"""Encounter IDs and CUDA move tables for the standard, solo simulator.

Registry order follows src/Sts2Sim.Core/Content/Acts. The initial 20 IDs are
stable for existing policies. Other IDs are assigned in ordinal name order and
remain reserved even if a specific mechanic is not implemented yet.
"""
import re
from .catalog import ENCOUNTERS

FIRST = ENCOUNTERS + (
    "TunnelerWeak", "HunterKillerNormal", "SpinyToadNormal", "EntomancerElite",
    "KnowledgeDemonBoss", "DevotedSculptorWeak", "FrogKnightNormal",
    "OwlMagistrateNormal", "SoulNexusElite", "AeonglassBoss", "QueenBoss")
ACTS = {
    "Overgrowth": """CubexConstruct FlyconidNormal Fogmog FuzzyWurmCrawler Inklets
        Mawler Nibbits LoneNibbit ShrinkerBeetleAndFuzzyWurmCrawler RubyRaiders
        ShrinkerBeetle SlimesNormal SlimesWeak SlitheringStrangler
        SnappingJaxfruitAndFlyconid VineShambler BygoneEffigy Byrdonis
        PhrogParasite CeremonialBeast TheKin Vantom""".split(),
    "Underdocks": """CorpseSlugsNormal CultistsNormal FossilStalkerNormal
        GremlinMercNormal HauntedShipNormal LivingFogNormal PunchConstructNormal
        SeapunkNormal SewerClamNormal TwoTailedRatsNormal CorpseSlugsWeak
        SeapunkWeak SludgeSpinnerWeak ToadpolesWeak PhantasmalGardenersElite
        SkulkingColonyElite TerrorEelElite LagavulinMatriarchBoss SoulFyshBoss
        WaterfallGiantBoss""".split(),
    "Hive": """BowlbugsNormal BowlbugsWeak ChompersNormal DecimillipedeElite
        EntomancerElite ExoskeletonsNormal ExoskeletonsWeak HunterKillerNormal
        KaiserCrabBoss InfestedPrismsElite KnowledgeDemonBoss LouseProgenitorNormal
        MytesNormal OvicopterNormal SlumberingBeetleNormal SpinyToadNormal
        TheInsatiableBoss TheObscuraNormal ThievingHopperWeak TunnelerWeak""".split(),
    "Glory": """AxebotsNormal ConstructMenagerieNormal DevotedSculptorWeak
        AeonglassBoss FabricatorNormal FrogKnightNormal GlobeHeadNormal
        KnightsElite MechaKnightElite OwlMagistrateNormal QueenBoss
        ScrollsOfBitingNormal ScrollsOfBitingWeak SlimedBerserkerNormal
        SoulNexusElite TestSubjectBoss TheLostAndForgottenNormal TurretOperatorWeak""".split()
}
ALL_ENCOUNTERS = FIRST + tuple(sorted(set(sum(ACTS.values(), []))-set(FIRST)))
# Forced event rooms are not members of any map's ordinary encounter pool.
# Keep their ids separate so the map encounter RNG is unchanged.
EVENT_FIGHTS = ("MysteriousKnightEvent", "DenseVegetationEvent", "PunchOffEvent",
                "BattlewornDummy1", "BattlewornDummy2", "BattlewornDummy3", "FakeMerchantEvent")
EVENT_ACT = dict(zip(EVENT_FIGHTS, (2, 1, 1, 3, 3, 3, 1)))
ALL_FIGHTS = ALL_ENCOUNTERS + EVENT_FIGHTS
ENCOUNTER_IDS = {name: i for i, name in enumerate(ALL_FIGHTS)}

# Each row is a model's actual move label, base/Deadly damage, hit count,
# successor index, optional block (base/Tough), and Strength (base/Deadly).
# Special hooks (powers, random/conditional transitions, phases) live in CUDA.
def move(label, damage=0, hits=None, *, to=None, block=0, strength=0):
    def pair(v):
        return v if isinstance(v,tuple) else (v,v)
    return (label, *pair(damage), *pair(int(bool(damage)) if hits is None else hits),
            to, *pair(block), *pair(strength))


# Min/max HP pairs are inclusive. The first move is the initial intent.
MONSTERS = {
    "Seapunk": ((44,46), (47,49), [
        move("SEA_KICK_MOVE",(11,13)), move("SPINNING_KICK_MOVE",2,4),
        move("BUBBLE_BURP_MOVE",block=(7,8),strength=(1,2))]),
    "CalcifiedCultist": ((38,41),(39,42),[move("INCANTATION_MOVE"),move("DARK_STRIKE_MOVE",(9,11),to=1,strength=2)]),
    "DampCultist": ((51,53),(52,54),[move("INCANTATION_MOVE"),move("DARK_STRIKE_MOVE",(1,3),to=1,strength=(5,6))]),
    "SewerClam": (56,58,[move("JET_MOVE",(10,11)),move("PRESSURIZE_MOVE",strength=4)]),
    "PunchConstruct": (55,60,[move("READY_MOVE",block=10),move("FAST_PUNCH_MOVE",(5,6),2),
                              move("STRONG_PUNCH_MOVE",(14,16))]),
    "SludgeSpinner": ((37,39),(41,42),[move("OIL_SPRAY_MOVE",(8,9)),move("SLAM_MOVE",(11,12)),
                                        move("RAGE_MOVE",(6,7),strength=3)]),
    "FossilStalker": ((51,53),(54,56),[move("LATCH_MOVE",(12,14)),move("TACKLE_MOVE",(9,11)),
                                        move("LASH_MOVE",(3,4),2)]),
    "Toadpole": ((21,25),(22,26),[move("SPIKEN_MOVE"),move("SPIKE_SPIT_MOVE",(3,4),3),
                                   move("WHIRL_MOVE",(7,8))]),
    "HauntedShip": (63,67,[move("HAUNT_MOVE"),move("SWIPE_MOVE",(13,14)),move("STOMP_MOVE",(4,5),3,to=1)]),
    "SkulkingColony": (75,80,[move("ZOOM_MOVE",(14,16)),move("ZOOM_MOVE_2",(14,16)),
                               move("INERTIA_MOVE",(9,11),strength=(2,4)),move("PIERCING_STABS_MOVE",(7,8),2)]),
    "TerrorEel": (140,150,[move("CRASH_MOVE",(16,18)),move("THRASH_MOVE",(3,4),3,to=0),
                            move("STUNNED"),move("TERROR_MOVE")]),
    "LagavulinMatriarch": (222,233,[move("SLEEP_MOVE"),move("SLASH_MOVE",(19,21)),
        move("DISEMBOWEL_MOVE",(9,10),2),move("SLASH2_MOVE",(12,14),block=(12,14)),
        move("SOUL_SIPHON_MOVE",strength=2,to=1),move("STUNNED",to=1)]),
    "WaterfallGiant": (240,250,[move("PRESSURIZE_MOVE"),move("STOMP_MOVE",(15,16)),
        move("RAM_MOVE",(10,11)),move("SIPHON_MOVE"),move("PRESSURE_GUN_MOVE",(20,23)),
        move("PRESSURE_UP_MOVE",(13,14),to=1),move("ABOUT_TO_BLOW_MOVE"),move("EXPLODE_MOVE",0,1,to=7)]),
    "SoulFysh": (211,221,[move("BECKON_MOVE"),move("DE_GAS_MOVE",(16,18)),move("GAZE_MOVE",(7,8)),
                           move("FADE_MOVE"),move("SCREAM_MOVE",(13,15))]),
    "CubexConstruct": (65,70,[move("CHARGE_UP_MOVE",strength=2),
        move("REPEATER_BLAST_MOVE",(7,8),strength=2),move("REPEATER_BLAST_MOVE_2",(7,8),strength=2),
        move("EXPEL_MOVE",(5,6),2,to=1)]),
    "VineShambler": (61,64,[move("SWIPE_MOVE",(6,7),2),move("GRASPING_VINES_MOVE",(8,9)),
                             move("CHOMP_MOVE",(16,18))]),
    "LouseProgenitor": ((134,136),(138,141),[move("WEB_CANNON_MOVE",(9,10)),
        move("CURL_AND_GROW_MOVE",block=(14,18),strength=(5,7)),move("POUNCE_MOVE",(14,16))]),
    "Chomper": ((60,64),(63,67),[move("CLAMP_MOVE",(8,9),2),move("SCREECH_MOVE")]),
    "MechaKnight": (300,320,[move("CHARGE_MOVE",(25,30)),move("FLAMETHROWER_MOVE",(8,12)),
                              move("WINDUP_MOVE",block=15,strength=5),move("HEAVY_CLEAVE_MOVE",(35,40),to=1)]),
    "GlobeHead": (148,158,[move("SHOCKING_SLAP",(13,14)),move("THUNDER_STRIKE",(6,7),3),
                            move("GALVANIC_BURST",(16,17),strength=2)]),
    "SlimedBerserker": (261,281,[move("VOMIT_ICHOR_MOVE"),move("FURIOUS_PUMMELING_MOVE",(4,5),4),
                                  move("LEECHING_HUG_MOVE",strength=3),move("SMOTHER_MOVE",(30,33))]),
    "TheInsatiable": (321,341,[move("LIQUIFY_GROUND_MOVE"),move("THRASH_MOVE",(8,9),2),
        move("LUNGING_BITE_MOVE",(28,31)),move("SALIVATE_MOVE",strength=(2,3)),
        move("THRASH_MOVE_2",(8,9),2,to=1)]),
    "CorpseSlug": ((25,27),(27,29),[move("WHIP_SLAP_MOVE",3,2),move("GLOMP_MOVE",(8,9)),
                                    move("GOOP_MOVE",to=0),move("STUNNED")]),
    "PhantasmalGardener": ((26,31),(27,32),[move("BITE_MOVE",5),move("LASH_MOVE",7),
                                            move("FLAIL_MOVE",1,3),move("ENLARGE_MOVE",strength=(2,3))]),
    "LeafSlimeS": ((11,15),(12,16),[move("TACKLE_MOVE",(3,4)),move("GOOP_MOVE")]),
    "TwigSlimeS": ((7,11),(8,12),[move("TACKLE_MOVE",(4,5))]),
    "LeafSlimeM": ((32,35),(33,36),[move("STICKY_SHOT"),move("CLUMP_SHOT",(8,9))]),
    "TwigSlimeM": ((26,28),(27,29),[move("STICKY_SHOT_MOVE"),move("POKEY_POUNCE_MOVE",(11,12))]),
    "SnappingJaxfruit": ((31,33),(34,36),[move("ENERGY_ORB_MOVE",(3,4),strength=2)]),
    "Flyconid": ((47,49),(51,53),[move("VULNERABLE_SPORES_MOVE"),move("FRAIL_SPORES_MOVE",(8,9)),
                                  move("SMASH_MOVE",(11,12))]),
    "SlitheringStrangler": ((53,55),(54,56),[move("CONSTRICT"),move("THWACK",(7,8),block=5,to=0),
                                             move("LASH",(12,13))]),
    "Inklet": ((11,17),(12,18),[move("JAB_MOVE",(3,4)),move("PIERCING_GAZE_MOVE",(10,11),to=0),
                                move("WHIRLWIND_MOVE",(2,3),3)]),
    "Vantom": (173,183,[move("INK_BLOT_MOVE",(7,8)),move("INKY_LANCE_MOVE",(6,7),2),
                        move("DISMEMBER_MOVE",(26,30)),move("PREPARE_MOVE",strength=2)]),
    "AxeRubyRaider": ((20,22),(21,23),[move("SWING_1",(5,6)),move("SWING_2",(5,6)),move("BIG_SWING",(12,13))]),
    "AssassinRubyRaider": ((18,23),(19,24),[move("KILLSHOT_MOVE",(10,11))]),
    "BruteRubyRaider": ((30,33),(31,34),[move("BEAT_MOVE",(7,8)),move("ROAR_MOVE",strength=3)]),
    "CrossbowRubyRaider": ((18,21),(19,22),[move("RELOAD_MOVE",block=3),move("FIRE_MOVE",(14,16))]),
    "TrackerRubyRaider": ((21,25),(22,26),[move("TRACK_MOVE"),move("HOUNDS_MOVE",1,(8,9),to=1)]),
    "Myte": ((61,67),(64,69),[move("TOXIC_MOVE"),move("BITE_MOVE",(13,15)),
                               move("SUCK_MOVE",(4,6),strength=(2,3))]),
    "Exoskeleton": ((24,28),(26,30),[move("SKITTER_MOVE",1,(3,4)),move("MANDIBLES_MOVE",(8,9)),
                                    move("ENRAGE_MOVE",strength=2)]),
    "InfestedPrism": (161,171,[move("JAB_MOVE",(15,17)),move("JAB_MOVE_2",(15,17)),
                                move("WHIRLWIND_MOVE",(5,6),3),move("PULSATE_MOVE",(8,10))]),
    "BowlbugRock": ((45,48),(46,49),[move("HEADBUTT_MOVE",(15,16)),move("STUNNED")]),
    "BowlbugEgg": ((21,22),(23,24),[move("BITE_MOVE",(7,8))]),
    "BowlbugSilk": ((40,43),(41,44),[move("TOXIC_SPIT_MOVE"),move("THRASH_MOVE",(4,5),2)]),
    "BowlbugNectar": ((35,38),(36,39),[move("THRASH_MOVE",3),move("BUFF_MOVE",strength=(15,16)),
                                       move("THRASH2_MOVE",3,to=2)]),
    "KinFollower": ((58,59),(62,63),[move("QUICK_SLASH_MOVE",5),move("BOOMERANG_MOVE",2,2),
                                     move("POWER_DANCE_MOVE",strength=(2,3))]),
    "KinPriest": (190,199,[move("ORB_OF_FRAILTY_MOVE",(8,9)),move("ORB_OF_WEAKNESS_MOVE",(8,9)),
                           move("BEAM_MOVE",3,3),move("RITUAL_MOVE",strength=(2,3))]),
    "SlumberingBeetle": (86,89,[move("SNORE_MOVE"),move("ROLL_OUT_MOVE",(16,18),strength=2,to=1),
                                 move("STUNNED",to=1)]),
    "TheLost": (93,99,[move("DEBILITATING_SMOG",strength=2),move("EYE_LASERS",(4,5),2)]),
    "TheForgotten": (106,111,[move("MIASMA",block=8),move("DREAD",(13,15))]),
    "LivingShield": (55,65,[move("SHIELD_SLAM_MOVE",6),move("SMASH_MOVE",(16,18),strength=3,to=1)]),
    "TurretOperator": (41,51,[move("UNLOAD_MOVE",(3,4),5),move("UNLOAD_MOVE_2",(3,4),5),
                              move("RELOAD_MOVE",strength=1)]),
    "Crusher": (209,219,[move("THRASH_MOVE",(12,14)),move("ENLARGING_STRIKE_MOVE",4),
                         move("BUG_STING_MOVE",(6,7),2),move("ADAPT_MOVE",strength=(2,3)),
                         move("GUARDED_STRIKE_MOVE",(12,14),block=18)]),
    "Rocket": (199,209,[move("CALCULATING_MOVE",(3,4)),move("PRECISE_SMASH_MOVE",(18,20)),
                         move("CHARGE_UP_MOVE",strength=(2,3)),move("ROCKET_CLAW_MOVE",(31,35)),
                         move("RECHARGE_MOVE")]),
    "ScrollOfBiting": ((30,37),(33,39),[move("CHOMP",(14,16),to=2),move("CHEW",(5,6),2),
                                         move("MORE_TEETH",strength=2,to=1)]),
    "DecimillipedeSegment": ((40,46),(46,52),[move("WRITHE_MOVE",(5,6),2,to=2),
            move("BULK_MOVE",(6,7),strength=2,to=0),move("CONSTRICT_MOVE",(8,9),to=1),
            move("DEAD_MOVE"),move("REATTACH_MOVE")]),
    "TestSubject": (100,111,[move("BITE_MOVE",(20,22)),move("SKULL_BASH_MOVE",(14,16),to=0),
               move("RESPAWN_MOVE"),move("MULTI_CLAW_MOVE",(10,11),3,to=3),
               move("PHASE3_LACERATE_MOVE",(10,11),3),move("BIG_POUNCE",45),
               move("BURNING_GROWL_MOVE",strength=(2,3),to=4)]),
    "Fogmog": (74,78,[move("ILLUSION_MOVE"),move("SWIPE_MOVE",(8,9),strength=1),
                       move("SWIPE_RANDOM_MOVE",(8,9),strength=1),move("HEADBUTT_MOVE",(14,16),to=1)]),
    "EyeWithTeeth": (6,6,[move("DISTRACT_MOVE",to=0),move("REVIVE_MOVE")]),
    "TheObscura": (123,129,[move("ILLUSION_MOVE"),move("PIERCING_GAZE_MOVE",(10,11)),
                            move("SAIL_MOVE"),move("HARDENING_STRIKE_MOVE",(6,7))]),
    "Parafright": (21,21,[move("SLAM_MOVE",(16,17),to=0),move("REVIVE_MOVE")]),
    "PhrogParasite": ((61,64),(66,68),[move("INFECT_MOVE"),move("LASH_MOVE",(4,5),4)]),
    "Wriggler": ((17,21),(18,22),[move("SPAWNED_MOVE"),move("NASTY_BITE_MOVE",(6,7)),
                                   move("WRIGGLE_MOVE",strength=2,to=1)]),
    "Axebot": (70,80,[move("HAMMER_UPPERCUT_MOVE",(14,18)),move("ONE_TWO_MOVE",(10,11),2,to=0),
                      move("BOOT_UP_MOVE",to=0)]),
    "FlailKnight": (101,108,[move("WAR_CHANT",strength=3),move("FLAIL_MOVE",(9,10),2),move("RAM_MOVE",(15,17))]),
    "SpectralKnight": (93,97,[move("HEX"),move("SOUL_SLASH",(15,17)),move("SOUL_FLAME",(3,4),3)]),
    "MagiKnight": (82,89,[move("POWER_SHIELD_MOVE",(6,7),block=(5,9)),move("DAMPEN_MOVE"),
                          move("RAM_MOVE",(10,11)),move("PREP_MOVE",block=(5,9)),move("MAGIC_BOMB",(35,40),to=2)]),
    "LivingFog": (80,82,[move("ADVANCED_GAS_MOVE",(8,9)),move("BLOAT_MOVE",(5,6)),
                         move("SUPER_GAS_BLAST_MOVE",(8,9),to=1)]),
    "GasBomb": (7,8,[move("EXPLODE_MOVE",(8,9))]),
    "Ovicopter": ((124,130),(126,132),[move("LAY_EGGS_MOVE"),move("SMASH_MOVE",(16,17)),
                       move("TENDERIZER_MOVE",(7,8),to=0),move("NUTRITIONAL_PASTE_MOVE",strength=(3,4),to=1)]),
    "ToughEgg": ((14,18),(15,19),[move("HATCH_MOVE"),move("NIBBLE_MOVE",(4,5),to=1)]),
    "Fabricator": (150,155,[move("FABRICATE_MOVE"),move("FABRICATING_STRIKE_MOVE",(18,21)),
                           move("DISINTEGRATE_MOVE",(11,13))]),
    "Guardbot": ((16,20),(17,21),[move("GUARD_MOVE")]),
    "Noisebot": ((18,23),(19,24),[move("NOISE_MOVE")]),
    "Zapbot": ((18,23),(19,24),[move("ZAP",(14,15),strength=2)]),
    "Stabbot": ((18,23),(19,24),[move("STAB_MOVE",(11,12))]),
    "GremlinMerc": ((47,49),(51,53),[move("GIMME_MOVE",(7,8),2),move("DOUBLE_SMASH_MOVE",(6,7),2),
                                      move("HEHE_MOVE",(8,9),strength=2)]),
    "FatGremlin": ((13,17),(14,18),[move("SPAWNED_MOVE"),move("FLEE_MOVE",to=1)]),
    "SneakyGremlin": ((10,14),(11,15),[move("SPAWNED_MOVE"),move("TACKLE_MOVE",(9,10),to=1)]),
    "ThievingHopper": (79,84,[move("THIEVERY_MOVE",(17,19)),move("FLUTTER_MOVE"),move("HAT_TRICK_MOVE",(21,23)),
                              move("NAB_MOVE",(14,16)),move("ESCAPE_MOVE",to=4),move("STUNNED")]),
    "TwoTailedRat": ((17,21),(18,22),[move("SCRATCH_MOVE",(8,9)),move("DISEASE_BITE_MOVE",(6,7)),
                                       move("SCREECH_MOVE"),move("CALL_FOR_BACKUP_MOVE")]),
    "MysteriousKnight": (101,108,[move("WAR_CHANT",strength=3),move("FLAIL_MOVE",(9,10),2),
                                  move("RAM_MOVE",(15,17))]),
    "BattleFriendV1": (75,75,[move("IDLE")]),
    "BattleFriendV2": (150,150,[move("IDLE")]),
    "BattleFriendV3": (300,300,[move("IDLE")]),
    "FakeMerchantMonster": (165,175,[move("SWIPE_MOVE",(13,15)),move("SPEW_COINS_MOVE",2,8),
                                      move("THROW_RELIC_MOVE",(9,10)),move("ENRAGE_MOVE",strength=2)]),
}
LAYOUTS = {
    "MysteriousKnightEvent":["MysteriousKnight"], "DenseVegetationEvent":["Wriggler"]*4,
    "PunchOffEvent":["PunchConstruct"]*2, "BattlewornDummy1":["BattleFriendV1"],
    "BattlewornDummy2":["BattleFriendV2"], "BattlewornDummy3":["BattleFriendV3"],
    "FakeMerchantEvent":["FakeMerchantMonster"],
    "SeapunkWeak": ["Seapunk"], "SeapunkNormal": ["CalcifiedCultist","Seapunk"],
    "CultistsNormal": ["CalcifiedCultist","DampCultist"], "SewerClamNormal":["SewerClam"],
    "PunchConstructNormal":["PunchConstruct"], "SludgeSpinnerWeak":["SludgeSpinner"],
    "FossilStalkerNormal":["FossilStalker"], "ToadpolesWeak":["Toadpole","Toadpole"],
    "HauntedShipNormal":["HauntedShip"], "SkulkingColonyElite":["SkulkingColony"],
    "TerrorEelElite":["TerrorEel"], "LagavulinMatriarchBoss":["LagavulinMatriarch"],
    "WaterfallGiantBoss":["WaterfallGiant"], "SoulFyshBoss":["SoulFysh"],
    "CubexConstruct":["CubexConstruct"], "VineShambler":["VineShambler"],
    "LouseProgenitorNormal":["LouseProgenitor"], "ChompersNormal":["Chomper","Chomper"],
    "TheInsatiableBoss":["TheInsatiable"], "MechaKnightElite":["MechaKnight"],
    "GlobeHeadNormal":["GlobeHead"], "SlimedBerserkerNormal":["SlimedBerserker"],
    "CorpseSlugsWeak":["CorpseSlug"]*2, "CorpseSlugsNormal":["CorpseSlug"]*3,
    "PhantasmalGardenersElite":["PhantasmalGardener"]*4,
    "ConstructMenagerieNormal":["PunchConstruct","CubexConstruct","CubexConstruct"],
    "Inklets":["Inklet"]*3, "Vantom":["Vantom"],
    "SnappingJaxfruitAndFlyconid":["SnappingJaxfruit","Flyconid"],
    "SlimesWeak":["LeafSlimeS","LeafSlimeM","TwigSlimeS"],
    "SlimesNormal":["TwigSlimeM","LeafSlimeM","LeafSlimeS","TwigSlimeS"],
    "SlitheringStrangler":["SnappingJaxfruit","SlitheringStrangler"],
    "FlyconidNormal":["LeafSlimeM","Flyconid"],
    "RubyRaiders":["AxeRubyRaider","AssassinRubyRaider","BruteRubyRaider"],
    "MytesNormal":["Myte"]*2, "ExoskeletonsWeak":["Exoskeleton"]*3,
    "ExoskeletonsNormal":["Exoskeleton"]*4, "InfestedPrismsElite":["InfestedPrism"],
    "BowlbugsNormal":["BowlbugRock","BowlbugEgg","BowlbugNectar"],
    "BowlbugsWeak":["BowlbugRock","BowlbugEgg"],
    "TheKin":["KinFollower","KinFollower","KinPriest"],
    "SlumberingBeetleNormal":["BowlbugRock","BowlbugSilk","SlumberingBeetle"],
    "TheLostAndForgottenNormal":["TheLost","TheForgotten"],
    "TurretOperatorWeak":["LivingShield","TurretOperator"],
    "KaiserCrabBoss":["Crusher","Rocket"],
    "ScrollsOfBitingNormal":["ScrollOfBiting"]*4, "ScrollsOfBitingWeak":["ScrollOfBiting"]*3,
    "DecimillipedeElite":["DecimillipedeSegment"]*3, "TestSubjectBoss":["TestSubject"],
    "Fogmog":["Fogmog"],"TheObscuraNormal":["TheObscura"],"PhrogParasite":["PhrogParasite"],
    "GremlinMercNormal":["GremlinMerc"], "ThievingHopperWeak":["ThievingHopper"],
    "LivingFogNormal":["LivingFog"], "TwoTailedRatsNormal":["TwoTailedRat"]*3,
    "OvicopterNormal":["Ovicopter"], "AxebotsNormal":["Axebot"],
    "FabricatorNormal":["Fabricator"], "KnightsElite":["FlailKnight","SpectralKnight","MagiKnight"],
}
SUPPORTED_ENCOUNTERS = tuple(e for e in ALL_ENCOUNTERS if e in FIRST or e in LAYOUTS)
KIND_IDS = {name: i+20 for i,name in enumerate(MONSTERS)}
MOVE_BASE = 65
MOVE_LABELS = tuple(row[0] for _,_,moves in MONSTERS.values() for row in moves)


def _xxh64_short(text):
    """XXH64(seed=0) for the short ASCII encounter keys used by RoomFactory."""
    mask = 2**64-1
    p1,p2,p3,p4,p5 = (11400714785074694791,14029467366897019727,1609587929392839161,
                       9650029242287828579,2870177450012600261)
    def rot(v, k):
        v &= mask
        return ((v << k) | (v >> (64-k))) & mask
    data = text.encode("ascii")
    if len(data)>=32:
        raise ValueError("Unexpected long encounter key")
    h = p5+len(data)
    while len(data)>=8:
        h ^= rot(int.from_bytes(data[:8],"little")*p2,31)*p1
        h = (rot(h,27)*p1+p4)&mask
        data = data[8:]
    if len(data)>=4:
        h ^= int.from_bytes(data[:4],"little")*p1
        h = (rot(h,23)*p2+p3)&mask
        data = data[4:]
    for char in data:
        h = rot(h^(char*p5),11)*p1 & mask
    h = (h^(h>>33))*p2 & mask
    h = (h^(h>>29))*p3 & mask
    return h^(h>>32)


def encounter_hash(name):
    if name == "PunchOffEvent":
        return _xxh64_short("PUNCH_OFF_EVENT_ENCOUNTER")
    overrides = {"RubyRaiders":"RUBY_RAIDERS_NORMAL","SlitheringStrangler":"SLITHERING_STRANGLER_NORMAL"}
    key = overrides.get(name,re.sub(r"(?<=[a-z0-9])(?=[A-Z])","_",name).upper())
    return _xxh64_short(key) if name in {"SlimesWeak","SlimesNormal","RubyRaiders","FlyconidNormal",
        "SlitheringStrangler","CorpseSlugsNormal","CorpseSlugsWeak","BowlbugsNormal","BowlbugsWeak",
        "TwoTailedRatsNormal","DecimillipedeElite","ScrollsOfBitingNormal","ScrollsOfBitingWeak"} else 0


def cuda_encounters():
    """Compile the verified encounter registry into CUDA read-only tables."""
    def table(ctype, name, rows):
        return "__device__ __constant__ " + ctype + " " + name + "[]={" + ",".join(
            "{"+",".join(map(str,r))+"}" for r in rows) + "};\n"
    def hp_pair(bounds):
        if not isinstance(bounds, tuple):
            return (bounds,1)
        return (bounds[0],bounds[1]-bounds[0]+1)

    code = "enum { "+", ".join(f"E_{name}={i}" for name,i in ENCOUNTER_IDS.items() if i>=20)+" };\n"
    code += "enum { "+", ".join(f"M_{name}={i}" for name,i in KIND_IDS.items())+" };\n"
    code += """struct FxUnit { short hp,count,high,highCount,first; };
struct FxMove { short lo,hi,hits,highHits,next,block,highBlock,strength,highStrength; };
struct FxFight { unsigned char act,count,roster[5]; };
"""
    units, moves, layouts = [], [], []
    for kind, (normal, high, rows) in MONSTERS.items():
        start = len(moves)+MOVE_BASE
        if not rows or any(not (1 <= hp_pair(x)[1] <= 32) for x in (normal,high)):
            raise ValueError(f"Invalid move or HP-width metadata in {kind}")
        units.append((*hp_pair(normal), *hp_pair(high), start))
        for i,row in enumerate(rows):
            offset = (i+1)%len(rows) if row[5] is None else row[5]
            if not 0<=offset<len(rows):
                raise ValueError(f"Invalid move in {kind}")
            moves.append((*row[1:5], start+offset, *row[6:]))
    for name in ALL_FIGHTS:
        act = EVENT_ACT.get(name) or next(i for i,lst in zip((1,1,2,3),ACTS.values()) if name in lst)
        roster = LAYOUTS.get(name,[])
        if name not in FIRST and not 1 <= len(roster) <= 5:
            raise ValueError(f"Encounter lacks a valid initial roster: {name}")
        units_list = ",".join(str(KIND_IDS[k]) for k in roster) or "0"
        layouts.append((act,len(roster),"{"+units_list+"}"))
    code += table("FxUnit","fx_units",units)
    code += table("FxMove","fx_moves",moves)
    code += table("FxFight","fx_fights",layouts)
    code += "__device__ __constant__ unsigned long long fx_hashes[]={" + ",".join(
        f"{encounter_hash(name)}ULL" for name in ALL_FIGHTS)+"};\n"
    code += f"""enum {{ FX_MOVE_BASE={MOVE_BASE}, FX_FIGHT_COUNT={len(layouts)} }};
__device__ __forceinline__ bool fight_supported(int enc) {{
    return unsigned(enc)<FX_FIGHT_COUNT && (enc<20 || fx_fights[enc].count>0);
}}
__device__ __forceinline__ int fight_act(int enc) {{
    return unsigned(enc)<FX_FIGHT_COUNT ? fx_fights[enc].act : 0;
}}
"""
    return code
