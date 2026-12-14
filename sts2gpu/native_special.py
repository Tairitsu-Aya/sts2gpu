"""Solo Regent and Fool effects dispatched by player_cards.cuh.

Only models with an implemented active effect or the status token they
generate belong here. Base costs, keywords and upgrades are in card_index.
"""
SPECIAL_CARDS = tuple("""
    SovereignBlade RefineBlade WroughtInWar TheSmith BeatIntoShape SummonForth
    SpoilsOfBattle BigBang Conqueror Bulwark Furnace SwordSage SeekingEdge Parry
    Genesis HiddenCache Glow Radiate ShiningStrike KnockoutBlow Hegemony LunarBlast
    ParticleWall Monologue PaleBlueDot BlackHole ChildOfTheStars TheSealedThrone
    CrescentSpear Arsenal NeutronAegis Convergence
    ArrowStab BlossomShot BowSmack Brace ChoFirm ChoReady DivineShot EpicRetrieval
    HeavyShot HobblingShot KiHop MelodicShot Nail Nock QuickShot Quiver
    Recall RepeatShot SkyShot TheShot TrickShot TwinShot Uproot WahHammer
    WhistlingArrows Wrest Archery ExplosiveArrows SerratedArrows Tune Yah
    Honing Quietus DislikeYou WahBlast WahSymphony KiWhip ChoKi ChoLimbs KiRest
    HarmonicShield RhythmStrike SteadyCadence DeepStretch Timber ViolentChord
    Lullaby SongPath Sadness Joy SorrowfulStrike Optimism Vitriol Jest BrightenUp
    MourningBlow PunchOfJoy Growth
    Begone BundleOfJoy Charge CollisionCourse CosmicIndifference CrashLanding
    CrushUnder DecisionsDecisions DyingStar ForegoneConclusion Glimmer Glitterstream
    Guards GuidingStar HeavenlyDrill HeirloomHammer IAmInvincible KinglyKick
    KinglyPunch MakeItSo ManifestAuthority MeteorShower MonarchsGaze Orbit PhotonCut
    PillarOfCreation Quasar Reflect Resonance Royalties SpectrumShift Tyranny VoidForm
    AllIsWell BlotOutTheSky Bounce ChoBarbs ChoChorus Coda Ecstasy Encore Ennui
    Florescence HiddenRoots KiChant KiVerse LockedIn LostLute Motif MythicForm
    RainShot Rummage ShowOff Simpleton WahKi Debris MinionStrike MinionSacrifice
""".split())
SPECIAL_META = {}
