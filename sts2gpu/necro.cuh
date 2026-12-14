// Necrobinder solo rules, included after effects.cuh. Host and device
// selection prompts use 1-based indices. No draw order in selection masks.
#ifdef NATIVE_NECRO
enum NecroState {
    NC_ETH=1152, NC_BORROW, NC_CALCIFY, NC_COUNTDOWN, NC_DANSE, NC_DOOM_TURN,
    NC_DEMESNE, NC_DEVOUR, NC_FRIENDSHIP, NC_HAUNT, NC_LETHALITY, NC_DEATH_COUNT,
    NC_MASTERY, NC_SURGE, NC_SELF_DOOM, NC_PAGESTORM, NC_REAPER, NC_SENTRY, NC_SHROUD,
    NC_SPIRIT, NC_VEIL, NC_ACTIVE, NC_ATTACKS, NC_OLD_OSTY, NC_MAX_OSTY, NC_OSTY_SYNC,
    NC_HIT_TOTAL, NC_UNPAID, NC_CHOICE, NC_CHOOSE_LEFT, NC_FLESH, NC_EARLY,
    NC_SIC=1184, NC_OBLIVION=1190, NC_PRIMED=1196, NC_HANG=1202, NC_HP_OLD=1208,
    NC_GRAVE=1214, NC_DEBILITATE=1220, NC_CHOICE_CARD=1226, NC_SCRATCH=1230,
    NC_PENDING, NC_CANDIDATES, NC_CALL_VOID, NC_SPENT, NC_DEBUFFS, NC_FROM_HAND, NC_PAGE
};
enum NecroPrompt { NC_TAKE_DISCARD=1,NC_ETHEREAL,NC_RETAIN,NC_CLEANSE,NC_SEANCE,NC_TRANSFIGURE };

D bool necro_card(int t) {
    switch(t) {
        case N_BansheesCry:
        case N_BlightStrike:
        case N_BoneShards:
        case N_BorrowedTime:
        case N_CallOfTheVoid:
        case N_Cleanse:
        case N_Calcify:
        case N_Countdown:
        case N_DanseMacabre:
        case N_DeathsDoor:
        case N_Debilitate:
        case N_Demesne:
        case N_DevourLife:
        case N_Dirge:
        case N_Dredge:
        case N_DrainPower:
        case N_Eidolon:
        case N_Fetch:
        case N_Flatten:
        case N_ForbiddenGrimoire:
        case N_Friendship:
        case N_Graveblast:
        case N_Hang:
        case N_Haunt:
        case N_HighFive:
        case N_Lethality:
        case N_Melancholy:
        case N_Misery:
        case N_NecroMastery:
        case N_NegativePulse:
        case N_Neurosurge:
        case N_NoEscape:
        case N_Oblivion:
        case N_Pagestorm:
        case N_Protector:
        case N_PullFromBelow:
        case N_Reanimate:
        case N_ReaperForm:
        case N_Reave:
        case N_RightHandHand:
        case N_Sacrifice:
        case N_Scourge:
        case N_SculptingStrike:
        case N_Seance:
        case N_SentryMode:
        case N_SharedFate:
        case N_Shroud:
        case N_SicEm:
        case N_Snap:
        case N_SleightOfFlesh:
        case N_SoulStorm:
        case N_SpiritOfAsh:
        case N_Squeeze:
        case N_SweepingGaze:
        case N_TimesUp:
        case N_TheScythe:
        case N_Transfigure:
        case N_Undeath:
        case N_Veilpiercer:
            return true;
        default:return false;
    }
}

D bool necro_can(Battle& b,int c) {
    return type(c)!=N_HighFive || b[H_OSTY_HP]>0;
}
// Ordinary cards use bits 17..21. Models with a private counter encode
// replays separately in the reserved code range in combat.cu.
D bool nc_counter(int t) {
    switch(t) {
        case H_FranticEscape:case N_TheScythe:case N_Guilty:case N_Thrash:
        case N_SovereignBlade:case N_Rampage:case N_GeneticAlgorithm:
        case N_KinglyKick:case N_KinglyPunch:case N_RocketPunch:
        case N_ShowOff:case N_UpMySleeve:case N_Dowsing:case N_MadScience:
        case DefendIronclad:case N_Modded:case N_DingyDagger:return true;
        default:return false;
    }
}
// A handle follows a physical card through upgrades, pile moves and shuffles.
// Bits 0..1 of a record are the free Hidden Gem replays. Bits 2..15 are
// Transfigure replays which also increase the energy cost. The upper half
// identifies the card family, independent of its current upgrade level.
enum { REPLAY_TABLE=1536, REPLAY_RECORDS=128 };
D int replay_handle(int c) {
    if(raw_type(c)>=DAGGER_HANDLES)return raw_type(c)-DAGGER_HANDLES+1;
    if(raw_type(c)>=REPLAY_FIRST) return (raw_type(c)-REPLAY_FIRST)/REPLAY_FAMILIES+1;
    int n=(c>>17)&31;
    return n && !nc_counter(type(c))?n:0;
}
// Each Hopper combat copy has an ordinal within its original model. This
// survives the initial shuffle, temporary upgrades and moves between piles.
// The actual deck and all model IDs exposed to the policy stay unchanged.
D int assign_handle(int c,int h) {
    int t=type(c);
    if(!nc_counter(t))return (c&~(31<<17))|(h<<17);
    if(t==N_DingyDagger)return (c&~2047)|(2*(DAGGER_HANDLES+h-1)+1+upgraded(c));
    for(int j=0;j<REPLAY_FAMILIES;++j)if(replay_types[j]==t)
        return (c&~2047)|(2*(REPLAY_FIRST+REPLAY_FAMILIES*(h-1)+j)+1+upgraded(c));
    return c;
}
__device__ __noinline__ void hopper_tag_deck(Battle& b) {
    for(int i=0;i<b[ND];++i) {
        int& c=b[DRAW+i];
        int t=type(c),h=1;
        for(int j=0;j<i;++j)h+=type(b[DRAW+j])==t;
        if(h>(t==N_DingyDagger?DAGGER_MAX:nc_counter(t)?REPLAY_MAX:31)){b[X_CAPACITY]=60000+__LINE__;return;}
        c=assign_handle(c,h);
    }
}
// A physical handle exists even if there are zero replays. Probe past
// collisions so assigning a replay can never overwrite a different record.
D int replay_row(Battle& b,int t,int handle) {
    int key=(t<<5)|handle;
    for(int step=0;step<REPLAY_RECORDS;++step) {
        int row=REPLAY_TABLE+((t*37+handle+step)&(REPLAY_RECORDS-1));
        if(!b[row] || ((unsigned(b[row])>>16)&32767)==unsigned(key)) return row;
    }
    return -1;
}
// The 15-bit physical key uses model IDs below 736 and a 5-bit
// ordinal. The high bit is independent of replay and price modifiers.
static_assert(REPLAY_FIRST*32<=32768,"Physical key space");
D bool temporary_sly(Battle& b,int c) {
    int h=replay_handle(c);
    if(!h)return false;
    int row=replay_row(b,type(c),h);
    return row>=0 && b[row]<0;
}
D bool card_sly(Battle& b,int c) {
    return (effect_kw(c)&32) || (c&(1<<22)) || temporary_sly(b,c);
}
D int replay_record(Battle& b,int c) {
    int h=replay_handle(c);
    if(!h)return 0;
    int row=replay_row(b,type(c),h);
    return row<0?0:b[row]&65535;
}
// The 16 words between the timed bomb bitsets and the replay table
// store a 16-bit growth baseline for each physical Claw handle.
enum { CLAW_BIRTH=1520 };
static_assert(CLAW_BIRTH+16==REPLAY_TABLE);
D int claw_birth(Battle& b,int c) {
    int h=replay_handle(c);
    return (unsigned(b[CLAW_BIRTH+h/2])>>(16*(h&1)))&65535;
}
D void set_claw_birth(Battle& b,int h,int value) {
    int& word=b[CLAW_BIRTH+h/2];int shift=16*(h&1);
    if(value>65535 || !h){b[X_CAPACITY]=60000+__LINE__;return;}
    word=int((unsigned(word)&~(65535u<<shift))|(unsigned(value)<<shift));
}
D u64 replay_sort_value(Battle& b,int c,int k) {
    // A Transfigured starter can compare after an otherwise identical
    // starter. Order its extra energy and replay before mutable counters.
    int record=replay_record(b,c), priced=record>>2;
    int extra=(c&(I_TEMP|I_FREE|I_FREE_ONCE))?0:priced;
    int copies=priced+(record&3);
    // A common field layout is essential across models. Damage is only
    // a final tiebreaker for equal model, upgrade, enchantment and cost.
    unsigned detail=type(c)==N_Claw ? 65535-claw_birth(b,c) : (k&255);
    return (u64(k>>11)<<46)|(u64(((k>>8)&7)+extra)<<31)|(u64(copies)<<16)|detail;
}
D int necro_replays(Battle& b,int c) {return replay_record(b,c)>>2;}
__device__ __noinline__ void add_card_replay(Battle& b,int& c,int increase) {
    int t=type(c),h=replay_handle(c),v=replay_record(b,c);
    bool previously_sly=temporary_sly(b,c);
    int birth=t==N_Claw?claw_birth(b,c):0;
    if(v+increase>65535){b[X_CAPACITY]=60000+__LINE__;return;}
    // A generated physical copy may share the same tag. Split only on write.
    if(h)for(int pile=0;pile<4 && h;++pile) {
        int base=pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
        for(int j=0;j<b[NH+pile];++j) {
            int& peer=b[base+j];
            if(&peer!=&c && type(peer)==t && replay_handle(peer)==h){h=0;break;}
        }
    }
    if(!h) {
        int limit=t==N_DingyDagger?DAGGER_MAX:nc_counter(t)?REPLAY_MAX:31;
        int first=1;
        if(b[ENCOUNTER]==E_ThievingHopperWeak && !b[FX_STOLEN]) {
            Route r=inv_route(b);
            for(int j=0;j<r[R_SIZE];++j)first+=type(r[R_DECK+j])==t;
        }
        for(int j=first;j<=limit;++j) {
            int row=replay_row(b,t,j);
            if(row>=0 && !b[row]){h=j;break;}
        }
        if(!h){b[X_CAPACITY]=60000+__LINE__;return;}
        c=assign_handle(c,h);
        if(t==N_Claw)set_claw_birth(b,h,birth);
    }
    int row=replay_row(b,t,h);
    if(row<0){b[X_CAPACITY]=60000+__LINE__;return;}
    b[row]=int((unsigned((t<<5)|h)<<16)|unsigned(v+increase)|(unsigned(previously_sly)<<31));
}
D int generated_attack(Battle& b,int c) {
    // New instances do not inherit increases earned before creation.
    if(type(c)==N_Claw && b[C_CLAW] && !replay_handle(c)) {
        add_card_replay(b,c,0);
        if(!b[X_CAPACITY])set_claw_birth(b,replay_handle(c),b[C_CLAW]);
    }
    return c;
}
D int necro_cost(Battle& b,int c,int raw) {
    int t=type(c);
    if(card_index[t].cost>=0) raw+=necro_replays(b,c);
    if(t==N_BansheesCry) raw=positive(raw-2*b[NC_ETH]);
    if(t==N_Flatten && b[C_OSTY_ATTACKS]) raw=0;
    if(t==N_Melancholy) raw=positive(raw-b[NC_DEATH_COUNT]);
    if(b[NC_VEIL] && (effect_kw(c)&2)) return 0;
    return raw+b[NC_BORROW];
}
D int necro_drawn(Battle& b,int c) {
    return (effect_kw(c)&2)?b[NC_PAGESTORM]:0;
}
D void nc_sync_pet(Battle& b) {
    int now=b[H_OSTY_HP], previous=b[NC_OSTY_SYNC];
    if(now<=0) b[NC_MAX_OSTY]=0;
    else if(previous<=0) b[NC_MAX_OSTY]=now;
    else if(now>previous) b[NC_MAX_OSTY]+=now-previous;
    b[NC_OSTY_SYNC]=now;
}
D void nc_spur(Battle& b,int u) {
    nc_sync_pet(b);
    b[H_OSTY_HP]+=3+2*u;
    nc_sync_pet(b);
    // Healing is capped by Osty's updated maximum. It is not a summon.
    b[H_OSTY_HP]=min(b[NC_MAX_OSTY],b[H_OSTY_HP]+5+2*u);
    b[NC_OSTY_SYNC]=b[H_OSTY_HP];
}
// Damage on loss of Osty HP and on debuff application must never dispatch
// Battle::hit from inside its own callbacks. Deliver the unpowered branch
// directly, retaining per-hit caps, death triggers and blocked damage.
D void nc_reaction(Battle& b,int e,int amount,bool bypass) {
    if(amount<=0 || !b[e+LIFE]) return;
    int loss=bypass?amount:positive(amount-b[e+SHIELD]);
    if(b[ENCOUNTER]>=20) {
        loss=ext_cap_loss(b,e,loss,true);
        ext_track_loss(b,e,loss);
    }
    if(!bypass) b[e+SHIELD]=positive(b[e+SHIELD]-amount);
    b[e+LIFE]=positive(b[e+LIFE]-loss);
    if(b[ENCOUNTER]>=9) ext_unpowered(b,e);
    if(!b[e+LIFE]) {
        if(b[ENCOUNTER]>=20 && ext_preserve_dead(b,e)) return;
        if(b[e+KIND]==M_ShrinkerBeetle) b[SHRINK]=0;
        for(int i=1;i<11;++i)b[e+i]=0;
    } else if(loss && b[e+LIFE]<=b[e+PLOW]) {
        b[e+PLOW]=b[e+POWER]=0;b[e+MOVE]=STUNNED;
    }
}
D void nc_doom(Battle& b,int e,int amount) {
    if(amount<=0 || !b[e]) return;
    Route r=inv_route(b);
    int slot=fx_slot(e);
    if(inv_artifact(b,slot)) return;
    r[I_DOOM+slot]+=amount;
    b[NC_DOOM_TURN]=1;
    b[BLOCK]+=b[NC_SHROUD];
    if(b[NC_FLESH]) nc_reaction(b,e,b[NC_FLESH],false);
}
D int nc_random_target(Battle& b) {
    int mask=effect_live(b);
    if(!mask) return -1;
    Route r=inv_route(b);
    int rank=r.roll_stream(R_COMBAT_TARGETS,__popc(mask));
    int actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
    for(int i=0;i<actors;++i) {
        int slot=fx_order(b,i,actors);
        if((mask&(1<<slot)) && !rank--)return enemy_slot(slot);
    }
    return -1;
}
D int nc_debuff_stacks(Battle& b,int e) {
    Route r=inv_route(b);
    int j=fx_slot(e);
    return b[e+EXPOSED]+b[e+WEAK]+r[I_POISON+j]+positive(-b[e+POWER]);
}
D void necro_pet_loss(Battle& b,int amount) {
    if(!amount) return;
    if(!b[H_OSTY_HP]) ++b[NC_DEATH_COUNT];
    nc_sync_pet(b);
    if(b[NC_MASTERY]) {
        // A replacement summoned by this reaction was never a target.
        int targets=0;
        for(int j=0;j<6;++j)if(ext_target(b,enemy_slot(j)))targets|=1<<j;
        for(int j=0;j<6;++j)if(targets&(1<<j))
            nc_reaction(b,enemy_slot(j),amount*b[NC_MASTERY],true);
    }
}
D int nc_lethality(Battle& b) { return b[NC_ATTACKS]?0:b[NC_LETHALITY]; }
D int necro_attack(Battle& b,int e,int base) {
    int add=b[STR], v=base+add, j=fx_slot(e);
    if(b[H_OSTY_ATTACK]) v+=b[NC_CALCIFY];
    if(b[NC_ACTIVE]==N_Hang && b[NC_HANG+j]) v=min(1000000LL,(long long)v*b[NC_HANG+j]);
    inv_route(b)[I_CURRENT_HP]=positive(v);
    return v-add;
}
D void necro_hit(Battle& b,int e,int total) {
    b[NC_HIT_TOTAL]+=total;
    if(b[NC_REAPER] && total>0) nc_doom(b,e,total*b[NC_REAPER]);
}
D void nc_osty_hit(Battle& b,int e) {
    if(b[H_OSTY_ATTACK]) b[H_OSTY_HP]+=b[NC_SIC+fx_slot(e)];
}
D void nc_pet_hit(Battle& b,int e,int amount) {
    int strength=b[STR],weakness=b[X_PLAYER_WEAK];
    b[STR]=b[X_PLAYER_WEAK]=0;
    b[H_OSTY_ATTACK]=1;
    b.hit(e,amount,0);
    b[H_OSTY_ATTACK]=0;
    b[STR]=strength;b[X_PLAYER_WEAK]=weakness;
}
D int nc_osty_tag(int t) {
    return t==H_Unleash || t==N_BoneShards || t==N_Fetch || t==N_Flatten ||
        t==N_HighFive || t==N_Poke || t==N_Protector || t==N_Rattle || t==N_RightHandHand ||
        t==N_SicEm || t==N_Snap || t==N_Squeeze || t==N_SweepingGaze;
}
D int nc_osty_count(Battle& b) {
    int n=0;
    for(int k=0;k<4;++k) {
        int p=k==0?HAND:k==1?DRAW+b[TOP]:k==2?DISCARD:EXHAUST;
        for(int j=0;j<b[NH+k];++j) n+=nc_osty_tag(type(b[p+j]));
    }
    return n;
}
D void necro_start(Battle& b) { nc_sync_pet(b); }
D void necro_predraw(Battle& b) {
    if(b[NC_SENTRY]) effect_make(b,2*N_SweepingGaze+1,HAND,b[NC_SENTRY]);
    for(int j=0;j<b[NC_CALL_VOID] && !b.dead();++j) {
        Route r=inv_route(b);
        if(inv_generate(r,r[R_HERO],0,1,1016))
            effect_make(b,r[1016]|(1<<30),HAND,1);
    }
}
D void necro_turn(Battle& b) {
    b[NC_ATTACKS]=b[NC_DOOM_TURN]=0;
    for(int j=0;j<6;++j) b[NC_DEBILITATE+j]=positive(b[NC_DEBILITATE+j]-1);
    b[ENERGY]+=b[NC_DEMESNE]+b[NC_FRIENDSHIP];
    if(b[NC_DEMESNE]) b.draw(b[NC_DEMESNE]);
    if(b[NC_COUNTDOWN]) {
        int e=nc_random_target(b);
        if(e>=0) nc_doom(b,e,b[NC_COUNTDOWN]);
    }
    if(b[NC_SURGE]) { b[NC_SELF_DOOM]+=b[NC_SURGE];b[BLOCK]+=b[NC_SHROUD];b[NC_DOOM_TURN]=1; }
    nc_sync_pet(b);
}
D void necro_end(Battle& b) {
    if(b[NC_SELF_DOOM]>=b[HP]) b[HP]=0;
    b[NC_BORROW]=0;
    for(int k=0;k<4;++k) {
        int p=k==0?HAND:k==1?DRAW+b[TOP]:k==2?DISCARD:EXHAUST;
        for(int j=0;j<b[NH+k];++j) if(type(b[p+j])==N_Fetch) b[p+j]&=~(1<<16);
    }
    for(int i=0;i<6;++i) {
        b[NC_SIC+i]=b[NC_OBLIVION+i]=0;
    }
}
D void necro_before(Battle& b,int c,int e) {
    nc_sync_pet(b);
    b[NC_ACTIVE]=type(c);
    b[NC_HIT_TOTAL]=0;
    b[NC_SPENT]=inv_route(b)[I_PAID];
    if(b[NC_FLESH]) {
        for(int j=0;j<6;++j) b[NC_GRAVE+j]=nc_debuff_stacks(b,enemy_slot(j));
    }
    if(effect_kw(c)&2) {
        if(b[NC_VEIL]) --b[NC_VEIL];
        b[BLOCK]+=b[NC_SPIRIT];
    }
    if(b[NC_DANSE] && b[NC_SPENT]>=2) b[BLOCK]+=b[NC_DANSE];
    for(int j=0;j<6;++j) {
        b[NC_PRIMED+j]=b[NC_OBLIVION+j];
        b[NC_HP_OLD+j]=b[enemy_slot(j)];
    }
}
D void necro_after(Battle& b,int c,int e) {
    int t=type(c);
    b[NC_ACTIVE]=-1;
    if(effect_kw(c)&2) {
        ++b[NC_ETH];
        // A local reduction added after Confused's absolute override
        // modifies the current card. The next draw can override it again.
        for(int pile=0;pile<4;++pile) {
            int base=pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
            for(int i=0;i<b[NH+pile];++i) {
                int& h=b[base+i];
                if(type(h)!=N_BansheesCry || !(h&I_FREE_ONCE) || !(h&I_TEMP))continue;
                h=(h&~I_TEMP)|(max(1,((h&I_TEMP)>>24)-2)<<24);
            }
        }
    }
    b[NC_ATTACKS]+=card_kind(t)==1;
    if(b[NC_CHOICE]) {
        // Separate the resolving card from the candidates. The owner commits
        // it to discard only once all mandatory choices are complete.
        if(b.pending_discard()) b[NC_PENDING]=c;
        else if(b[NS] && b[DISCARD+b[NS]-1]==c) {
            --b[NS];b[NC_PENDING]=c;
        }
    }
    if((t==N_Fetch || t==N_TheScythe) && !b.dead()) {
        int add=t==N_Fetch?1:5+2*upgraded(c);
        if(t==N_Fetch && b[NS] && b[DISCARD+b[NS]-1]==c) b[DISCARD+b[NS]-1]|=1<<16;
        if(t==N_TheScythe && b[NX] && b[EXHAUST+b[NX]-1]==c)
            b[EXHAUST+b[NX]-1]+=add<<16;
    }
    if(b[NC_SPENT]>=2 && !b.dead()) {
        for(int i=0;i<b[NS] && b[NH]<10;) {
            if(type(b[DISCARD+i])!=N_RightHandHand) { ++i;continue; }
            b[HAND+b[NH]++]=effect_remove(b,DISCARD,NS,i);
        }
    }
    if(t==N_Soul) {
        b[H_OSTY_HP]+=b[NC_DEVOUR];
        if(b[NC_HAUNT]) {
            int target=nc_random_target(b);
            if(target>=0) nc_reaction(b,target,b[NC_HAUNT],true);
        }
    }
    for(int j=0;j<6;++j) {
        int dst=enemy_slot(j);
        if(b[NC_PRIMED+j]) nc_doom(b,dst,b[NC_PRIMED+j]);
        if(b[NC_FLESH] && ext_target(b,dst) && nc_debuff_stacks(b,dst)>b[NC_GRAVE+j])
            nc_reaction(b,dst,b[NC_FLESH],false);
        if(b[NC_HP_OLD+j] && !b[dst]) ++b[NC_DEATH_COUNT];
    }
    nc_sync_pet(b);
}
// Draw-pile prompts enumerate visible cards in stable model order. The
// shuffle order is never used to assign a public action number.
D int nc_draw_index(Battle& b,int rank) {
    int chosen=-1, prev=-1;
    for(int k=0;k<=rank;++k) {
        int key=2147483647,last=chosen;
        chosen=-1;
        for(int i=0;i<b[ND];++i) {
            int order=sort_key(b[DRAW+b[TOP]+i]);
            if((order>prev || (order==prev && i>last)) && order<key) {key=order;chosen=i;}
        }
        if(chosen<0)return -1;
        prev=key;
    }
    return chosen;
}
D int nc_live_candidates(Battle& b) {
    int k=b[NC_CHOICE];
    if(k==NC_TAKE_DISCARD)return b[NH]<10?min(b[NC_CANDIDATES],b[NS]):0;
    if(k==NC_SEANCE || k==NC_CLEANSE)return min(b[NC_CANDIDATES],b[ND]);
    return b[NH];
}
D u64 necro_mask(Battle& b) {
    int kind=b[NC_CHOICE];
    if(!kind) return 0;
    if(kind==NC_TAKE_DISCARD || kind==NC_SEANCE || kind==NC_CLEANSE) {
        int n=nc_live_candidates(b),start=b[NC_PAGE]*60;
        if(n<=0)return 0;
        return ((2ULL<<min(60,positive(n-start)))-2)|
            (u64(start>0)<<62)|(u64(start+60<n)<<63);
    }
    if(kind==NC_TRANSFIGURE) return (2ULL<<b[NH])-2;
    u64 mask=0;
    for(int i=0;i<b[NH];++i) {
        int kw=effect_kw(b[HAND+i]);
        if(!(kw&(kind==NC_ETHEREAL?2:4))) mask|=2ULL<<i;
    }
    return mask;
}
D void nc_finish_choice(Battle& b) {
    b[NC_CHOICE]=b[NC_PAGE]=0;
    if(b[NC_PENDING]) {
        int c=b[NC_PENDING];b[NC_PENDING]=0;
        inv_finish_attack_selection(b,c);
        if((effect_kw(c)&1) || (b[C_CORRUPTION] && played_kind(c)==2)) {
            b[EXHAUST+b[NX]++]=c;
            Route owner=inv_route(b);inv_exhausts(b,owner,1);
        } else final_discard(b,c);
    }
}
D void necro_select(Battle& b,int a) {
    int kind=b[NC_CHOICE];
    if(a>=62){b[NC_PAGE]+=a==62?-1:1;return;}
    a+=60*b[NC_PAGE];
    if(kind==NC_TAKE_DISCARD) {
        if(!a || a>b[NS] || b[NH]>=10) { b[X_CAPACITY]=60000+__LINE__;return; }
        b[HAND+b[NH]++]=effect_remove(b,DISCARD,NS,a-1);--b[NC_CANDIDATES];
    } else if(kind==NC_TRANSFIGURE) {
        add_card_replay(b,b[HAND+a-1],4);
    } else if(kind==NC_SEANCE || kind==NC_CLEANSE) {
        int i=nc_draw_index(b,a-1);
        if(i<0 || i>=b[ND]) { b[X_CAPACITY]=60000+__LINE__;return; }
        if(kind==NC_SEANCE) b[DRAW+b[TOP]+i]=2*N_Soul+1;
        else b[EXHAUST+b[NX]++]=effect_remove(b,DRAW+b[TOP],ND,i);
    } else {
        b[HAND+a-1]|=kind==NC_ETHEREAL?(1<<30):int(1u<<31);
    }
    if(b[NC_PAGE] && b[NC_PAGE]*60>=nc_live_candidates(b))--b[NC_PAGE];
    if(!--b[NC_CHOOSE_LEFT] || !necro_mask(b))nc_finish_choice(b);
}
D void nc_pick(Battle& b,int kind,int n=1) {
    if(b.dead())return;
    int count=kind==NC_TAKE_DISCARD?b[NS]:
        (kind==NC_ETHEREAL||kind==NC_RETAIN||kind==NC_TRANSFIGURE)?b[NH]:b[ND];
    b[NC_PAGE]=0;
    if(kind==NC_TAKE_DISCARD) n=min(n,10-b[NH]);
    if(!count || n<=0) return;
    b[NC_CHOICE]=kind; b[NC_CANDIDATES]=count;
    int total=__popcll(necro_mask(b));
    if(!total) { b[NC_CHOICE]=0;return; }
    b[NC_CHOOSE_LEFT]=min(total,n);
    if(total<=n) for(int i=0;i<total && b[NC_CHOICE];++i) necro_select(b,__ffsll(necro_mask(b))-1);
}

D void necro_play(Battle& b,int c,int e,int& dmg,int& block,int& repeats,
                     int& extra,int& vuln,int& weak,int& self,bool& power,bool& exhaust,bool& aoe,int spend) {
    int t=type(c),u=upgraded(c),slot=fx_slot(e);
    Route r=inv_route(b);
    switch(t) {
        case N_BansheesCry:dmg=33;aoe=true;break;
        case N_BlightStrike:
            b.hit(e,9+2*u,b[SHRINK]);nc_doom(b,e,b[NC_HIT_TOTAL]);break;
        case N_BoneShards:case N_HighFive: {
            if(!b[H_OSTY_HP])break;
            int value=t==N_BoneShards?9+3*u:11+2*u;
            for(int j=0;j<6;++j) {
                int k=enemy_slot(j);
                if(ext_target(b,k)) nc_pet_hit(b,k,value);
            }
            ++b[C_OSTY_ATTACKS];
            if(t==N_BoneShards) {
                effect_block(b,c,value);
                int loss=b[H_OSTY_HP];b[H_OSTY_HP]=0;necro_pet_loss(b,loss);
            } else {
                for(int j=0;j<6;++j) if(ext_target(b,enemy_slot(j))) effect_debuff(b,enemy_slot(j),2+u,0);
            }
            break;
        }
        case N_BorrowedTime:b[ENERGY]+=4+2*u;++b[NC_BORROW];break;
        case N_Calcify:b[NC_CALCIFY]+=4+2*u;break;
        case N_CallOfTheVoid:++b[NC_CALL_VOID];break;
        case N_Cleanse:b[H_OSTY_HP]+=3+2*u;nc_pick(b,NC_CLEANSE);break;
        case N_Countdown:b[NC_COUNTDOWN]+=6+3*u;break;
        case N_DanseMacabre:b[NC_DANSE]+=4+2*u;break;
        case N_DeathsDoor:
            for(int i=0;i<(b[NC_DOOM_TURN]?3:1);++i) effect_block(b,c,6+u);
            break;
        case N_Debilitate:
            b.hit(e,10+2*u,b[SHRINK]);
            if(b[e] && !inv_artifact(b,slot))b[NC_DEBILITATE+slot]+=2+u;
            break;
        case N_Demesne:++b[NC_DEMESNE];break;
        case N_DevourLife:b[NC_DEVOUR]+=1+u;break;
        case N_Dirge:{
            int count=spend+2*inv_has(r,IR_Chemical);
            b[H_OSTY_HP]+=count*(3+u);
            effect_make(b,2*N_Soul+1+u,DRAW,count);break;
        }
        case N_Dredge:nc_pick(b,NC_TAKE_DISCARD,3);break;
        case N_DrainPower: {
            b.hit(e,10+2*u,b[SHRINK]);
            int count=0;
            PileWork options{b};
            for(int k=0;k<b[NS];++k)
                if(effect_upgradeable(b[DISCARD+k]))options[count++]=k;
            Rng g;g.init(r.next_stream(R_COMBAT_CARD_SELECTION));
            for(int j=count-1;j>0;--j) {
                int i=g.index(j+1),tmp=options[i];
                options[i]=options[j];options[j]=tmp;
            }
            if(!b.dead())for(int i=0;i<min(2+u,count);++i)level_up(b[DISCARD+options[i]]);
            break;
        }
        case N_Eidolon:
            if(!r[I_IN_FLIGHT]) {
                red_command(b,c,RED_COMPLETE|RED_EXHAUST);
                r[I_IN_FLIGHT]=1;
            }
            // red_queue executes in LIFO order. Enqueue the snapshot backwards
            // so that new exhausts never enter this Eidolon's candidate set.
            for(int j=b[NX]-1;j>=0;--j) {
                int kw=effect_kw(b[EXHAUST+j]);
                if((kw&(2|16))==2) red_queue(b,effect_remove(b,EXHAUST,NX,j));
            }
            break;
        case N_ForbiddenGrimoire: ++r[R_GRIMOIRE];break;
        case N_Fetch:case N_RightHandHand:case N_Snap:
            if(b[H_OSTY_HP]){
                nc_pet_hit(b,e,t==N_Fetch?3+3*u:t==N_Snap?7+3*u:4+2*u);++b[C_OSTY_ATTACKS];
                if(t==N_Fetch)extra=!(c&(1<<16));
            }
            if(t==N_Snap)nc_pick(b,NC_RETAIN);
            break;
        case N_Flatten:case N_Protector:case N_Squeeze:case N_SicEm:case N_SweepingGaze:{
            if(b[H_OSTY_HP]) {
                int target=t==N_SweepingGaze?nc_random_target(b):e;
                int amount=t==N_Flatten?12+4*u:t==N_Protector?10+5*u+b[NC_MAX_OSTY]:
                    t==N_Squeeze?25+5*u+(5+u)*nc_osty_count(b):t==N_SicEm?5+u:10+5*u;
                if(target>=0){nc_pet_hit(b,target,amount);++b[C_OSTY_ATTACKS];}
            }
            if(t==N_SicEm && b[e] && !inv_artifact(b,slot)) b[NC_SIC+slot]+=3+u;
            break;
        }
        case N_Friendship:b[STR]-=2-u;++b[NC_FRIENDSHIP];break;
        case N_Graveblast:b.hit(e,4+2*u,b[SHRINK]);nc_pick(b,NC_TAKE_DISCARD);break;
        case N_Hang:
            b.hit(e,10+3*u,b[SHRINK]);
            if(b[e] && !inv_artifact(b,slot)) {
                int& old=b[NC_HANG+slot];old=min(999999999,old+max(2,old));
            }
            break;
        case N_Haunt:b[NC_HAUNT]+=7+2*u;break;
        case N_Lethality:b[NC_LETHALITY]+=50+25*u;break;
        case N_Melancholy:block=13+4*u;break;
        case N_Misery: {
            int v=b[e+EXPOSED],w=b[e+WEAK],poison=r[I_POISON+slot],doom=r[I_DOOM+slot];
            int strength=positive(-b[e+POWER]-r[I_SHACKLE+slot]);
            b.hit(e,7+2*u,b[SHRINK]);
            for(int j=0;j<6;++j) if(j!=slot && ext_target(b,enemy_slot(j))) {
                int dst=enemy_slot(j);effect_debuff(b,dst,v,w);
                if(poison)effect_poison(b,dst,poison);
                if(doom)nc_doom(b,dst,doom);
                if(strength)effect_lower(b,dst,strength,false);
            }
            break;
        }
        case N_NecroMastery:b[H_OSTY_HP]+=5+3*u;++b[NC_MASTERY];break;
        case N_NegativePulse:
            effect_block(b,c,5+u);
            for(int j=0;j<6;++j) if(ext_target(b,enemy_slot(j)))nc_doom(b,enemy_slot(j),7+4*u);
            break;
        case N_Neurosurge:b[ENERGY]+=3+u;extra=2;b[NC_SURGE]+=3;break;
        case N_NoEscape:nc_doom(b,e,10+5*u+5*(r[I_DOOM+slot]/10));break;
        case N_Oblivion:if(!inv_artifact(b,slot))b[NC_OBLIVION+slot]+=3+u;break;
        case N_Pagestorm:++b[NC_PAGESTORM];break;
        case N_PullFromBelow:dmg=5+2*u;repeats=b[NC_ETH];break;
        case N_Reanimate:b[H_OSTY_HP]+=20+5*u;break;
        case N_ReaperForm:++b[NC_REAPER];break;
        case N_Reave:
            b.hit(e,10+3*u,b[SHRINK]);
            effect_make(b,2*N_Soul+1+u,DRAW,1);break;
        case N_Sacrifice:
            if(b[H_OSTY_HP]) {
                block=3*b[NC_MAX_OSTY];int loss=b[H_OSTY_HP];b[H_OSTY_HP]=0;necro_pet_loss(b,loss);
            }
            break;
        case N_Scourge:nc_doom(b,e,13+3*u);extra=1+u;break;
        case N_SculptingStrike:b.hit(e,9+3*u,b[SHRINK]);nc_pick(b,NC_ETHEREAL,1+u);break;
        case N_Seance:nc_pick(b,NC_SEANCE);break;
        case N_SentryMode:++b[NC_SENTRY];break;
        case N_SleightOfFlesh:b[NC_FLESH]+=9+4*u;break;
        case N_SharedFate:b[STR]-=2;effect_lower(b,e,2+u,false);break;
        case N_Shroud:b[NC_SHROUD]+=3+u;break;
        case N_SoulStorm:{
            int count=0;
            for(int j=0;j<b[NX];++j)count+=type(b[EXHAUST+j])==N_Soul;
            dmg=9+count*(4+2*u);break;
        }
        case N_SpiritOfAsh:b[NC_SPIRIT]+=4+u;break;
        case N_TheScythe: {
            int boost=(c>>16)&255;
            dmg=13+boost;
            for(int j=0;j<r[R_SIZE];++j) {
                int& orig=r[R_DECK+j];
                if((orig&0xffffff)==(c&0xffffff)) {
                    if(boost>248) b[X_CAPACITY]=60000+__LINE__;
                    else orig+=(5+2*u)<<16;
                    break;
                }
            }
            break;
        }
        case N_TimesUp:dmg=r[I_DOOM+slot];break;
        case N_Transfigure:nc_pick(b,NC_TRANSFIGURE);break;
        case N_Undeath:effect_block(b,c,7+2*u);effect_make(b,c&65535,DISCARD,1);break;
        case N_Veilpiercer:dmg=10+3*u;++b[NC_VEIL];break;
    }
}
#endif
