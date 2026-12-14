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
D bool red_strike(int t) {
    return t==N_StrikeIronclad || t==N_AshenStrike || t==N_PerfectedStrike ||
           t==N_PommelStrike || t==N_SetupStrike || t==N_TwinStrike ||
           t==N_ShiningStrike || t==N_SorrowfulStrike || t==N_RhythmStrike || t==N_SolarStrike;
}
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
    b[RED_INFINITE_PLAYS]=0;
    if(!b[RED_AGGRESSION]) return;
    Route r=inv_route(b);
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
D void red_status_loss(Battle& b,int before) {
    if(b[RED_INFERNO] && b[HP] && before>b[HP] && !b.dead())
        inv_aoe(b,b[RED_INFERNO]);
}
D void red_turn(Battle& b) {
    b[RED_BLOCKS]=b[RED_ATTACKS]=b[RED_BLOCK_PAID]=0;
    b[RED_FIRST_EXHAUST]=b[RED_SEEN_EXHAUST]=b[NX];
    b[RED_COLOSSUS]=positive(b[RED_COLOSSUS]-1);
    int hp=b[HP],prior=b[C_HPLOSS];
    if(b[RED_MANTLE_HP]) {
        inv_self_loss(b,b[RED_MANTLE_HP]);
        if (hp>b[HP] && b[RED_INFERNO]) inv_aoe(b,b[RED_INFERNO]);
        if (b[HP]) b[BLOCK]+=b[RED_MANTLE];
    }
    if (b[HP] && b[RED_INFERNO_HP]) {
        hp=b[HP];
        inv_self_loss(b,b[RED_INFERNO_HP]);
        if (hp>b[HP] && b[HP]) inv_aoe(b,b[RED_INFERNO]);
    }
    b[STR]+=b[C_RUPTURE]*(b[C_HPLOSS]-prior);
}
D int red_total_vulnerable(Battle& b) {
    int total=0;
    for(int j=0;j<6;++j) total+=b[enemy_slot(j)+EXPOSED];
    return total;
}
D void red_before(Battle& b,int c,int e) {
    b[RED_HP]=b[HP];
    b[RED_LAST_BLOCK]=b[BLOCK];
    b[RED_BLOCK_PAID]=int(b[RED_BLOCKS]>=b[RED_UNMOVABLE]);
    b[RED_VULN]=red_total_vulnerable(b);
    b[RED_STORE]=b[RED_AUTO_COUNT];
    int t=type(c);
    if (card_kind(t)==1) {
        ++b[RED_ATTACKS];
        if(b[RED_FREE_ATTACK]) --b[RED_FREE_ATTACK];
    }
    if(t==N_Feed) {
        int k=b[e+KIND];
        b[RED_FOOD]=k!=M_TorchHeadAmalgam && k!=M_KinFollower && k!=M_EyeWithTeeth &&
            k!=M_Parafright && k!=M_ToughEgg && k!=M_GasBomb && k!=M_Guardbot &&
            k!=M_Noisebot && k!=M_Stabbot && k!=M_Zapbot;
    }
}

// Combat candidate order is IroncladCardPool.OfficialCardTypes, with
// multiplayer-only, Basic, Ancient, event-only, Feed and NotYet filtered.
__device__ __constant__ int red_candidates[]={

    N_Aggression, N_Anger, N_Armaments, N_AshenStrike,
    N_Barricade, N_BattleTrance, N_BloodWall, N_Bloodletting,
    N_Bludgeon, N_BodySlam, N_Brand, N_Breakthrough,
    N_Bully, N_BurningPact, N_Cascade, N_Cinder,
    N_Colossus, N_Conflagration, N_CrimsonMantle, N_Cruelty,
    N_DarkEmbrace, N_DemonForm, N_Dismantle, N_Dominate,
    N_DrumOfBattle, N_EvilEye, N_ExpectAFight, N_FeelNoPain,
    N_FiendFire, N_FightMe, N_FlameBarrier, N_ForgottenRitual,
    N_Havoc, N_Headbutt, N_Hellraiser, N_Hemokinesis,
    N_HowlFromBeyond, N_Impervious, N_InfernalBlade, N_Inferno,
    N_Inflame, N_IronWave, N_Juggernaut, N_Juggling,
    N_Mangle, N_MoltenFist, N_Offering, N_OneTwoPunch,
    N_PactsEnd, N_PerfectedStrike, N_Pillage, N_PommelStrike,
    N_PrimalForce, N_Pyre, N_Rage, N_Rampage,
    N_Rupture, N_SecondWind, N_SetupStrike, N_ShrugItOff,
    N_Spite, N_Stampede, N_Stoke, N_Stomp,
    N_StoneArmor, N_SwordBoomerang, N_Taunt, N_TearAsunder,
    N_Thrash, N_Thunderclap, N_Tremble, N_TrueGrit,
    N_TwinStrike, N_Unmovable, N_Unrelenting, N_Uppercut,
    N_Vicious, N_Whirlwind
};
D int red_generate(Battle& b,bool attack) {
    Route r=inv_route(b);
    int pool[96],count=0;
    for(int i=0;i<int(sizeof(red_candidates)/sizeof(int));++i) {
        int id=red_candidates[i];
        if (!attack || card_kind(id)==1) pool[count++]=id;
    }
    int t;
    if(attack) {
        Rng child;child.init(r.next_stream(R_COMBAT_CARD_GENERATION));
        for(int i=count-1;i>0;--i) {
            int j=child.index(i+1), tmp=pool[j]; pool[j]=pool[i]; pool[i]=tmp;
        }
        t=pool[0];
    } else t=pool[r.roll_stream(R_COMBAT_CARD_GENERATION,count)];
    if(!card_enabled(t)) { r.unsupported(3,t); return 0; }
    return 2*t+1;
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
        case N_Rampage:return 10+((c>>16)&255)*(5+5*u);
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
        default:return 0;
    }
}

D void red_finish_choice(Battle& b) {
    if (!b[C_PROMPT] && b[RED_BRAND]) {
        b[STR]+=b[RED_BRAND]; b[RED_BRAND]=0;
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
            int n=t==N_Havoc?1:spend+u+(inv_has(r,IR_Chemical)?2:0);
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
                if(!b.dead() && b[HP]) b[EXHAUST+b[NX]++]=effect_remove(b,HAND,NH,slot);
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
                if(played_kind(card)==1 && card_index[type(card)].cost!=-2 && b.price(card)>0) {
                    int reduced=positive(b.price(card)-1);
                    card=(card&~I_TEMP)|I_FREE_ONCE|((min(6,reduced)+1)<<24);
                }
            }
            break;
        case N_FightMe: dmg=5+u; repeats=2; break;
        case N_ForgottenRitual:
            if(b[NX]>b[RED_FIRST_EXHAUST]) b[ENERGY]+=3+u;
            break;
        case N_Hellraiser: b[RED_HELLRAISER]=1; break;
        case N_HowlFromBeyond: dmg=18+6*u; aoe=true; break;
        case N_InfernalBlade: {
            int generated=red_generate(b,true);
            if(generated) sp_generate(b,generated|(1<<24));
            break;
        }
        case N_Inferno: b[RED_INFERNO]+=6+3*u; ++b[RED_INFERNO_HP]; break;
        case N_Juggling: ++b[RED_JUGGLING]; break;
        case N_Mangle: dmg=20+6*u; break;
        case N_MoltenFist: dmg=10+4*u; vuln=b[e+EXPOSED]; break;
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
                if (played_kind(b[HAND+i])==1) b[HAND+i]=2*N_GiantRock+1+u;
            break;
        case N_SecondWind: {
            int count=b[NH];
            for(int i=0;i<count;) {
                if(played_kind(b[HAND+i])==1) { ++i; continue; }
                b[EXHAUST+b[NX]++]=effect_remove(b,HAND,NH,i);
                --count;
                effect_block(b,c,5+2*u);
            }
            break;
        }
        case N_SetupStrike: dmg=7+2*u; break;
        case N_Stampede: ++b[RED_STAMPEDE]; break;
        case N_Stoke: {
            int n=b[NH];
            for(int i=0;i<n;++i) b[EXHAUST+b[NX]++]=effect_remove(b,HAND,NH,0);
            for(int i=0;i<n;++i) {
                int generated=red_generate(b,false);
                if(!generated) break;
                sp_generate(b,generated+u);
            }
            break;
        }
        case N_Thrash: {
            int bonus=(c>>16)&255;
            for(int i=0;i<2 && b[e] && b[HP];++i) b.hit(e,4+2*u+bonus,b[SHRINK]);
            int selected=red_rand_hand(b,true);
            if(selected>=0 && !b.dead()) {
                int raw=red_thrash_value(b,b[HAND+selected]);
                int gain=positive(raw+b[STR])*(b[X_PLAYER_WEAK]?3:4)*(b[SHRINK]?7:10)/40;
                b[RED_NOW]=bonus+gain;
                b[EXHAUST+b[NX]++]=effect_remove(b,HAND,NH,selected);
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
    if(t==N_Feed && !b[e] && b[RED_FOOD] && b[HP]) {
        r[R_MAXHP]+=3+u; b[HP]+=3+u;
    }
    if(b.dead() || !b[HP]) return;
    if(t==N_FightMe) { b[STR]+=3+u; if(b[e]) ++b[e+POWER]; }
    if(t==N_Mangle) effect_lower(b,e,10+5*u,true);
    if(t==N_SetupStrike) { b[STR]+=3+u; b[RED_TEMP]+=3+u; }
    if(t==N_Unrelenting) ++b[RED_FREE_ATTACK];
    if(b[RED_FORCE] && b[C_PENDING]) b[1312]=1; // Havoc waits for the choice
    if (b[BLOCK]>b[RED_LAST_BLOCK] && card_kind(t)!=3) ++b[RED_BLOCKS];
    b[RED_BLOCK_PAID]=int(b[RED_BLOCKS]>=b[RED_UNMOVABLE]);
    if(!r[I_IN_FLIGHT] && b[NS] && type(b[DISCARD+b[NS]-1])==t) {
        int& last=b[DISCARD+b[NS]-1];

        if(t==N_Thrash && b[RED_NOW]) {
            if(b[RED_NOW]>255) b[X_CAPACITY]=30000+__LINE__;
            else last=(last&~(255<<16))|(b[RED_NOW]<<16);
            b[RED_NOW]=0;
        }
        if(b[RED_FORCE]) {
            b[EXHAUST+b[NX]++]=last; --b[NS];
        } else if((t==N_Cascade || t==N_Havoc || b[RED_HELLRAISER]) && b[RED_AUTO_COUNT]>b[RED_STORE]) {
            // This originating card is in play until the preloaded batch resolves.
            if (b[RED_AUTO_COUNT]>=RED_LIMIT) b[X_CAPACITY]=30000+__LINE__;
            else {
                int saved=last;
                --b[NS];
                for(int j=b[RED_AUTO_COUNT];j>b[RED_STORE];--j)
                    red_store(b,j,b[RED_QUEUE+j-1],red_flags(b,j-1));
                red_store(b,b[RED_STORE],saved&~I_FREE,RED_COMPLETE);
                ++b[RED_AUTO_COUNT];
            }
        }
    }
    if(b[RED_INFERNO] && b[RED_HP]>b[HP]) inv_aoe(b,b[RED_INFERNO]);
    red_drum(b);
}

D void red_vicious_draw(Battle& b) {
    // Resolve the Vulnerable hook before the played attack can enter
    // Discard. Otherwise it can shuffle into its own draw.
    if(b[RED_VICIOUS] && red_total_vulnerable(b)>b[RED_VULN] && !b.dead())
        b.draw(b[RED_VICIOUS]);
}
D void red_juggle(Battle& b,int c,int original) {
    // CreateClone runs while the played instance still has its turn waiver.
    if((original&(I_TURN_FREE|I_FREE_ONCE))==I_TURN_FREE)c|=I_TURN_FREE;
    if(b[RED_JUGGLING] && played_kind(c)==1 && b[RED_ATTACKS]==3)
        for(int j=0;j<min(CAP,b[RED_JUGGLING]);++j) sp_generate(b,c);
}

// Bounded device-side continuation stack: never call play recursively from
// another play. Interactive choices suspend this loop and preserve the stack.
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
        if(flags&RED_COMPLETE) {
            if(flags&RED_EXHAUST) {
                b[EXHAUST+b[NX]++]=inv_deferred_card(b,c);
                inv_exhausts(b,r,1);
            } else b[DISCARD+b[NS]++]=c;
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
    if (b[RED_AUTO_COUNT] && !b.dead() && b[HP] && !b.pending_discard() && !r[I_PROMPT])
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
            if(effect_exhaust(b,card,effect_kw(card)&1))b[EXHAUST+b[NX]++]=card;
            else final_discard(b,card);
            continue;
        }
        if(bound)b[X_USED_BOUND]=1;
        red_queue(b,card);red_resume(b);
    }
    for(int j=0,n=0;j<b[NX] && n<CAP && !b.dead();++n) {
        if(type(b[EXHAUST+j])!=N_HowlFromBeyond) {++j;continue;}
        red_queue(b,effect_remove(b,EXHAUST,NX,j)); red_resume(b);
    }
    b[STR]-=b[RED_TEMP];
    b[RED_PUNCH]=b[RED_TEMP]=0;
}
