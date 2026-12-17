// Ironclad-specific effects for solo combat. Commands use the same card,
// inventory and action queues as ordinary plays. No C# calls on the step path.
enum RedState {
    RED_PUNCH=768, RED_COLOSSUS, RED_UNMOVABLE, RED_BLOCK_PAID,
    RED_CRUELTY, RED_MANTLE, RED_MANTLE_HP, RED_INFERNO, RED_INFERNO_HP,
    RED_TEMP, RED_FREE_ATTACK, RED_AGGRESSION, RED_VICIOUS, RED_JUGGLING,
    RED_STAMPEDE, RED_HELLRAISER, RED_INFINITE_PLAYS, RED_BRAND, RED_HP,
    RED_BLOCKS, RED_ATTACKS, RED_FIRST_EXHAUST, RED_SEEN_EXHAUST, RED_FOOD,
    RED_VULN, RED_FORCE, RED_AUTOS, RED_AUTO_COUNT, RED_STORE, RED_NOW,
    RED_SUSPEND, RED_DRAW_LEFT=799, RED_DRAW_PAUSE=800, RED_LAST_BLOCK=801,
    RED_QUEUE=802, RED_LIMIT=88
};
static_assert(RED_QUEUE+RED_LIMIT==890,"Ironclad card queue layout mismatch");
enum RedQueueFlags {
    RED_FLAGS=741, RED_EXHAUST=1, RED_COMPLETE=2
};

D bool red_card(int t) {
    switch(t) {
        case N_Aggression:
        case N_Brand:
        case N_Break:
        case N_Cascade:
        case N_Cinder:
        case N_Colossus:
        case N_CrimsonMantle:
        case N_Cruelty:
        case N_Dominate:
        case N_DrumOfBattle:
        case N_EvilEye:
        case N_ExpectAFight:
        case N_FightMe:
        case N_ForgottenRitual:
        case N_Havoc:
        case N_Hellraiser:
        case N_HowlFromBeyond:
        case N_InfernalBlade:
        case N_Inferno:
        case N_Juggling:
        case N_Mangle:
        case N_MoltenFist:
        case N_NotYet:
        case N_OneTwoPunch:
        case N_Pillage:
        case N_PrimalForce:
        case N_SecondWind:
        case N_SetupStrike:
        case N_Stampede:
        case N_Stoke:
        case N_Thrash:
        case N_Unmovable:
        case N_Unrelenting:
        case N_Vicious:
            return true;
        default:return false;
    }
}
D int red_vulnerable(Battle& b) { return 150+b[RED_CRUELTY]; }
D int red_cost(Battle& b,int c,int raw) {
    int t=type(c);
    if(card_kind(t)==1 && card_index[t].cost!=-2) {
        if(b[RED_FREE_ATTACK]) return 0;

    }
    return raw;
}
D bool red_can(Battle& b,int c) {
    switch(type(c)) {
        case N_Blaze: case N_DemonicShield: case N_Midnight:
        case N_Outrage: case N_Tank: return false;
        default: return true;
    }
}
D bool red_strike(int t) { return inv_strike(2*t+1); }
D int red_rand_hand(Battle& b,bool attacks) {
    int bits=0;
    for(int i=0;i<b[NH];++i)
        if(!attacks || (inv_attack(b[HAND+i]) && !(effect_kw(b[HAND+i])&16)))bits|=1<<i;
    if (!bits) return -1;
    int rank=inv_route(b).roll_stream(R_COMBAT_CARD_SELECTION,__popc(bits));
    for(int j=0;j<rank;++j) bits&=bits-1;
    return __ffs(bits)-1;
}
D void red_drum(Battle& b) {
    // Exhaust reactions count only new cards, not a card's presence in the pile.
    for(int k=b[RED_SEEN_EXHAUST];k<b[NX];++k) {
        int c=b[EXHAUST+k];
        if(type(c)==N_DrumOfBattle) b[ENERGY]+=2+upgraded(c);
    }
    b[RED_SEEN_EXHAUST]=b[NX];
}
// Queue control flags never occupy card bits. High bits remain available
// to the card keyword overlays (temporary Ethereal and Retain).
D int red_flags(Battle& b,int j) {
    return (unsigned(b[RED_FLAGS+j/16])>>(2*(j%16)))&3;
}
D void red_store(Battle& b,int j,int c,int flags) {
    int shift=2*(j%16);
    int& word=b[RED_FLAGS+j/16];
    word=int((unsigned(word)&~(3u<<shift))|(unsigned(flags)<<shift));
    b[RED_QUEUE+j]=c;
}
D void red_command(Battle& b,int c,int flags) {
    if (b[RED_AUTO_COUNT]>=RED_LIMIT) { b[X_CAPACITY]=30000+__LINE__; return; }
    int j=b[RED_AUTO_COUNT]++;
    red_store(b,j,c,flags);
}
D void red_queue(Battle& b,int c) { red_command(b,c,0); }
D void red_start(Battle& b) {
    b[RED_FIRST_EXHAUST]=b[RED_SEEN_EXHAUST]=b[NX];
}
D void red_predraw(Battle& b) {
    Route r=inv_route(b);
    inv_reset_turn_counters(b,r);
    effect_reset_turn(b);
    b[RED_BLOCKS]=b[RED_ATTACKS]=b[RED_BLOCK_PAID]=0;
    red_start(b);
    b[RED_INFINITE_PLAYS]=0;
    if(!b[RED_AGGRESSION]) return;
    Rng sample; sample.init(r.next_stream(R_COMBAT_CARD_SELECTION));
    PileWork pool{b};
    int count=0;
    for(int i=0;i<b[NS];++i) if(played_kind(b[DISCARD+i])==1) pool[count++]=i;
    for(int i=count-1;i>0;--i) {
        int j=sample.index(i+1), tmp=pool[i]; pool[i]=pool[j]; pool[j]=tmp;
    }
    for(int i=0;i<min(count,b[RED_AGGRESSION]);++i) {
        int c=effect_remove(b,DISCARD,NS,pool[i]);
        level_up(c);
        sp_unlock_arrow(b,c);
        if (b[NH]<10) b[HAND+b[NH]++]=c;
        else b[DISCARD+b[NS]++]=c;
        for(int j=i+1;j<count;++j) pool[j]-=pool[j]>pool[i];
    }
}
D void red_drawn(Battle& b,int card) {
    if (!b[RED_HELLRAISER] || !red_strike(type(card))) return;
    if ((b[E0+MAX_HP]==999999999 || b[FX_HARDENED]==20) && b[RED_INFINITE_PLAYS]++>=9)
        return;
    // Resolve the drawn Strike before drawing again. Its discard may be
    // part of the following shuffle, including a shuffle in this batch.
    if (b[NH] && b[HAND+b[NH]-1]==card) {
        --b[NH];
        red_queue(b,card);
        b[RED_DRAW_PAUSE]=1;
    }
}
D void red_pause_draw(Battle& b,int count,bool hand_draw) {
    b[RED_DRAW_PAUSE]=0;
    if(count<=0 || b[RED_AUTO_COUNT]<=0) return;
    if(b[RED_AUTO_COUNT]>=RED_LIMIT) { b[X_CAPACITY]=30000+__LINE__; return; }
    int j=b[RED_AUTO_COUNT]++, top_card=b[RED_QUEUE+j-1], top_flags=red_flags(b,j-1);
    int frame=-((count<<12)|(int(hand_draw)<<11));
    red_store(b,j-1,frame,0);
    red_store(b,j,top_card,top_flags);
}
D bool red_has_queued_draws(Battle& b) { return b[RED_AUTO_COUNT]>b[RED_STORE]; }
D void red_queue_no_draw(Battle& b) {
    if (b[RED_AUTO_COUNT]>=RED_LIMIT) { b[X_CAPACITY]=30000+__LINE__; return; }
    for(int j=b[RED_AUTO_COUNT];j>b[RED_STORE];--j)
        red_store(b,j,b[RED_QUEUE+j-1],red_flags(b,j-1));
    red_store(b,b[RED_STORE],-2048,0);
    ++b[RED_AUTO_COUNT];
}
D void red_on_hp_loss(Battle& b) {
    if(!inv_route(b)[I_ENEMY_SIDE] && b[RED_INFERNO] && b[HP] && !b.dead())
        inv_aoe(b,b[RED_INFERNO]);
}
D void red_status_loss(Battle& b,int before) {}
D void red_turn(Battle& b) {
    if(b[RED_MANTLE_HP]) {
        inv_self_loss(b,b[RED_MANTLE_HP]);
        if (b[HP]) { Route r=inv_route(b); effect_unpowered_block(b,r,b[RED_MANTLE]); }
    }
    if (b[HP] && b[RED_INFERNO_HP]) inv_self_loss(b,b[RED_INFERNO_HP]);
}
D void red_before(Battle& b,int c,int e) {
    Route r=inv_route(b);
    if(!r[I_REPLAY]) b[RED_NOW]=0;
    b[RED_HP]=b[HP];
    b[RED_LAST_BLOCK]=b[BLOCK];
    b[RED_BLOCK_PAID]=int(b[RED_BLOCKS]>=b[RED_UNMOVABLE]);
    b[RED_STORE]=b[RED_AUTO_COUNT];
    int t=type(c);
    if (card_kind(t)==1) {
        ++b[RED_ATTACKS];
        if(b[RED_FREE_ATTACK]) --b[RED_FREE_ATTACK];
    }
}

D int red_thrash_value(Battle& b,int c) {
    int u=upgraded(c),t=type(c);
    switch(t) {
        case N_StrikeIronclad: return 6+3*u;
        case N_Bash: return 8+2*u;
        case N_Anger: return 6+2*u;
        case N_AshenStrike: return 6+(3+u)*b[NX];
        case N_Bludgeon: return 32+10*u;
        case N_BodySlam: return b[BLOCK];
        case N_Break: return 20+10*u;
        case N_Breakthrough: return 9+4*u;
        case N_Bully:return 4;
        case N_Cinder:case N_HowlFromBeyond:case N_PactsEnd:return 18+6*u;
        case N_Conflagration:return 2;
        case N_Dismantle:return 8+2*u;
        case N_Feed:return 10+2*u;
        case N_FiendFire:return 7+3*u;
        case N_FightMe:return 5+u;
        case N_Headbutt:return 9+3*u;
        case N_Hemokinesis:return 15+5*u;
        case N_IronWave:case N_TwinStrike:return 5+2*u;
        case N_Mangle:return 20+6*u;
        case N_MoltenFist:return 10+4*u;
        case N_PerfectedStrike:return 6+(2+u)*effect_strikes(b,0);
        case N_Pillage:return 6+3*u;
        case N_PommelStrike:return 9+u;
        case N_Rampage:return 10+((c>>16)&255);
        case N_SetupStrike:return 7+2*u;
        case N_Spite:return 5;
        case N_Stomp:return 12+3*u;
        case N_SwordBoomerang:return 3;
        case N_TearAsunder:return 5+2*u;
        case N_Peck:return 2; // DamageVar is per hit, independent of RepeatVar.
        case N_Thrash:return 4+2*u+((c>>16)&255);
        case N_Thunderclap:return 4+3*u;
        case N_Unrelenting:return 14+6*u;
        case N_Uppercut:return 13;
        case N_Whirlwind:return 5+3*u;
        case N_Neutralize: return 3+u;
        case N_FallingStar: return 8+4*u;
        case N_Unleash: return 6+3*u+b[H_OSTY_HP];
        case N_DaggerSpray: return 4+2*u;
        case N_Dash: return 10+3*u;
        case N_Slice: return 6+3*u;
        case N_SuckerPunch: return 8+2*u;
        case N_BeamCell: return 3+u;
        case N_Ftl: return 5+u;
        case N_GoForTheEyes: return 3+u;
        case N_SweepingBeam: return 6+3*u;
        case N_Bury: return 52+11*u;
        case N_Defile: return 13+4*u;
        case N_Reap: return 27+6*u;
        case N_Sow: return 12+4*u;
        case N_Anguish: return (6+2*u)*(1+b[SP_SADNESS]);
        case N_WahCho: return 3+2*u;
        case N_WahChoKi: return 8+2*u;
        case N_WahSweep: return 8+3*u;
        case N_WahTouch: return 6+2*u;
        case N_AdaptiveStrike: return 18+5*u;
        case N_AllForOne: return 10+4*u;
        case N_ArrowStab: return 14+3*u;
        case N_Assassinate: return 10+3*u;
        case N_Backstab: return 11+4*u;
        case N_BallLightning: return 7+3*u;
        case N_BansheesCry: return 33;
        case N_Barrage: return 5+2*u;
        case N_BlightStrike: return 9+2*u;
        case N_BlossomShot: return 14+4*u;
        case N_Bolas: return 3+u;
        case N_Bombardment: return 18+6*u;
        case N_BoneShards: return 9+3*u;
        case N_BowSmack: return 8+3*u;
        case N_ByrdSwoop: return 14+4*u;
        case N_Clash: return 14+4*u;
        case N_Coda: return 45+15*u;
        case N_ColdSnap: return 6+3*u;
        case N_CollisionCourse: return 10+4*u;
        case N_CompileDriver: return 7+3*u;
        case N_CrashLanding: return 21+5*u;
        case N_DaggerThrow: return 9+3*u;
        case N_DeathMarch: return (4+2*u)*(1+b[C_EXTRA]);
        case N_Debilitate: return 10+2*u;
        case N_DingyDagger: { int l=dagger_level(c); return 7+3*l+l*(l+1)/2; }
        case N_DislikeYou: return 8+u;
        case N_DivineShot: return 40+10*u;
        case N_DrainPower: return 10+2*u;
        case N_EchoingSlash: return 10+3*u;
        case N_EpicRetrieval: return 16+5*u;
        case N_Eradicate: return 11+3*u;
        case N_Fetch: return 3+3*u;
        case N_Finisher: return 6+2*u;
        case N_FlakCannon: return 8+3*u;
        case N_Flatten: return 12+4*u;
        case N_Flechettes: return 5+2*u;
        case N_FlickFlack: return 7+2*u;
        case N_FocusedStrike: return 9+2*u;
        case N_GiantRock: return 20+4*u;
        case N_GoldAxe: return b[C_TOTAL];
        case N_GrandFinale: return 60+15*u;
        case N_Graveblast: return 4+2*u;
        case N_GunkUp: return 4+u;
        case N_HandOfGreed: return 20+5*u;
        case N_Hang: return 10+3*u;
        case N_HeavyShot: return 16+u;
        case N_Hegemony: return 15+3*u;
        case N_HeirloomHammer: return 20+5*u;
        case N_HelixDrill: return 3+2*u;
        case N_HighFive: return 11+2*u;
        case N_HobblingShot: return 12+2*u;
        case N_Hyperbeam: return 24+6*u;
        case N_IceLance: return 19+5*u;
        case N_Jackpot: return 25+5*u;
        case N_Justice: return 30+5*u;
        case N_KiHop: return 7+u;
        case N_KiWhip: return 5+u;
        case N_KinglyKick: return 27+8*u;
        case N_KinglyPunch: return 8+2*u+((c>>16)&255);
        case N_KnockoutBlow: return 30+8*u;
        case N_LeadingStrike: return 3+3*u;
        case N_LunarBlast: return 4+u;
        case N_MadScience: return ((c>>16)&15)<=3?12:0;
        case N_MakeItSo: return 6+3*u;
        case N_Maul: return 5+u+b[C_MAUL];
        case N_MelodicShot: return 12+2*u;
        case N_MementoMori: return 19+4*u;
        case N_MeteorStrike: return 24+6*u;
        case N_MightyWeapon: return 25+5*u;
        case N_MinionDiveBomb: return 11+2*u;
        case N_MinionStrike: return 6+3*u;
        case N_Misery: return 7+2*u;
        case N_MomentumStrike: return 11+4*u;
        case N_MourningBlow: return 10+5*u;
        case N_Murder: return 1+b[C_EARLY];
        case N_MyShinies: return 2+u;
        case N_Nail: return 25+5*u;
        case N_NeowsFury: return 10+4*u;
        case N_Null: return 10+3*u;
        case N_PhotonCut: return 10+3*u;
        case N_Pinpoint: return 15+4*u;
        case N_PoisonedStab: return 6+2*u;
        case N_Poke: return 6+3*u;
        case N_Pounce: return 14+6*u;
        case N_PreciseCut: return 13+3*u-2*positive(b[NH]-1);
        case N_PullFromBelow: return 5+2*u;
        case N_PunchOfJoy: return 14+2*u;
        case N_QuickShot: return 10+3*u;
        case N_Radiate: return 3+u;
        case N_RainShot: return 12+3*u;
        case N_Rattle: return 7+2*u;
        case N_Reave: return 10+3*u;
        case N_Rebound: return 9+3*u;
        case N_Refract: return 10+3*u;
        case N_RepeatShot: return 13+3*u;
        case N_RhythmStrike: return 4+u;
        case N_Ricochet: return 3;
        case N_RightHandHand: return 4+2*u;
        case N_RipAndTear: return 7+2*u;
        case N_RocketPunch: return 13+u;
        case N_Salvo: return 10+4*u;
        case N_Scrape: return 7+3*u;
        case N_SculptingStrike: return 9+3*u;
        case N_SeekerStrike: return 9+3*u;
        case N_Severance: return 13+5*u;
        case N_Shatter: return 7+4*u;
        case N_ShiningStrike: return 8+3*u;
        case N_Shiv: return 4+2*u;
        case N_SicEm: return 5+u;
        case N_Skewer: return 8+3*u;
        case N_SkyShot: return 30+10*u;
        case N_Snap: return 7+3*u;
        case N_SorrowfulStrike: return 13+4*u;
        case N_SoulStorm: {
            int count=0;
            for(int i=0;i<b[NX];++i) count+=type(b[EXHAUST+i])==N_Soul;
            return 9+count*(4+2*u);
        }
        case N_SovereignBlade: return 10+b[SP_FORGED]-b[SP_BIRTH+((c>>16)&127)];
        case N_Strangle: return 8+2*u;
        case N_Sunder: return 26+8*u;
        case N_Supermassive: return 5+(3+u)*b[C_GEN];
        case N_Suppress: return 11+6*u;
        case N_SweepingGaze: return 10+5*u;
        case N_Synthesis: return 14+6*u;
        case N_TeslaCoil: return 3+u;
        case N_TheChariot: return 25+5*u;
        case N_TheHunt: return 10+5*u;
        case N_TheScythe: return 13+((c>>16)&255);
        case N_TheShot: return 20+5*u;
        case N_TheTower: return inv_route(b)[R_FLOOR]*(1+u);
        case N_TimesUp: return 0;
        case N_TrickShot: return 13+2*u;
        case N_TwinShot: return 8+3*u;
        case N_Uproar: return 6+2*u;
        case N_Veilpiercer: return 10+3*u;
        case N_WahBlast: return 14+4*u;
        case N_WahHammer: return 9+2*u;
        case N_WahKi: return 3+u;
        case N_WahSymphony: return 6+(4+2*u)*sp_count(b,2);
        case N_Whistle: return 33+11*u;
#ifdef NATIVE_NECRO
        case N_Claw: return 3+u+b[C_CLAW]-claw_birth(b,c);
        case N_Protector: return b[H_OSTY_HP]?10+5*u+nc_max_osty(b):10+5*u;
        case N_Squeeze: return 25+5*u+(5+u)*positive(nc_osty_count(b)-1);
#endif
        default:return 0;
    }
}

D void red_finish_choice(Battle& b) {
    if (!b[C_PROMPT] && b[RED_BRAND]) {
        inv_add_str(b,b[RED_BRAND]); b[RED_BRAND]=0;
    }
    red_drum(b);
}
D void red_play(Battle& b,int c,int e,int& dmg,int& block,int& repeats,
                int& extra,int& vuln,int& weak,int& self,bool& power,bool& exhaust,
                bool& aoe,int spend) {
    int t=type(c),u=upgraded(c);
    Route r=inv_route(b);
    switch(t) {
        case N_Aggression: ++b[RED_AGGRESSION]; break;
        case N_Brand:
            inv_self_loss(b,1);
            if(b[HP]) {
                b[RED_BRAND]=1+u;
                effect_offer(b,SEL_EXHAUST);
                red_finish_choice(b);
            }
            break;
        case N_Break: dmg=20+10*u; vuln=5+2*u; break;
        case N_Cascade: case N_Havoc: {
            int n=t==N_Havoc?1:spend+u+inv_x_bonus(b);
            int first=b[RED_AUTO_COUNT];
            for(int i=0;i<min(n,CAP);++i) {
                if(!b[ND] && b[NS]) b.shuffle(false);
                if(!b[ND]) break;
                int card=b[DRAW+b[TOP]++];
                --b[ND];
                red_command(b,card,t==N_Havoc?int(RED_EXHAUST):0);
            }
            // The top of the device stack is the next command.
            int last=b[RED_AUTO_COUNT]-1;
            for(int i=first;i<last;++i,--last) {
                int tmp=b[RED_QUEUE+i];
                b[RED_QUEUE+i]=b[RED_QUEUE+last];b[RED_QUEUE+last]=tmp;
            }
            break;
        }
        case N_Cinder:
            b.hit(e,18+6*u,b[SHRINK]);
            // Cinder still draws a random hand index on lethal attacks.
            if (b[NH]) {
                int slot=r.roll_stream(R_COMBAT_CARD_SELECTION,b[NH]);
                if(!b.dead() && b[HP]) { int ex=effect_remove(b,HAND,NH,slot); b[EXHAUST+b[NX]++]=ex; sp_unlock_arrow(b,ex); }
            }
            break;
        case N_Colossus: block=4+3*u; ++b[RED_COLOSSUS]; break;
        case N_CrimsonMantle: b[RED_MANTLE]+=7+3*u; ++b[RED_MANTLE_HP]; break;
        case N_Cruelty: b[RED_CRUELTY]+=25+25*u; break;
        case N_Dominate: break; // effect_after executes Vulnerable, then Strength.
        case N_DrumOfBattle: extra=2; break;
        case N_EvilEye:
            sp_gain_block(b,c,8+3*u,1+int(b[NX]>b[RED_FIRST_EXHAUST]));
            break;
        case N_ExpectAFight:
            block=15+5*u;
            for(int i=0;i<b[NH];++i) {
                int& card=b[HAND+i];
                if(played_kind(card)==1 && card_index[type(card)].cost!=-2)
                    inv_add_until_played(b,card,1);
            }
            break;
        case N_FightMe: dmg=5+u; repeats=2; break;
        case N_ForgottenRitual:
            if(b[NX]>b[RED_FIRST_EXHAUST]) b[ENERGY]+=3+u;
            break;
        case N_Hellraiser: b[RED_HELLRAISER]=1; break;
        case N_HowlFromBeyond: dmg=18+6*u; aoe=true; break;
        case N_InfernalBlade:
            if(inv_generate(r,r[R_HERO],1,1,I_OPTIONS))
                sp_generate(b,generated_card(b,inv_turn_free(r[I_OPTIONS])));
            break;
        case N_Inferno: b[RED_INFERNO]+=6+3*u; ++b[RED_INFERNO_HP]; break;
        case N_Juggling: ++b[RED_JUGGLING]; break;
        case N_Mangle: dmg=20+6*u; break;
        case N_MoltenFist: dmg=10+4*u; break;
        case N_NotYet: b[HP]=min(r[R_MAXHP],b[HP]+10+3*u); break;
        case N_OneTwoPunch: b[RED_PUNCH]+=1+u; break;
        case N_Pillage:
            b.hit(e,6+3*u,b[SHRINK]);
            for(int i=0;i<CAP && !b.dead() && b[NH]<10;++i) {
                int old=b[NH]; b.draw(1);
                if (old==b[NH] || played_kind(b[HAND+b[NH]-1])!=1) break;
            }
            break;
        case N_PrimalForce:
            for (int i=0;i<b[NH];++i)
                if (played_kind(b[HAND+i])==1) {
                    b[HAND+i]=2*N_GiantRock+1+u;
                    inv_generated(b,b[HAND+i],true);
                }
            break;
        case N_SecondWind: {
            int count=b[NH];
            for(int i=0;i<count;) {
                if(played_kind(b[HAND+i])==1) { ++i; continue; }
                int ex=effect_remove(b,HAND,NH,i);
                b[EXHAUST+b[NX]++]=ex;
                sp_unlock_arrow(b,ex);
                --count;
                inv_fire_exhaust(b,1);
                effect_block(b,c,5+2*u);
            }
            break;
        }
        case N_SetupStrike: dmg=7+2*u; break;
        case N_Stampede: ++b[RED_STAMPEDE]; break;
        case N_Stoke: {
            int n=b[NH];
            for(int i=0;i<n;++i) {
                int ex=effect_remove(b,HAND,NH,0);
                b[EXHAUST+b[NX]++]=ex;
                sp_unlock_arrow(b,ex);
                inv_fire_exhaust(b,1);
            }
            for(int i=0;i<n;++i) {
                int generated=s_generate(b,r[R_HERO],-1,0);
                if(!generated) break;
                if(u && can_level(generated)) level_up(generated);
                sp_generate(b,generated_card(b,generated));
            }
            break;
        }
        case N_Thrash: {
            int bonus=((c>>16)&255)+b[RED_NOW];
            for(int i=0;i<2+inv_has(inv_route(b),IR_Thumbscrew) && b[e] && b[HP];++i) b.hit(e,4+2*u+bonus,b[SHRINK]);
            int selected=red_rand_hand(b,true);
            if(selected>=0 && !b.dead()) {
                int sel=b[HAND+selected], raw=red_thrash_value(b,sel);
                int enchant=inv_enchantment(sel), st=type(sel), half=0;
                if(enchant==IE_CORRUPTED) {
                    half=raw>0 && (raw&1);
                    raw=raw>=0?raw+raw/2:(raw*3)/2;
                }
                if(enchant==IE_INSTINCT) raw*=2;
                if(enchant==IE_SHARP) raw+=3;
                if(enchant==IE_SHARP_TWO) raw+=2;
                if(enchant==IE_VIGOR && !inv_enchant_disabled(b,sel)) raw+=8;
                if(enchant==IE_MOMENTUM) raw+=5*inv_ext_read(b,sel,0,255);
                if((enchant || (st==N_Shiv && (sel&(1<<16)))) && inv_has(r,IR_Mystic)) raw+=9*inv_instances(r,IR_Mystic);
                if(inv_strike(sel)) raw+=3*inv_instances(r,IR_Dummy);
                if(inv_has(r,IR_FakeDummy) && inv_strike(sel)) raw+=inv_instances(r,IR_FakeDummy);
                if(inv_has(r,IR_Cannon) && upgraded(sel)) raw+=3*inv_instances(r,IR_Cannon);
#ifdef NATIVE_SKILLS
                if(st==N_Shiv) raw+=skill_thrash_shiv_bonus(b);
#endif
                raw+=r[I_VIGOR]+b[STR];
                long long mult=(2LL*raw+half)*(skill_double_damage(b)?2:1)*
                    (inv_has(r,IR_Vitruvian) && inv_minion(sel)?2:1)*(b[X_PLAYER_WEAK]?3:4)*(b[SHRINK]?7:10)/80;
                int gain=mult>0?int(mult):0;
                b[RED_NOW]+=gain;
                int ex=effect_remove(b,HAND,NH,selected);
                b[EXHAUST+b[NX]++]=ex;
                sp_unlock_arrow(b,ex);
                inv_fire_exhaust(b,1);
            }
            break;
        }
        case N_Unmovable: ++b[RED_UNMOVABLE]; break;
        case N_Unrelenting: dmg=14+6*u; break;
        case N_Vicious: b[RED_VICIOUS]+=1+u; break;
    }
}
D void red_after(Battle& b,int c,int e) {
    int t=type(c),u=upgraded(c);
    Route r=inv_route(b);
    if(b.dead() || !b[HP]) return;
    if(t==N_FightMe) { inv_add_str(b,3+u); if(b[e]) ++b[e+POWER]; }
    if(t==N_Mangle) effect_lower(b,e,10+5*u,true,TL_MANGLE);
    if(t==N_MoltenFist && b[e] && b[e+EXPOSED]) effect_debuff(b,e,b[e+EXPOSED],0);
    if(t==N_SetupStrike) { inv_add_str(b,3+u); b[RED_TEMP]+=3+u; }
    if(t==N_Unrelenting) ++b[RED_FREE_ATTACK];
    if(b[RED_FORCE] && b[C_PENDING]) b[1312]=1; // Havoc waits for the choice
    if (b[BLOCK]>b[RED_LAST_BLOCK] && played_kind(c)!=3) ++b[RED_BLOCKS];
    b[RED_BLOCK_PAID]=int(b[RED_BLOCKS]>=b[RED_UNMOVABLE]);
    if(!r[I_IN_FLIGHT] && b[RED_NOW]) {
        if(b[NS] && type(b[DISCARD+b[NS]-1])==N_Thrash) {
            int& last=b[DISCARD+b[NS]-1],total=((last>>16)&255)+b[RED_NOW];
            if(total>255) b[X_CAPACITY]=30000+__LINE__;
            else last=(last&~(255<<16))|(total<<16);
        } else if(b[NX] && type(b[EXHAUST+b[NX]-1])==N_Thrash) {
            int& last=b[EXHAUST+b[NX]-1],total=((last>>16)&255)+b[RED_NOW];
            if(total>255) b[X_CAPACITY]=30000+__LINE__;
            else last=(last&~(255<<16))|(total<<16);
        }
        b[RED_NOW]=0;
    }
    if(!r[I_IN_FLIGHT] && !b.pending_discard() &&
       (t==N_Cascade || t==N_Havoc || b[RED_HELLRAISER]) && b[RED_AUTO_COUNT]>b[RED_STORE]) {
        int pile=b[RED_FORCE]?EXHAUST:DISCARD;
        int& count=b[b[RED_FORCE]?NX:NS];
        if(count && type(b[pile+count-1])==t) {
            // This originating card is in play until the preloaded batch resolves.
            if (b[RED_AUTO_COUNT]>=RED_LIMIT) b[X_CAPACITY]=30000+__LINE__;
            else {
                int saved=b[pile+--count];
                for(int j=b[RED_AUTO_COUNT];j>b[RED_STORE];--j)
                    red_store(b,j,b[RED_QUEUE+j-1],red_flags(b,j-1));
                red_store(b,b[RED_STORE],saved&~I_FREE,RED_COMPLETE|(b[RED_FORCE]?RED_EXHAUST:0));
                ++b[RED_AUTO_COUNT];
                inv_mark_red_complete(b);
            }
        }
    }
    red_drum(b);
}

D void red_juggle(Battle& b,int c,int original) {
    if(b[RED_JUGGLING] && played_kind(c)==1 && b[RED_ATTACKS]==3)
        for(int j=0;j<min(CAP,b[RED_JUGGLING]);++j) sp_generate(b,clone_played_card(c,original));
}

// Bounded device-side continuation stack: never call play recursively from
// another play. Interactive choices suspend this loop and preserve the stack.
D bool red_queued(Battle& b){return b[RED_AUTO_COUNT] || b[RED_DRAW_LEFT];}
D bool red_force_exhaust(Battle& b){return b[RED_FORCE];}
B_SLOW void red_resume(Battle& b) {
    Route r=inv_route(b);
    for(int n=0;n<192 && (b[RED_AUTO_COUNT] || b[RED_DRAW_LEFT]) && b[HP] && !b.dead() && !r[R_OUTCOME];++n) {
        if(b.pending_discard() || r[I_PROMPT] || b[X_PENDING]) return;
        if (!b[RED_AUTO_COUNT]) {
            int remaining=b[RED_DRAW_LEFT]; b[RED_DRAW_LEFT]=0;
            b.draw(remaining);
            continue;
        }
        int top=--b[RED_AUTO_COUNT],c=b[RED_QUEUE+top], flags=red_flags(b,top);
        if(!(c&2047)) {
            int count=int(unsigned(-c)>>12);
            if(!count) { ++b[NO_DRAW]; continue; }
            bool hand_draw=(unsigned(-c)&2048)!=0;
            b.draw(count,hand_draw,true);
            continue;
        }
        if(flags&RED_COMPLETE) {
            bool exhaust=effect_exhaust(b,c,(flags&RED_EXHAUST)!=0);
            int resolved=inv_deferred_card(b,c);
            if(exhaust) {
                b[EXHAUST+b[NX]++]=resolved;
                inv_exhausts(b,r,1);
            } else final_discard(b,resolved);
            if(!(b[FX_CURRENT_CARD]>>16)) ext_after_card_played(b,c);
            continue;
        }
        if(r[I_AUTO_INDEX]<r[I_AUTO_COUNT]) { red_command(b,c,flags); return; }
        b[RED_FORCE]=(flags&RED_EXHAUST)!=0;
        r[I_AUTO_INDEX]=0;
        r[I_AUTO_COUNT]=1;
        r[I_AUTO]=c;
        inv_resume(b,r);
        b[RED_FORCE]=0;
    }
    if (b[RED_AUTO_COUNT] && !b.dead() && b[HP] && !b.pending_discard() && !r[I_PROMPT] && !b[X_PENDING])
        b[X_CAPACITY]=30000+__LINE__;
}
D void red_end(Battle& b) {
    for(int j=0;j<min(CAP,b[RED_STAMPEDE]) && !b.dead();++j) {
        int slot=red_rand_hand(b,true);
        if(slot<0) break;
        // Selection precedes the ShouldPlay veto. An already used Bound
        // card moves to its result pile without rolling an attack target.
        bool bound=(b[X_BOUND]>>slot)&1;
        int card=effect_remove(b,HAND,NH,slot);
        if(bound && b[X_USED_BOUND]) {
            if(effect_exhaust(b,card,effect_kw(card)&1)){b[EXHAUST+b[NX]++]=card;sp_unlock_arrow(b,card);inv_fire_exhaust(b,1);}
            else final_discard(b,card);
            continue;
        }
        bool encore_veto=b[1043] && !b[1037];
        if(bound && !encore_veto) b[X_USED_BOUND]=1;
        red_queue(b,card);red_resume(b);
    }
    for(int j=0,n=0;j<b[NX] && n<CAP && !b.dead();++n) {
        if(type(b[EXHAUST+j])!=N_HowlFromBeyond) {++j;continue;}
        red_queue(b,effect_remove(b,EXHAUST,NX,j)); red_resume(b);
    }
    b[STR]-=b[RED_TEMP];
    b[RED_PUNCH]=b[RED_TEMP]=0;
}
