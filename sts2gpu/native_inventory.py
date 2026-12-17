"""Serialise pre-existing native inventory. No on-pickup event is replayed."""
RELICS = (
    "BurningBlood", "Anchor", "Vajra", "Lantern", "BloodVial", "BagOfPreparation",
    "Strawberry", "Pear", "Mango", "RegalPillow", "OldCoin", "MealTicket", "BowlerHat",
    "JuzuBracelet", "EternalFeather", "ChosenCheese", "StoneHumidifier", "PaelsWing",
    "GoldenPearl", "PreciseScissors", "SmallCapsule", "ArcaneScroll", "Circlet",
    "Pomander", "NewLeaf", "BigMushroom", "FragrantMushroom", "ScrollBoxes",
    "Akabeko", "BagOfMarbles", "BronzeScales", "CentennialPuzzle",
    "OddlySmoothStone", "RedMask", "StrikeDummy", "RedSkull", "HappyFlower",
    "GremlinHorn", "HornCleat", "Kusarigama", "LetterOpener", "MercuryHourglass",
    "Nunchaku", "Orichalcum", "OrnamentalFan", "Pantograph", "ParryingShield",
    "PenNib", "PetrifiedToad", "ReptileTrinket", "SelfFormingClay", "TwistedFunnel",
    "Vambrace", "Kunai", "Shuriken", "TungstenRod", "WhiteBeastStatue",
    "StoneCalendar", "MeatOnTheBone", "TheAbacus", "MembershipCard", "LeesWaffle",
    "CaptainsWheel", "LizardTail",
    "DataDisk", "GoldPlatedCables", "RunicCapacitor", "Pendulum", "Candelabra", "Gorget",
    "FestivePopper", "Permafrost", "TuningFork", "RippleBasin", "SparklingRouge",
    "MiniatureCannon", "ArtOfWar", "Bellows", "BookOfFiveRings", "Planisphere",
    "VenerableTeaSet", "LuckyFysh", "DragonFruit", "WarPaint", "Whetstone", "StoneCracker",
    "CharonsAshes", "JossPaper", "CloakClasp", "Pocketwatch", "IceCream",
    "SneckoSkull", "SlingOfCourage", "GalacticDust", "Brimstone", "ExerciseMat",
    # 96..116 reserved for Ancient options owned by the route.
    "CursedPearl", "DowsingRod", "HeftyTablet", "LargeCapsule", "LeafyPoultice", "NeowsBones",
    "NeowsSacrifice", "PrecariousShears", "SilkenTress", "SilverCrucible", "BoomingConch",
    "FishingRod", "Kaleidoscope", "LeadPaperweight", "LostCoffer", "NeowsTorment",
    "PhialHolster", "WingedBoots", "LavaRock", "NutritiousOyster", "NeowsTalisman",
    "RingOfTheSnake", "CrackedCore", "DivineRight", "BoundPhylactery", "SongBow",
    "SymbioticVirus", "EmotionChip", "Metronome", "PowerCell", "BoneFlute", "BookRepairKnife",
    "Regalite", "FuneraryMask", "Ocarina", "WhittlingKnife", "FencingManual", "ChemicalX",
    "MummifiedHand", "DemonTongue", "IntimidatingHelmet", "RainbowRing", "Fertilizer",
    "IvoryTile", "NinjaScroll", "ScreamingFlagon", "Bread", "Chandelier", "BeatingRemnant",
    "GamePiece", "RazorTooth", "UnceasingTop", "LunarPastry", "Tingsha", "ToughBandages",
    "PaperPhrog", "PaperKrane", "Twine", "FrozenEgg", "MoltenEgg", "ToxicEgg", "LavaLamp",
    "AmethystAubergine", "TinyMailbox",
    "LastingCandy", "PotionBelt",
    "Girya", "Shovel", "PrayerWheel", "WhiteStar", "TheCourier", "Cauldron",
    "DingyRug", "DollysMirror", "MiniatureTent", "Orrery",
    "GamblingChip", "SturdyClamp", "VexingPuzzlebox", "RuinedHelmet", "HelicalDart",
    "MiniRegent", "OrangeDough", "BigHat", "Bookmark", "ConductorsBaton", "BeltBuckle",
    "BizarreLamp", "BurningSticks", "GhostSeed", "RingingTriangle", "Toolbox",
    "UndyingSigil", "VitruvianMinion", "UnsettlingLamp",
    "BoneTea", "EmberTea", "TeaOfDiscourtesy", "PaelsBlood", "VeryHotCocoa",
    "PaelsFlesh", "RoyalPoison", "Sai", "SealOfGold", "PumpkinCandle", "Ectoplasm",
    "BathRobes", "BathTowel", "DarkstonePeriapt", "DaughterOfTheWind",
    "FakeAnchor", "FakeBloodVial", "FakeHappyFlower", "FakeLeesWaffle", "FakeMango",
    "FakeOrichalcum", "FakeStrikeDummy", "FakeVenerableTeaSet", "ForgottenSoul", "HandDrill",
    "LostWisp", "MightyWings", "MrStruggles", "ObsidianVice", "PollinousCore",
    "SwordOfJade", "SwordOfStone", "TheBoot", "Thumbscrew", "TormentousCollar",
    "BlessedAntler", "Crossbow", "DelicateFrond", "DiamondDiadem", "IronClub",
    "JeweledMask", "LoomingFruit", "PaelsEye", "PaelsTears", "PhilosophersStone",
    "BloodSoakedRose", "RunicPyramid", "SandCastle", "SignetRing", "SpikedGauntlets",
    "ThrowingAxe", "ToastyMittens", "WarHammer",
    "Kifuda", "GnarledHammer", "MysticLighter", "PunchDagger", "RoyalStamp", "WingCharm",
    "Byrdpip", "Byrdine", "HistoryCourse", "FakeSneckoEye", "FakeMerchantsRug", "SneckoEye",
)

POTIONS = (
    None, "FirePotion", "BlockPotion", "StrengthPotion", "ExplosiveAmpoule", "EnergyPotion",
    "WeakPotion", "VulnerablePotion", "SwiftPotion", "FlexPotion", "DexterityPotion",
    "SpeedPotion", "BloodPotion", "PoisonPotion", "PotionOfDoom", "StarPotion",
    "PrecisionPotion", "BlessingOfTheForge", "Clarity", "CureAll", "Fortifier",
    "FyshOil", "HeartOfIron", "LiquidBronze", "PotionOfBinding", "PowderedDemise",
    "RadiantTincture", "RegenPotion", "StableSerum", "BoneBrew", "Ashwater",
    "GamblersBrew", "BeetleJuice", "FairyInABottle", "FruitJuice", "GigantificationPotion",
    "LuckyTonic", "MazalethsGift", "ShacklingPotion", "ShipInABottle", "GhostInAJar",
    "PotionShapedRock", "GlowwaterPotion", "FoulPotion", "BottledPotential",
    "EntropicBrew", "FocusPotion", "PotionOfCapacity", "SneckoOil", "TouchOfInsanity",
    "LiquidMemories", "DropletOfPrecognition", "AttackPotion", "SkillPotion",
    "PowerPotion", "ColorlessPotion", "OrobicAcid", "CosmicConcoction",
    "EssenceOfDarkness", "CunningPotion", "PotOfGhouls", "CrystallineEuphoria",
    "Duplicator", "SoldiersStew",
    "Ambergris", "BottledSong", "DistilledChaos", "KingsCourage",
)

# Source order matters to both UnstableShuffle and PotionFactory.NextItem.
# Each row lists a shared pool followed by the six character contributions.
_RELIC_POOLS = (
    ("Akabeko BowlerHat Candelabra EternalFeather GremlinHorn HornCleat JossPaper Kusarigama "
     "LastingCandy LetterOpener LuckyFysh MercuryHourglass MiniatureCannon Nunchaku Orichalcum "
     "OrnamentalFan Pantograph ParryingShield Pear PenNib Permafrost PetrifiedToad Planisphere "
     "ReptileTrinket RippleBasin SparklingRouge StoneCracker TinyMailbox TuningFork Vambrace",
     "PaperPhrog SelfFormingClay", "Tingsha TwistedFunnel", "GoldPlatedCables SymbioticVirus",
     "GalacticDust Regalite", "BookRepairKnife FuneraryMask", "Ocarina WhittlingKnife"),
    ("AmethystAubergine Anchor BagOfMarbles BagOfPreparation BloodVial BookOfFiveRings BronzeScales "
     "CentennialPuzzle FestivePopper Gorget HappyFlower JuzuBracelet Lantern MealTicket "
     "OddlySmoothStone Pendulum PotionBelt RedMask RegalPillow Strawberry StrikeDummy Vajra "
     "VenerableTeaSet WarPaint Whetstone",
     "RedSkull", "SneckoSkull", "DataDisk", "FencingManual", "BoneFlute", "ExerciseMat"),
    ("ArtOfWar BeatingRemnant Bellows CaptainsWheel Chandelier CloakClasp FrozenEgg GamblingChip "
     "GamePiece Girya IceCream IntimidatingHelmet Kunai LizardTail Mango MeatOnTheBone MoltenEgg "
     "MummifiedHand OldCoin Pocketwatch PrayerWheel RainbowRing RazorTooth Shovel Shuriken "
     "StoneCalendar SturdyClamp TheCourier ToxicEgg TungstenRod UnceasingTop UnsettlingLamp "
     "VexingPuzzlebox WhiteBeastStatue WhiteStar",
     "CharonsAshes DemonTongue RuinedHelmet", "HelicalDart PaperKrane ToughBandages",
     "EmotionChip PowerCell Metronome", "LunarPastry MiniRegent OrangeDough", "BigHat Bookmark IvoryTile",
     "ConductorsBaton Fertilizer Twine"),
    ("BeltBuckle Bread BurningSticks Cauldron ChemicalX DingyRug DollysMirror DragonFruit GhostSeed "
     "GnarledHammer Kifuda LavaLamp LeesWaffle MembershipCard MiniatureTent MysticLighter Orrery "
     "PunchDagger RingingTriangle RoyalStamp ScreamingFlagon SlingOfCourage TheAbacus Toolbox WingCharm",
     "Brimstone", "NinjaScroll", "RunicCapacitor", "VitruvianMinion", "UndyingSigil", "BizarreLamp"),
)
_POTION_POOLS = (
    ("AttackPotion BlockPotion ColorlessPotion DexterityPotion EnergyPotion ExplosiveAmpoule FirePotion "
     "FlexPotion PowerPotion SkillPotion SpeedPotion StrengthPotion SwiftPotion VulnerablePotion WeakPotion",
     "BloodPotion", "PoisonPotion", "FocusPotion", "StarPotion", "PotionOfDoom", "PrecisionPotion"),
    ("BlessingOfTheForge Clarity CureAll Duplicator Fortifier FyshOil GamblersBrew HeartOfIron "
     "LiquidBronze PotionOfBinding PowderedDemise RadiantTincture RegenPotion StableSerum TouchOfInsanity",
     "Ashwater", "CunningPotion", "PotionOfCapacity", "KingsCourage", "BoneBrew", "BottledSong"),
    ("BeetleJuice BottledPotential DistilledChaos DropletOfPrecognition EntropicBrew FairyInABottle "
     "FruitJuice GigantificationPotion LiquidMemories LuckyTonic MazalethsGift OrobicAcid ShacklingPotion "
     "ShipInABottle SneckoOil", "SoldiersStew", "GhostInAJar", "EssenceOfDarkness",
     "CosmicConcoction", "PotOfGhouls", "CrystallineEuphoria"),
)
_NO_SHOP = {"AmethystAubergine", "BowlerHat", "LuckyFysh", "OldCoin", "TheCourier"}
_NO_LATE = set(("AmethystAubergine BookOfFiveRings BowlerHat DragonFruit FrozenEgg Girya JuzuBracelet "
                "LastingCandy LuckyFysh MealTicket MoltenEgg OldCoin Planisphere Shovel ToxicEgg "
                "WhiteBeastStatue WhiteStar").split())


def _strict_names(supported, pools):
    rest = sorted({n for group in pools for items in group for n in items.split()} - set(supported))
    return supported + (None,)*max(0,128-len(supported)) + tuple(rest)


# Unimplemented content is indexed for strict-mode diagnostics only. These ids
# cannot enter an explicit loadout or silently become another item.
STRICT_RELICS = _strict_names(RELICS, _RELIC_POOLS)
STRICT_POTIONS = _strict_names(POTIONS, _POTION_POOLS)
LOADOUT_RELICS = tuple(n for i, n in enumerate(RELICS)
                       if not 96 <= i <= 116 or i in (105, 106, 107, 113, 114))


# Canonical IsTradable in the pinned Core, ordered by ModelId.Entry.
# Runtime consumption and removal are checked on the device.
_TRADABLE = """
Akabeko AmethystAubergine Anchor ArtOfWar BagOfMarbles BagOfPreparation BeatingRemnant Bellows
BeltBuckle BigHat BizarreLamp BloodVial BoneFlute Bookmark BookOfFiveRings BookRepairKnife
BowlerHat Bread Brimstone BronzeScales BurningSticks Candelabra CaptainsWheel CentennialPuzzle
Chandelier CharonsAshes ChemicalX Circlet CloakClasp ConductorsBaton DataDisk DemonTongue DingyRug
DragonFruit EmotionChip EternalFeather ExerciseMat FencingManual Fertilizer FestivePopper FrozenEgg
FuneraryMask GalacticDust GamblingChip GamePiece GhostSeed Girya GoldPlatedCables Gorget
GremlinHorn HappyFlower HelicalDart HornCleat IceCream IntimidatingHelmet IvoryTile JossPaper
JuzuBracelet Kunai Kusarigama Lantern LastingCandy LavaLamp LetterOpener LizardTail LuckyFysh
LunarPastry MealTicket MeatOnTheBone MembershipCard MercuryHourglass Metronome MiniatureCannon
MiniatureTent MiniRegent MoltenEgg MummifiedHand MysticLighter NinjaScroll Nunchaku Ocarina
OddlySmoothStone OrangeDough Orichalcum OrnamentalFan Pantograph PaperKrane PaperPhrog
ParryingShield Pendulum PenNib Permafrost PetrifiedToad Planisphere Pocketwatch PowerCell
PrayerWheel RainbowRing RazorTooth RedMask RedSkull Regalite RegalPillow ReptileTrinket
RingingTriangle RippleBasin RuinedHelmet RunicCapacitor ScreamingFlagon SelfFormingClay Shovel
Shuriken SlingOfCourage SneckoSkull SparklingRouge StoneCalendar StoneCracker StrikeDummy
SturdyClamp SymbioticVirus TheAbacus TheCourier Tingsha TinyMailbox Toolbox ToughBandages ToxicEgg
TungstenRod TuningFork Twine TwistedFunnel UnceasingTop UndyingSigil UnsettlingLamp Vajra Vambrace
VenerableTeaSet VexingPuzzlebox VitruvianMinion WhiteBeastStatue WhiteStar WhittlingKnife WingCharm
""".split()


def cuda_inventory():
    """Generate immutable rarity pools and item metadata. All draws run on device."""
    if len(STRICT_RELICS) > 256 or len(STRICT_POTIONS) > 256:
        raise ValueError("Inventory lookup requires wider than eight-bit model IDs")
    def table(name, values):
        return "__device__ __constant__ unsigned char "+name+"[]={"+",".join(map(str, values))+"};\n"

    def pool(prefix, names, groups):
        ids, bounds = [], [0]
        grades = [0]*len(names)
        for grade, items in enumerate(groups):
            for group in items:
                for name in group.split():
                    i = names.index(name)
                    grades[i] = grade
                    ids.append(i)
                bounds.append(len(ids))
        return (table(prefix+"_ids", ids) + table(prefix+"_bounds", bounds)
                + table(prefix+"_grade", grades))

    flags = [int(n in _NO_SHOP) + 2*int(n in _NO_LATE) for n in STRICT_RELICS]
    # GetOutOfCombatPool concatenates the unfiltered character pool and
    # SharedPotionPool. Filtering by rarity is a separate operation.
    shared=sorted(name for grade in _POTION_POOLS for name in grade[0].split())
    personal=[_POTION_POOLS[g][role+1] for role in range(6)
              for g in ((0,1,2) if role==5 else (0,2,1))]
    return (f"enum {{ INVENTORY_RELICS={len(RELICS)} }};\n"
            + pool("gpu_relic", STRICT_RELICS, _RELIC_POOLS)
            + pool("gpu_potion", STRICT_POTIONS, _POTION_POOLS)
            + table("gpu_potion_unfiltered",[STRICT_POTIONS.index(n) for n in personal+shared])
            + table("gpu_trade_rank", [1+_TRADABLE.index(n) if n in _TRADABLE else 0
                                       for n in STRICT_RELICS])
            + table("gpu_relic_flags", flags))


def pack_inventory(relics=None, potions=None):
    """Ownership words, potion slots, belt slots and excess Circlet copies."""
    if isinstance(relics, str) or isinstance(potions, str):
        raise TypeError("Inventory arguments must be sequences of model names")
    relics, potions = list(relics or ()), list(potions or ())
    if len(potions) > (5 if "PotionBelt" in relics else 3):
        raise ValueError("Potion count exceeds belt capacity")
    extra = max(0, relics.count("Circlet")-1)
    if len(set(relics)) + extra != len(relics):
        raise ValueError("Only Circlet is stackable")
    mask = 0
    for name in relics:
        if name not in LOADOUT_RELICS:
            raise ValueError(f"Unsupported relic {name!r}")
        mask |= 1 << RELICS.index(name)
    words = [((mask >> (32*i)) + 2**31) % 2**32 - 2**31 for i in range(8)]
    ids = []
    for name in potions + [None] * (5 - len(potions)):
        if name not in POTIONS:
            raise ValueError(f"Unsupported potion {name!r}")
        ids.append(POTIONS.index(name))
    return tuple(words[:4] + ids[:3] + words[4:] + ids[3:] + [extra])
