"""Exercise campaign progression on fresh seeds using a fixed public-information policy."""
import argparse
from collections import Counter
import json
from pathlib import Path

import torch

from .native import I, P, NativeRunEnv, PHASES, ROLES, native_kernel


class Guide:
    def __init__(self, env, variant="guide"):
        if variant not in ("guide","discovery"):
            raise ValueError(variant)
        self.entry=variant+"_step"
        self.env = env
        self.action = torch.empty(env.n, device=env.device, dtype=torch.long)
        self.kernel = native_kernel(env.device,("guide_step","discovery_step"),True)
        self.args = (I(env.n), *(P(x.data_ptr()) for x in (env.features,env.legal,self.action)))

    def __call__(self):
        self.kernel(self.env.n,self.env._stream,self.args,self.entry)
        return self.action


@torch.no_grad()
def check(n, seed, ascension, character,strict=True,variant="guide"):
    env = NativeRunEnv(n, seed=seed, character=character, ascension=ascension, autoreset=False,strict=strict)
    guide = Guide(env,variant)
    counts = torch.zeros((len(PHASES),n),device="cuda",dtype=torch.int32)
    invalid = torch.zeros(n,device="cuda",dtype=torch.bool)
    for t in range(4096):
        live = env.legal.ne(0)
        result = env.step(guide())
        counts.scatter_add_(0,result.phase[None].long(),live[None].int())
        invalid.logical_or_(result.invalid)
        if t%128==127 and result.outcome.ne(0).all().item():
            break
    if invalid.any() or (result.outcome==0).any():
        raise AssertionError("Invalid action or unfinished campaign")
    if not torch.equal(counts.sum(0),result.steps):
        raise AssertionError("Step accounting mismatch")
    final = torch.stack((result.outcome,result.act,result.floor,result.steps,result.hp)).cpu()
    histogram = dict(zip(PHASES,counts.sum(1).tolist()))
    report = {"policy":variant, "episodes":n, "seed":seed, "character":character,
              "ascension":ascension, "decisions":sum(histogram.values()),"by_phase":histogram,
              "outcomes":dict(Counter(final[0].tolist())), "by_role":{}}
    faults=env.truncation_report()
    report.update(strict=strict,fault_count=len(faults),examples_of_faults=faults[:20])
    for j,role in enumerate(ROLES):
        subset = final[:,(j-seed)%6::6] if character=="all" else final if role==character else None
        if subset is None or subset.size(1)==0:
            continue
        report["by_role"][role] = dict(episodes=subset.size(1),act2=int(subset[1].ge(2).sum()),
            act3=int(subset[1].eq(3).sum()),wins=int(subset[0].eq(1).sum()),
            max_floor=int(subset[2].max()),max_steps=int(subset[3].max()))
    # Replay the first observed victory or deepest run through an independent one-lane instance.
    victories = (final[0]==1).nonzero().flatten()
    i = int(victories[0]) if len(victories) else int(final[2].argmax())
    single = NativeRunEnv(1, seed=seed+i, character=character, ascension=ascension, autoreset=False,strict=strict)
    agent = Guide(single,variant)
    trace = torch.empty(int(final[3,i]),dtype=torch.int16,device="cuda")
    for k in range(len(trace)):
        action = agent()
        trace[k].copy_(action[0])
        end = single.step(action)
    replay = torch.stack((end.outcome,end.act,end.floor,end.steps,end.hp)).cpu()
    if not torch.equal(replay[:,0],final[:,i]):
        raise AssertionError("Single-lane and batch disagree")
    report["example"] = dict(seed=seed+i,role=ROLES[(seed+i)%6] if character=="all" else character,
                             outcome=int(final[0,i]),hp=int(final[4,i]),floor=int(final[2,i]),
                             actions=trace.tolist())
    return report


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--envs",type=int,default=24576)
    p.add_argument("--seed",type=int,default=2000000000)
    p.add_argument("--ascension",type=int,default=0)
    p.add_argument("--character",choices=(*ROLES,"all"),default="all")
    p.add_argument("--variant",choices=("guide","discovery"),default="guide")
    p.add_argument("--out",type=Path)
    a=p.parse_args()
    report=check(a.envs,a.seed,a.ascension,a.character,variant=a.variant)
    if a.out:
        a.out.parent.mkdir(exist_ok=True,parents=True)
        a.out.write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps({k:v for k,v in report.items() if k!="example"}))
