"""A card enters the CUDA pools only with explicit effect code or lifecycle hooks."""
from pathlib import Path
import re
from .card_index import INDEX

def declared():
    text = Path(__file__).with_name("effects.cuh").read_text(encoding="utf8")
    names = set(re.findall(r"case N_(\w+):",text.split("// EXPLICIT PLAY")[1].split("// END PLAY")[0]))
    # Curses and status cards with only keyword/turn hooks, never played.
    names.update(("AscendersBane BadLuck Clumsy CurseOfTheBell Debt Decay Doubt Folly Greed "
                  "Guilty Injury Normality PoorSleep Regret Shame Sadness Writhe").split())
    result = {name:{} for name in names}
    if names-set(INDEX):
        raise ValueError("Missing card definitions "+str(names-set(INDEX)))
    result["Shiv"]={"meta":{"aim":1}}
    result["Apparition"]={"meta":{"up":1}}
    return result

RULES = declared()

def cuda_rules(names):
    return ""
