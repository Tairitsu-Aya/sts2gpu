"""Ironclad-specific lifecycle hooks outside the general effect table.

The single-player selectable pool excludes multiplayer-only cards. Break is
available to explicitly supplied Ancient decks. Dominate's post-play effect is
already implemented by effect_after and is registered here for dispatch.
"""
RED_CARDS = tuple("""
    Aggression Brand Break Cascade Cinder Colossus CrimsonMantle Cruelty Dominate
    DrumOfBattle EvilEye ExpectAFight FightMe ForgottenRitual Havoc Hellraiser
    HowlFromBeyond InfernalBlade Inferno Juggling Mangle MoltenFist NotYet
    OneTwoPunch Pillage PrimalForce SecondWind SetupStrike Stampede Stoke Thrash
    Unmovable Unrelenting Vicious
""".split())
