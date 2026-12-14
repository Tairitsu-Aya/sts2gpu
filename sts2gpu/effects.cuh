// State transitions for additional card effects. Per-environment rows, no host object access.
enum CardState {
    C_ATTACKS=STATE_SIZE+160, C_SKILLS, C_TOTAL, C_DRAWS, C_EXTRA, C_HPLOSS, C_LOSS_TURN,
    C_NX_START, C_GEN, C_CLAW, C_MAUL, C_DRAW_NEXT, C_ENERGY_NEXT, C_STARS_NEXT,
    C_SHIV, C_STARS_TURN, C_DISCARD, C_FUEL, C_PROMPT, C_LEFT, C_PENDING,
    C_DRAW_SNAPSHOT, C_OLD_BLOCK, C_OLDHP, C_OLDSTR, C_OLDSTAR, C_SELF, C_OLD_EXHAUST,
    C_LATE, C_EARLY,
    C_AFTERIMAGE=STATE_SIZE+240, C_RAGE, C_FEEL, C_EMBRACE, C_RUPTURE,
    C_PYRE, C_FUMES, C_ENVENOM, C_GENESIS, C_STRETNGTH_TEMP, C_BARRIER,
    C_CORRUPTION, C_INFINITE, C_BIASED, C_NEXTSTRENGTH, C_BOMB, C_BOMBTIME,
    C_FREE_SKILL, C_DOUBLE_BLOCK, C_PERM_DRAW, C_BLUR, C_WRATH, C_JUGGER,
    C_PANACHE, C_PAN_COUNT, C_BONUS, C_INTANGIBLE, C_NEXT_BLOCK, C_MALA,
    C_OSTY_ATTACKS, C_ETHEREAL, C_NEXT_SUMMON, C_EXPIRE, C_POISON_BONUS,
    C_RETAIN, C_GAINED, C_MANA, C_GUILTY, C_DEFER_TURN, C_MOMENTUM, C_STARTHP,
    C_BONUS_HP, C_NEXT_WEAK, C_NEXT_FRAIL, C_ULT, C_ATK_ALL, C_BLOOD,
    C_REBOUND,C_LAST_DEF,C_EFFECT_LAST
};
D int flame_barrier_amount(Battle& b) {return b[C_BARRIER];}
D void effect_record_loss(Battle& b) { ++b[C_HPLOSS]; ++b[C_LOSS_TURN]; }
enum SelectionKind { SEL_UPGRADE=1, SEL_EXHAUST, SEL_DISCARD, SEL_BURN, SEL_DISCARD_TOP };
#ifdef NATIVE_NECRO
D void nc_spur(Battle& b,int u);
#endif
D int effect_kw(int c) {
    auto meta=card_index[type(c)];
    int enchant=inv_enchantment(c);
    int printed=upgraded(c)?meta.up:meta.kw;
    if(enchant==IE_SOULS)printed&=~1;
    return printed | (((unsigned(c)>>30)&3)<<1) |
           (enchant==IE_ROYAL?12:0) | int(enchant==IE_GOOPY);
}
D bool effect_exhaust(Battle& b,int c,bool original) {
    int enchant=inv_enchantment(c);
    if(enchant==IE_GOOPY || (b[C_CORRUPTION] && played_kind(c)==2))return true;
    if(enchant==IE_SOULS && ((upgraded(c)?card_index[type(c)].up:card_index[type(c)].kw)&1))
        return false;
    return original;
}
D bool effect_upgradeable(int c) {
    return can_level(c) && (played_kind(c)>=1 && played_kind(c)<=3);
}
D void effect_make(Battle& b,int code,int where,int n) {
    for(int k=0;k<n && !b.dead();++k) {
        if(!Extension{b}.capacity(1)) break;
        inv_generated(b,code);
        if(where==HAND && b[NH]<10) b[HAND+b[NH]++]=code;
        else if(where==DRAW) Extension{b}.random_insert(DRAW,ND,code);
        else b[DISCARD+b[NS]++]=code;
    }
}
D void effect_generated(Battle& b) {
    ++b[C_GEN];b[STR]+=b[SP_ARSENAL];
    // AfterCardGeneratedForCombat applies to all player generation,
    // including another character's cards obtained via Sea Glass.
    if(b[SX_PILLAR]) {
        Route r=inv_route(b);
        effect_unpowered_block(b,r,b[SX_PILLAR]);
    }
}
D void effect_delayed_block(Battle& b,int amount) {b[C_NEXT_BLOCK]+=amount;}
D void effect_notify_block(Battle& b) {
    if(b[C_JUGGER] && b[BLOCK]>b[C_OLD_BLOCK] && !b.dead()) {
        Route r=inv_route(b);
        inv_random_damage(b,r,b[C_JUGGER]);
    }
    b[C_OLD_BLOCK]=b[BLOCK];
}
D void effect_block(Battle& b,int c,int base) {
    int raw=inv_block(b,c,base);
    b[BLOCK]+=b[ENCOUNTER]>=9?ext_block(b,raw):(b[X_FRAIL]?raw*3/4:raw);
    effect_notify_block(b);
}
D int hand_count(Battle& b,int kind) {
    int total=0;
    for(int j=0;j<b[NH];++j) total+=played_kind(b[HAND+j])==kind;
    return total;
}
D int effect_live(Battle& b) {
    int live=0;
    for(int j=0;j<6;++j) if(ext_target(b,enemy_slot(j))) live|=1<<j;
    return live;
}
D void effect_debuff(Battle& b,int e,int v,int w) {
    if(b[ENCOUNTER]>=9) ext_debuff(b,e,v,w);
    else if(b[e]) {b[e+EXPOSED]+=v; b[e+WEAK]+=w;}
}
D int effect_cost(Battle& b,int c,int raw) {
    int t=type(c);
    if(card_kind(t)==2 && (b[C_CORRUPTION] || b[C_FREE_SKILL])) return 0;
    if(t==N_Stomp) return positive(3-b[C_ATTACKS]);
    return raw;
}
D bool effect_can(Battle& b,int c) {
    int t=type(c);
    if (t==N_Clash && hand_count(b,1)!=b[NH]) return false;
    if (t==N_GrandFinale && b[ND]) return false;
    for(int i=0;i<b[NH];++i) {
        int p=type(b[HAND+i]);
        if (p==N_Enthralled && t!=N_Enthralled) return false;
        if (p==N_Normality && b[PLAYED]>=3) return false;
    }
    return true;
}
D int effect_remove(Battle& b, int base, int count, int pos) {
    int c=b[base+pos];
    --b[count];
    for(int j=pos;j<b[count];++j) b[base+j]=b[base+j+1];
    if(base==HAND) {
        int bit=1<<pos;
        b[X_BOUND]=(b[X_BOUND]&(bit-1))|((b[X_BOUND]>>(pos+1))<<pos);
    }
    return c;
}
D u64 effect_mask(Battle& b) {
    int k=b[C_PROMPT];
    if (!k) return 0;
    if(k==SEL_DISCARD_TOP) return paged_choices(b[NS],b[C_PAGE]);
    u64 bits=0;
    for(int i=0;i<b[NH];++i)
        if(k!=SEL_UPGRADE || effect_upgradeable(b[HAND+i])) bits|=2ULL<<i;
    return bits;
}
D void skill_calamity(Battle&);
D void effect_close(Battle& b) {
    b[C_PROMPT]=b[C_LEFT]=0;
    if(!b[C_PENDING])return;
    bool exhausted=effect_exhaust(b,b[C_PENDING],effect_kw(b[C_PENDING])&1);
    int c=inv_deferred_card(b,b[C_PENDING]);b[C_PENDING]=0;
    inv_finish_attack_selection(b,c);
    if(played_kind(c)==1)skill_calamity(b);
    if(b[1312] || exhausted) {
        b[1312]=0;b[EXHAUST+b[NX]++]=c;
    }
    else final_discard(b,c);
}
D void effect_choose(Battle& b,int slot) {
    int k=b[C_PROMPT];
    if (k==SEL_UPGRADE) level_up(b[HAND+slot]);
    else if(k==SEL_DISCARD_TOP) {
        int c=effect_remove(b,DISCARD,NS,slot+61*b[C_PAGE]);
        if(b[TOP]) --b[TOP];
        else for(int j=b[ND];j>0;--j) b[DRAW+j]=b[DRAW+j-1];
        b[DRAW+b[TOP]]=c; ++b[ND];
    } else if(k==SEL_DISCARD) {
        int c=effect_remove(b,HAND,NH,slot);
        if(card_sly(b,c))sx_auto(b,c);
        else b[DISCARD+b[NS]++]=c;
        ++b[C_DISCARD];
        inv_discard(b);
    } else {
        int c=effect_remove(b,HAND,NH,slot);
        b[EXHAUST+b[NX]++]=c;
        if(k==SEL_BURN) b.draw(2+upgraded(b[C_PENDING]));
    }
    if (--b[C_LEFT]<=0 || !effect_mask(b))effect_close(b);
}
D void effect_offer(Battle& b,int k,int count=1) {
    b[C_PROMPT]=k; b[C_LEFT]=count;
    b[C_PAGE]=0;
    u64 m=effect_mask(b);
    if (!m) { b[C_PROMPT]=0; return; }
    if (__popcll(m)<=count) {
        for(int i=0;i<count && b[C_PROMPT];++i) effect_choose(b,__ffsll(effect_mask(b))-2);
    }
}
D void effect_poison(Battle& b,int e,int amount) {
    Route r=inv_route(b);
    int j=fx_slot(e);
    if(b[e] && !inv_artifact(b,j)) r[I_POISON+j]+=amount+inv_has(r,IR_SkullPoison);
}
D void effect_doom(Battle& b,int e,int amount) {
    if(b[e] && !inv_artifact(b,fx_slot(e))) inv_route(b)[I_DOOM+fx_slot(e)]+=amount;
}
D void effect_lower(Battle& b,int e,int amount,bool temporary) {
    int j=fx_slot(e);
    if(!b[e] || inv_artifact(b,j)) return;
    Route r=inv_route(b);
    if(inv_has(r,IR_Unsettling) && r[I_LAMP]!=1) {
        r[I_LAMP]=2;amount*=2;
    }
    b[e+POWER]-=amount;
    if(temporary)r[I_SHACKLE+j]+=amount;
}
D void effect_random_attack(Battle& b,int damage,int k) {
    Route r=inv_route(b);
    if(k>1 && inv_has(r,IR_Thumbscrew))++k;
    for(int i=0;i<k&&!b.dead()&&b[HP];++i) {
        int pool=effect_live(b);
        if(!pool) return;
        int j=r.roll_stream(R_COMBAT_TARGETS,__popc(pool));
        int actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
        for(int y=0;y<actors;++y) {
            int slot=fx_order(b,y,actors);
            if((pool&(1<<slot)) && !j--) {
                b.hit(enemy_slot(slot),damage,b[SHRINK]);
                break;
            }
        }
    }
}
D int effect_strikes(Battle& b,int c) {
    int total=inv_strike(c);
    for(int pile=0;pile<4;pile++) {
        int base=pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
        for(int j=0;j<b[NH+pile];++j) total+=inv_strike(b[base+j]);
    }
    return total;
}
D void effect_before(Battle& b,int c) {
    b[C_DRAW_SNAPSHOT]=inv_route(b)[I_DRAW_COUNT];
    b[C_OLD_BLOCK]=b[BLOCK]; b[C_OLDHP]=b[HP]; b[C_OLDSTAR]=b[H_STARS]; b[C_OLD_EXHAUST]=b[NX];
    if(played_kind(c)==2 && b[C_FREE_SKILL]) --b[C_FREE_SKILL];
    if(played_kind(c)==1 && b[C_RAGE]) effect_block(b,c,b[C_RAGE]);
}
// EXPLICIT PLAY
B_SLOW void effect_play(Battle& b,int c,int e,int& dmg,int& block,int& repeats,int& extra,
        int& vuln,int& weak,int& self,bool& power,bool& exhaust,bool& aoe,int spend) {
    int t=type(c),u=upgraded(c);
    Route r=inv_route(b);
    switch(t) {
        case N_Enthralled: case N_SporeMind: break;
        case N_Anger: dmg=6+2*u; break;
        case N_AshenStrike: dmg=6+(3+u)*b[NX]; break;
        case N_Backstab: dmg=11+4*u; break;
        case N_BloodWall: block=16+4*u; self=2; break;
        case N_BootSequence: block=10+3*u; break;
        case N_Breakthrough: self=1; dmg=9+4*u; break;
        case N_Bully: dmg=4+(2+u)*b[e+EXPOSED]; break;
        case N_ByrdSwoop: dmg=14+4*u; break;
        case N_Clash: dmg=14+4*u; break;
        case N_Claw: dmg=3+u+b[C_CLAW]-claw_birth(b,c); b[C_CLAW]+=2+u; break;
        case N_Conflagration: dmg=2; repeats=4+u; break;
        case N_Dismantle: dmg=8+2*u; repeats=1+(b[e+EXPOSED]>0); break;
        case N_Eradicate: dmg=11+3*u; repeats=spend; break;
        case N_Finisher: dmg=6+2*u; repeats=b[C_ATTACKS]; break;
        case N_Flechettes: dmg=5+2*u; repeats=hand_count(b,2); break;
        case N_GiantRock: dmg=20+4*u; break;
        case N_GoldAxe: dmg=b[C_TOTAL]; break;
        case N_GrandFinale: dmg=60+15*u; break;
        case N_Justice: dmg=30+5*u; break;
        case N_LeadingStrike: dmg=3+3*u; break;
        case N_Maul: dmg=5+u+b[C_MAUL]; repeats=2;b[C_MAUL]+=2+u;break;
        case N_MindBlast: dmg=b[ND];break;
        case N_MinionDiveBomb:dmg=11+2*u;break;
        case N_Murder:dmg=1+b[C_EARLY];break;
        case N_PactsEnd:if(b[NX]>=3)dmg=18+6*u;break;
        case N_Peck:dmg=2;repeats=3+u;break;
        case N_PerfectedStrike:dmg=6+(2+u)*effect_strikes(b,c);break;
        case N_PreciseCut:dmg=positive(13+3*u-2*b[NH]);break;
        case N_RipAndTear:effect_random_attack(b,7+2*u,2);break;
        case N_Skewer:dmg=8+3*u;repeats=spend;break;
        case N_Spite:dmg=5;repeats=b[C_LOSS_TURN]?2+u:1;break;
        case N_Stomp:dmg=12+3*u;break;
        case N_SwordBoomerang:effect_random_attack(b,3,3+u);break;
        case N_TearAsunder:dmg=5+2*u;repeats=1+b[C_HPLOSS];break;
        case N_TheChariot:dmg=25+5*u;break;
        case N_TheTower:dmg=r[R_FLOOR]*(1+u);break;
        case N_Taunt:block=6+u;vuln=1+u;break;
        case N_Turbo:b[ENERGY]+=2+u;effect_make(b,2*H_Void+1,DISCARD,1);break;
        case N_Overclock:extra=2+u;break;
        case N_Sunder:
            if(b[e]) {
                b.hit(e,26+8*u,b[SHRINK]);
                if(!b[e])b[ENERGY]+=3;
            }
            break;
        case N_HandOfGreed:{
            int k=b[e+KIND];
            bool fatal=b[e] && k!=M_TorchHeadAmalgam && k!=M_KinFollower && k!=M_EyeWithTeeth &&
                k!=M_Parafright && k!=M_ToughEgg && k!=M_GasBomb && k!=M_Guardbot &&
                k!=M_Noisebot && k!=M_Stabbot && k!=M_Zapbot &&
                !(k==M_Axebot && fx_slot(e)<2) && !ext_preserve_dead(b,e);
            b.hit(e,20+5*u,b[SHRINK]);
            if(fatal && !b[e])r.gain(20+5*u);
            break;
        }
        case N_Feed:dmg=10+2*u;break;
        case N_Predator:dmg=15+5*u;b[C_DRAW_NEXT]+=2;break;
        case N_Pounce:dmg=14+6*u;++b[C_FREE_SKILL];break;
        case N_DeathMarch:dmg=(4+2*u)*(1+b[C_EXTRA]);break;
        case N_LunarBlast:dmg=4+u;repeats=b[C_SKILLS];break;
        case N_Supermassive:dmg=5+(3+u)*b[C_GEN];break;
        case N_Rampage:dmg=10+((c>>16)&255)*(5+5*u);break;
        case N_Bombardment:dmg=18+6*u;repeats=2;break;
        case N_Stardust: {
            int paid=b[H_STARS];
            if(paid && !r[I_REPLAY] && !r[I_COPY_ACTIVE] && !b.free_play()) {
                b[BLOCK]+=b[SP_CHILD]*paid;
                b[H_STARS]=0;
                if(b[SP_HOLE])sp_victims(b,b[SP_HOLE],true);
            }
            effect_random_attack(b,5+2*u,paid);break;
        }
        case N_Volley:effect_random_attack(b,10+4*u,spend);break;
        case N_SevenStars:dmg=7;repeats=7;break;
        case N_Finesse:block=4+3*u;extra=1;break;
        case N_UltimateDefend:block=11+4*u;break;
        case N_UltimateStrike:dmg=14+6*u;break;
        case N_DramaticEntrance:dmg=11+4*u;break;
        case N_Devastate:dmg=35+10*u;break;
        case N_Exterminate:dmg=3+u;repeats=4;break;
        case N_FlashOfSteel:dmg=5+3*u;extra=1;break;
        case N_KnowThyPlace:weak=vuln=1;break;
        case N_Patter:block=8+2*u;r[I_VIGOR]+=2+u;break;
        case N_Production:b[ENERGY]+=2+u;break;
        case N_Prophesize:extra=6+3*u;break;
        case N_MasterOfStrategy:extra=3+u;break;
        case N_Shockwave:weak=vuln=3+2*u;break;
        case N_Squash:dmg=10+2*u;vuln=2+u;break;
        case N_Terraforming:r[I_VIGOR]+=7+3*u;break;
        case N_RoyalGamble:b[H_STARS]+=9;break;
        case N_EternalArmor:r[I_PLATING]+=9+3*u;break;
        case N_NeutronAegis:r[I_PLATING]+=8+3*u;break;
        case N_StoneArmor:r[I_PLATING]+=4+2*u;break;
        case N_Footwork:r[I_DEX]+=2+u;break;
        case N_Abrasive:++r[I_DEX];r[I_THORNS]+=4+2*u;break;
        case N_Caltrops:r[I_THORNS]+=3+2*u;break;
        case N_Accuracy:b[C_SHIV]+=4+2*u;break;
        case N_Afterimage:++b[C_AFTERIMAGE];break;
        case N_Apparition:++r[I_INTANGIBLE];break;
        case N_WraithForm:r[I_INTANGIBLE]+=2+u;++b[C_WRATH];break;
        case N_Buffer:r[I_BUFFER]+=1+u;break;
        case N_Corruption:++b[C_CORRUPTION];break;
        case N_DarkEmbrace:++b[C_EMBRACE];break;
        case N_FeelNoPain:b[C_FEEL]+=3+u;break;
        case N_Envenom:b[C_ENVENOM]+=1+u;break;
        case N_NoxiousFumes:b[C_FUMES]+=2+u;break;
        case N_Pyre:b[C_PYRE]+=1+u;break;
        case N_Rage:b[C_RAGE]+=3+2*u;break;
        case N_InfiniteBlades:++b[C_INFINITE];break;
        case N_MachineLearning:++b[C_PERM_DRAW];break;
        case N_Genesis:b[C_GENESIS]+=2+u;break;
        case N_Strength:b[STR]+=4+u;break;
        case N_Prowess:b[STR]+=1+u;r[I_DEX]+=1+u;break;
        case N_Rupture:b[C_RUPTURE]+=1+u;break;
        case N_Juggernaut:b[C_JUGGER]+=6+2*u;break;
        case N_Panache:b[C_PANACHE]+=10+4*u;break;
        case N_FlameBarrier:block=12+4*u;b[C_BARRIER]+=4+2*u;r[I_THORNS]+=4+2*u;break;
        case N_Entrench: b[BLOCK]+=b[BLOCK];break;
        case N_Outmaneuver:b[C_ENERGY_NEXT]+=2+u;break;
        case N_Sidestep:b[C_ENERGY_NEXT]+=1+u;break;
        case N_Delay:block=11+2*u;b[C_ENERGY_NEXT]+=1+u;break;
        case N_ChargeBattery:block=7+3*u;++b[C_ENERGY_NEXT];break;
        case N_DodgeAndRoll:block=4+2*u;break;
        case N_TheStar:b[C_DRAW_NEXT]+=3+u;b[C_ENERGY_NEXT]+=3+u;break;
        case N_Plot:b[C_DRAW_NEXT]+=2+u;break;
        case N_EnergySurge:b[ENERGY]+=2+u;break;
        case N_Scrawl:extra=10;break;
        case N_Impatience:if(!hand_count(b,1))extra=2+u;break;
        case N_EscapePlan:extra=1;break;
        case N_Expertise:extra=2+u;++r[I_RETAIN];break;
        case N_DaggerThrow:dmg=9+3*u;extra=1;break;
        case N_Acrobatics:extra=3+u;break;
        case N_Prepared:extra=1+u;break;
        case N_Armaments:block=5;break;
        case N_TrueGrit:block=7+2*u;break;
        case N_BurningPact:break;
        case N_Headbutt:dmg=9+3*u;break;
        case N_CalculatedGamble:
        case N_StormOfSteel:{
            int held=b[NH];
            int start=b[NS];
            while(b[NH]) {
                b[DISCARD+b[NS]++]=effect_remove(b,HAND,NH,0);
                inv_discard(b);
            }
            b[C_DISCARD]+=held;
            if(t==N_CalculatedGamble)b.draw(held);
            else effect_make(b,2*N_Shiv+1+u,HAND,held);
            // DiscardAndDraw auto-plays Sly in original hand order after
            // the draw. The auto-play stack runs in reverse insertion order.
            for(int i=min(b[NS],start+held)-1;i>=start;--i) {
                int card=b[DISCARD+i];
                if(card_sly(b,card)) {
                    if(b[912]>=96){b[X_CAPACITY]=40000+__LINE__;return;}
                    b[AUTOPLAY_CARDS+b[912]++]=effect_remove(b,DISCARD,NS,i);
                }
            }
            break;
        }
        case N_Apotheosis:
            for(int p=0;p<4;++p) {
                int base=p==0?HAND:p==1?DRAW+b[TOP]:p==2?DISCARD:EXHAUST;
                for(int i=0;i<b[NH+p];++i) if(effect_upgradeable(b[base+i])) level_up(b[base+i]);
            }
            break;
        case N_Shiv:dmg=4+2*u+b[C_SHIV];break;
        case N_BladeDance:effect_make(b,2*N_Shiv+1,HAND,3+u);break;
        case N_CloakAndDagger:block=6;break;
        case N_PoisonedStab:dmg=6+2*u;break;
        case N_DeadlyPoison:effect_poison(b,e,5+2*u);break;
        case N_Snakebite:effect_poison(b,e,7+3*u);break;
        case N_BouncingFlask:
            for(int i=0;i<3+u;++i){
                int m=effect_live(b); if(!m)break;
                int k=r.roll_stream(R_COMBAT_TARGETS,__popc(m));
                int actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
                for(int j=0;j<actors;++j) {
                    int slot=fx_order(b,j,actors);
                    if((m&(1<<slot)) && !k--) {effect_poison(b,enemy_slot(slot),3);break;}
                }
            }
            break;
        case N_Haze:weak=1+u;
            for(int j=0;j<6;++j)effect_poison(b,enemy_slot(j),4+2*u); break;
        case N_DarkShackles:effect_lower(b,e,9+6*u,true);break;
        case N_PiercingWail:for(int j=0;j<6;++j)effect_lower(b,enemy_slot(j),6+2*u,true);break;
        case N_EnfeeblingTouch:effect_lower(b,e,8+3*u,true);break;
        case N_Malaise:effect_lower(b,e,spend+u,false);weak=spend+u;break;
        case N_Dominate:break;
        case N_TheEmpress:weak=vuln=3+u;break;
        case N_Death:effect_doom(b,e,66+15*u);break;
        case N_Deathbringer:weak=1;aoe=true;
            for(int j=0;j<6;++j)effect_doom(b,enemy_slot(j),21+5*u);break;
        case N_EndOfDays:{
            unsigned doomed=0;
            for(int j=0;j<6;++j) {
                int slot=enemy_slot(j);
                if(!ext_target(b,slot))continue;
                effect_doom(b,slot,29+8*u);
                if(b[slot] && inv_doomed(b,j))doomed|=1u<<j;
            }
            for(int j=0;j<6;++j)if(doomed&(1u<<j))inv_doom_kill(b,r,enemy_slot(j));
            break;
        }
        case N_Afterlife:b[H_OSTY_HP]+=6+3*u;break;
        case N_LegionOfBone:b[H_OSTY_HP]+=6+2*u;break;
        case N_Invoke:b[C_NEXT_SUMMON]+=2+u;b[C_ENERGY_NEXT]+=2+u;break;
        case N_PullAggro:b[H_OSTY_HP]+=4+u;block=7+2*u;break;
#ifdef NATIVE_NECRO
        case N_Spur:nc_spur(b,u);break;
#endif
        case N_Poke:case N_Rattle:case N_SweepingGaze:
            if(b[H_OSTY_HP]) {
                int str=b[STR],weakness=b[X_PLAYER_WEAK]; b[STR]=b[X_PLAYER_WEAK]=0;b[H_OSTY_ATTACK]=1;
                if(t==N_SweepingGaze) effect_random_attack(b,10+5*u,1);
                else for(int j=0;j<(t==N_Rattle?b[C_OSTY_ATTACKS]+1:1);j++) b.hit(e,t==N_Rattle?7+2*u:6+3*u,0);
                b[H_OSTY_ATTACK]=0;b[STR]=str;b[X_PLAYER_WEAK]=weakness;++b[C_OSTY_ATTACKS];
            }break;
        case N_Soul:extra=2+u;break;
        case N_CaptureSpirit:inv_bypass(b,e,3+u);effect_make(b,2*N_Soul+1,DRAW,3+u);break;
        case N_GraveWarden:block=8+3*u;effect_make(b,2*N_Soul+1,DRAW,1);break;
        case N_Severance:dmg=13+5*u;break;
        case N_Joy:b[ENERGY]+=1+u;extra=1;break;
        case N_Putrefy:weak=vuln=2+u;break;
        default:r.unsupported(3,t);break;
    }
}
// END PLAY

B_SLOW void effect_after(Battle& b,int c,int e) {
    int t=type(c), u=upgraded(c);
    Route r=inv_route(b);
    if(b.dead() || !b[HP]) return;
    switch(t) {
        case N_Anger:effect_make(b,c&65535,DISCARD,1);break;
        case N_Dominate:effect_debuff(b,e,1+u,0);b[STR]+=b[e+EXPOSED];break;
        case N_Overclock:effect_make(b,2*H_Burn+1,DISCARD,1);break;
        case N_LeadingStrike:effect_make(b,2*N_Shiv+1,HAND,2);break;
        case N_PoisonedStab:effect_poison(b,e,3+u);break;
        case N_CloakAndDagger:effect_make(b,2*N_Shiv+1,HAND,1+u);break;
        case N_Armaments:
            if(u) { for(int i=0;i<b[NH];i++) if(effect_upgradeable(b[HAND+i])) level_up(b[HAND+i]); }
            else effect_offer(b,SEL_UPGRADE);
            break;
        case N_TrueGrit:
            if(u) effect_offer(b,SEL_EXHAUST);
            else if(b[NH]) b[EXHAUST+b[NX]++]=effect_remove(b,HAND,NH,r.roll_stream(R_COMBAT_CARD_SELECTION,b[NH]));
            break;
        case N_BurningPact:effect_offer(b,SEL_BURN);break;
        case N_Prepared:effect_offer(b,SEL_DISCARD,1+u);break;
        case N_DaggerThrow:case N_Acrobatics:effect_offer(b,SEL_DISCARD);break;
        case N_Headbutt:effect_offer(b,SEL_DISCARD_TOP);break;
        case N_DodgeAndRoll:break;
        case N_EscapePlan:if(r[I_DRAW_COUNT]>b[C_DRAW_SNAPSHOT] && b[NH] && played_kind(b[HAND+b[NH]-1])==2)effect_block(b,c,3+2*u);break;
        case N_Severance:
            effect_make(b,2*N_Soul+1,DRAW,1);effect_make(b,2*N_Soul+1,DISCARD,1);
            effect_make(b,2*N_Soul+1,HAND,1);break;
        case N_TheEmpress:break;
    }
    if(b[C_PROMPT]) b[C_PENDING]=c;
}
D int skill_block_multiplier(Battle&);
D void effect_finish(Battle& b,int c,int e) {
    Route r=inv_route(b);
    int kind=played_kind(c);
    b[C_ATTACKS]+=kind==1;b[C_SKILLS]+=kind==2;++b[C_TOTAL];
    if (b[HP]<b[C_OLDHP]) b[STR]+=b[C_RUPTURE];
    if (type(c)==H_Unleash) ++b[C_OSTY_ATTACKS];
    if (b.dead() || !b[HP]) return;
    if(b[C_AFTERIMAGE])b[BLOCK]+=positive(b[C_AFTERIMAGE]-int(type(c)==N_Afterimage))*skill_block_multiplier(b);
    if(b[C_PANACHE] && type(c)!=N_Panache && ++b[C_PAN_COUNT]>=5) {b[C_PAN_COUNT]=0;inv_aoe(b,b[C_PANACHE]);}
    int exhausted=positive(b[NX]-b[C_OLD_EXHAUST]);
    if(exhausted) {
        b[BLOCK]+=b[C_FEEL]*exhausted;
        if(b[C_EMBRACE]) b.draw(b[C_EMBRACE]*exhausted);
    }
    effect_notify_block(b);
}
D void inv_end_exhausts(Battle& b,int n) {
    if(!b[HP] || b.dead())return;
    Route r=inv_route(b);
    if(n) {
        // Resolve exhaust hooks on the player's side. A new monster
        // block or an enemy summon on the following side is too late.
        inv_exhausts(b,r,n);
        r[I_OLD_EXHAUST]=b[NX];
        if(b[C_FEEL])for(int i=0;i<n;++i)effect_unpowered_block(b,r,b[C_FEEL]);
        if(b[C_EMBRACE])b.draw(n*b[C_EMBRACE]);
    }
    if(b[BLOCK]>=10 && inv_has(r,IR_Parry))inv_random_damage(b,r,6);
}
D void effect_tick_debuffs(Battle& b) {
    // Doubt/Shame skip the next enemy-side tick only when applying
    // a new power. A player extra turn does not consume this flag.
    int skip=b.inv?b.inv[u64(R_CURSE_TICK)*b.n]:0;
    b[X_PLAYER_WEAK]=positive(b[X_PLAYER_WEAK]-int(!(skip&1)));
    b[X_FRAIL]=positive(b[X_FRAIL]-int(!(skip&2)));
    if(b.inv)b.inv[u64(R_CURSE_TICK)*b.n]=0;
}
D void effect_end(Battle& b) {
    Route r=inv_route(b);
    b[C_PAN_COUNT]=0;
    // A Puzzle draw from a hand effect is not itself in the original set.
    int initial_hand=b[NH], prior=b[C_HPLOSS];
    for(int j=0;j<initial_hand;++j) {
        switch(type(b[HAND+j])) {
            case N_Debt:r[R_GOLD]=positive(r[R_GOLD]-10);break;
            case N_Regret:inv_self_loss(b,b[NH]);break;
            case H_Beckon:inv_self_loss(b,6);break;
            case N_Decay:ext_hurt(b,2);break;
            case N_BadLuck:inv_self_loss(b,13);break;
            case N_Doubt:case N_Shame:{
                bool frail=type(b[HAND+j])==N_Shame;
                if(!inv_debuff(b,frail?2:0,1)) {
                    int& duration=b[frail?X_FRAIL:X_PLAYER_WEAK];
                    if(!duration)r[R_CURSE_TICK]|=frail?2:1;
                    ++duration;
                }
                break;
            }
        }
    }
    b[STR]+=b[C_RUPTURE]*(b[C_HPLOSS]-prior);
    r[I_DEX]-=b[C_WRATH];
}
D void effect_unpowered_block(Battle& b,Route& r,int value) {
    b[BLOCK]+=value*skill_block_multiplier(b);
    if(b[C_JUGGER])inv_random_damage(b,r,b[C_JUGGER]);
}
D int effect_hand_draw_bonus(Battle& b) {
    int extra=b[C_PERM_DRAW]+b[C_DRAW_NEXT];
    b[C_DRAW_NEXT]=0;
    return extra;
}
D void effect_turn(Battle& b) {
    Route r=inv_route(b);
    b[C_STARTHP]=b[HP];
    b[C_LOSS_TURN]=b[C_EXTRA]=b[C_SKILLS]=b[C_ATTACKS]=b[C_RAGE]=b[C_OSTY_ATTACKS]=0;
    b[C_NX_START]=b[NX];
    r[I_THORNS]-=b[C_BARRIER];b[C_BARRIER]=0;
    b[ENERGY]+=b[C_PYRE]+b[C_ENERGY_NEXT]; b[C_ENERGY_NEXT]=0;
    b[H_STARS]+=b[C_GENESIS]+b[C_STARS_NEXT]; b[C_STARS_NEXT]=0;
    b[H_OSTY_HP]+=b[C_NEXT_SUMMON];b[C_NEXT_SUMMON]=0;
    b[BLOCK]+=b[C_NEXT_BLOCK]; b[C_NEXT_BLOCK]=0;
    if(b[C_FUMES])for(int j=0;j<6;++j)effect_poison(b,enemy_slot(j),b[C_FUMES]);
    b[C_DRAWS]=r[I_DRAW_COUNT];
}
D void effect_enter(Battle& b) {
    b[C_STARTHP]=b[HP];
    int innate=0;
    // Player.ArrangeDrawPileForFirstHand moves each Innate card to the
    // top in sequence. Later cards therefore precede earlier ones.
    for(int k=0;k<b[ND];++k) {
        int c=b[DRAW+k];
        if(!(effect_kw(c)&8)) continue;
        for(int j=k;j>0;--j)b[DRAW+j]=b[DRAW+j-1];
        b[DRAW]=c;++innate;
    }
    b[C_LATE]=min(10,innate);
}
D void effect_victory(Battle& b,Route& r) {
    for(int i=0;i<r[R_SIZE];++i) {
        int& c=r[R_DECK+i];
        if(type(c)==N_Guilty && ((c+=65536)>>16)>=5) {
            for(int j=i+1;j<r[R_SIZE];++j) r[R_DECK+j-1]=r[R_DECK+j];
            --r[R_SIZE]; --i;
        }
    }
}
