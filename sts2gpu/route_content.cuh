// Room schedules, first-act selection and event streams. Encounter lists are
// filtered from the source-defined order, never the implementation order.
enum RouteEventId {
    EV_NA=0,
    EV_AromaOfChaos=1,
    EV_JungleMazeAdventure=2,
    EV_MorphicGrove=3,
    EV_TabletOfTruth=4,
    EV_WhisperingHollow=5,
    EV_SlipperyBridge=6,
    EV_RanwidTheElder=7,
    EV_RelicTrader=8,
    EV_HungryForMushrooms=9,
    EV_AbyssalBaths=10,
    EV_Amalgamator=11,
    EV_BattlewornDummy=12,
    EV_BrainLeech=13,
    EV_Bugslayer=14,
    EV_ByrdonisNest=15,
    EV_ColorfulPhilosophers=16,
    EV_ColossalFlower=17,
    EV_CrystalSphere=18,
    EV_DenseVegetation=19,
    EV_DollRoom=20,
    EV_DoorsOfLightAndDark=21,
    EV_DrowningBeacon=22,
    EV_EndlessConveyor=23,
    EV_FakeMerchant=24,
    EV_FieldOfManSizedHoles=25,
    EV_GraveOfTheForgotten=26,
    EV_InfestedAutomaton=27,
    EV_LostWisp=28,
    EV_LuminousChoir=29,
    EV_MuseumOfTorture=30,
    EV_PotionCourier=31,
    EV_PunchOff=32,
    EV_Reflections=33,
    EV_RoomFullOfCheese=34,
    EV_RoundTeaParty=35,
    EV_SapphireSeed=36,
    EV_SelfHelpBook=37,
    EV_ShrineOfTheWarlord=38,
    EV_SpiralingWhirlpool=39,
    EV_SpiritGrafter=40,
    EV_StoneOfAllTime=41,
    EV_SunkenStatue=42,
    EV_SunkenTreasury=43,
    EV_Symbiote=44,
    EV_TeaMaster=45,
    EV_TheFutureOfPotions=46,
    EV_TheLanternKey=47,
    EV_TheLegendsWereTrue=48,
    EV_ThermaeNonupeipe=49,
    EV_ThisOrThat=50,
    EV_TinkerTime=51,
    EV_TrashHeap=52,
    EV_Trial=53,
    EV_UnrestSite=54,
    EV_WarHistorianRepy=55,
    EV_WaterfallOfObviousSecrets=56,
    EV_WaterloggedScriptorium=57,
    EV_WelcomeToWongos=58,
    EV_Wellspring=59,
    EV_WoodCarvings=60,
    EV_WuppyInTrouble=61,
    EV_ZenWeaver=62
};
__device__ __constant__ u64 event_keys[] = {
    0x4f18907a711e6c41ULL /* NA */,
    0xa086124b855773b2ULL /* AROMA_OF_CHAOS */,
    0x6533320b808dd29bULL /* JUNGLE_MAZE_ADVENTURE */,
    0x63be90b898eed446ULL /* MORPHIC_GROVE */,
    0x8a6fe308dcb7ed6ULL /* TABLET_OF_TRUTH */,
    0x967a5678ba55d65eULL /* WHISPERING_HOLLOW */,
    0x37cd74bc360fa5f8ULL /* SLIPPERY_BRIDGE */,
    0xb3cd73519239a758ULL /* RANWID_THE_ELDER */,
    0xb584bd88e84e6b3eULL /* RELIC_TRADER */,
    0xd48bb8fc1087dc37ULL /* HUNGRY_FOR_MUSHROOMS */,
    0x69e98d15d2c64475ULL /* ABYSSAL_BATHS */,
    0x5e1715e869df45d3ULL /* AMALGAMATOR */,
    0x53e3e6f1fe449402ULL /* BATTLEWORN_DUMMY */,
    0x94f0facf38cb882dULL /* BRAIN_LEECH */,
    0xe667adcc61946dbdULL /* BUGSLAYER */,
    0x1900d64d645523c9ULL /* BYRDONIS_NEST */,
    0xb0ea387cb39d0a7cULL /* COLORFUL_PHILOSOPHERS */,
    0xd6e8e0d554c98fbaULL /* COLOSSAL_FLOWER */,
    0x11e77e2b5866bdcdULL /* CRYSTAL_SPHERE */,
    0xb552e2b456e44a2fULL /* DENSE_VEGETATION */,
    0x80b44e3b9316563ULL /* DOLL_ROOM */,
    0x13b6f1ebfe1cf33fULL /* DOORS_OF_LIGHT_AND_DARK */,
    0x74e5a5f4e479911fULL /* DROWNING_BEACON */,
    0x69583a14479e856aULL /* ENDLESS_CONVEYOR */,
    0x5ba11adb38cb7d6ULL /* FAKE_MERCHANT */,
    0x483577074d81e72cULL /* FIELD_OF_MAN_SIZED_HOLES */,
    0x87b5da8e1464cfb2ULL /* GRAVE_OF_THE_FORGOTTEN */,
    0x314cf6851fedaf28ULL /* INFESTED_AUTOMATON */,
    0xe47ba77d55fbce5aULL /* LOST_WISP */,
    0xe6d894c83a56f3eULL /* LUMINOUS_CHOIR */,
    0x28def509b961d349ULL /* MUSEUM_OF_TORTURE */,
    0x345cc76b083b45b5ULL /* POTION_COURIER */,
    0xe8ff4d4e7dd636f8ULL /* PUNCH_OFF */,
    0x947770a85a3750ccULL /* REFLECTIONS */,
    0x45c3e1a1bba985b9ULL /* ROOM_FULL_OF_CHEESE */,
    0xe98609c581837391ULL /* ROUND_TEA_PARTY */,
    0xc0565443b1311da3ULL /* SAPPHIRE_SEED */,
    0xb9de39e3c8f690a8ULL /* SELF_HELP_BOOK */,
    0x3d6f4bef1e0b489eULL /* SHRINE_OF_THE_WARLORD */,
    0xb99854fe7c7c9f54ULL /* SPIRALING_WHIRLPOOL */,
    0x471a64989ad205eaULL /* SPIRIT_GRAFTER */,
    0xde34007b6c1bbb32ULL /* STONE_OF_ALL_TIME */,
    0x2f9445854e8aedfdULL /* SUNKEN_STATUE */,
    0xb092ed99fb37ad83ULL /* SUNKEN_TREASURY */,
    0xcacdd69dc5a7f146ULL /* SYMBIOTE */,
    0xd8c42fcc74412ae5ULL /* TEA_MASTER */,
    0xe8fa67e8ec304a58ULL /* THE_FUTURE_OF_POTIONS */,
    0xac24553e7cd88bfeULL /* THE_LANTERN_KEY */,
    0x3e8c0c20b8d36beULL /* THE_LEGENDS_WERE_TRUE */,
    0x2dc1b81cc3bf8bdeULL /* THERMAE_NONUPEIPE */,
    0x777ef56f831e522aULL /* THIS_OR_THAT */,
    0x25d631ef8fae0d71ULL /* TINKER_TIME */,
    0xddb3f371a68f3a0eULL /* TRASH_HEAP */,
    0xd8dbb41b426281c7ULL /* TRIAL */,
    0x19fa12cf8d81dcc4ULL /* UNREST_SITE */,
    0x3f3c8e9b633078bdULL /* WAR_HISTORIAN_REPY */,
    0xe0b2d9f43aeed501ULL /* WATERFALL_OF_OBVIOUS_SECRETS */,
    0xcdd0de0dcdfdf8a3ULL /* WATERLOGGED_SCRIPTORIUM */,
    0x89a4746bf25f0098ULL /* WELCOME_TO_WONGOS */,
    0x16c1f5b2f7b77484ULL /* WELLSPRING */,
    0xf2d98224d7677a8eULL /* WOOD_CARVINGS */,
    0x8aafa3f832a92f2cULL /* WUPPY_IN_TROUBLE */,
    0x71e03eba9dde6b7eULL /* ZEN_WEAVER */
};
__device__ __constant__ byte event_pools[4][32] = {
    {EV_AromaOfChaos,EV_ByrdonisNest,EV_DenseVegetation,EV_JungleMazeAdventure,EV_LuminousChoir,EV_MorphicGrove,EV_SapphireSeed,EV_SunkenStatue,EV_TabletOfTruth,EV_UnrestSite,EV_Wellspring,EV_WhisperingHollow,EV_WoodCarvings,EV_BrainLeech,EV_CrystalSphere,EV_DollRoom,EV_FakeMerchant,EV_MuseumOfTorture,EV_PotionCourier,EV_RanwidTheElder,EV_RelicTrader,EV_RoomFullOfCheese,EV_SelfHelpBook,EV_SlipperyBridge,EV_StoneOfAllTime,EV_Symbiote,EV_TeaMaster,EV_TheFutureOfPotions,EV_TheLegendsWereTrue,EV_ThisOrThat,EV_WarHistorianRepy,EV_WelcomeToWongos},
    {EV_AbyssalBaths,EV_DrowningBeacon,EV_EndlessConveyor,EV_PunchOff,EV_SpiralingWhirlpool,EV_SunkenStatue,EV_SunkenTreasury,EV_DoorsOfLightAndDark,EV_TrashHeap,EV_WaterfallOfObviousSecrets,EV_WaterloggedScriptorium,EV_WuppyInTrouble,EV_BrainLeech,EV_CrystalSphere,EV_DollRoom,EV_FakeMerchant,EV_MuseumOfTorture,EV_PotionCourier,EV_RanwidTheElder,EV_RelicTrader,EV_RoomFullOfCheese,EV_SelfHelpBook,EV_SlipperyBridge,EV_StoneOfAllTime,EV_Symbiote,EV_TeaMaster,EV_TheFutureOfPotions,EV_TheLegendsWereTrue,EV_ThisOrThat,EV_WarHistorianRepy,EV_WelcomeToWongos},
    {EV_Amalgamator,EV_Bugslayer,EV_ColorfulPhilosophers,EV_ColossalFlower,EV_FieldOfManSizedHoles,EV_InfestedAutomaton,EV_LostWisp,EV_SpiritGrafter,EV_TheLanternKey,EV_ZenWeaver,EV_BrainLeech,EV_CrystalSphere,EV_DollRoom,EV_FakeMerchant,EV_MuseumOfTorture,EV_PotionCourier,EV_RanwidTheElder,EV_RelicTrader,EV_RoomFullOfCheese,EV_SelfHelpBook,EV_SlipperyBridge,EV_StoneOfAllTime,EV_Symbiote,EV_TeaMaster,EV_TheFutureOfPotions,EV_TheLegendsWereTrue,EV_ThisOrThat,EV_WarHistorianRepy,EV_WelcomeToWongos},
    {EV_BattlewornDummy,EV_GraveOfTheForgotten,EV_HungryForMushrooms,EV_Reflections,EV_RoundTeaParty,EV_ShrineOfTheWarlord,EV_ThermaeNonupeipe,EV_TinkerTime,EV_Trial,EV_BrainLeech,EV_CrystalSphere,EV_DollRoom,EV_FakeMerchant,EV_MuseumOfTorture,EV_PotionCourier,EV_RanwidTheElder,EV_RelicTrader,EV_RoomFullOfCheese,EV_SelfHelpBook,EV_SlipperyBridge,EV_StoneOfAllTime,EV_Symbiote,EV_TeaMaster,EV_TheFutureOfPotions,EV_TheLegendsWereTrue,EV_ThisOrThat,EV_WarHistorianRepy,EV_WelcomeToWongos}
};
__device__ __constant__ byte event_counts[] = { 32, 31, 29, 28 };
__device__ __constant__ u64 ancient_keys[] = {
    0x19989cba53b05e6dULL /* NEOW */,
    0xe29720ec2ffc38aaULL /* OROBAS */,
    0x8f54795a23412d79ULL /* PAEL */,
    0x4161b6b9ea72554ULL /* TEZCATARA */,
    0xd268140c301e1c2bULL /* NONUPEIPE */,
    0xce4a2103efbfb432ULL /* TANX */,
    0x7802bdd8b901065fULL /* VAKUU */,
    0xc339c0ee49af2f20ULL /* DARV */
};

struct RoomPool { byte weak,regular, ids[22]; };
__device__ __constant__ RoomPool room_pools[] = {
 {4,12,{
    E_FuzzyWurmCrawler,E_LoneNibbit,E_ShrinkerBeetle,E_SlimesWeak,
    E_CubexConstruct,E_FlyconidNormal,E_Fogmog,E_Inklets,E_Mawler,E_Nibbits,
    E_ShrinkerBeetleAndFuzzyWurmCrawler,E_RubyRaiders,E_SlimesNormal,
    E_SlitheringStrangler,E_SnappingJaxfruitAndFlyconid,E_VineShambler,
    E_BygoneEffigy,E_Byrdonis,E_PhrogParasite,
    E_CeremonialBeast,E_TheKin,E_Vantom}},
 {4,10,{
    E_CorpseSlugsWeak,E_SeapunkWeak,E_SludgeSpinnerWeak,E_ToadpolesWeak,
    E_CorpseSlugsNormal,E_CultistsNormal,E_FossilStalkerNormal,E_GremlinMercNormal,
    E_HauntedShipNormal,E_LivingFogNormal,E_PunchConstructNormal,E_SeapunkNormal,
    E_SewerClamNormal,E_TwoTailedRatsNormal,
    E_PhantasmalGardenersElite,E_SkulkingColonyElite,E_TerrorEelElite,
    E_LagavulinMatriarchBoss,E_SoulFyshBoss,E_WaterfallGiantBoss}},
 {4,10,{
    E_BowlbugsWeak,E_ExoskeletonsWeak,E_ThievingHopperWeak,E_TunnelerWeak,
    E_BowlbugsNormal,E_ChompersNormal,E_ExoskeletonsNormal,E_HunterKillerNormal,
    E_LouseProgenitorNormal,E_MytesNormal,E_OvicopterNormal,E_SlumberingBeetleNormal,
    E_SpinyToadNormal,E_TheObscuraNormal,
    E_DecimillipedeElite,E_EntomancerElite,E_InfestedPrismsElite,
    E_KaiserCrabBoss,E_KnowledgeDemonBoss,E_TheInsatiableBoss}},
 {3,9,{
    E_DevotedSculptorWeak,E_ScrollsOfBitingWeak,E_TurretOperatorWeak,
    E_AxebotsNormal,E_ConstructMenagerieNormal,E_FabricatorNormal,E_FrogKnightNormal,
    E_GlobeHeadNormal,E_OwlMagistrateNormal,E_ScrollsOfBitingNormal,
    E_SlimedBerserkerNormal,E_TheLostAndForgottenNormal,
    E_KnightsElite,E_MechaKnightElite,E_SoulNexusElite,
    E_AeonglassBoss,E_QueenBoss,E_TestSubjectBoss}}
};

D int route_tags(int id) {
    switch(id) {
        case E_FlyconidNormal: return 1|2;
        case E_SlimesNormal: case E_SlimesWeak: return 2;
        case E_SlitheringStrangler: return 2|4;
        case E_SnappingJaxfruitAndFlyconid: return 1|4;
        case E_FuzzyWurmCrawler: return 8;
        case E_ShrinkerBeetle:return 16;
        case E_ShrinkerBeetleAndFuzzyWurmCrawler:return 8|16;
        case E_CorpseSlugsWeak:case E_CorpseSlugsNormal:return 32;
        case E_SeapunkWeak:case E_SeapunkNormal:return 64;
        case E_BowlbugsNormal:case E_BowlbugsWeak:case E_SlumberingBeetleNormal:return 128;
        case E_ExoskeletonsNormal:case E_ExoskeletonsWeak:return 256;
        case E_ScrollsOfBitingNormal:case E_ScrollsOfBitingWeak:return 512;
        default:return 0;
    }
}
D int route_grab(Rng& g,const RoomPool& pool,int start,int size,int& bag,int last) {
    if(!bag) {
        bag=((1<<size)-1)<<start;
#ifndef NATIVE_STRICT
        for(int j=start;j<start+size;++j) if(!fight_supported(pool.ids[j])) bag&=~(1<<j);
        if(!bag) return -1;
#endif
    }
    int legal=bag, conflict=route_tags(last);
    if(last>=0) for(int m=bag; m; m&=m-1) {
        int j=__ffs(m)-1, id=pool.ids[j];
        if(id==last || (route_tags(id)&conflict)) legal&=~(1<<j);
    }
    // Reference GrabBag samples the full bag, rejecting conflicting tags.
    if(!legal) legal=bag;
    int slot,tries=0;
    do {
        if(++tries>192) return -1;
        int index=g.index(__popc(bag)), m=bag;
        while(index-->0) m&=m-1;
        slot=__ffs(m)-1;
    } while(!(legal&(1<<slot)));
    bag&=~(1<<slot);
    return pool.ids[slot];
}

#define ROUTE_FN __device__ __noinline__
D void route_shuffle(Route& r,int base,int count,Rng& parent) {
    Rng child; child.init(parent.next());
    for(int i=count-1;i>0;--i) {
        int j=child.index(i+1), tmp=r[base+j];
        r[base+j]=r[base+i]; r[base+i]=tmp;
    }
}

ROUTE_FN void Route::generate_rooms() {
    Route& r=*this;
    Rng g; restore_stream(R_UPFRONT,g);
    g.next(); // UnstableShuffle([Darv])
    int second=g.index(2), third=g.index(2-second);
    for(int a=0;a<3;++a) {
        int biome=a?a+1:r[R_BIOME], n=event_counts[biome];
        int ep=R_EVENT_ORDER+a*32, base=R_ROSTER+a*33;
        for(int i=0;i<n;++i) r[ep+i]=event_pools[biome][i];
        route_shuffle(r,ep,n,g);
        const RoomPool& pool=room_pools[biome];
        int weak=a?2:3, last=-1, bag=0;
        for(int i=0;i<15-a;++i) {
            if(i==weak) bag=0;
            last=route_grab(g,pool,i<weak?0:pool.weak,i<weak?pool.weak:pool.regular,bag,last);
            if(last<0) {unsupported(5,506);return;}
            r[base+i]=last;
        }
        bag=0; last=-1;
        int first=pool.weak+pool.regular;
        for(int i=0;i<15;++i) {
            last=route_grab(g,pool,first,3,bag,last);
            if(last<0) {unsupported(5,507);return;}
            r[base+15+i]=last;
        }
        int bosses=7;
#ifndef NATIVE_STRICT
        for(int i=0;i<3;++i) if(!fight_supported(pool.ids[first+3+i])) bosses&=~(1<<i);
#endif
        if(!bosses) { unsupported(1,pool.ids[first+3]);return; }
        int selected=__popc(bosses), rank=g.index(selected), bmask=bosses;
        for(int i=0;i<rank;++i) bmask&=bmask-1;
        int boss=__ffs(bmask)-1;
        r[base+30]=pool.ids[first+3+boss];
        int ancient=g.index(a==0?1:3+(a==1?second:third));
        r[base+31]=a==0?0:ancient==3?7:(a==1?1:4)+ancient;
#ifndef NATIVE_STRICT
        // Vakuu has no representative without its curse card.
        if(r[base+31]==6 && !card_enabled(N_Wish)) r[base+31]=4+g.index(2);
#endif
        r[base+32]=-1;
        if(a==2 && r[R_ASC]>=10) {
            bosses&=~(1<<boss);
            if(!bosses) { unsupported(1,pool.ids[first+3]);return; }
            rank=g.index(__popc(bosses));
            for(int i=0;i<rank;++i) bosses&=bosses-1;
            r[base+32]=pool.ids[first+3+__ffs(bosses)-1];
        }
    }
    commit_stream(R_UPFRONT,g);
}
ROUTE_FN void Route::begin_ancient() {
    Route& r=*this;
    int base=R_ROSTER+(r[R_ACT]-1)*33;
    r[R_ELITES]=0;
    // RunState.RecordAncientRoomVisit increments EventsVisited even though
    // the Ancient is selected independently of the shuffled ordinary list.
    r[R_ACT_EVENT]=1;
    r[R_BOSS_ID]=r[base+30]; r[R_ANCIENT_ID]=r[base+31]; r[R_BOSS2_ID]=r[base+32];
    Rng g; g.init(seed_hash(rng[0])+ancient_keys[r[R_ANCIENT_ID]]);
    if(r[R_ANCIENT_ID]==0) {
        int curse=R_CURSED_PEARL+g.index(10);
        int count=0;
        const int positives[13]={R_SCROLL,R_CONCH,R_FISHING,R_PEARL,R_KALEIDO,R_LEAD,
            R_COFFER,R_TORMENT,R_LEAF,R_HOLSTER,R_SCISSORS,R_SCROLL_BOXES,R_BOOTS};
        for(int j=0;j<13;++j) {
            int id=positives[j];
            if((curse==R_CURSED_PEARL && id==R_PEARL) ||
               (curse==R_HEFTY && id==R_SCROLL) || (curse==R_LEAFY && id==R_LEAF) ||
               (curse==R_SHEARS && id==R_SCISSORS) ||
               (curse==R_SACRIFICE_NEOW && (id==R_HOLSTER || id==R_COFFER))) continue;
            r[R_SCRATCH+count++]=id;
        }
        if(curse!=R_LARGE) r[R_SCRATCH+count++]=g.index(2)==0?R_LAVA:R_CAPSULE;
        r[R_SCRATCH+count++]=g.index(2)==0?R_OYSTER:R_STONE;
        r[R_SCRATCH+count++]=g.index(2)==0?R_TALISMAN:R_POMANDER;
        route_shuffle(r,R_SCRATCH,count,g);
        r[R_STOCK]=r[R_SCRATCH]; r[R_STOCK+1]=r[R_SCRATCH+1]; r[R_STOCK+2]=curse;
    } else later_ancient(g);
    r[R_COUNT]=3;
#ifndef NATIVE_STRICT
    // The explicitly limited mode offers only enabled entries from this
    // Ancient. Strict mode never re-rolls a missing mechanic.
    int count=0;
    for(int i=0;i<3;++i) if(ancient_enabled(r[R_STOCK+i])) r[R_STOCK+count++]=r[R_STOCK+i];
    if(!count) {
        const int available[8]={R_PEARL,137,R_WING,151,167,178,184,193};
        r[R_STOCK]=available[r[R_ANCIENT_ID]];count=1;
    }
    r[R_COUNT]=count;
#endif
    commit_stream(R_EVENT_RNG,g);
}
ROUTE_FN void Route::encounter(int room) {
    Route& r=*this;
    int base=R_ROSTER+33*(r[R_ACT]-1);
    int id=room==R_BOSS?(r[R_ROW]>length()+1?r[R_BOSS2_ID]:r[R_BOSS_ID]):
           room==R_ELITE?r[base+15+(r[R_ELITES]++%15)]:r[base+r[R_NORMALS]++%length()];
    r[R_ENC]=r[R_LAST_ENC]=id;
    if(!fight_supported(id)) { unsupported(1,id); return; }
    r[R_PHASE]=R_FIGHT;
}
D bool Route::event_eligible(int id,int trades,int potions) {
    Route& r=*this;
    int act=r[R_ACT], gold=r[R_GOLD], hp=r[R_HP], count=__popc(potions);
#ifndef NATIVE_STRICT
    switch(id) {
        case EV_AromaOfChaos: case EV_JungleMazeAdventure: case EV_MorphicGrove:
        case EV_TabletOfTruth: case EV_WhisperingHollow: case EV_SlipperyBridge:
        case EV_RanwidTheElder: case EV_RelicTrader: case EV_HungryForMushrooms:
        case EV_AbyssalBaths: case EV_DoorsOfLightAndDark: case EV_PotionCourier:
        case EV_TeaMaster: case EV_RoundTeaParty: break;
        case EV_ByrdonisNest:if(!card_enabled(N_ByrdonisEgg)||!card_enabled(N_GodByrd)||!card_enabled(N_ByrdSwoop))return false;break;
        case EV_TheLegendsWereTrue:if(!card_enabled(N_SpoilsMap))return false;break;
        case EV_TinkerTime:if(!card_enabled(N_MadScience))return false;break;
        case EV_TheLanternKey:if(!fight_supported(80)||!card_enabled(N_LanternKey))return false;break;
        case EV_DenseVegetation:if(!fight_supported(81))return false;break;
        case EV_PunchOff:if(!fight_supported(82)||!card_enabled(N_Injury))return false;break;
        case EV_BattlewornDummy:if(!fight_supported(83)||!fight_supported(84)||!fight_supported(85))return false;break;
        case EV_FakeMerchant:if(!fight_supported(86))return false;break;
        case EV_LostWisp:if(!card_enabled(N_Decay))return false;break;
        case EV_ColossalFlower:case EV_SunkenStatue:break;
        case EV_DollRoom:case EV_Symbiote:break;
        case EV_CrystalSphere:case EV_SelfHelpBook:case EV_GraveOfTheForgotten:
        case EV_DrowningBeacon:case EV_MuseumOfTorture:case EV_ShrineOfTheWarlord:
        case EV_FieldOfManSizedHoles:case EV_SapphireSeed:case EV_SpiralingWhirlpool:
        case EV_StoneOfAllTime:case EV_WaterloggedScriptorium:case EV_WuppyInTrouble:
        case EV_WoodCarvings:case EV_WelcomeToWongos:break;
        case EV_Trial: if(!card_enabled(N_Regret)||!card_enabled(N_Shame)||!card_enabled(N_Doubt))return false;break;
        case EV_Reflections:if(!card_enabled(N_BadLuck)||r[R_SIZE]>15)return false;break;
        case EV_ZenWeaver: if(!card_enabled(N_Enlightenment)) return false;break;
        case EV_ThisOrThat: if(!card_enabled(N_Clumsy)) return false;break;
        case EV_SunkenTreasury: if(!card_enabled(N_Greed)) return false;break;
        case EV_Wellspring: if(!card_enabled(N_Guilty)) return false;break;
        case EV_UnrestSite: if(!card_enabled(N_PoorSleep)) return false;break;
        case EV_SpiritGrafter: if(!card_enabled(N_Metamorphosis)) return false;break;
        case EV_Bugslayer: if(!card_enabled(N_Exterminate)||!card_enabled(N_Squash)) return false;break;
        case EV_LuminousChoir: if(!card_enabled(N_SporeMind)) return false;break;
        case EV_RoomFullOfCheese: {
            int k=16*r[R_HERO]+4;
            if(pool_boundary[k+1]-pool_boundary[k]<8) return false;
            break;
        }
        case EV_BrainLeech: if(pool_boundary[97]-pool_boundary[96]<3) return false;break;
        default:return false;
    }
#endif
    switch(id) {
        case EV_MorphicGrove: return gold>=100 && targets(false).count()>=2;
        case EV_ByrdonisNest:case EV_WuppyInTrouble:return !has(250)&&!has(251)&&!r[R_MAX_WUPPY]&&!find_card(N_ByrdonisEgg);
        case EV_FieldOfManSizedHoles:return bool(event_targets(14));
        case EV_SpiralingWhirlpool:return bool(event_targets(7));
        case EV_WhisperingHollow:return gold>=44;
        case EV_UnrestSite:return hp*10<=7*r[R_MAXHP];
        case EV_LuminousChoir:return gold>=149;
        case EV_PunchOff:return r[R_FLOOR]>6;
        case EV_EndlessConveyor:return gold>=120;
        case EV_TrashHeap:return hp>5;
        case EV_WaterloggedScriptorium:return gold>=55;
        case EV_ColossalFlower:return hp>=19;
        case EV_WoodCarvings:
            return bool(wood_targets());
        case EV_Amalgamator: {
            int strikes=0,defs=0;
            for(int j=0;j<r[R_SIZE];++j) {
                int t=type(r[R_DECK+j]);strikes+=t==StrikeIronclad && !is_ember(r[R_DECK+j]);defs+=t==DefendIronclad;
            }
            return strikes>=2 && defs>=2;
        }
        case EV_ZenWeaver:return gold>=125;
        case EV_RoundTeaParty:return hp>=12;
        case EV_ShrineOfTheWarlord:return r[R_ANCIENT_ID]!=5;
        case EV_ThermaeNonupeipe:return gold>175 && hp*4<=3*r[R_MAXHP] && r[R_ANCIENT_ID]!=4;
        case EV_RanwidTheElder:return act>1 && trades && count && gold>=100;
        case EV_RelicTrader:return act>1 && trades>=5;
        case EV_CrystalSphere:return act>1 && gold>=100;
        case EV_GraveOfTheForgotten:return bool(event_targets(11));
        case EV_FakeMerchant: {
            if(act<=1) return false;
            for(int i=0;i<slots();++i) if(r[inv_slot(i)]==43) return true;
            return gold>=100;
        }
        case EV_PotionCourier:case EV_Symbiote:return act>1;
        case EV_DollRoom:case EV_MuseumOfTorture:return act==2;
        case EV_BrainLeech:case EV_RoomFullOfCheese:return act<3;
        case EV_TeaMaster:return act<3 && gold>=150;
        case EV_TheFutureOfPotions:return count>=2;
        case EV_TheLegendsWereTrue:return act==1 && hp>=10 && r[R_SIZE]>0;
        case EV_WelcomeToWongos:return act==2 && gold>=100;
        case EV_StoneOfAllTime:return act==2 && count;
        case EV_SlipperyBridge:return r[R_FLOOR]>7 && targets(false);
        case EV_WarHistorianRepy:return false;
        default:return true;
    }
}
ROUTE_FN int Route::pull_event(int trades,int potions) {
    Route& r=*this;
    int n=event_counts[r[R_BIOME]], first=R_EVENT_ORDER+(r[R_ACT]-1)*32;
    for(int i=0;i<n*2;++i) {
        int id=r[first+r[R_ACT_EVENT]++%n];
        if(id==EV_WarHistorianRepy) continue;
        u64 flags=word(R_VISITED);
        if(i<n && (flags&(1ULL<<id))) continue;
#ifdef NATIVE_STRICT
        if(i<n && !event_eligible(id,trades,potions)) continue;
#else
        if(!event_eligible(id,trades,potions)) continue;
#endif
        if(r[R_ACT]==3 && find_card(N_LanternKey)) id=EV_WarHistorianRepy;
        set_word(R_VISITED,flags|(1ULL<<id));
        Rng g; g.init(seed_hash(rng[0])+event_keys[id]);
        commit_stream(R_EVENT_RNG,g); return id;
    }
    unsupported(2,-1); return 0;
}

// Second and third act candidate tables use a private ID range to distinguish
// offers from owned inventory. Unsupported relic effects fail at acquisition,
// never silently turning into an unrelated reward.
ROUTE_FN void Route::later_ancient(Rng& g) {
    Route& r=*this;
    int id=r[R_ANCIENT_ID], count=0;
    int basics=0;
    for(int i=0;i<r[R_SIZE];++i) basics+=type(r[R_DECK+i])==StrikeIronclad;
    switch(id) {
        case 1: { // Orobas
            const int order[6]={0,1,3,4,2,5};
            int role=g.index(5);
            for(int j=0;j<6;++j)if(order[j]!=r[R_HERO] && role--==0){r[R_SEA_ROLE]=order[j];break;}
            int third=float(g.uniform())<1.f/3.f?132:133;
            int i=g.index(3); r[R_STOCK]=i==2?third:130+i;
            r[R_STOCK+1]=134+g.index(4);
            bool original=false;
            for(int j=0;j<r[R_SIZE];++j) original|=transcend(type(r[R_DECK+j]))>=0;
            r[R_STOCK+2]=138+g.index(1+int(original));
            break;
        }
        case 2: { // Pael. Goopy only enchants Defends, and Legion adds a pet.
            r[R_STOCK]=140+g.index(3);
            int n=0;
            r[R_SCRATCH+n++]=R_WING;
            int defends=0;
            for(int j=0;j<r[R_SIZE];++j) {
                int card=r[R_DECK+j];
                defends+=type(card)==DefendIronclad && !inv_enchantment(card);
            }
            if(defends>=3) r[R_SCRATCH+n++]=143;
            if(targets(false).count()>=5) r[R_SCRATCH+n++]=144;
            int i=g.index(n*2+1);
            r[R_STOCK+1]=i==2*n?145:r[R_SCRATCH+i%n];
            bool pet=has(250)||has(251)||r[R_MAX_WUPPY]||find_card(N_ByrdonisEgg);
            r[R_STOCK+2]=146+g.index(pet?2:3);
            break;
        }
        case 3: // Tezcatara
            r[R_STOCK]=150+g.index(basics?3:2);
            r[R_STOCK+1]=153+g.index(3);
            r[R_STOCK+2]=156+g.index(4); break;
        case 4: case 5: { // Nonupeipe, Tanx
            // Tanx adds TriBoomerang only with three Instinct-eligible attacks.
            count=9+(id==4?event_targets(14).count()>=4:event_targets(20).count()>=3);
            for(int i=0;i<count;++i) r[R_SCRATCH+i]=(id==4?160:170)+i;
            route_shuffle(r,R_SCRATCH,count,g);
            for(int i=0;i<3;++i) r[R_STOCK+i]=r[R_SCRATCH+i];
            break;
        }
        case 6: // Vakuu
            r[R_STOCK]=180+g.index(3);
            r[R_STOCK+1]=183+g.index(3);
            r[R_STOCK+2]=186+g.index(4); break;
        case 7: // Darv
            for(int i=0;i<11;++i) {
                if(r[R_ACT]==3 && (i==7 || i==8)) continue;
                g.next(); r[R_SCRATCH+count++]=190+i;
            }
            route_shuffle(r,R_SCRATCH,count,g);
            for(int i=0;i<3;++i) r[R_STOCK+i]=r[R_SCRATCH+i];
            if(g.index(2)==0) {
                r[R_STOCK+2]=201;
                // Dusty Tome is populated when offered, even if declined.
                roll_stream(R_REWARDS,1);
            }
            break;
        default: unsupported(4,id);
    }
}

ROUTE_FN void Route::extra_ancient(int id) {
    Route& r=*this;
    switch(id) {
        case 130:event_enchant(18,1);return;
        case 143:
            for(int i=0;i<r[R_SIZE];++i) {
                int& c=r[R_DECK+i];
                if(type(c)==DefendIronclad && !(unsigned(c)&((15u<<11)|(1u<<31))))c|=8<<11;
            }
            break;
        case 145:event_enchant(19,1);return;
        case 179:event_enchant(20,3);return;
        case 181:case 182:case 186:case 187:case 188:break;
        case 134: coffer_slots(); break;
        case 132:case 135:break;
        case 133:sea_glass();return;
        case 144:
            r[R_TOOTH_COUNT]=0;r[R_LATENT]=144;
            if(int n=(targets(true)&targets(false)).count()) {
                enter_selection(R_REMOVE,R_MAP,min(5,n));return;
            }
            break;
        case 153:r[R_LATENT]=153;enter_selection(R_REMOVE,R_MAP,4);return;
        case 158:
            r[R_LATENT]=158;r[R_STREAM]=R_REWARDS;
            for(int j=0;j<5;++j)r[R_FAKE_RELICS+j]=relic();
            r[R_EXTRA_RELICS]=31;r[R_PHASE]=R_REWARD;return;
        case 170:r[R_LATENT]=170;r[R_SELECTED]=0;enter_selection(R_TRANSFORM,R_MAP,6);return;
        case 148: break; // Pael's Legion is checked per block and per turn.
        case 152:
            for(int i=0;i<r[R_SIZE];++i) {
                int& c=r[R_DECK+i];
                if(type(c)==StrikeIronclad && !(unsigned(c)&((15u<<11)|(1u<<31))))c|=(2<<11)|32768;
            }
            break;
        case 161:r[R_SCARF]=1;break;
        case 164:mark_fur();break;
        case 165:r[R_GLITTER]=1;break;
        case 136: // Radiant Pearl and Touch of Orobas are combat hooks.
        case 138:
        case 198: // Sozu
        case 200: // Velvet Choker
            break;
        case 139: { // Archaic Tooth preserves the upgrade and enchantments.
            for(int i=0;i<r[R_SIZE];++i) {
                int& c=r[R_DECK+i];
                int replacement=transcend(type(c));
                if(replacement<0) continue;
                if(!card_enabled(replacement)){unsupported(3,replacement);return;}
                int result=(c&~2047)|(2*replacement+1+upgraded(c));
                consume(R_DECK+i);
                add(result);
                break;
            }
            break;
        }
        case 154: add(2*N_BrightestFlame+1); break;
        case 156: { // GoldenPathActMap. A single fixed column, all '?' are events.
            const int rooms[16]={5,1,5,4,5,4,1,3,1,3,1,2,6,4,6,4};
            for(int i=0;i<16;++i) {
                r[R_TYPES+i]=rooms[i]<<9;
                r[R_EDGES+i]=(i<15?2:0)<<9;
            }
            break;
        }
        case 176: add(2*N_Whistle+1);break;
        case 183: r[R_LATENT]=183; enter_selection(R_REMOVE,R_MAP,3);return;
        case 185: {
            const int curses[]={N_Clumsy,N_Debt,N_Decay,N_Doubt,N_Guilty,N_Injury,
                                N_Normality,N_Regret,N_Shame,N_Writhe};
            int first=roll_stream(R_NONCOMBAT,10),second=roll_stream(R_NONCOMBAT,9);
            add(2*curses[first]+1);add(2*curses[second+(second>=first)]+1);
            for(int j=0;j<3;++j)add(2*N_Apparition+1);
            break;
        }
        case 190: r[R_LATENT]=190; enter_selection(R_TRANSFORM,R_MAP,3);return;
        case 192: {
            add(2*N_CurseOfTheBell+1);
            r[R_STREAM]=R_REWARDS;
            const int price[]={175,225,275};
            for(int i=0;i<3;++i) r[R_FAKE_RELICS+i]=inv_relic_rarity(r,price[i],false);
            r[R_EXTRA_RELICS]=7;r[R_PHASE]=R_REWARD;return;
        }
        case 201: {
            const int books[]={N_Corruption,N_WraithForm,N_BiasedCognition,N_TheSealedThrone,
                               N_ForbiddenGrimoire,N_LostLute};
            add(2*books[r[R_HERO]]+2);break;
        }
        default: unsupported(4,id);return;
    }
    complete_room();
}

// Additional event adapters. The case labels are real model IDs. An offered
// branch with an unavailable card, relic, encounter or enchantment always
// reports its ID; no placeholder action is consumed.
D bool Route::potion_locked() const {
    int id=(*this)[R_EVENT];
    return id==EV_RanwidTheElder || id==EV_TheFutureOfPotions || id==EV_StoneOfAllTime;
}
D DeckBits Route::event_targets(int enchant) const {
    const Route& r=*this;
    DeckBits mask;
    for(int i=0;i<r[R_SIZE];++i) {
        int c=r[R_DECK+i],t=type(c),kind=card_kind(t);
        if(t==N_MadScience)kind=1+positive(((c>>16)&15)-1)/3;
        if(kind<1 || kind>3 || (unsigned(c)&((15u<<11)|(1u<<31))))continue;
        int kw=upgraded(c)?card_index[t].up:card_index[t].kw;
        if(enchant==7 && t!=StrikeIronclad && t!=DefendIronclad)continue;
        if((enchant==6 || enchant==8 || enchant==12) && kind!=1)continue;
        if(enchant==9 && (kind!=2 || !route_gains_block(c)))continue;
        if(enchant==10 && kind!=3)continue;
        if(enchant==18 && kind!=2)continue;
        if(enchant==20 && kind!=1)continue;
        if(enchant==11 && !(kw&1))continue;
        if(enchant==13 && ((kw&16) || card_index[t].cost==-2))continue;
        mask.set(i);
    }
    return mask;
}
D void Route::event_enchant(int enchant,int count) {
    Route& r=*this;
    DeckBits targets=event_targets(enchant);
    if(!targets){complete_room();return;}
    r[R_LATENT]=R_AFTER_ENCHANT;r[R_STAGE]=enchant;r[R_VALUE]=enchant;
    r[R_PHASE]=R_TRANSFORM;r[R_RETURN]=R_MAP;r[R_PICK_COUNT]=min(count,targets.count());
    r[R_SKIPPED]=0;
    // A mandatory selection covering the entire initial candidate set is
    // resolved in deck order by CardSelectCmd, without a decision.
    int n=targets.count();
    if(n<=count)for(int i=0;i<n;++i)pick_card(targets.at(i)+1,R_TRANSFORM);
}
D u64 Route::event_mask() const {
    const Route& r=*this;
    switch(r[R_EVENT]) {
        case EV_CrystalSphere:return !r[R_STAGE]?3:r[R_STAGE]==1?2047ULL:4194303ULL;
        case EV_SelfHelpBook:{
            int mask=0;for(int k=0;k<3;++k) if(event_targets(8+k)) mask|=1<<k;
            return mask?mask:1;
        }
        case EV_TinkerTime:return r[R_STAGE]?3:1;
        case EV_DollRoom:return r[R_STAGE]?(1<<r[R_COUNT])-1:7;
        case EV_ThermaeNonupeipe:return 7;
        case EV_GraveOfTheForgotten:return event_targets(11)?3:2;
        case EV_StoneOfAllTime:return event_targets(12)?3:1;
        case EV_BattlewornDummy:return 7;
        case EV_WarHistorianRepy:return r[R_STAGE]?1:3;
        case EV_FakeMerchant:{
            u64 actions=1;
            for(int i=0;i<6;++i)
                if(r[R_STOCK+i] && r[R_PRICE+i]<=r[R_GOLD])actions|=2ULL<<i;
            if(fight_supported(86))
                for(int j=0;j<slots();++j) if(r[inv_slot(j)]==43)actions|=128ULL<<j;
#ifdef NATIVE_STRICT
            if(!fight_supported(86))
                for(int j=0;j<slots();++j) if(r[inv_slot(j)]==43)actions|=128ULL<<j;
#endif
            return actions;
        }
        case EV_RanwidTheElder: case EV_RelicTrader: case EV_WuppyInTrouble:
        case EV_ColorfulPhilosophers: case EV_TeaMaster: return 7;
        case EV_TheFutureOfPotions: return (1ULL<<r[R_COUNT])-1;
        case EV_ZenWeaver:{
            int gold=r[R_MENU_GOLD]?r[R_MENU_GOLD]-1:r[R_GOLD];
            return 1+(gold>=125?2:0)+(gold>=250?4:0);
        }
        case EV_WaterloggedScriptorium:return 1+(r[R_VALUE]>=55?2:0)+(r[R_VALUE]>=120?4:0);
        case EV_WaterfallOfObviousSecrets:return !r[R_STAGE]?1:r[R_GOLD]>=70?7:3;
        case EV_DenseVegetation:return r[R_STAGE]?1:3;
        case EV_PunchOff:case EV_RoundTeaParty:case EV_TheLanternKey:return r[R_STAGE]?1:3;
        case EV_MuseumOfTorture:return r[R_STAGE]<2?1:3;
        case EV_EndlessConveyor:return r[R_GOLD]>=40?3:2;
        case EV_WelcomeToWongos:{
            int gold=r[R_MENU_GOLD]?r[R_MENU_GOLD]-1:r[R_GOLD];
            return 8|(gold>=100?1:0)|(gold>=200?2:0)|(gold>=300?4:0);
        }
        case EV_WoodCarvings:return event_targets(13)?7:5;
        case EV_Symbiote:return event_targets(6)?3:2;
        case EV_ShrineOfTheWarlord:return 7;
        default:return 3;
    }
}
D int Route::uniform_potion(int grade) {
    // For guaranteed potions the actual pool is character-first then shared.
    Route& r=*this;
    if(grade<0) {
        int count=int(sizeof(gpu_potion_unfiltered))-18+3;
        int pos=roll_stream(r[R_EVENT]==EV_CrystalSphere?R_EVENT_RNG:R_REWARDS,count);
        return gpu_potion_unfiltered[pos<3?3*r[R_HERO]+pos:18+pos-3];
    }
    int count=0;
    for(int i=0;i<3;++i) if(grade<0 || grade==i) {
        for(int j=0;j<2;++j) {
            int key=7*i+(j?0:r[R_HERO]+1);
            for(int k=gpu_potion_bounds[key];k<gpu_potion_bounds[key+1];++k)
                r[R_SCRATCH+count++]=gpu_potion_ids[k];
        }
    }
    return r[R_SCRATCH+roll_stream(r[R_EVENT]==EV_CrystalSphere?R_EVENT_RNG:R_REWARDS,count)];
}
D void Route::downgrade_random(int n) {
    Route& r=*this; DeckBits mask;
    for(int i=0;i<r[R_SIZE];++i)if(upgraded(r[R_DECK+i]))mask.set(i);
    for(int j=0;j<n && mask;++j) {
        int i=mask.at(roll(mask.count()));
        int& c=r[R_DECK+i];
        c-=type(c)==N_DingyDagger && dagger_level(c)>1 ? 1<<16 : 1;
        mask.clear(i);
    }
}
D void Route::next_dish() {
    Route& r=*this;
    int prev=r[R_DISH], turn=++r[R_DISH_COUNT];
    if(turn%5==0) r[R_DISH]=8;
    else {
        const int weights[7]={6,3,3,3,free_slot()>=0?3:0,r[R_HP]<r[R_MAXHP]?6:0,turn>1?1:0};
        int sum=0;
        for(int k=0;k<7;++k) if(k+1!=prev)sum+=weights[k];
        float x=float(uniform_stream(R_EVENT_RNG))*sum;
        for(int k=0;k<7;++k) if(k+1!=prev && weights[k]) {
            r[R_DISH]=k+1;x-=weights[k];if(x<0)break;
        }
    }
    r[R_VALUE]=r[R_GOLD]<40?0:r[R_DISH];
}
ROUTE_FN void Route::setup_extra(int id) {
    Route& r=*this;
    switch(id) {
        case EV_CrystalSphere:r[R_VALUE]=51+roll(49);break;
        case EV_SelfHelpBook:case EV_TinkerTime:case EV_WarHistorianRepy:case EV_BattlewornDummy:break;
        case EV_GraveOfTheForgotten:case EV_TrashHeap:case EV_DollRoom:break;
        case EV_StoneOfAllTime:{
            int m=0;for(int j=0;j<slots();++j)if(r[inv_slot(j)]) m|=1<<j;
            if(!m){unsupported(2,id);return;}
            r[R_SELECTED]=inv_slot(bitpick(m));r[R_VALUE]=r[r[R_SELECTED]];break;
        }
        case EV_ThermaeNonupeipe:{
            int index=roll(9);r[R_VALUE]=160+index+(index>=7);break;
        }
        case EV_FakeMerchant:{
            Rng g; restore_stream(R_EVENT_RNG,g);
            for(int j=0;j<9;++j) r[R_STOCK+j]=j==6?253:j>6?205+j:206+j;
            route_shuffle(r,R_STOCK,9,g);commit_stream(R_EVENT_RNG,g);
            for(int i=0;i<6;++i) r[R_PRICE+i]=__float2int_rn(50.f*(.85f+.30f*float(uniform_stream(R_SHOPS))));
            r[R_COUNT]=6;break;
        }
        case EV_AbyssalBaths:r[R_VALUE]=3;break;
        case EV_EndlessConveyor:next_dish();break;
        case EV_LostWisp:r[R_VALUE]=45+roll(31);break;
        case EV_TeaMaster:case EV_RoundTeaParty:case EV_Trial:case EV_Reflections:
        case EV_ShrineOfTheWarlord:case EV_MuseumOfTorture:case EV_WoodCarvings:break;
        case EV_PunchOff:case EV_TheLanternKey:
            // EventRoom.Prepare consumes HP draws before showing the menu.
            // Retain the samples for the optional fight, even across restores.
            r[PREPARED_ENC]=id==EV_PunchOff?82:80;
            set_word(PREPARED_HP,next_stream(R_NICHE));
            if(id==EV_PunchOff)set_word(PREPARED_HP+2,next_stream(R_NICHE));
            break;
        case EV_WelcomeToWongos:
            // Both Wongo offers pull from the front with the shop eligibility filter.
            r[R_STOCK]=inv_relic_rarity(r,275,true,true);r[R_COUNT]=(r[R_MENU_GOLD]?r[R_MENU_GOLD]-1:r[R_GOLD])>=200;break;
        case EV_ColossalFlower:r[R_VALUE]=35;break;
        case EV_DenseVegetation:r[R_VALUE]=61+roll(39);break;
        case EV_LuminousChoir:r[R_VALUE]=149-roll(50);break;
        case EV_SunkenStatue:r[R_VALUE]=101+roll(21);break;
        case EV_SunkenTreasury:
            r[R_VALUE]=52+roll(16);r[R_STOCK]=303+roll(61);r[R_COUNT]=1;break;
        case EV_ThisOrThat:r[R_VALUE]=41+roll(28);break;
        case EV_ColorfulPhilosophers: {
            const int order[6]={4,0,3,5,1,2};
            int count=0;
            for(int i=0;i<6;++i) if(order[i]!=r[R_HERO]) r[R_STOCK+count++]=order[i];
            while(count>3) {
                int p=roll(count--);
                for(int i=p;i<count;++i) r[R_STOCK+i]=r[R_STOCK+i+1];
            }
            r[R_COUNT]=3; break;
        }
        case EV_TheFutureOfPotions:
            for(int j=0;j<slots();++j) if(r[inv_slot(j)]) {
                int p=r[inv_slot(j)], i=r[R_COUNT]++;
                int grade=p==42 || p==43 || p==64?2:gpu_potion_grade[p];
                r[R_STOCK+i]=1+roll(grade?3:2);
                if(i<3) r[R_STAGE_SLOT+i]=j;
            }
            r[R_COUNT]=min(3,r[R_COUNT]);
            if(!r[R_COUNT]) unsupported(2,id);
            break;
        case EV_BrainLeech: case EV_Bugslayer: case EV_ByrdonisNest:
        case EV_DoorsOfLightAndDark: case EV_DrowningBeacon: case EV_InfestedAutomaton:
        case EV_RoomFullOfCheese: case EV_SapphireSeed: case EV_SpiralingWhirlpool:
        case EV_SpiritGrafter: case EV_Symbiote: case EV_TheLegendsWereTrue:
        case EV_UnrestSite: case EV_WaterfallOfObviousSecrets: case EV_WaterloggedScriptorium:
        case EV_Wellspring: case EV_WuppyInTrouble: case EV_ZenWeaver: case EV_PotionCourier:
        case EV_Amalgamator: case EV_FieldOfManSizedHoles: break;
        default: unsupported(2,id);
    }
}
D void Route::arm_card_grid(int count,int minimum) {
    Route& r=*this;
    r[R_COUNT]=count;
    r[R_BUNDLES]=0;
    r[R_VALUE]=minimum;
    r[R_PICK_COUNT]=max(1,minimum);
    r[R_PHASE]=R_PICK;
}
D u64 Route::pick_mask() const {
    const Route& r=*this;
    if(r[R_LATENT]==133) {
        u64 available=1;
        for(int j=0;j<15;++j)if(r[R_ORO_CARDS+j])available|=2ULL<<j;
        return available;
    }
    if(r[R_BUNDLES]) return 6;
    u64 m=r[R_VALUE]?0:1;
    for(int i=0;i<r[R_COUNT];++i) if(r[R_STOCK+i]) m|=2ULL<<i;
    return m;
}
D void Route::resolve_grid(int a) {
    Route& r=*this;
    if(r[R_LATENT]==133) {
        // Sea Glass commits the entire ordered selection at once.
        // Adding earlier can trigger Book of Five Rings while the picker
        // is still open. Deck workspace is idle throughout this menu.
        if(a) {
            r[R_DECK_WORK+15-r[R_PICK_COUNT]]=r[R_ORO_CARDS+a-1];
            r[R_ORO_CARDS+a-1]=0;
            --r[R_PICK_COUNT];
        }
        if(!a || !r[R_PICK_COUNT]) {
            int chosen=15-r[R_PICK_COUNT];
            for(int j=0;j<chosen && !r[R_OUTCOME];++j)add(r[R_DECK_WORK+j]);
            complete_room();
        }
        return;
    }
    if(r[R_EVENT]==EV_RoomFullOfCheese && r[R_VALUE]==2 && a) {
        // SelectCardsAsync returns both cards before the first AddToDeck.
        if(r[R_PICK_COUNT]==2) {
            r[R_STOCK+8]=r[R_STOCK+a-1];r[R_STOCK+a-1]=0;
            --r[R_PICK_COUNT];return;
        }
        int second=r[R_STOCK+a-1];
        add(r[R_STOCK+8]);add(second);complete_room();return;
    }
    if(r[R_BUNDLES]) {
        for(int j=0;j<3;++j) add(r[R_STOCK+3*(a-1)+j]);
    } else if(a) {
        add(r[R_STOCK+a-1]); r[R_STOCK+a-1]=0;
        if(--r[R_PICK_COUNT]>0) return;
    }
    if(r[R_LATENT]==R_HEFTY) add(2*N_Injury+1);
    complete_room();
}
D DeckBits Route::removable() const {
    const Route& r=*this;
    if(r[R_LATENT]==144)return targets(true)&targets(false);
    DeckBits mask=targets(false);
    if(r[R_LATENT]==R_AFTER_COOK)mask.clear(r[R_SELECTED]-1);
    if(r[R_EVENT]==EV_Amalgamator) {
        int t=r[R_STAGE]?DefendIronclad:StrikeIronclad;
        for(int j=0;j<r[R_SIZE];++j)
            if(type(r[R_DECK+j])!=t) mask.clear(j);
    }
    return mask;
}
D void Route::complete_event() {
    Route& r=*this;
    if(r[R_LATENT]==R_AFTER_COOK) grow(5);
    if(r[R_LATENT]==R_HEFTY) return;
    if(r[R_LATENT]==R_AFTER_GUILTY) add(2*N_Guilty+1);
    if(r[R_LATENT]==R_AFTER_SPORE) add(2*N_SporeMind+1);
    if(r[R_LATENT]==R_AFTER_NORMALITY) add(2*N_Normality+1);
    if(r[R_LATENT]==R_AFTER_GRAFTER) inv_event_damage(r,10);
    if(r[R_LATENT]==R_AFTER_ZEN) r[R_GOLD]-=r[R_VALUE];
    if(r[R_LATENT]==R_AFTER_AMALGAMATE)
        add(2*(r[R_STAGE]?N_UltimateDefend:N_UltimateStrike)+1);
}
// The 11x11 board lives in the map scratch area between two map generations.
// Retry batches retain all previous placements, as in CrystalSphereMinigame.
// Bits 0..7=private placement ID, 8..15=origin, 16=cleared, 17=visible,
// 18=fully revealed. Only the three public states enter the policy encoding.
D int sphere_width(int item) {
    if(item==0)return 4;
    return item==1 || item==2 || (item>=8 && item<13)?1:2;
}
D int sphere_height(int item) {
    return item==0?4:item==1 || item==2?3:item>=8?1:2;
}
ROUTE_FN void sphere_begin(Route& r,int attempts) {
    r[R_SPHERE_COUNT]=0;r[R_SPHERE_FAILED]=-1;
    for(int x=0;x<11;++x) {
        int occupied=0;
        for(int y=0;y<11;++y) {
            bool corner=min(x,10-x)+min(y,10-y)<=2;
            r[R_SCRATCH+11*x+y]=corner<<16;
            occupied|=int(corner)<<y;
        }
        r[R_BACKUP+x]=occupied;
    }
    for(int batch=0;batch<10;++batch) {
        r[R_SPHERE_BATCHES]=batch+1;
        int item=0;
        for(;item<15;++item) {
            int w=sphere_width(item), h=sphere_height(item), total=0;
            for(int x=0;x<=11-w;++x) {
                int blocked=0;
                for(int dx=0;dx<w;++dx) blocked|=r[R_BACKUP+x+dx];
                int free=~blocked;
                for(int dy=1;dy<h;++dy) free&=~(blocked>>dy);
                free&=(1<<(12-h))-1;
                r[R_HUNT_CARDS+x]=free;total+=__popc(free);
            }
            if(!total) {
                if(r[R_SPHERE_FAILED]<0)r[R_SPHERE_FAILED]=15*batch+item;
                break;
            }
            int rank=r.roll_stream(R_EVENT_RNG,total),x=0;
            for(;x<=11-w;++x) {
                int n=__popc(r[R_HUNT_CARDS+x]);
                if(rank<n)break;
                rank-=n;
            }
            int choices=r[R_HUNT_CARDS+x];
            for(int j=0;j<rank;++j)choices&=choices-1;
            int y=__ffs(choices)-1;
            int marker=(15*batch+item+1)|(x<<8)|(y<<12);
            for(int dx=0;dx<w;++dx) {
                r[R_BACKUP+x+dx]|=((1<<h)-1)<<y;
                for(int dy=0;dy<h;++dy)r[R_SCRATCH+(x+dx)*11+y+dy]=marker;
            }
        }
        if(item==15)break;
    }
    r[R_STAGE]=1;r[R_VALUE]=attempts;r[R_COUNT]=0;
}
D void sphere_clear(Route& r,int x,int y) {
    if(unsigned(x)>=11 || unsigned(y)>=11)return;
    int& cell=r[R_SCRATCH+11*x+y];
    if(cell&(1<<16))return;
    cell|=1<<16;
    int index=(cell&255)-1;
    if(index<0)return;
    int item=index%15,w=sphere_width(item),h=sphere_height(item);
    int corner=R_SCRATCH+11*((cell>>8)&15)+((cell>>12)&15);
    bool all=true;
    for(int i=0;i<w;++i)for(int j=0;j<h;++j) {
        int& point=r[corner+11*i+j];point|=1<<17;
        all&=(point&(1<<16))!=0;
    }
    if(!all)return;
    for(int i=0;i<w;++i)for(int j=0;j<h;++j)r[corner+11*i+j]|=1<<18;
    if(item==7){r.add(2*N_Doubt+1);return;}
    if(r[R_SPHERE_COUNT]>=54){r.unsupported(7,54);return;}
    r[R_SPHERE_REVEALS+r[R_SPHERE_COUNT]++]=index;
}
ROUTE_FN void sphere_reveal(Route& r,int a) {
    if(!r[R_STAGE]) {
        if(a)r.add(2*N_Debt+1);else r[R_GOLD]-=r[R_VALUE];
        if(!r[R_OUTCOME]) sphere_begin(r,a?6:3);
        return;
    }
    if(r[R_STAGE]==1){r[R_STAGE]=2+a;return;}
    int x=r[R_STAGE]-2,y=a%11;
    if(a<11) {
        sphere_clear(r,x-1,y);sphere_clear(r,x+1,y);
        sphere_clear(r,x,y-1);sphere_clear(r,x,y+1);
        for(int dx=-1;dx<=1;dx+=2) for(int dy=-1;dy<=1;dy+=2)sphere_clear(r,x+dx,y+dy);
    }
    sphere_clear(r,x,y);
    if(r[R_OUTCOME]) return;
    r[R_STAGE]=1;
    if(--r[R_VALUE])return;
    r[R_STAGE]=0;
    if(!r[R_SPHERE_COUNT]){r.complete_room();return;}
    r[R_PHASE]=R_REWARD;r[R_STREAM]=R_EVENT_RNG;
    int potions=0,others=0;
    // The source constructs potion rewards before populating other entries.
    // Each retry subscribes all prior placements to the reveal hook again.
    for(int pass=0;pass<2;++pass) for(int i=0;i<r[R_SPHERE_COUNT];++i) {
        int index=r[R_SPHERE_REVEALS+i],item=index%15;
        bool potion=item>=1 && item<=3;
        if(potion!=(pass==0)) continue;
        for(int j=index/15;j<r[R_SPHERE_BATCHES];++j) {
            if(potion) {
                int p=r.uniform_potion(item==3?2:0);
                if(potions==0)r[R_RPOTION]=p;
                else if(potions==1)r[R_EXTRA_POTION]=p;
                else if(potions<5) {
                    r[R_STOCK+potions-2]=p;r[R_POTIONS_LEFT]|=1<<(potions-2);++r[R_COUNT];
                } else {r.unsupported(7,potions+1);return;}
                ++potions;
            } else if(item==0 || item>=8) {
                int acquired=item==0?r.relic():item>=13?-30:-10;
                if(item)r.next_stream(R_EVENT_RNG);
                if(!item && !r[R_RRELIC])r[R_RRELIC]=acquired;
                else if(item && !r[R_RGOLD])r[R_RGOLD]=-acquired;
                else if(others<9) {
                    r[R_FAKE_RELICS+others]=acquired;r[R_EXTRA_RELICS]|=1<<others++;
                } else {r.unsupported(7,others+1);return;}
            } else {
                if(r[R_HUNT]>=8){r.unsupported(7,9);return;}
                int k=r[R_HUNT]++,start=R_HUNT_CARDS+3*k;
                r[R_HUNT_META]|=((item-4+1)&3)<<(2*k);
                r.generate_pack(start,3,0,r[R_HERO],item-4,true,true,true,false,R_EVENT_RNG);
                if(r[R_OUTCOME]) return;
                r.finish_pack(start,3);
                r[R_HUNT_MASK]|=1<<k;
            }
        }
    }
}
D void route_forced_fight(Route& r,int enc) {
    if(!fight_supported(enc)) {r.unsupported(1,enc);return;}
    r[R_ENC]=r[R_LAST_ENC]=enc;r[R_PHASE]=R_FIGHT;r[R_ROOM]=R_MONSTER;
    r[R_COUNT]=r[R_VALUE]=0;
}
ROUTE_FN void Route::extra_choice(int a) {
    Route& r=*this;
    int value=r[R_VALUE], id=r[R_EVENT], hero=r[R_HERO];
    switch(id) {
        case EV_CrystalSphere:sphere_reveal(r,a);return;
        case EV_SelfHelpBook:event_enchant(8+a);return;
        case EV_BattlewornDummy:route_forced_fight(r,83+a);return;
        case EV_GraveOfTheForgotten:
            if(!a){add(2*N_Decay+1);event_enchant(11);return;}
            obtain(214);break;
        case EV_StoneOfAllTime:
            if(a){inv_event_damage(r,6);if(r[R_HP]<=0)break;event_enchant(12);return;}
            r[r[R_SELECTED]]=0;grow(10);roll(100);break;
        case EV_DollRoom:{
            if(!r[R_STAGE] && a) {
                inv_event_damage(r,a==1?5:15);if(r[R_HP]<=0)break;
                r[R_STOCK]=-1;r[R_STOCK+1]=205;r[R_STOCK+2]=218;
                Rng g;restore_stream(R_EVENT_RNG,g);
                route_shuffle(r,R_STOCK,3,g);commit_stream(R_EVENT_RNG,g);
                r[R_COUNT]=1+a;r[R_STAGE]=1;return;
            }
            const int dolls[]={205,218,-1};
            int doll=r[R_STAGE]?r[R_STOCK+a]:dolls[roll(3)];
            if(doll<0){r[R_BING]=1;break;}
            obtain(doll);break;
        }
        case EV_TrashHeap:{
            if(!a) {
                const int items[]={204,-1,215,-2,223};
                int item=items[roll(5)];
                inv_event_damage(r,8);
                if(item==-1)r[R_DREAM]=1+int(has(159));
                else if(item==-2)r[R_MAW]=1;
                else obtain(item);
            } else {
                const int names[]={N_Caltrops,N_Clash,N_Distraction,N_DualWield,N_Entrench,
                    N_HelloWorld,N_Outmaneuver,N_Rebound,N_RipAndTear,N_Stack};
                gain(100);add(2*names[roll(10)]+1);
            }
            break;
        }
        case EV_ThermaeNonupeipe:
            if(a<2){r[R_GOLD]=a?0:r[R_GOLD]-88;obtain(a?202:203);}
            else {
                int item=ancient_inventory(value);
                inv_event_damage(r,31);for(int j=0;j<3;++j)add(2*N_Guilty+1);
                if(value==161 || value==164 || value==165){r[R_THERMAE_RELIC]=value;extra_ancient(value);return;}
                if(item<0 && value!=166 && value!=169){unsupported(4,value);return;}
                if(value==166){r[R_THERMAE_RELIC]=value;add(2*N_Apotheosis+1);}
                else if(value==169){r[R_THERMAE_RELIC]=value;bracelet();}
                else obtain(item);
            }
            break;
        case EV_TinkerTime:{
            if(r[R_STAGE]==2){add((2*N_MadScience+1)|(r[R_STOCK+a]<<16));break;}
            int offset=r[R_STAGE]?3*(r[R_STOCK+a]-1):0;
            for(int i=0;i<3;++i)r[R_STOCK+i]=offset+i+1;
            Rng g;restore_stream(R_EVENT_RNG,g);
            route_shuffle(r,R_STOCK,3,g);commit_stream(R_EVENT_RNG,g);
            r[R_COUNT]=2;r[R_VALUE]=++r[R_STAGE];return;
        }
        case EV_WarHistorianRepy:{
            bool more=r[R_STAGE]!=0, chest=more?r[R_STAGE]==1:a!=0;
            int pos=find_card(N_LanternKey);
            if(!pos){unsupported(2,id);return;}
            consume(pos);
            if(more)for(int j=r[R_SIZE]-1;j>=0;--j)if(type(r[R_DECK+j])==N_LanternKey)consume(R_DECK+j);
            r[R_STAGE]=find_card(N_LanternKey)?(chest?2:1):0;
            if(!chest){obtain(252);if(r[R_STAGE])return;break;}
            r[R_STREAM]=R_REWARDS;
            r[R_RPOTION]=potion_drop();r[R_EXTRA_POTION]=potion_drop();
            r[R_RRELIC]=relic();r[R_LAVA_GIFT]=relic();r[R_PHASE]=R_REWARD;return;
        }
        case EV_FakeMerchant:{
            if(!a)break;
            if(a<=6){
                if(r[R_MAW]==1)r[R_MAW]=-1;
                r[R_GOLD]-=r[R_PRICE+a-1];obtain(r[R_STOCK+a-1]);r[R_STOCK+a-1]=0;return;
            }
            r[inv_slot(a-7)]=0;
            r[R_FAKE_RELICS]=254;int k=1;
            for(int i=0;i<6;++i)if(r[R_STOCK+i])r[R_FAKE_RELICS+k++]=r[R_STOCK+i];
            r[R_EXTRA_RELICS]=(1<<k)-1;
            route_forced_fight(r,86);return;
        }
        case EV_TeaMaster:
            obtain(191+a); // IsUsedUp does not remove the relic.
            if(!a){r[R_GOLD]-=50;++r[R_BONE_TEA];}
            else if(a==1){r[R_GOLD]-=150;r[R_EMBER_TEA]+=5;}
            else ++r[R_DISCOURTESY];
            break;
        case EV_Reflections:
            if(!a) {downgrade_random(2);upgrade_random(4);}
            else {
                int count=r[R_SIZE];
                if(count*2+1+int(r[R_BING]!=0)>DECK_LIMIT){unsupported(7,count*2+1);return;}
                for(int i=0;i<count;++i)add(r[R_DECK+i],true);
                add(2*N_BadLuck+1);
            }
            break;
        case EV_RoundTeaParty:
            if(r[R_STAGE]) {inv_event_damage(r,11);obtain(relic());}
            else if(!a){r[R_POISON]=1;heal(r[R_MAXHP]);}
            else {r[R_STAGE]=r[R_VALUE]=1;return;}
            break;
        case EV_LostWisp:
            if(!a){add(2*N_Decay+1);obtain(216);break;}
            gain(value);break;
        case EV_TheLanternKey:
            if(r[R_STAGE]){route_forced_fight(r,80);return;}
            if(a){r[R_STAGE]=r[R_VALUE]=1;return;}
            r[PREPARED_ENC]=0;
            gain(100);break;
        case EV_PunchOff:
            if(r[R_STAGE]){route_forced_fight(r,82);return;}
            if(a){r[R_STAGE]=r[R_VALUE]=1;return;}
            r[PREPARED_ENC]=0;
            add(2*N_Injury+1);r[R_STREAM]=R_REWARDS;r[R_RRELIC]=relic();r[R_PHASE]=R_REWARD;return;
        case EV_MuseumOfTorture:
            if(!r[R_STAGE]){r[R_STAGE]=r[R_VALUE]=1;return;}
            if(r[R_STAGE]==1){const int items[]={219,224,225};r[R_STAGE]=2;r[R_VALUE]=items[roll(3)];return;}
            if(!a){
                const int curses[]={N_Clumsy,N_Debt,N_Decay,N_Doubt,N_Guilty,N_Injury,N_Normality,N_Regret,N_Shame,N_Writhe};
                obtain(value);add(2*curses[roll_stream(R_NONCOMBAT,10)]+1);break;
            }
            inv_lose_max_hp(r,10);break;
        case EV_ShrineOfTheWarlord:
            if(a==2){add(2*N_Clumsy+1);obtain(217);break;}
            add(2*(a?N_MightyShield:N_MightyWeapon)+1);break;
        case EV_Trial:
            if(value<2) {
                if(!a){r[R_VALUE]=2+roll(3);return;}
                if(value==0){r[R_VALUE]=1;return;}
                r[R_HP]=0;break;
            }
            if(value==2) {
                add(2*(a?N_Shame:N_Regret)+1);
                if(a){enter_selection(R_SMITH,R_MAP,2);return;}
                obtain(relic());obtain(relic());
            } else if(value==3) {
                if(a){add(2*N_Regret+1);gain(300);}else heal(10);
            } else {
                add(2*N_Doubt+1);r[R_VALUE]=0;
                if(a){enter_selection(R_TRANSFORM,R_MAP,2);return;}
                multi_offer(r[R_HERO],2,false,false);return;
            }
            break;
        case EV_WelcomeToWongos:
            if(a==3){downgrade_random(1);break;}
            if(a==2){r[R_GOLD]-=300;r[R_WONGO_TICKET]=5;r[R_WONGO_POINTS]=8;route_record_reward_relic(r,5);break;}
            r[R_GOLD]-=100*(a+1);r[R_WONGO_POINTS]=a?16:32;
            obtain(a?r[R_STOCK]:inv_relic_rarity(r,175,true,true));break;
        case EV_EndlessConveyor:
            if(a){if(r[R_DISH_COUNT]==1)upgrade_random(1);break;}
            if(value!=7) r[R_GOLD]-=40;
            if(value==1)grow(4);
            if(value==2)upgrade_random(1);
            if(value==3){r[R_LATENT]=R_AFTER_CONVEYOR;enter_selection(R_TRANSFORM);return;}
            if(value==4){r[R_STREAM]=R_REWARDS;r[R_STOCK]=inv_augment(r,reward_card(6,roll_grade(0),0,true,false,0,false),false,false);apply_late_card_modifiers(R_STOCK,1,false);add(r[R_STOCK]);}
            if(value==5){r[R_LATENT]=R_AFTER_CONVEYOR;r[R_RPOTION]=uniform_potion();r[R_VALUE]=0;r[R_PHASE]=R_REWARD;return;}
            if(value==6)heal(10);
            if(value==7)gain(75);
            if(value==8)add(2*N_FeedingFrenzy+1);
            r[R_STREAM]=R_EVENT_RNG;next_dish();return;
        case EV_WoodCarvings:
            if(a==1){event_enchant(13);return;}
            r[R_LATENT]=R_AFTER_WOOD;r[R_VALUE]=a?N_ToricToughness:N_Peck;
            enter_selection(R_TRANSFORM);return;
        case EV_AbyssalBaths:
            if(!a) { grow(2);inv_event_damage(r,r[R_VALUE]++);r[R_STAGE]=1; if(r[R_HP]>0) return; }
            else if(!r[R_STAGE]) heal(10);
            break;
        case EV_Amalgamator: {
            r[R_STAGE]=a; r[R_LATENT]=R_AFTER_AMALGAMATE;enter_selection(R_REMOVE,R_MAP,2);
            DeckBits eligible=removable();
            if(eligible.count()==2) {
                // The sole possible set is consumed automatically by CardSelectCmd.
                int first=eligible.at(0),second=eligible.at(1);
                consume(R_DECK+second);consume(R_DECK+first);complete_room();
            }
            return;
        }
        case EV_BrainLeech:
            if(!a) { offer(5,0);arm_card_grid(5,1);return; }
            inv_event_damage(r,5);
            if(r[R_HP]>0) { offer(3,0,6);r[R_PHASE]=R_REWARD;return; }
            break;
        case EV_Bugslayer:add(2*(a?N_Squash:N_Exterminate)+1);break;
        case EV_ByrdonisNest:
            if(!a) grow(7); else add(2*N_ByrdonisEgg+1);break;
        case EV_ColorfulPhilosophers: {
            multi_offer(r[R_STOCK+a],3,false,true);return;
        }
        case EV_ColossalFlower:
            if(!a) gain(value);
            else if(r[R_STAGE]<2) {
                inv_event_damage(r,5+r[R_STAGE]++);
                r[R_VALUE]=r[R_STAGE]==1?75:135;
                if(r[R_HP]>0) return;
            } else { inv_event_damage(r,7);obtain(220); }
            break;
        case EV_DenseVegetation:
            if(r[R_STAGE]) { route_forced_fight(r,81);return; }
            if(a) {
                heal(rest_amount());r[R_STAGE]=1;
                if(has(R_STONE))grow(5);
                if(r[R_DREAM] || has(159)) {
                    r[R_STREAM]=R_REWARDS;
                    if(r[R_DREAM]==1)offer(3,R_MONSTER);
                    if(has(159)){r[R_RPOTION]=potion_drop();r[R_EXTRA_POTION]=potion_drop();}
                    if(r[R_DREAM]==2)offer(3,R_MONSTER);
                    r[R_STAGE]=2;r[R_VALUE]=0;r[R_PHASE]=R_REWARD;
                }
                return;
            }
            inv_event_damage(r,8);gain(value);break;
        case EV_DoorsOfLightAndDark:
            enter_selection(a?R_REMOVE:R_SMITH);return;
        case EV_DrowningBeacon:
            if(a) {
                inv_lose_max_hp(r,13);
                r[R_FRESNEL]=1|(r[R_GLITTER]?0:2);break;
            }
            r[R_RPOTION]=42;r[R_PHASE]=R_REWARD;return;
        case EV_FieldOfManSizedHoles:
            if(a) {event_enchant(14);return;}
            r[R_LATENT]=R_AFTER_NORMALITY;enter_selection(R_REMOVE,R_MAP,2);return;
        case EV_InfestedAutomaton: {
            r[R_STREAM]=R_REWARDS;
            int grade=roll_grade(0);
            for(int d=0;d<3;++d) {
                int k=16*hero+4*(1+(grade+d)%3)+(a?0:3),n=0;
                for(int i=pool_boundary[k];i<pool_boundary[k+1];++i) {
                    int t=pool_id[i];
                    if(a && (card_index[t].cost!=0 || t==Whirlwind)) continue;
                    if(n>=100) {unsupported(7,n);return;}
                    r[R_SCRATCH+n++]=t;
                }
                if(n) { add(2*r[R_SCRATCH+roll(n)]+1);break; }
            }
            break;
        }
        case EV_LuminousChoir:
            if(!a) { r[R_LATENT]=R_AFTER_SPORE;enter_selection(R_REMOVE,R_MAP,2);return; }
            r[R_GOLD]-=value;obtain(relic());break;
        case EV_PotionCourier:
            if(a) r[R_RPOTION]=uniform_potion(1);
            else { r[R_RPOTION]=43;r[R_VALUE]=43;r[R_EXTRA_POTION]=43; }
            r[R_PHASE]=R_REWARD;return;
        case EV_RoomFullOfCheese:
            if(!a) { offer(8,0,hero,0);arm_card_grid(8,2);return; }
            inv_event_damage(r,14);obtain(R_CHEESE);break;
        case EV_SapphireSeed:
            if(a) {event_enchant(15);return;}
            heal(9); enter_selection(R_SMITH);return;
        case EV_SpiralingWhirlpool:
            if(!a) {event_enchant(7);return;}
            heal(r[R_MAXHP]*33/100);break;
        case EV_SpiritGrafter:
            if(!a) { heal(25);add(2*N_Metamorphosis+1);break; }
            r[R_LATENT]=R_AFTER_GRAFTER;enter_selection(R_SMITH);return;
        case EV_SunkenStatue:
            if(!a) { obtain(222);break; }
            gain(value);inv_event_damage(r,7);break;
        case EV_SunkenTreasury:
            gain(a?r[R_STOCK]:value);
            if(a) add(2*N_Greed+1);
            break;
        case EV_Symbiote:
            if(!a) {event_enchant(6);return;}
            enter_selection(R_TRANSFORM);return;
        case EV_TheFutureOfPotions: {
            int slot=inv_slot(r[R_STAGE_SLOT+a]),p=r[slot],kind=r[R_STOCK+a];
            int grade=p==42 || p==43 || p==64?2:gpu_potion_grade[p];
            r[slot]=0; r[R_STREAM]=R_REWARDS;
            r[R_REROLL_KIND]=kind|8;
            generate_pack(R_STOCK,3,0,hero,grade,true,false,false,false,R_REWARDS);
            if(r[R_OUTCOME]) return;
            finish_pack(R_STOCK,3);
            for(int i=0;i<3;++i) if(can_level(r[R_STOCK+i])) level_up(r[R_STOCK+i]);
            r[R_REROLL]=r[R_ACT2_CHOSEN]==135 && !(r[R_PACK_REROLL_USED]&1);
            r[R_REROLL_SOURCE]=0;r[R_REROLL_ROLE]=hero;r[R_REROLL_RARITY]=grade;
            r[R_COUNT]=3;r[R_PHASE]=R_REWARD;return;
        }
        case EV_TheLegendsWereTrue:
            if(!a) { add(2*N_SpoilsMap+1);break; }
            inv_event_damage(r,8);if(!r[R_HP])break;r[R_RPOTION]=uniform_potion();r[R_PHASE]=R_REWARD;return;
        case EV_ThisOrThat:
            if(!a) { inv_event_damage(r,6);gain(value); }
            else { obtain(relic());add(2*N_Clumsy+1); }
            break;
        case EV_UnrestSite:
            if(!a) { heal(r[R_MAXHP]);add(2*N_PoorSleep+1); }
            else { inv_lose_max_hp(r,8);obtain(relic()); }
            break;
        case EV_WaterfallOfObviousSecrets:
            if(!r[R_STAGE]) { r[R_STAGE]=1;r[R_VALUE]=70;return; }
            if(!a) add(2*N_DingyDagger+1);
            else if(a==1) { obtain(relic());add(2*N_Guilty+1);add(2*N_Guilty+1); }
            else { r[R_GOLD]-=70;r[R_STREAM]=R_REWARDS;r[R_STOCK]=inv_augment(r,reward_card(hero,2,0,false,false,0,false),false,false);apply_late_card_modifiers(R_STOCK,1,false);add(r[R_STOCK]); }
            break;
        case EV_WaterloggedScriptorium:
            if(a) {r[R_GOLD]-=a==1?55:120;event_enchant(16,a);return;}
            grow(6);break;
        case EV_Wellspring:
            if(a) { r[R_LATENT]=R_AFTER_GUILTY;enter_selection(R_REMOVE);return; }
            r[R_VALUE]=0;r[R_RPOTION]=uniform_potion();r[R_PHASE]=R_REWARD;return;
        case EV_WuppyInTrouble:
            if(a!=2) {
                if(!a)add(2*N_Injury+1);else inv_event_damage(r,r[R_VALUE]);
                r[R_MAX_WUPPY]=r[R_WUPPY]=a?30:60;break;
            }
            r[R_VALUE]=0;r[R_RPOTION]=uniform_potion();r[R_PHASE]=R_REWARD;return;
        case EV_ZenWeaver:
            if(!a) { r[R_GOLD]-=25;add(2*N_Enlightenment+1);break; }
            r[R_VALUE]=125*a; r[R_LATENT]=R_AFTER_ZEN; enter_selection(R_REMOVE,R_MAP,a);return;
        default: unsupported(2,id);return;
    }
    complete_room();
}
#undef ROUTE_FN
