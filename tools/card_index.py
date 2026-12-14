"""Extract constant declarations from the pinned source for authoring GPU rules.

This index describes names and literal properties, never authorizes a card for
gameplay. native_cards.py checks for an independently implemented effect.
"""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
models = root/".reference/sts2-sim/src/Sts2Sim.Core/Models"
classes = ["Ironclad","Silent","Defect","Regent","Necrobinder","Fool"]
membership = {}
for j,name in enumerate(classes):
    txt = (models/"CardPools"/(name+"CardPool.cs")).read_text(encoding="utf8")
    # Regent declares several epoch groups before the ordered combat pool.
    # Only the actual OfficialCardTypes initializer defines generation order.
    txt = txt.split("Type[] OfficialCardTypes =",1)[1].split(";",1)[0]
    for c in re.findall(r"typeof\((?:\w+\.)*(\w+)\)",txt):
        membership[c] = j

rows = {}
excluded=[]
multiplayer_cards=[]
for path in sorted((models/"Cards").glob("*.cs")):
    name = path.stem
    txt = re.sub(r"//[^\n]*","",path.read_text(encoding="utf-8-sig"))
    if not re.search(r'sealed class \w+\s*:\s*(Generated)?CardModel',txt):
        continue
    def get(pattern,default=""):
        match = re.search(pattern,txt)
        return match[1] if match else default
    spec = re.search(r'new\(\s*(-?\d+),\s*(-?\d+),\s*CardType\.(\w+),\s*CardRarity\.(\w+),\s*TargetType\.(\w+),\s*(\w+),\s*(\w+),\s*(\w+),',txt)
    cost = int(get(r'CanonicalEnergyCost\s*=>\s*(-?\d+)\s*;',spec[1] if spec else "-1"))
    star = int(get(r'CanonicalStarCost\s*=>\s*(-?\d+)\s*;',spec[2] if spec else "0"))
    cardtype = get(r'CardType Type\s*=>\s*CardType\.(\w+)',spec[3] if spec else "")
    rarity = get(r'CardRarity Rarity\s*=>\s*CardRarity\.(\w+)',spec[4] if spec else "")
    target = get(r'TargetType TargetType\s*=>\s*TargetType\.(\w+)',spec[5] if spec else "")
    colorless = get(r'IsColorless\s*=>\s*(\w+)',spec[6] if spec else "")=="true"
    role = 6 if colorless else membership.get(name,7)
    multiplayer = 'IsMultiplayerOnly => true' in txt
    if multiplayer: multiplayer_cards.append(name)
    if re.search(r'CanBeGeneratedInCombat\s*=>\s*false',txt): excluded.append(name)
    grade = {"Common":0,"Uncommon":1,"Rare":2}.get(rarity,-1) if not multiplayer else -1
    kind = {"Attack":1,"Skill":2,"Power":3,"Curse":4,"Status":5}.get(cardtype,0)
    aim = {"AnyEnemy":1,"AllEnemies":2,"RandomEnemy":3,"AnyAlly":4}.get(target,0)
    kw = get(r"CanonicalKeywords\s*=>\s*([^;]+)")
    if spec: kw=txt[spec.end():].split("m,")[0]
    def flags(text):
        return sum(1<<i for i,s in enumerate(["Exhaust","Ethereal","Retain","Innate","Unplayable","Sly","Eternal"])
                   if "CardKeyword."+s in text)
    base=flags(kw)
    plus=(base|flags(" ".join(re.findall(r"AddKeyword\([^)]*\)",txt))))&~flags(" ".join(re.findall(r"RemoveKeyword\([^)]*\)",txt)))
    if spec:
        for add,remove in re.findall(r'(?:true|false),\s*(null|CardKeyword\.\w+),\s*(null|CardKeyword\.\w+)',txt):
            plus=(plus|flags(add))&~flags(remove)
    reduced = int(get(r"ReduceEnergyCost\((\d+)\)","0"))
    if spec and re.search(r"true,\s*(?:null|CardKeyword\.\w+),\s*(?:null|CardKeyword\.\w+)",txt): reduced=1
    x = "IsXEnergyCost => true" in txt or (spec and spec[7]=="true")
    costs = (-2,-2) if x else (cost,max(-1,cost-reduced))
    rows[name]=(role,grade,kind,aim,*costs,max(0,star),base,plus)
header = "# Literal declarations only. Rebuild with tools/card_index.py against sts2-sim v0.115.0.0.\n# role, rarity, kind, target, cost, upgraded cost, star cost, keyword flags, upgraded flags\nINDEX = {\n"
text=header+"".join(f"    {k!r}: {v},\n" for k,v in sorted(rows.items()))+"}\n"
text+=f"EXCLUDED_GENERATION={tuple(excluded)!r}\nMULTIPLAYER={tuple(multiplayer_cards)!r}\n"
text+=f"POOL_ORDER={tuple(membership)!r}\n"
(root/"sts2gpu/card_index.py").write_text(text,encoding='utf8')
