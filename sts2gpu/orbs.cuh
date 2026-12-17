// Single-player OrbQueue. Each lane owns ten permanent slots. O_VALUE stores
// the mutable raw charge of Dark and Glass; Focus is added at resolution.
enum OrbField {
    O_KIND=STATE_SIZE+190, O_VALUE=STATE_SIZE+200, O_COUNT=STATE_SIZE+210,
    O_TOTAL, O_LIGHTNING_TOTAL, O_TEMP_FOCUS, O_DECAY, O_LOOP, O_ROD,
    O_THUNDER, O_SHADOW, O_COOLANT, O_HAILSTORM, O_STORM, O_SPINNER,
    O_HURT, O_STORM_AT_PLAY, O_FOCUS_DEBT, O_LIGHTNING_TRIGGERED
};
enum OrbKind { ORB_LIGHT=1, ORB_FROST, ORB_DARK, ORB_PLASMA, ORB_GLASS };
enum DefectField {
    D_CREATIVE=896,D_ITERATION,D_DRAW_STATUS,D_ECHO,D_FIRST,D_SIGNAL,D_FERAL,D_ZERO,
    D_SMOKE,D_TRASH,D_SUBROUTINE,D_FREE_POWER,D_SPENT,D_RETURN,D_PICK_CARD,
    D_PICK_ENERGY,D_AUTO_COUNT,D_GENETIC,D_REPLAY_COST,D_REPLAY_SEQUENCE,
    D_FIELDS_END=920,D_AUTO_QUEUE=AUTOPLAY_CARDS
};
static_assert(D_AUTO_COUNT==912 && D_AUTO_QUEUE+96<=1424, "autoplay ABI");
D int orb_local_price(Battle& b,int c,int raw) {
    if(type(c)==N_RocketPunch) return raw-(
#ifdef NATIVE_NECRO
        nc_enlightened(b,c)?min((c>>16)&255,inv_ext_read(b,c,0,255)):
#endif
        ((c>>16)&255));
    return raw;
}
D int orb_price(Battle& b,int c,int raw,bool hand_or_play) {
    // FreePowerPower only affects cards in Hand and Play, never Discard.
    if(hand_or_play && b[D_FREE_POWER] && played_kind(c)==3) return 0;
    return raw;
}
D int orb_replays(Battle& b,int c) {
    int extra=int(b[D_FIRST]++<b[D_ECHO]);
    if(played_kind(c)==3 && b[D_SIGNAL]) { --b[D_SIGNAL]; ++extra; }
    return extra;
}
D void orb_paid(Battle& b,int c,int amount) {
    Route r=inv_route(b);
    if(!r[I_REPLAY]) {
        if(played_kind(c)==3 && b[D_FREE_POWER]) --b[D_FREE_POWER];
        if(!r[I_SKIPPED_COST] && (r[I_TURN_FLAGS]&TF_PLAY_FROM_HAND)) b[D_SPENT]+=amount;
    }
    b[D_RETURN]=0;
    if(!amount && played_kind(c)==1 && !r[I_COPY_ACTIVE]) {
        if(!b[D_FERAL]) ++b[D_ZERO];
        else if(!r[I_IN_FLIGHT]) b[D_RETURN]=b[D_ZERO]<b[D_FERAL];
    }
}
D bool orb_feral_take(Battle& b,int c) {
    int take=b[D_RETURN]; b[D_RETURN]=0;
    if(!take || inv_route(b)[I_IN_FLIGHT]) return false;
    ++b[D_ZERO];
    if(b[NH]<10) {
        if(!(b[952]&2)) c&=~I_FREE;
        if(type(c)==N_MomentumStrike) c=(c&~(I_TEMP|I_FREE_ONCE))|I_COMBAT_ZERO;
        for(int i=b[NH];i>0;--i) b[HAND+i]=b[HAND+i-1];
        b[HAND]=c; ++b[NH]; b[X_BOUND]<<=1;
#ifdef NATIVE_INVENTORY
        inv_mark_feral(b);
#endif
#ifdef NATIVE_SPECIAL
        sp_unlock_arrow(b,c);
#endif
        return true;
    }
    return false;
}
D void orb_choice_finished(Battle& b,int p) {
    Route r=inv_route(b);
    int c=b[D_PICK_CARD];
    if(p==I_SCAVENGE) b[D_PICK_ENERGY]+=2+upgraded(c);
    b[D_PICK_CARD]=0;
    bool exhaust=effect_exhaust(b,c,(p==I_HOLOGRAM && !upgraded(c)) || (effect_kw(c)&1)) || (r[I_REPLAY]&2);
    int resolved=inv_deferred_card(b,c);
    if(!r[I_DELAYED]) {
        if(exhaust) {
            b[EXHAUST+b[NX]++]=resolved;
            inv_exhausts(b,r,1);
        } else final_discard(b,resolved);
    }
    if(inv_finish_deferred_play(b)) effect_finish_deferred(b,c);
    if(!(b[FX_CURRENT_CARD]>>16)) ext_after_card_played(b,c);
    inv_try_top(b);
}
D int orb_on_draw(Battle& b,int card) {
    if(played_kind(card)!=5) return 0;
    return b[D_DRAW_STATUS]++ ? 0:b[D_ITERATION];
}
__device__ __noinline__ void orb_channel(Battle& b,int kind,int count);
D void orb_before_draw(Battle& b) {
    b[D_DRAW_STATUS]=b[D_FIRST]=b[D_ZERO]=b[D_SPENT]=0;
    b[ENERGY]+=b[D_PICK_ENERGY]; b[D_PICK_ENERGY]=0;
    // AfterEnergyReset precedes hand draw, including lethal evocations.
    if(b[O_ROD]) { --b[O_ROD]; orb_channel(b,ORB_LIGHT,1); }
    if(b[O_SPINNER] && !b.dead()) orb_channel(b,ORB_GLASS,b[O_SPINNER]);
    Route r=inv_route(b);
    for(int i=0;i<b[D_CREATIVE] && b[HP] && !b.dead();++i) {
        if(inv_generate(r,r[R_HERO],3,1,I_OPTIONS)) inv_hand(b,r,r[I_OPTIONS]);
    }
}
D int orb_types(Battle& b) {
    int mask=0;
    for(int i=0;i<b[O_COUNT];++i) mask|=1<<b[O_KIND+i];
    return mask;
}
D int orb_targets(Battle& b) {
    int size=0,actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
    for(int i=0;i<actors;++i) size+=int(ext_target(b,enemy_slot(i)));
    return size;
}
D int orb_target(Battle& b,bool weakest) {
    int actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
    int count=orb_targets(b);
    if(!count) return -1;
    Route r=inv_route(b);
    int choice=weakest?0:r.roll_stream(R_COMBAT_TARGETS,count);
    int best=-1;
    for(int i=0;i<actors;++i) {
        int e=enemy_slot(fx_order(b,i,actors));
        if(!ext_target(b,e)) continue;
        if(!weakest && !choice--) return e;
        if(best<0 || b[e]<b[best]) best=e;
    }
    return best;
}
D void orb_lightning(Battle& b,int target,int base,bool evoke) {
    if(inv_route(b)[R_ACT2_CHOSEN]==138 && b[H_ROLE]==2) ++base;
    int e=target>=0 ? target:orb_target(b,false);
    if(e<0 || !ext_target(b,e)) return;
    b.hit(e,positive(base+inv_focus(b)),0,true);
    if(evoke && b[e] && b[O_THUNDER]) b.hit(e,b[O_THUNDER],0,true);
}
__device__ __noinline__ void orb_passive_once(Battle& b,int j,int target) {
    if(b.dead() || b[HP]<=0 || j<0 || j>=b[O_COUNT]) return;
    int focus=inv_focus(b);
    switch(b[O_KIND+j]) {
        case ORB_LIGHT: orb_lightning(b,target,3,false); break;
        case ORB_FROST: {
            Route owner=inv_route(b);
            effect_unpowered_block(b,owner,positive(2+focus));break;
        }
        case ORB_DARK: b[O_VALUE+j]+=positive(6+focus); break;
        case ORB_PLASMA: ++b[ENERGY]; break;
        case ORB_GLASS: {
            int amount=positive(b[O_VALUE+j]+focus);
            if(amount) {
                b[O_VALUE+j]=positive(b[O_VALUE+j]-1);
                inv_aoe(b,amount);
            }
            break;
        }
    }
}
D void orb_passive(Battle& b,int j,bool hooks=true,int target=-1) {
    int times=1+int(hooks && j==0 && inv_cables(b));
    for(int k=0;k<times;++k) orb_passive_once(b,j,target);
}
__device__ __noinline__ void orb_evoke(Battle& b,int j,int repeats) {
    if(j<0 || j>=b[O_COUNT] || repeats<=0) return;
    int orb=b[O_KIND+j],value=b[O_VALUE+j];
    for(int k=0;k<repeats && !b.dead() && b[HP];++k) {
        // MultiCast, Quadcast, Dualcast and Shatter leave the same orb in place
        // through all non-final evocations.
        if(k+1==repeats) {
            for(int i=j;i<b[O_COUNT]-1;++i) {
                b[O_KIND+i]=b[O_KIND+i+1];
                b[O_VALUE+i]=b[O_VALUE+i+1];
            }
            --b[O_COUNT];
            b[O_KIND+b[O_COUNT]]=b[O_VALUE+b[O_COUNT]]=0;
            if(orb==ORB_LIGHT) --b[H_LIGHTNING];
        }
        int focus=inv_focus(b);
        switch(orb) {
            case ORB_LIGHT: orb_lightning(b,-1,8,true); break;
            case ORB_FROST: {
                Route owner=inv_route(b);
                effect_unpowered_block(b,owner,positive(5+focus));break;
            }
            case ORB_PLASMA: b[ENERGY]+=2; break;
            case ORB_DARK: {
                int e=orb_target(b,true);
                if(e>=0) b.hit(e,value,0,true);
                break;
            }
            case ORB_GLASS:
                if(value+focus>0) inv_aoe(b,2*(value+focus));
                break;
        }
    }
}
D void orb_resize(Battle& b,int delta) {
    Route r=inv_route(b);
    int capacity=min(10,positive(r[I_ORBS]+delta));
    r[I_ORBS]=capacity;
    while(b[O_COUNT]>capacity) {
        --b[O_COUNT];
        int j=b[O_COUNT];
        if(b[O_KIND+j]==ORB_LIGHT) --b[H_LIGHTNING];
        b[O_KIND+j]=b[O_VALUE+j]=0;
    }
}
__device__ __noinline__ void orb_channel(Battle& b,int kind,int count) {
    Route r=inv_route(b);
    if(!r[I_ORBS] && r[R_HERO]!=2 && count>0) r[I_ORBS]=1;
    for(int i=0;i<count && r[I_ORBS]>0 && !b.dead() && b[HP];++i) {
        if(b[O_COUNT]>=r[I_ORBS]) orb_evoke(b,0,1);
        if(b.dead() || !b[HP]) return;
        int j=b[O_COUNT]++;
        b[O_KIND+j]=kind;
        b[O_VALUE+j]=kind==ORB_GLASS?4:kind==ORB_DARK?6:0;
        if(kind==ORB_LIGHT) { ++b[H_LIGHTNING]; ++b[O_LIGHTNING_TOTAL]; }
        if(++b[O_TOTAL]==7 && inv_has(r,IR_Metronome)) inv_aoe(b,30);
    }
}
D void orb_zap(Battle& b) { orb_channel(b,ORB_LIGHT,1); }
D void orb_generated(Battle& b,int card) {
    if(played_kind(card)!=5 || b.dead()) return;
    Route r=inv_route(b);
    if(b[D_SMOKE]) inv_aoe(b,b[D_SMOKE]);
    for(int j=0;j<b[D_TRASH] && !b.dead();++j)
        orb_channel(b,1+r.roll_stream(R_COMBAT_ORBS,5),1);
    // Rocket Punch tracks a discount per physical copy until that copy is played.
    for(int pile=0;pile<4;++pile) {
        int base=pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
        for(int j=0;j<b[NH+pile];++j) {
            int &c=b[base+j];
            if(type(c)==N_RocketPunch && ((c>>16)&255)<2) c+=65536;
        }
    }
}
D void orb_dualcast(Battle& b) { orb_evoke(b,0,2); }
D void orb_essence(Battle& b) { orb_channel(b,ORB_DARK,inv_orb_capacity(b)); }
D void orb_hurt(Battle& b) { b[O_HURT]=1; }
D void orb_temp_focus(Battle& b,int delta) {
    if(delta<0 && inv_debuff(b,5,-delta)) return;
    if(delta<0)b[TEMP_HYPERBEAM]-=delta;
    inv_route(b)[I_FOCUS]+=delta;
    b[O_TEMP_FOCUS]+=delta;
}
__device__ __noinline__ void orb_power_cell(Battle& b,Route& r) {
    // Power Cell independently randomizes non-Innate and Innate cards.
    int slots[DECK_LIMIT],chosen[2],n=0;
    for(int group=0;group<2;++group) {
        int count=0;
        for(int i=0;i<b[ND] && count<DECK_LIMIT;++i) {
            int c=b[DRAW+b[TOP]+i],t=type(c);
            bool innate=(upgraded(c)?card_index[t].up:card_index[t].kw)&8;
            if(innate!=group || card_index[t].cost==-2 || cost(t,upgraded(c),0)!=0) continue;
            slots[count++]=i;
        }
        // StableShuffle first invokes List.Sort. Its three-element sorting
        // network can swap equal copies when the third card sorts first.
        sort_models(count,[&](int i)->int&{return slots[i];},
            [&](int i){return b[DRAW+b[TOP]+i];},false,&b);
        Rng rng; rng.init(r.next_stream(R_COMBAT_CARD_SELECTION));
        for(int i=count-1;i>0;--i) {
            int k=rng.index(i+1),save=slots[k]; slots[k]=slots[i]; slots[i]=save;
        }
        for(int i=0;i<count && n<2;++i) chosen[n++]=slots[i];
    }
    for(int i=0;i<n && b[NH]<10;++i) {
        int pos=chosen[i]-(i>0 && chosen[0]<chosen[i]);
        b[HAND+b[NH]++]=b[DRAW+b[TOP]+pos];
        --b[ND];
        for(int j=pos;j<b[ND];++j) b[DRAW+b[TOP]+j]=b[DRAW+b[TOP]+j+1];
    }
}
D void orb_start(Battle& b,Route& r) {
    for(int k=D_CREATIVE;k<D_FIELDS_END;++k) b[k]=0;
    b[H_LIGHTNING]=0;
    if((r[R_HERO]==2 && !r[319]) || inv_has(r,118)) orb_channel(b,ORB_LIGHT,r[R_ACT2_CHOSEN]==138?3:1);
    if(inv_has(r,IR_Virus)) orb_channel(b,ORB_DARK,1);
}
D bool defer_loop(Battle&);
D void run_loop(Battle& b) {
    for(int i=0;i<b[O_LOOP] && b[O_COUNT] && !b.dead();++i)orb_passive(b,0,false);
}
D void orb_turn(Battle& b,Route& r) {
    if(b[O_HURT] && inv_has(r,IR_Emotion)) {
        for(int i=0;i<b[O_COUNT];++i) orb_passive(b,i);
    }
    b[O_HURT]=0;
    if(b[O_LOOP] && !defer_loop(b))run_loop(b);
    if(b[O_DECAY] && !inv_debuff(b,5,b[O_DECAY])) r[I_FOCUS]-=b[O_DECAY];
    if(b[O_COOLANT])effect_unpowered_block(b,r,b[O_COOLANT]*__popc(orb_types(b)));
    for(int i=0;i<b[O_COUNT];++i) if(b[O_KIND+i]==ORB_PLASMA) orb_passive(b,i);
}
D void orb_end(Battle& b,Route& r) {
    if(b[O_COUNT]) {
        if(b[O_HAILSTORM] && (orb_types(b)&(1<<ORB_FROST))) inv_aoe(b,b[O_HAILSTORM]);
        for(int i=0;i<b[O_COUNT];++i) if(b[O_KIND+i]!=ORB_PLASMA) orb_passive(b,i);
        for(int i=0;i<b[O_SHADOW] && b[O_COUNT];++i) orb_evoke(b,b[O_COUNT]-1,1);
        // A passive may have broken a Burrow shield during the same end turn.
        if(b[ENCOUNTER]==E_TunnelerWeak && b[E0+MOVE]==STUNNED) b[E0+DAMAGE]=b[E0+HITS]=0;
    }
    r[I_FOCUS]-=b[O_TEMP_FOCUS]; b[O_TEMP_FOCUS]=0;b[TEMP_HOTFIX]=b[TEMP_SYNC]=b[TEMP_HYPERBEAM]=0;
}
D void orb_after_card(Battle& b,int c,bool power) {
    Route r=inv_route(b);
    if(power) b[ENERGY]+=positive(b[D_SUBROUTINE]-int(type(c)==N_Subroutine));
    if(!r[I_IN_FLIGHT] && !b.pending_discard() && !r[I_PROMPT] && !b.dead()) {
        int pile=0, count=0;
        if(b[NS] && type(b[DISCARD+b[NS]-1])==type(c)) { pile=DISCARD;count=NS; }
        else if(b[NX] && type(b[EXHAUST+b[NX]-1])==type(c)) { pile=EXHAUST;count=NX; }
        if(pile) {
            int& current=b[pile+b[count]-1];
            if(type(c)==N_MomentumStrike) current=(current&~(I_TEMP|I_FREE_ONCE))|I_COMBAT_ZERO;
            if(type(c)==N_RocketPunch) current&=~(255<<16);
        }
    }
    if(power && b[O_STORM]) {
        int triggers=b[O_STORM]-(type(c)==N_Storm ? 1+upgraded(c):0);
        if(triggers>0) orb_channel(b,ORB_LIGHT,triggers);
    }
}
D void orb_features(Battle& b,float* f) {
    if(b[H_ROLE]!=2 && !b[O_COUNT]) return;
    // Ten packed public slots. Low 4 bits are kind; raw Dark charge and
    // remaining Glass value occupy the higher bits. An empty slot is zero.
    for(int j=0;j<10;++j)
        f[22+j]=j<b[O_COUNT]?float(b[O_KIND+j]+16*b[O_VALUE+j])/256.f:0.f;
    f[15]=inv_focus(b)/10.f; f[16]=inv_orb_capacity(b)/10.f;
}
D bool orb_card(int type_id) {
    switch(type_id) {
        case N_AdaptiveStrike: case N_AllForOne: case N_BoostAway: case N_Compact:
        case N_CreativeAi: case N_EchoForm: case N_Feral: case N_FightThrough:
        case N_FlakCannon: case N_GeneticAlgorithm: case N_GunkUp: case N_HelixDrill:
        case N_Hologram: case N_Iteration: case N_MomentumStrike: case N_Reboot:
        case N_RocketPunch: case N_Scavenge: case N_Scrape: case N_SignalBoost:
        case N_Smokestack: case N_Subroutine: case N_Synthesis: case N_TrashToTreasure:
        case N_Uproar: case N_WhiteNoise: case N_Fuel:
        case N_BallLightning: case N_Barrage: case N_BiasedCognition: case N_BulkUp:
        case N_Capacitor: case N_Chaos: case N_Chill: case N_ColdSnap: case N_CompileDriver:
        case N_ConsumingShadow: case N_Coolant: case N_Coolheaded: case N_Darkness:
        case N_Defragment: case N_FocusedStrike: case N_Fusion: case N_Glacier:
        case N_Glasswork: case N_Hailstorm: case N_Hotfix: case N_Hyperbeam:
        case N_IceLance: case N_LightningRod: case N_Loop: case N_MeteorStrike:
        case N_Modded: case N_MultiCast: case N_Null: case N_Quadcast: case N_Rainbow:
        case N_Refract: case N_ShadowShield: case N_Shatter: case N_Spinner: case N_Storm:
        case N_Synchronize: case N_Tempest: case N_TeslaCoil: case N_Thunder: case N_Voltaic:
            return true;
        default:return false;
    }
}

// Resolve channels that follow a strike or a block only after the normal
// combat hook chain has applied that damage, block and any status changes.
D void defect_generate_discard(Battle& b,int c,int count) {
    for(int i=0;i<count && !b.dead() && Extension{b}.capacity(1);++i) {
        b[DISCARD+b[NS]++]=c;
        ++b[STATE_SIZE+168];
        inv_generated(b,c);
    }
}
D int defect_exhaust_status(Battle& b) {
    int n=0;
    for(int pile=0;pile<3;++pile) {
        int start=pile==0?HAND:pile==1?DRAW+b[TOP]:DISCARD,kept=0,bound=0;
        for(int i=0;i<b[NH+pile];++i) {
            int card=b[start+i];
            if(played_kind(card)==5) { b[EXHAUST+b[NX]++]=card; ++n; }
            else {
                if(!pile && (b[X_BOUND]&(1<<i))) bound|=1<<kept;
                b[start+kept++]=card;
            }
        }
        b[NH+pile]=kept;
        if(!pile) b[X_BOUND]=bound;
    }
    return n;
}
__device__ __noinline__ void defect_uproar(Battle& b,int c) {
    Route r=inv_route(b);
    PileWork slots{b};
    int start=DRAW+b[TOP];
    for(int pass=0;pass<2;++pass) {
        int count=0;
        for(int j=0;j<b[ND];++j) {
            int code=b[start+j],t=type(code);
            if(!inv_attack(code) || (!pass && (card_index[t].kw&16))) continue;
            slots[count++]=j;
        }
        sort_models(count,[&](int i)->int&{return slots[i];},[&](int i){return b[start+i];},b[X_CHAINS]!=0,&b);
        Rng rng; rng.init(r.next_stream(R_COMBAT_CARD_SELECTION));
        if(!count) continue;
        for(int i=count-1;i>0;--i) {
            int j=rng.index(i+1),temp=slots[i]; slots[i]=slots[j]; slots[j]=temp;
        }
        if(b[D_AUTO_COUNT]>38) { b[X_CAPACITY]=50000+__LINE__; return; }
        // Stack the original's final disposition below its chosen attack.
        if(!r[I_IN_FLIGHT]) {
            int pos=b[D_AUTO_COUNT]++;
            r[I_RETURN_MASK+pos/32]|=int(1u<<(pos%32));
            b[D_AUTO_QUEUE+pos]=c;
        }
        r[I_IN_FLIGHT]=1;
        int index=slots[0];
        b[D_AUTO_QUEUE+b[D_AUTO_COUNT]++]=b[start+index];
        --b[ND];
        for(int i=index;i<b[ND];++i) b[start+i]=b[start+i+1];
        return;
    }
}
D void orb_play(Battle& b,int c,int target,int& dmg,int& block,int& repeats,
                int& extra,int& vuln,int& weak,int& self,bool& power,bool& exhaust,
                bool& aoe,int spend) {
    int t=type(c),u=upgraded(c);
    Route r=inv_route(b);
    if(card_index[t].cost==-2) spend+=inv_x_bonus(b);
    power=card_kind(t)==3;
    switch(t) {
        case N_AdaptiveStrike: dmg=18+5*u; break;
        case N_AllForOne: dmg=10+4*u; break;
        case N_BoostAway: block=6+3*u; break;
        case N_Compact: block=6+u; break;
        case N_CreativeAi: ++b[D_CREATIVE]; break;
        case N_EchoForm: ++b[D_ECHO]; break;
        case N_Feral:
#ifdef NATIVE_FINAL
            if(!b[D_FERAL]) final_loc_add(b,1);
#endif
            ++b[D_FERAL]; break;
        case N_FightThrough: block=13+4*u; break;
        case N_FlakCannon: {
            int hits=defect_exhaust_status(b);
            // CardPileCmd.Exhaust completes before the first random hit.
            // A lethal hit must not suppress the preceding Joss Paper draws.
            inv_exhausts(b,r,hits);
            r[I_OLD_EXHAUST]=b[NX];
            if(hits>1 && inv_has(r,IR_Thumbscrew)) ++hits;
            for(int i=0;i<hits && !b.dead();++i) {
                int victim=orb_target(b,false);
                if(victim>=0) b.hit(victim,8+3*u,b[SHRINK]);
            }
            break;
        }
        case N_GeneticAlgorithm: {
            int old=(c>>16)&255;
            if(old+3+u>255) { b[X_CAPACITY]=50000+__LINE__; break; }
            block=1+old;
            for(int i=0;i<r[R_SIZE];++i) {
                int& master=r[R_DECK+i];
                if(type(master)==t && ((master>>16)&255)==old) { master+=(3+u)<<16; break; }
            }
            break;
        }
        case N_GunkUp: dmg=4+u; repeats=3; break;
        case N_HelixDrill: dmg=3+2*u; repeats=positive(b[D_SPENT]-inv_energy_spent(b)); break;
        case N_Hologram: block=3+2*u; exhaust=!u; break;
        case N_Iteration: b[D_ITERATION]+=2+u; break;
        case N_MomentumStrike: dmg=11+4*u; break;
        case N_Reboot:
            for(int j=0;j<b[NH];++j) b[DISCARD+b[NS]++]=b[HAND+j];
            for(int j=0;j<b[ND];++j) b[DISCARD+b[NS]++]=b[DRAW+b[TOP]+j];
            b[NH]=b[ND]=b[X_BOUND]=0; b.shuffle(false); extra=4+2*u; break;
        case N_RocketPunch: dmg=13+u; extra=1+u; break;
        case N_Scavenge:
            if(b[NH]>1) {
                b[D_PICK_CARD]=c; r[I_IN_FLIGHT]=1; r[I_PROMPT]=I_SCAVENGE;
            } else {
                if(b[NH]) { b[EXHAUST+b[NX]++]=b[HAND]; b[NH]=b[X_BOUND]=0; inv_fire_exhaust(b,1); }
                b[D_PICK_ENERGY]+=2+u;
            }
            break;
        case N_Scrape: dmg=7+3*u; break;
        case N_SignalBoost: ++b[D_SIGNAL]; break;
        case N_Smokestack: b[D_SMOKE]+=5+2*u; break;
        case N_Subroutine: ++b[D_SUBROUTINE]; break;
        case N_Synthesis: dmg=14+6*u; break;
        case N_TrashToTreasure: ++b[D_TRASH]; break;
        case N_Uproar: dmg=6+2*u; repeats=2; break;
        case N_WhiteNoise:
            if(inv_generate(r,r[R_HERO],3,1,I_OPTIONS)) inv_hand(b,r,inv_turn_free(r[I_OPTIONS]));
            break;
        case N_Fuel: b[ENERGY]+=1+u; break;
        case N_BallLightning: dmg=7+3*u; break;
        case N_Barrage: dmg=5+2*u; repeats=b[O_COUNT]; break;
        case N_BiasedCognition:
            r[I_FOCUS]+=5+u;
            if(!inv_debuff(b,5,1)) ++b[O_DECAY];
            break;
        case N_BulkUp: orb_resize(b,-1); b[STR]+=2+u; r[I_DEX]+=2+u; break;
        case N_Capacitor: orb_resize(b,2+u); break;
        case N_Chaos:
            for(int k=0;k<=u;++k) orb_channel(b,1+r.roll_stream(R_COMBAT_ORBS,5),1);
            break;
        case N_Chill: orb_channel(b,ORB_FROST,orb_targets(b)); exhaust=!u; break;
        case N_ColdSnap: dmg=6+3*u; break;
        case N_CompileDriver: dmg=7+3*u; extra=__popc(orb_types(b)); break;
        case N_ConsumingShadow: orb_channel(b,ORB_DARK,2+u); ++b[O_SHADOW]; break;
        case N_Coolant: b[O_COOLANT]+=2+u; break;
        case N_Coolheaded: orb_channel(b,ORB_FROST,1); extra=1+u; break;
        case N_Darkness:
            orb_channel(b,ORB_DARK,1);
            for(int j=0;j<b[O_COUNT];++j) if(b[O_KIND+j]==ORB_DARK)
                for(int k=0;k<=u;++k) orb_passive(b,j,false);
            break;
        case N_Defragment: r[I_FOCUS]+=1+u; break;
        case N_FocusedStrike: dmg=9+2*u; break;
        case N_Fusion: orb_channel(b,ORB_PLASMA,1); exhaust=!u; break;
        case N_Glacier: block=6+3*u; break;
        case N_Glasswork: block=5+3*u; break;
        case N_Hailstorm: b[O_HAILSTORM]+=6+2*u; break;
        case N_Hotfix: b[TEMP_HOTFIX]+=2;orb_temp_focus(b,2); exhaust=!u; break;
        case N_Hyperbeam: dmg=24+6*u; aoe=true; break;
        case N_IceLance: dmg=19+5*u; break;
        case N_LightningRod: block=4+3*u; b[O_ROD]+=2; break;
        case N_Loop: b[O_LOOP]+=1+u; break;
        case N_MeteorStrike: dmg=24+6*u; break;
        case N_Modded: orb_resize(b,1); extra=1+u; break;
        case N_MultiCast: orb_evoke(b,0,spend+u); break;
        case N_Null: dmg=10+3*u; weak=1+u; break;
        case N_Quadcast: orb_evoke(b,0,4); break;
        case N_Rainbow:
            orb_channel(b,ORB_LIGHT,1); orb_channel(b,ORB_FROST,1);
            orb_channel(b,ORB_DARK,1); exhaust=!u; break;
        case N_Refract: dmg=10+3*u; repeats=2; break;
        case N_ShadowShield: block=11+4*u; break;
        case N_Shatter: dmg=7+4*u; aoe=true; exhaust=true; break;
        case N_Spinner: if(u) orb_channel(b,ORB_GLASS,1); ++b[O_SPINNER]; break;
        case N_Storm: b[O_STORM]+=1+u; break;
        case N_Synchronize: {int n=(1+u)*__popc(orb_types(b));b[TEMP_SYNC]+=n;orb_temp_focus(b,n);break;}
        case N_Tempest: orb_channel(b,ORB_LIGHT,spend+u); break;
        case N_TeslaCoil: dmg=3+u; break;
        case N_Thunder: b[O_THUNDER]+=8+3*u; break;
        case N_Voltaic: orb_channel(b,ORB_LIGHT,b[O_LIGHTNING_TOTAL]); exhaust=!u; break;
    }
}
D void orb_after(Battle& b,int c,int e) {
    // Skittish reacts to the attack before a full orb queue evokes.
    Extension{b}.finish_attack();
    if(b.dead() && type(c)==N_Uproar && b[HP]) {
        // Uproar still calls StableShuffle after a finishing blow. No
        // autoplay can start, but both empty-pool draws are observable.
        Route r=inv_route(b);
        r.next_stream(R_COMBAT_CARD_SELECTION);
        bool playable=false;
        for(int j=0;j<b[ND];++j) {
            int card=b[DRAW+b[TOP]+j];
            if(played_kind(card)==1 && !(effect_kw(card)&16)) {playable=true;break;}
        }
        if(!playable)r.next_stream(R_COMBAT_CARD_SELECTION);
        return;
    }
    if(b.dead() || !b[HP]) return;
    Route r=inv_route(b);
    switch(type(c)) {
        case N_AdaptiveStrike: {
            defect_generate_discard(b,inv_adaptive_clone(b,c),1);
            break;
        }
        case N_BoostAway: defect_generate_discard(b,2*Dazed+1,1); break;
        case N_FightThrough: defect_generate_discard(b,2*H_Wound+1,2); break;
        case N_GunkUp: defect_generate_discard(b,2*H_Slimed+1,1); break;
        case N_Compact: {
            // Batch Transform records each index *at removal*, then inserts
            // replacements in ascending index order into the remaining hand.
            int positions[10],n=0,kept=0;
            for(int j=0;j<b[NH];++j) {
                int card=b[HAND+j];
                if(played_kind(card)==5)positions[n++]=kept;
                else b[HAND+kept++]=card;
            }
            for(int j=0;j<n;++j) {
                for(int i=kept++;i>positions[j];--i)b[HAND+i]=b[HAND+i-1];
                b[HAND+positions[j]]=2*N_Fuel+1+upgraded(c);
                inv_generated(b,b[HAND+positions[j]],true);
            }
            break;
        }
        case N_AllForOne: {
            // AllForOne attempts every qualifying move, including after
            // Hand fills. Overflow re-enters the back of Discard in order.
            int count=0,overflow=0;
            PileWork extra{b};
            for(int j=0;j<b[NS];++j) {
                int h=b[DISCARD+j],t=type(h);
                if(card_index[t].cost>=0 && played_kind(h)>=1 && played_kind(h)<=3 &&
                   !b.price(h,false)) {
#ifdef NATIVE_SPECIAL
                    sp_unlock_arrow(b,h);
#endif
                    if(b[NH]<10)b[HAND+b[NH]++]=h;
                    else extra[overflow++]=h;
                } else b[DISCARD+count++]=h;
            }
            for(int j=0;j<overflow;++j)b[DISCARD+count++]=extra[j];
            b[NS]=count; break;
        }
        case N_Hologram:
            if(b[NS]==1 && b[NH]<10) {
                int moved=b[DISCARD]; b[HAND+b[NH]++]=moved; b[NS]=0;
#ifdef NATIVE_SPECIAL
                sp_unlock_arrow(b,moved);
#endif
            }
            else if(b[NS]>1) {
                r[I_IN_FLIGHT]=1; r[I_PROMPT]=I_HOLOGRAM; r[I_PAGE]=0; b[D_PICK_CARD]=c;
            }
            break;
        case N_Scrape: {
            int old=b[NH]; b.draw(4+upgraded(c));int start=b[NS];
            int kept=old;
            for(int j=old;j<b[NH];++j) {
                int h=b[HAND+j];
                if(card_index[type(h)].cost<0 || b.price(h)!=0) {
                    b[DISCARD+b[NS]++]=h;
#ifdef NATIVE_SPECIAL
                    sp_unlock_arrow(b,h);
#endif
                    inv_discard(b);
                } else b[HAND+kept++]=h;
            }
            b[NH]=kept; b[518]+=b[NS]-start;inv_redraw_sly(b,start,0);break;
        }
        case N_Synthesis: ++b[D_FREE_POWER]; break;
        case N_Uproar: defect_uproar(b,c); break;
        case N_BallLightning: orb_channel(b,ORB_LIGHT,1); break;
        case N_ColdSnap: orb_channel(b,ORB_FROST,1); break;
        case N_FocusedStrike: orb_temp_focus(b,1+upgraded(c)); break;
        case N_Glacier: orb_channel(b,ORB_FROST,2); break;
        case N_Glasswork: orb_channel(b,ORB_GLASS,1); break;
        case N_Hyperbeam: orb_temp_focus(b,-3); break;
        case N_IceLance: orb_channel(b,ORB_FROST,3); break;
        case N_MeteorStrike: orb_channel(b,ORB_PLASMA,3); break;
        case N_Null: case N_ShadowShield: orb_channel(b,ORB_DARK,1); break;
        case N_Refract: orb_channel(b,ORB_GLASS,2); break;
        case N_Shatter: {
            int total=b[O_COUNT];
            for(int i=0;i<total && !b.dead();++i) orb_evoke(b,0,2);
            break;
        }
        case N_TeslaCoil:
            for(int i=0;i<b[O_COUNT];++i) if(b[O_KIND+i]==ORB_LIGHT)
                for(int j=0;j<=upgraded(c);++j) orb_passive(b,i,false,e);
            break;
    }
}
