"""Public schema. Id zero in hand means empty. Card order also defines stable reshuffles."""
CARDS = (
    "AscendersBane", "Barricade", "Bash", "BattleTrance", "Bloodletting", "Bludgeon",
    "BodySlam", "DefendIronclad", "DemonForm", "FiendFire", "Hemokinesis", "Impervious",
    "Inflame", "IronWave", "Offering", "PommelStrike", "ShrugItOff", "StrikeIronclad",
    "Thunderclap", "Tremble", "TwinStrike", "Uppercut", "Whirlwind",
)
CARD_NAMES = ("",) + tuple(name + suffix for name in CARDS for suffix in ("", "+"))
CARD_COUNT = len(CARD_NAMES) - 1  # AscendersBane+ is reserved, never legal
STARTER = ("StrikeIronclad",) * 5 + ("DefendIronclad",) * 4 + ("Bash",)
ENCOUNTERS = (
    "LoneNibbit", "FuzzyWurmCrawler", "ShrinkerBeetle", "Nibbits",
    "ShrinkerBeetleAndFuzzyWurmCrawler", "Mawler", "BygoneEffigy", "Byrdonis",
    "CeremonialBeast",
)
MONSTERS = ("", "Nibbit", "FuzzyWurmCrawler", "ShrinkerBeetle", "Mawler",
            "BygoneEffigy", "Byrdonis", "CeremonialBeast")
MOVES = ("", "BUTT_MOVE", "SLICE_MOVE", "HISS_MOVE", "FIRST_ACID_GOOP", "INHALE",
         "ACID_GOOP", "SHRINKER_MOVE", "CHOMP_MOVE", "STOMP_MOVE", "CLAW_MOVE",
         "RIP_AND_TEAR_MOVE", "ROAR_MOVE", "SLEEP_MOVE", "WAKE_MOVE", "SLASHES_MOVE",
         "SWOOP_MOVE", "PECK_MOVE", "STAMP_MOVE", "PLOW_MOVE", "STUNNED",
         "BEAST_CRY_MOVE", "CRUSH_MOVE")

PLAYER = ("hp", "block", "energy", "turn", "played", "strength", "vulnerable", "shrink",
          "demon_form", "barricade", "no_draw", "ringing", "hand_size", "draw_size",
          "discard_size", "exhaust_size", "encounter", "ascension", "steps", "roared")
ENEMY = ("hp", "max_hp", "block", "strength", "vulnerable", "weak", "plow",
         "kind", "intent", "damage_per_hit", "hits")
FIELDS = (PLAYER + tuple(f"enemy{i}_{k}" for i in range(2) for k in ENEMY)
          + tuple(f"hand{i}" for i in range(10))
          + tuple(f"{pile}:{card}" for pile in ("draw", "discard", "exhaust") for card in CARD_NAMES[1:]))
OBS_SIZE = len(FIELDS)
ACTIONS = 21
MAX_DECK = 32


def card_code(name):
    if not name or name == "AscendersBane+" or name not in CARD_NAMES:
        raise ValueError(f"Unsupported card {name!r}")
    return CARD_NAMES.index(name)


def cuda_enums(cap=MAX_DECK):
    def enum(names, start):
        return "enum { " + ", ".join(f"{k}={i}" for i, k in enumerate(names, start)) + " };\n"
    return (enum(CARDS, 0) + enum(MOVES[1:], 1)
            + enum(("M_" + k for k in MONSTERS[1:]), 1)
            + enum(("E_" + k for k in ENCOUNTERS), 0)
            + f"enum {{ NC={CARD_COUNT}, CAP={cap}, OBS={OBS_SIZE}, NA={ACTIONS} }};\n")
