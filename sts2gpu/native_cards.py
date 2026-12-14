"""GPU card registration. Only cards with an effect implementation enter the pools."""
from .card_index import INDEX, POOL_ORDER, EXCLUDED_GENERATION

STATUS = ("Burn","Wound","Slimed","Void","Fear","Infection","FranticEscape","Beckon","Toxic")
# The stored ID remains stable as new effects are activated. Blank entries in
# the public names table are not legal cards. Compiling literal data is not
# sufficient to register a card.
from .effects import RULES, cuda_rules
from .native_orbs import ORB_CARDS
from .native_special import SPECIAL_CARDS
from .native_red import RED_CARDS
from .native_necro import NECRO_CARDS
from pathlib import Path
import re


def support_cards():
    text=Path(__file__).with_name("skills.cuh").read_text("utf8")
    return tuple(re.findall(r"case N_(\w+):",text.split("// SKILL DISPATCH")[1].split("// END SKILL")[0]))

SKILL_CARDS=support_cards()


def registry(base):
    names = base + STATUS
    extra=set(RULES)|set(ORB_CARDS)|set(SPECIAL_CARDS)|set(NECRO_CARDS)|set(SKILL_CARDS)
    if Path(__file__).with_name("final_cards.cuh").exists():
        from .native_final import FINAL_CARDS
        extra.update(FINAL_CARDS)
    extra.update(("ByrdonisEgg","Dowsing","SpoilsMap","LanternKey"))
    if Path(__file__).with_name("red_cards.cuh").is_file():
        extra.update(RED_CARDS)
    return names + tuple(n if n in extra else "" for n in sorted(set(INDEX)-set(names)))


def cuda_cards(names,strict=False):
    meta = []
    pools = {}
    all_names = names[:85] + tuple(sorted(set(INDEX)-set(names[:85])))
    for i,name in enumerate(names):
        if strict and not name: name=all_names[i]
        if not name:
            meta.append((-1,-1,0,0,0,0,0,0,0))
            continue
        role,grade,kind,aim,cost,plus,stars,kw,up = INDEX[name]
        if name=="MadScience":
            kind,aim=1,1
        if name in ("Mirage","Prolong","Apparition","SecretWeapon","SecretTechnique","ThinkingAhead"):
            up&=~(2 if name=="Apparition" else 1)
        if name in RULES:
            meta_override=RULES[name].get("meta",{})
            aim=meta_override.get("aim",aim)
            cost=meta_override.get("cost",cost)
            plus=meta_override.get("plus",plus)
            kw=meta_override.get("kw",kw)
            up=meta_override.get("up",up)
        meta.append((role,grade,kind,aim,cost,plus,stars,kw,up))
        if grade>=0 and role<7 and kind in (1,2,3):
            for rarity in (-1,grade):
                for k in (-1,kind):
                    pools.setdefault((role,rarity,k),[]).append(i)
    def table(name,ctype,values):
        return f"__device__ __constant__ {ctype} {name}[]={{"+",".join(map(str,values))+"};\n"
    out = ("enum NativeCardIds {" + ",".join(f"N_{name}={i}" for i,name in enumerate(all_names) if name) + "};\n"
        + "struct CardMeta { signed char role,grade,kind,aim,cost,plus,stars,kw,up; };\n"
        +table("card_index","CardMeta",["{"+",".join(map(str,r))+"}" for r in meta]))
    ranks=[]; ids=[]
    inverse=[0]*(len(names)*4)
    rank={n:i for i,n in enumerate(POOL_ORDER)}
    for role in range(7):
        for grade in range(-1,3):
            for kind in (-1,1,2,3):
                pool=pools.get((role,grade,kind),[])
                pool.sort(key=lambda t: (rank.get(all_names[t],len(rank)),all_names[t]))
                ranks.append(len(ids));ids+=pool
                for pos,code in enumerate(pool):
                    inverse[4*code+2*(grade>=0)+(kind>0)]=pos+1
    ranks.append(len(ids))
    for k in range(96):
        extra=96+k%16
        if ranks[k+1]-ranks[k]+ranks[extra+1]-ranks[extra]>192:
            raise ValueError("Combined card pool exceeds native rank mask")
    out+="__device__ const unsigned char pool_inverse[]={"+",".join(map(str,inverse))+"};\n"
    out+=table("pool_boundary","int",ranks)+table("pool_id","int",ids)
    out+=table("implemented_card","unsigned char",[int(bool(n)) for n in names])
    out+=table("ng_block","unsigned char",[int(n in EXCLUDED_GENERATION) for n in all_names])
    out+=table("skill_card","unsigned char",[int(n in SKILL_CARDS) for n in names])
    out+='''__device__ __forceinline__ int card_role(int t){ return card_index[t].role; }
__device__ __forceinline__ bool card_enabled(int t){return t>=0 && t<int(sizeof(card_index)/sizeof(CardMeta)) && implemented_card[t];}
__device__ __forceinline__ int card_kind(int t){ return card_index[t].kind; }
__device__ __forceinline__ int card_grade(int t){ return card_index[t].grade; }
__device__ __forceinline__ int expanded_roll(int role,int grade,int kind,int ban_type,unsigned long long random){
    if(unsigned(role)>=7 || grade < -1 || grade>2 || kind>3) return -1;
    int k=16*role+4*(grade+1)+(kind>0?kind:0);
    int first=pool_boundary[k], n=pool_boundary[k+1]-first;
    if (!n) return -1;
    int offset=int(__umul64hi(random,(unsigned long long)n));
    int id=pool_id[first+offset];
    if(id!=ban_type) return id;
    return n>1?pool_id[first+(offset+1==n?0:offset+1)]:-1;
}
'''
    return out+cuda_rules(names)
