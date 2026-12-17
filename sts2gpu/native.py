"""Batched single-player campaigns running on CUDA."""
from __future__ import annotations

import ctypes as ct
from functools import lru_cache
from pathlib import Path
from typing import NamedTuple

import torch

from .backend import Kernel, I, P
from .catalog import CARDS, cuda_enums
from .native_cards import registry, cuda_cards
from .native_encounters import ALL_FIGHTS as NATIVE_ENCOUNTERS, ALL_FIGHTS as SUPPORTED_ENCOUNTERS, cuda_encounters
from .native_inventory import pack_inventory
from . import native_inventory


def _int(name, value, low, high):
    if type(value) is not int or not low <= value <= high:
        raise ValueError(f"{name} must be an integer in [{low}, {high}]")
    return value


PHASES = ("combat", "ancient", "map", "reward", "shop", "rest", "treasure", "event",
          "upgrade", "remove", "select", "transform", "boss_choice", "discard","inventory","card_choice","target_six","special_choice","necro_choice","skill_choice","pile_choice","deck_page")
ROLES = ("Ironclad", "Silent", "Defect", "Regent", "Necrobinder", "Fool")
MAX_HP = (80,70,75,75,66,77)
RUN_CARDS = registry(CARDS + ("Dazed", "Wither", "Neutralize", "Survivor", "Zap", "Dualcast",
    "FallingStar", "Venerate", "Bodyguard", "Unleash", "FoolishShot") + ("",)*6 + (
    "Adrenaline", "Backflip", "DaggerSpray", "Dash", "Deflect", "LegSweep", "Slice", "SuckerPunch",
    "BeamCell", "DoubleEnergy", "Ftl", "GoForTheEyes", "Leap", "Skim", "Supercritical", "SweepingBeam",
    "Alignment", "AstralPulse", "CelestialMight", "CloakOfStars", "Comet", "GammaBlast", "GatherLight", "SolarStrike",
    "Bury", "Defile", "Defy", "Parse", "Reap", "Sow", "Wisp",
    "Anguish", "WahCho", "WahChoKi", "WahSweep", "WahTouch"))


def native_card(name):
    if not isinstance(name,str) or name.endswith("++"):
        raise ValueError(f"Invalid card name: {name!r}")
    for basic in ("Strike", "Defend"):
        if name.rstrip("+") in (basic+role for role in ROLES):
            name = basic+"Ironclad"+("+" if name.endswith("+") else "")
    base = name.removesuffix("+")
    if not base or base not in RUN_CARDS or (name.endswith("+") and base in ("Dazed","Wither","AscendersBane","Burn","Wound","FranticEscape","Infection","Slimed","Void","Beckon","Toxic")):
        raise ValueError(f"Card is not supported by NativeRunEnv: {name}")
    return 1+2*RUN_CARDS.index(base)+int(name.endswith("+"))


def _card_order():
    import re
    slugs = [re.sub(r"(?<=[A-Za-z0-9])(?=[A-Z])", "_", name).upper() for name in RUN_CARDS]
    order = sorted(slugs)
    pub = sorted(RUN_CARDS)
    return ("__device__ __constant__ int card_order[]={" + ",".join(str(order.index(s)) for s in slugs) + "};\n"
            + "__device__ __constant__ int public_card_order[]={" + ",".join(str(pub.index(n)) for n in RUN_CARDS) + "};\n")
PILE_CAP = 16384
PILE_INLINE = 256
PAGE_ROW = 1664 + 3*(PILE_INLINE-96) + PILE_INLINE
BATTLE_WORDS = PAGE_ROW+2
ROUTE_WORDS = 1480
REFERENCE_RULESET = 'sts2-sim-0.115.0.0'
INTERACTIVE_RULESET = 'interactive'
RULESETS = (REFERENCE_RULESET, INTERACTIVE_RULESET)
RULESET_ROW = 1479
DECK_PAGE = 53
MAX_DECK = 3 * DECK_PAGE
FEATURES = 96


def native_source(names=("run_step","run_observe"),heroes=False,strict=False):
    """The CUDA translation unit, without allocating or initializing a device."""
    run = "run_step" in names or "guide_step" in names
    parts = ["combat.cu"]
    if run:
        parts += ["encounters.cuh"]
        parts += ["heroes.cuh", "heropool.cuh"]
        parts += ["route.cuh", "map.cuh"]
        for header in ("route_content.cuh", "inventory.cuh", "orbs.cuh", "player_cards.cuh", "effects.cuh", "red_cards.cuh", "necro.cuh", "skills.cuh", "final_cards.cuh"):
            if Path(__file__).with_name(header).exists():
                parts.append(header)
        parts.append("ancient.cuh")
        if "run_step" in names:
            parts.append("native.cuh")
        if "guide_step" in names:
            parts += ["guide.cuh"]
    code = ("#define NATIVE_RUN 1\n"+_card_order() if run else "") + cuda_enums(192 if run else 32)
    if run:
        if "orbs.cuh" in parts:
            code += "#define NATIVE_ORBS 1\n"
        if "effects.cuh" in parts:
            code += "#define NATIVE_EFFECTS 1\n"
        if "player_cards.cuh" in parts:
            code += "#define NATIVE_SPECIAL 1\n"
        if "red_cards.cuh" in parts:
            code += "#define NATIVE_RED 1\n"
        if "final_cards.cuh" in parts:
            code += "#define NATIVE_FINAL 1\n"
        if "inv_enchant_play(" in Path(__file__).with_name("inventory.cuh").read_text("utf8"):
            code += "#define NATIVE_ENCHANT 1\n"
        if "necro.cuh" in parts:
            code += "#define NATIVE_NECRO 1\n"
        if "skills.cuh" in parts:
            code += "#define NATIVE_SKILLS 1\n"
        if "special_choose(" in Path(__file__).with_name("player_cards.cuh").read_text("utf8"):
            code += "#define NATIVE_SPECIAL_CHOICES 1\n"
        code += "#define NATIVE_HEROES 1\n#define NATIVE_EXPANDED 1\n#define NATIVE_INVENTORY 1\n#define NATIVE_SCHEDULER 1\n"
        code += cuda_encounters()+cuda_cards(RUN_CARDS,strict)
        if strict:
            code += "#define NATIVE_STRICT 1\n"
        if hasattr(native_inventory,"cuda_inventory"):
            code += native_inventory.cuda_inventory()
    for f in parts:
        code += f'\n#line 1 "{f}"\n' + Path(__file__).with_name(f).read_text(encoding="utf8")
    return code


@lru_cache(None)
def native_kernel(device, names=("run_step","run_observe"), heroes=False, strict=False):
    device = torch.device(device)
    code = native_source(names, heroes, strict)
    with torch.cuda.device(device):
        torch.cuda.init()
        return Kernel(device, code, names)


@lru_cache(None)
def _dispatch_kernel(device):
    src=Path(__file__).with_name("dispatch.cuh").read_text(encoding="utf-8")
    with torch.cuda.device(device):
        return Kernel(device,src,("dispatch_index","dispatch_scan","dispatch_scatter","dispatch_local"))


class NativeStep(NamedTuple):
    features: torch.Tensor
    legal: torch.Tensor
    reward: torch.Tensor
    terminated: torch.Tensor
    truncated: torch.Tensor
    invalid: torch.Tensor
    outcome: torch.Tensor
    phase: torch.Tensor
    act: torch.Tensor
    floor: torch.Tensor
    steps: torch.Tensor
    hp: torch.Tensor
    choice_count: torch.Tensor
    encounter: torch.Tensor


class NativeRunEnv:
    """One independent lane per run. Outputs are views, overwritten on each call.

    encounter=None starts a campaign. A fixed encounter starts an isolated
    battle with no relics, intended for parity testing. Only public
    numeric observations are exposed. Private buffers include future RNG.

    The default follows the pinned single-player simulator, including its
    fixed Guards decision and end-of-combat power cleanup. The explicit
    interactive ruleset retains the additional choices of earlier builds.
    """
    def __init__(self, num_envs, *, seed=0, ascension=0, autoreset=True, max_steps=4096,
                 encounter=None, deck=None, hp=None, character="Ironclad", device="cuda",
                 relics=None, potions=None, strict=True, compact_reset=False, dispatch="direct",
                 overflow_pages=None, ruleset=REFERENCE_RULESET):
        if ruleset not in RULESETS:
            raise ValueError(f'Unknown campaign ruleset {ruleset!r}')
        self.ruleset=ruleset
        self.n = n = _int("num_envs", num_envs, 1, 2**21)
        self.ascension = _int("ascension", ascension, 0, 10)
        self.max_steps = _int("max_steps", max_steps, 1, 65536)
        self.autoreset = autoreset
        if type(autoreset) is not bool:
            raise TypeError("autoreset must be bool")
        if torch.device(device).type != "cuda" or not torch.cuda.is_available():
            raise RuntimeError("NativeRunEnv requires CUDA PyTorch")
        if encounter is None:
            enc = -1
        elif isinstance(encounter, str):
            enc = NATIVE_ENCOUNTERS.index(encounter)
        else:
            enc = _int("encounter", encounter, 0, len(NATIVE_ENCOUNTERS)-1)
        if enc>=0 and NATIVE_ENCOUNTERS[enc] not in SUPPORTED_ENCOUNTERS:
            raise NotImplementedError(f"Unported encounter: {NATIVE_ENCOUNTERS[enc]}")
        if potions is not None and len(potions)>3+2*int("PotionBelt" in (relics or ()))-int(ascension>=4):
            raise ValueError("Too many potions for the selected ascension")
        inventory=pack_inventory(relics,potions)
        self.character = character
        role = -1 if character == "all" else ROLES.index(character)
        hp = 0 if hp is None else _int("hp",hp,1,MAX_HP[role] if role>=0 else min(MAX_HP))
        cards = [] if deck is None else [native_card(c) for c in deck]
        if deck is not None:
            _int("deck size", len(cards), 1, MAX_DECK)
        self.spec = (n,ascension,autoreset,max_steps,enc,tuple(cards),hp,role,inventory,relics is None,ruleset,strict)
        self._deck = torch.tensor([*cards,*inventory[:7],int(relics is not None),*inventory[7:13],RULESETS.index(ruleset),inventory[13],0,0],device=device,dtype=torch.int32)
        self.device = self._deck.device
        self._stream = torch.cuda.current_stream(self.device)
        self.kernel = native_kernel(self.device,heroes=True,strict=strict)
        def make(*dims, dtype=torch.int32):
            return torch.empty(*dims, device=self.device, dtype=dtype)
        self._battle = make(BATTLE_WORDS,n)
        # One bitmap word per 32 spill pages. Ordinary lanes need no backing
        # allocation beyond the first 256 entries in each pile.
        requested = min(n,max(128,(n+127)//128)) if overflow_pages is None else _int(
            "overflow_pages",overflow_pages,1,n)
        self._arena_words=(requested+31)//32
        self.overflow_pages=self._arena_words*32
        # Four pile tails, route scratch, and independent special-choice bindings.
        self._arena = make(1+self._arena_words+self.overflow_pages*(4*(PILE_CAP-PILE_INLINE)+2*PILE_CAP))
        self._arena.zero_()
        self._arena[0].fill_(self._arena_words)
        self._battle[PAGE_ROW:].zero_()
        self._arena_ptr=P(self._arena.data_ptr())
        self._route = make(ROUTE_WORDS,n)
        self._rng = make(18,n,dtype=torch.int64)
        self.features = make(n,FEATURES,dtype=torch.float32)
        self.legal = make(n,dtype=torch.int64)
        self._result = make(40,n)
        self._flags = make(3,n,dtype=torch.bool)
        self._reward = make(n,dtype=torch.float32)
        self._reset_jobs = make(n+1) if compact_reset and autoreset else None
        if dispatch not in ("direct","hero","card","local"):
            raise ValueError("Unknown CUDA dispatch mode")
        self.dispatch = dispatch
        if dispatch!="direct":
            self._scheduler=_dispatch_kernel(self.device)
            if dispatch!="local":
                self._bins,self._keys,self._rank=make(1024),make(n),make(n)
            self._packed=make(2,n,dtype=torch.int64)
        self.result = NativeStep(self.features,self.legal,self._reward,*self._flags.unbind(),
                                 *self._result[:8].unbind())
        self._common = (I(n), *(P(t.data_ptr()) for t in (self._battle,self._route,self._rng,
            self._deck,self.features,self.legal,self._reward,self._flags,self._result)),
            I(len(cards)),I(hp),I(ascension),I(max_steps),I(autoreset),I(enc),I(role))
        self._seed = ct.c_uint64(_int("seed",seed,0,2**64-1))
        self._publish=(*self._common[:4],P(self.features.data_ptr()),self._arena_ptr)
        self.reset()

    def _launch(self, mode, ptr=0):
        with torch.cuda.device(self.device):
            if torch.cuda.current_stream(self.device) != self._stream:
                raise RuntimeError("Use the creation stream")
            work = self._reset_jobs if mode in (1,2,4) else None
            if work is not None:
                work[:1].zero_()
            queue = P(work.data_ptr() if work is not None else 0)
            self.kernel(self.n,self._stream,(*self._common,self._seed,I(mode),P(ptr),queue,self._arena_ptr),"run_step")
            if work is not None:
                self.kernel(self.n,self._stream,(*self._common,self._seed,I(5),P(0),queue,self._arena_ptr),"run_step")
            elif mode==4:
                self.kernel(self.n,self._stream,self._publish,"run_observe")
        return self.result

    def reset(self, seed=None):
        if seed is not None:
            self._seed = ct.c_uint64(_int("seed",seed,0,2**64-1))
        self._launch(0)
        return self.features,self.legal

    def _local_actions(self,actions):
        self._scheduler(((self.n+4095)//4096)*128,self._stream,(I(self.n),P(self._battle.data_ptr()),
            P(self._route.data_ptr()),P(actions.data_ptr()),P(self._packed.data_ptr())),"dispatch_local")
        return self._packed

    def step(self, actions):
        if (not isinstance(actions, torch.Tensor) or actions.device!=self.device or
            actions.dtype!=torch.int64 or actions.shape!=(self.n,) or not actions.is_contiguous()):
            raise ValueError(f"Expected contiguous int64 [{self.n}] on {self.device}")
        if self.dispatch=="direct":
            return self._launch(1,actions.data_ptr())
        if torch.cuda.current_stream(self.device)!=self._stream:
            raise RuntimeError("Use the creation stream")
        if self.dispatch=="local":
            return self._launch(4,self._local_actions(actions).data_ptr())
        self._bins.zero_()
        ptrs=tuple(P(t.data_ptr()) for t in (self._bins,self._keys,self._rank))
        self._scheduler(self.n,self._stream,(I(self.n),P(self._battle.data_ptr()),
            P(self._route.data_ptr()),P(actions.data_ptr()),*ptrs,
            I(1 if self.dispatch=="hero" else 2)),"dispatch_index")
        self._scheduler(128,self._stream,ptrs[:1],"dispatch_scan")
        self._scheduler(self.n,self._stream,(I(self.n),*ptrs,P(actions.data_ptr()),
            P(self._packed.data_ptr())),"dispatch_scatter")
        return self._launch(4,self._packed.data_ptr())

    def random_step(self):
        """Uniform legal action generated on the GPU using a separate policy stream."""
        return self._launch(2)

    def action_mask(self):
        return ((self.legal[:,None] >> torch.arange(64,device=self.device)) & 1).bool()

    def truncation_report(self):
        """Last truncation in each affected lane since reset. Never policy input."""
        faults = self._result[8:]
        lanes = torch.nonzero(faults[0],as_tuple=True)[0]
        fields = ("reason","steps","act","floor","phase","encounter","turn","hp",
                  "cards","hero","seed_low","seed_high","rule_id","event_id","decision","outcome",
                  "next_phase","special","skill","pile","effect","inventory",
                  *(f"hand{i}" for i in range(10)))
        return [dict(lane=i,**dict(zip(fields,nums)))
                for i,nums in zip(lanes.tolist(),faults[:,lanes].T.tolist())]

    def snapshot(self):
        return (self.spec, self._seed.value, self._battle.clone(), self._route.clone(),
                self._rng.clone(),self._arena.clone())

    def restore(self, snapshot):
        spec, seed, *states = snapshot
        buffers = (self._battle,self._route,self._rng)
        if len(states)==4:
            buffers+= (self._arena,)
        if (spec != self.spec or len(states)!=len(buffers) or
                any(a.shape!=b.shape or a.dtype!=b.dtype for a,b in zip(states,buffers))):
            raise ValueError("Incompatible snapshot")
        if len(states)==3:
            if states[0][PAGE_ROW].any():
                raise ValueError("Missing large-pile storage")
            self._arena[1:1+self._arena_words].zero_()
        for a,b in zip(states,buffers):
            b.copy_(a)
        self._seed = ct.c_uint64(seed)
        self._launch(3)
        return self.features,self.legal
