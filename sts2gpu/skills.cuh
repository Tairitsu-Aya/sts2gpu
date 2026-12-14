// Discard, generated cards, selections and ongoing skill effects.
enum SkillFields {
 S_ACCEL=960,S_SHIV_PLAYED,S_PHANTOM,S_SERPENT,S_TOOLS,S_BLUR,S_MASTER,S_MELD,S_NEXT_DAMAGE,S_TRACK,
 S_AUTOMATE,S_AUTODRAW,S_PREP,S_FASTEN,S_ROLL,S_GOD,S_GAMBIT,S_FAN,S_NO_BLOCK,S_WAVE,
 S_STEPS,S_NIGHT,S_BURST,S_CORR,S_SPEED,S_PLANS,S_THIS,S_SEL,S_CHOICE,S_QTY,
 S_STRANGLE=990,S_CATCH=996,S_BOMB_T=1320,S_BOMB_BITS=1424,S_CACHE=1006,S_MAYHEM=1010,S_IN_HAND,
 S_CALAMITY,S_PENDING_DAMAGE,S_OPTION,S_RETAIN,S_SLY,S_VIGOR,S_VITAL,S_HUNT,S_EGG,S_AFTER,S_USED,S_GEN
};
enum SkillSelect {S_DUAL=1,S_PLAN,S_AHEAD,S_HIDDEN,S_HERMIT,S_PURIFY,S_DISCOVER,S_FETCH_A,S_FETCH_S,
    S_FETCH_ANY,S_COPY,S_MARK_SLY,S_RECALL,S_SEEKER,S_CHOOSE_X};
D void s_make(Battle& b,int card,int count,int dest=HAND) {
    effect_make(b,card,dest,count);
}
D void s_top(Battle& b,int card) {
    if(b[TOP])--b[TOP];
    else for(int k=b[ND];k>0;--k)b[DRAW+k]=b[DRAW+k-1];
    b[DRAW+b[TOP]]=card;++b[ND];
}
D int s_generate(Battle& b,int role,int grade,int kind) {
    Route r=inv_route(b);
    // GetForCombat samples with replacement from the filtered pool.
    int k=16*role+4*(grade+1)+kind,n=0,t=-1;
    for(int i=pool_boundary[k];i<pool_boundary[k+1];++i)n+=!ng_block[pool_id[i]];
    if(!n)return 0;
    int pick=r.roll_stream(R_COMBAT_CARD_GENERATION,n);
    for(int i=pool_boundary[k];i<pool_boundary[k+1];++i) {
        int id=pool_id[i];
        if(!ng_block[id] && !pick--){t=id;break;}
    }
    if(t<0||!card_enabled(t)) { r.unsupported(3,t);return 0; }
    return 2*t+1;
}
// A single predicate for mask, published choices and execution. Mad
// Science changes type per instance and cannot use its model's category.
D bool s_available(Battle& b,int mode,int j,int card) {
    if(mode==S_FETCH_A)return played_kind(card)==1;
    if(mode==S_FETCH_S)return played_kind(card)==2;
    if(mode==S_SEEKER)return j==b[S_CACHE] || j==b[S_CACHE+1] || j==b[S_CACHE+2];
    return true;
}
D int s_ordered(Battle& b,int mode,int rank,float *published=nullptr) {
    int selected=-1,last=-1,lastPos=-1;
    for(int i=0;i<=rank;++i) {
        int key=2147483647;
        selected=-1;
        for(int j=0;j<b[ND];++j) {
            int v=b[DRAW+b[TOP]+j],k=sort_key(v);
            if(!s_available(b,mode,j,v))continue;
            if(k<last || (k==last && j<=lastPos) || k>=key)continue;
            key=k;selected=j;
        }
        if(selected<0)break;
        if(published && i>=rank-60)
            published[60+i-rank]=(b[DRAW+b[TOP]+selected]&2047)/1600.f;
        last=key;lastPos=selected;
    }
    return selected;
}
__device__ __noinline__ void skill_choice_features(Battle& b,float* f) {
    // Reuse the exact public rank order used by skill_select. No draw
    // indices or unsorted future order are copied into the observation.
    for(int j=0;j<61;++j)f[34+j]=0;
    s_ordered(b,b[S_SEL],b[S_PAGE]*61+60,f+34);
    f[95]=b[S_PAGE]/268.f;
}
D u64 skill_mask(Battle& b) {
    int k=b[S_SEL];
    if(!k)return 0;
    if(k==S_DISCOVER) return type(b[S_CHOICE])==N_Abundance?14:15;
    if(k==S_FETCH_A||k==S_FETCH_S||k==S_FETCH_ANY||k==S_SEEKER) {
        int n=0;
        for(int j=0;j<b[ND];++j) {
            n+=s_available(b,k,j,b[DRAW+b[TOP]+j]);
        }
        return paged_choices(n,b[S_PAGE]);
    }
    u64 m=k==S_PURIFY;
    for(int j=0;j<b[NH];++j) {
        int c=b[HAND+j], kind=played_kind(c);
        if(k==S_DUAL && kind!=1 && kind!=3)continue;
        if(k==S_MARK_SLY && (kind!=2 || card_sly(b,c))) continue;
        m|=2ULL<<j;
    }
    return m;
}
D void skill_select(Battle& b,int a) {
    int k=b[S_SEL], c=b[S_CHOICE],slot=a-1,u=upgraded(c);
    if(k==S_DISCOVER) {
        if(a) s_make(b,generated_attack(b,b[S_CACHE+slot]|I_TURN_FREE),1);
    } else if(k==S_FETCH_A || k==S_FETCH_S || k==S_FETCH_ANY || k==S_SEEKER) {
        int pos=s_ordered(b,k,slot+61*b[S_PAGE]);
        if(pos<0) { b[X_CAPACITY]=70000+__LINE__;return; }
        int picked=effect_remove(b,DRAW+b[TOP],ND,pos);
        if (b[NH]<10) b[HAND+b[NH]++]=picked;
        else b[DISCARD+b[NS]++]=picked;
    } else if(a>0) {
        int pick=b[HAND+slot];
        if(k==S_DUAL) s_make(b,pick,1+u);
        if(k==S_AHEAD)s_top(b,effect_remove(b,HAND,NH,slot));
        if(k==S_MARK_SLY) {
            int& chosen=b[HAND+slot];
            add_card_replay(b,chosen,0);
            if(b[X_CAPACITY])return;
            int record=replay_row(b,type(chosen),replay_handle(chosen));
            if(record<0){b[X_CAPACITY]=70000+__LINE__;return;}
            b[record]=int(unsigned(b[record])|0x80000000u);
            b[S_SLY]=1;
        }
        if(k==S_COPY)b[S_NIGHT]=pick;
        if(k==S_PURIFY || k==S_HERMIT || k==S_HIDDEN) {
            int removed=effect_remove(b,HAND,NH,slot);
            if(k==S_PURIFY || (k==S_HERMIT && played_kind(removed)==4)) b[EXHAUST+b[NX]++]=removed;
            else {
                if(card_sly(b,removed))sx_auto(b,removed);
                else b[DISCARD+b[NS]++]=removed;
                inv_discard(b);
            }
        }
    }
    if(a && --b[S_QTY]>0 && (skill_mask(b)&~1ULL)) return;
    b[S_SEL]=0;
    if(k==S_HIDDEN)s_make(b,2*N_Shiv+1+u,2);
    if(k==S_HERMIT)b.draw(3+u);
    if(b[S_THIS]) {
        if((effect_kw(c)&1) || b[C_CORRUPTION]) {
            b[EXHAUST+b[NX]++]=inv_deferred_card(b,c);
            Route owner=inv_route(b);inv_exhausts(b,owner,1);
        }
        else final_discard(b,inv_deferred_card(b,c));
        b[S_THIS]=0;
    }
}
D void s_offer(Battle& b,int mode,int c,int n=1) {
    b[S_SEL]=mode;b[S_QTY]=n;b[S_CHOICE]=c;b[S_PAGE]=0;
    u64 mask=skill_mask(b);
    if(mode==S_HIDDEN && b[NH]<=n) {
        int left=b[NH];
        if(!left){b[S_SEL]=0;s_make(b,2*N_Shiv+1+upgraded(c),2);return;}
        int start=b[912];
        while(left-->0 && b[S_SEL])skill_select(b,1);
        Route owner=inv_route(b);
        if(b[912]>start && !owner[I_IN_FLIGHT]) {
            if(b[912]>=64){b[X_CAPACITY]=40000+__LINE__;return;}
            // Hidden Daggers is in play when its discarded Sly cards fire.
            // Return them in their original hand order, then the parent.
            for(int lo=start,hi=b[912]-1;lo<hi;++lo,--hi) {
                int tmp=b[AUTOPLAY_CARDS+lo];
                b[AUTOPLAY_CARDS+lo]=b[AUTOPLAY_CARDS+hi];b[AUTOPLAY_CARDS+hi]=tmp;
            }
            for(int j=b[912]++;j>start;--j)b[AUTOPLAY_CARDS+j]=b[AUTOPLAY_CARDS+j-1];
            b[AUTOPLAY_CARDS+start]=c;
            owner[I_RETURN_MASK+start/32]|=int(1u<<(start%32));
            owner[I_IN_FLIGHT]=1;
        }
        return;
    }
    if(!mask || mask==1) {b[S_SEL]=0;return;}
    if(__popcll(mask)==1) {skill_select(b,__ffsll(mask)-1);return;}
    b[S_THIS]=1;
}
D int skill_price(Battle& b,int c,int price) {
    int t=type(c);
    if(t==N_Pinpoint) return positive(price-b[C_SKILLS]);
    if(t==N_UpMySleeve) return positive(price-((c>>16)&63));
    if(c&(1<<23)) return min(price,1);
    return price;
}
D void skill_drew(Battle& b,int c) {
    if(b[S_AUTOMATE] && ++b[S_AUTODRAW]>=10) {
        b[ENERGY]+=b[S_AUTOMATE]; b[S_AUTODRAW]=0;
    }
    if(b[S_WAVE] || b[S_SPEED]) ++b[S_STEPS];
}
D void skill_finish_draw(Battle& b) {
    int n=b[S_STEPS];b[S_STEPS]=0;
    if (n && !b.dead()) for(int k=0;k<n;++k) {
        if(b[S_WAVE])for(int j=0;j<6;++j)effect_poison(b,enemy_slot(j),b[S_WAVE]);
        if(b[S_SPEED])inv_aoe(b,b[S_SPEED]);
    }
}
D void skill_self(Battle& b,int raw) {
    int soaked=min(raw,b[BLOCK]);b[BLOCK]-=soaked;inv_self_loss(b,raw-soaked);
}
D bool skill_burst(Battle& b,int t) {return b[S_BURST] && card_kind(t)==2;}
D void skill_before(Battle& b,int c,int e) {
    Route r=inv_route(b);
    b[S_AFTER]=b[S_SERPENT];b[S_USED]=b[S_PENDING_DAMAGE]=0;
    if(b[S_BURST]&&played_kind(c)==2 && !r[I_REPLAY]) --b[S_BURST];
}
D void skill_turn(Battle& b) {
    Route r=inv_route(b);
    if(b[S_ROLL]) {inv_aoe(b,b[S_ROLL]);b[S_ROLL]+=5;}
    if(b[S_GOD]) {inv_aoe(b,b[S_GOD]);b[S_GOD]=0;}
    if(b[S_NEXT_DAMAGE]) {b[S_NEXT_DAMAGE]=0;b[S_VIGOR]=1;}
    if(b[S_NO_BLOCK]) --b[S_NO_BLOCK];
    r[I_VIGOR]+=b[S_PREP];
    if(b[S_TOOLS]){b.draw(b[S_TOOLS]);effect_offer(b,SEL_DISCARD,b[S_TOOLS]);}
    if(b[S_MAYHEM] && r[I_AUTO_INDEX]>=r[I_AUTO_COUNT]){
        r[I_AUTO_COUNT]=0;
        r[I_AUTO_INDEX]=0;
        // FromTopOfDrawPile can shuffle when the hand draw emptied Draw.
        sx_top_auto(b,b[S_MAYHEM]);
    }
    b[S_STEPS]=0;
}
D void skill_end(Battle& b) {
    Route r=inv_route(b);
    if(b[S_ACCEL])for(int j=0;j<6;++j)
        for(int k=0;k<b[S_ACCEL] && b[enemy_slot(j)] && r[I_POISON+j];++k)
            inv_bypass(b,enemy_slot(j),r[I_POISON+j]--);
    // Each instance resolves separately in play order on the third
    // end-of-turn callback. One bit per copy records its upgrade.
    int due=(b[TURN]+1)%3;
    for(int i=0;i<b[S_BOMB_T+due] && !b.dead() && b[HP];++i) {
        unsigned bits=unsigned(b[S_BOMB_BITS+32*due+i/32]);
        inv_aoe(b,40+10*((bits>>(i&31))&1));
    }
    b[S_BOMB_T+due]=0;
    for(int j=0;j<6;++j)b[S_STRANGLE+j]=0;
    if(b[S_PLANS]) r[I_RETAIN]=max(r[I_RETAIN],1);
    // Hand Trick's keyword expires even if the skill moved into a
    // different pile. Master Planner gives a separate combat-long grant.
    if(b[S_SLY]) {
        for(int j=0;j<REPLAY_RECORDS;++j)b[REPLAY_TABLE+j]&=0x7fffffff;
    }
    b[S_SLY]=0;
    b[S_MELD]=b[S_VIGOR]=b[S_WAVE]=b[S_BURST]=0;
}
D void skill_predraw(Battle& b) {
    b[S_SHIV_PLAYED]=0;
    if(b[C_INFINITE]) effect_make(b,2*N_Shiv+1,HAND,b[C_INFINITE]);
    if(b[S_NIGHT]) {s_make(b,b[S_NIGHT],3);b[S_NIGHT]=0;}
    if(b[S_GEN]) {
        Route r=inv_route(b);
        int count=inv_generate(r,b[H_ROLE],-2,min(b[S_GEN],4),I_OPTIONS);
        for(int j=0;j<count;++j) s_make(b,r[I_OPTIONS+j],1);
    }
}
D void skill_return_cards(Battle& b) {
    // Returning cards are processed after BeforeHandDraw power listeners.
    // A played card may have moved to draw (Headbutt), or been exhausted.
    for(int pile=0;pile<4;++pile) {
        int base=pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
        for(int i=b[NH+pile]-1;i>=0;--i) {
            int& c=b[base+i];
            if((type(c)==N_ThrummingHatchet || type(c)==N_Bolas) && (c&(1<<16))) {
                c&=~(1<<16);
                if(pile && b[NH]<10)b[HAND+b[NH]++]=effect_remove(b,base,NH+pile,i);
            }
        }
    }
}
D void skill_unblocked_hit(Battle& b) {
    if(b[S_GAMBIT]) { b[S_GAMBIT]=0; b[HP]=0; }
}
D void skill_calamity(Battle& b) {
    // CardFactory samples after the attack resolves, even on a finishing hit.
    for(int j=0;j<b[S_CALAMITY] && b[HP];++j) {
        int card=s_generate(b,b[H_ROLE],-1,1);
        if(card && !b.dead())s_make(b,card,1);
    }
}
D void skill_finish_survivor(Battle& b) {
    Route r=inv_route(b);
    if(b[S_AFTER] && b[HP] && !b.dead())inv_random_damage(b,r,b[S_AFTER]);
}
D void skill_after(Battle& b,int c,int e) {
    Route r=inv_route(b);
    if(b[HP] && !b.dead()) {
        if(type(c)==N_TheSun)s_make(b,2*N_Soot+1,2,DRAW);
        if(type(c)==N_MightyWeapon)s_make(b,2*Dazed+1,2,DRAW);
        skill_finish_draw(b);
        if(b[S_AFTER] && !b[H_DISCARD])inv_random_damage(b,r,b[S_AFTER]);
        for(int j=0;j<6;++j)if(b[enemy_slot(j)] && b[S_STRANGLE+j])
            inv_bypass(b,enemy_slot(j),b[S_STRANGLE+j]);
        if(type(c)==N_Strangle && b[e]) b[S_STRANGLE+fx_slot(e)]+=2+upgraded(c);
        if(type(c)==N_MadScience && ((c>>16)&15)==3 && b[e] && !inv_artifact(b,fx_slot(e)))
            b[S_STRANGLE+fx_slot(e)]+=6;
        if(type(c)==N_Fisticuffs)effect_block(b,c,b[S_PENDING_DAMAGE]);
        if(type(c)==N_Omnislice) {
            // Same AttackContext and cap-only splash as RainShot.
            int splash=b[S_PENDING_DAMAGE];
            b[SX_SPLASH]=splash;
            for(int j=0;j<6 && splash;++j) {
                int other=enemy_slot(j);
                if(other!=e && b[other])b.hit(other,splash,0);
            }
            b[SX_SPLASH]=0;
        }
        if(type(c)==N_PanicButton)b[S_NO_BLOCK]=2;
        if(type(c)==N_TheGambit && !inv_debuff(b,0,1))b[S_GAMBIT]=1;
    }
    if(played_kind(c)==1 && !b[C_PROMPT])skill_calamity(b);
}
D void skill_hit(Battle& b,int e,int damage,int loss) {
    if(b[SP_ARROW_SHOT])b[SP_LAST_DAMAGE]=positive(damage);
    b[S_PENDING_DAMAGE]=damage;
    if(loss && b[C_ENVENOM] && b[e])effect_poison(b,e,b[C_ENVENOM]);
}
D int skill_block_multiplier(Battle& b) {return 1<<min(10,b[S_MELD]);}
D int skill_block(Battle& b,int c,int value) {
    return b[S_NO_BLOCK]?0:(value+(type(c)==DefendIronclad?b[S_FASTEN]:0))*(1<<min(10,b[S_MELD]));
}
D bool skill_targets_one(Battle& b,int t) {
    return t==N_Shiv?!b[S_FAN]:targeted(t);
}
// Count all Shivs this turn, even those played before Phantom Blades.
D int skill_shiv_bonus(Battle& b) {
    int bonus=b[S_SHIV_PLAYED]?0:b[S_PHANTOM];
    b[S_SHIV_PLAYED]=1;
    return bonus;
}
D bool phantom_retain(Battle& b,int c) {
    return type(c)==N_Shiv && b[S_PHANTOM]>0;
}
D bool skill_double_damage(Battle& b) {return b[S_VIGOR]>0;}
D int skill_damage(Battle& b,int e,int value) {
    if(b[S_TRACK] && b[e+WEAK])value+=value*b[S_TRACK]/100;
    return value;
}
D void skill_disposition(Battle& b,int& c) {
    if(type(c)==N_ThrummingHatchet || type(c)==N_Bolas) c|=1<<16;
    if(type(c)==N_UpMySleeve)c+=65536;
    if(b[S_MASTER] && played_kind(c)==2)c|=1<<22;
}
D void skill_peak(Battle& b,int c,int e,int& dmg,int& block,int& repeats,int& extra,int& vuln,
                   int& weak,int& self,bool& power,bool& exhaust,bool& aoe,int spend) {
    int t=type(c),u=upgraded(c);
    Route r=inv_route(b);
    switch(t) {
    // SKILL DISPATCH
    case N_Accelerant:b[S_ACCEL]+=1+u;break;
    case N_Anticipate:r[I_DEX]+=2+2*u;r[I_TMP_DEX]+=2+2*u;break;
    case N_Assassinate:dmg=10+3*u;vuln=1+u;break;
    case N_BladeOfInk:s_make(b,(2*N_Shiv+1)|(1<<16),2+u);break;
    case N_Blur:block=5+3*u;++b[S_BLUR];break;
    case N_BubbleBubble:if(r[I_POISON+fx_slot(e)])effect_poison(b,e,9+3*u);break;
    case N_BulletTime:
        for(int i=0;i<b[NH];++i) if(card_index[type(b[HAND+i])].cost!=-2)b[HAND+i]|=1<<24;
        b[NO_DRAW]=1;break;
    case N_Burst:b[S_BURST]+=1+u;break;
    case N_CorrosiveWave:b[S_WAVE]+=2+u;break;
    case N_EchoingSlash:{
        int strikes=1;
        for(int i=0;i<strikes && i<24 && !b.dead();++i) {
            int mask=effect_live(b);
            for(int j=0;j<6;++j)if(mask&(1<<j)){
                int dst=enemy_slot(j);b.hit(dst,10+3*u,b[SHRINK]);strikes+=!b[dst];
            }
        }
        break;
    }
    case N_Expose:
        b[e+SHIELD]=0;
        if(b[ENCOUNTER]>=20)b[FX_ART+fx_slot(e)]=0;
        else b[X_ARTIFACT]=0;
        vuln=2+u;break;
    case N_FanOfKnives:++b[S_FAN];s_make(b,2*N_Shiv+1,4+u);break;
    case N_FlickFlack:dmg=7+2*u;break;
    case N_HandTrick:block=7+3*u;s_offer(b,S_MARK_SLY,c);break;
    case N_HiddenDaggers:s_offer(b,S_HIDDEN,c,2);break;
    case N_MasterPlanner:++b[S_MASTER];break;
    case N_MementoMori:{
        int victim=-1;
        for(int j=0;j<6;++j)if(ext_target(b,enemy_slot(j)) && (victim<0 || b[enemy_slot(j)]<b[victim])) victim=enemy_slot(j);
        if(victim>=0)b.hit(victim,19+4*u,b[SHRINK]);break;
    }
    case N_Mirage:for(int j=0;j<6;++j)if(b[enemy_slot(j)])block+=r[I_POISON+j];break;
    case N_Nightmare:s_offer(b,S_COPY,c);break;
    case N_Outbreak:for(int j=0;j<6;++j) {
        int dst=enemy_slot(j);
        if(!b[dst])continue;
        effect_poison(b,dst,9+3*u);
        for(int k=0;k<1+b[S_ACCEL] && b[dst] && r[I_POISON+j];++k)inv_bypass(b,dst,r[I_POISON+j]--);
    } break;
    case N_PhantomBlades:b[S_PHANTOM]+=8+3*u;break;
    case N_Pinpoint:dmg=15+4*u;break;
    case N_Reflex:extra=2+u;break;
    case N_Ricochet:effect_random_attack(b,3,4+u);break;
    case N_SerpentForm:b[S_SERPENT]+=4+2*u;break;
    case N_ShadowStep:while(b[NH]) {b[DISCARD+b[NS]++]=effect_remove(b,HAND,NH,0);inv_discard(b);}
        ++b[S_NEXT_DAMAGE];break;
    case N_Shadowmeld:++b[S_MELD];break;
    case N_Speedster:b[S_SPEED]+=3;break;
    case N_Strangle:dmg=8+2*u;break;
    case N_Suppress:dmg=11+6*u;weak=3+2*u;break;
    case N_Tactician:b[ENERGY]+=1+u;break;
    case N_ToolsOfTheTrade:++b[S_TOOLS];break;
    case N_Tracking:b[S_TRACK]+=50;break;
    case N_Untouchable:block=6+3*u;break;
    case N_UpMySleeve:s_make(b,2*N_Shiv+1,3+u);break;
    case N_WellLaidPlans:++b[S_PLANS];break;
    case N_Alchemize:{int slot=r.free_slot(); if(slot>=0)r[slot]=inv_potion(r,false);break;}
    case N_Anointed:{
        // TakeRandom consumes one child seed even for an empty candidate list.
        Rng random; random.init(r.next_stream(R_COMBAT_CARD_SELECTION));
        PileWork indices{b};
        int n=0;
        for(int i=0;i<b[ND];++i)
            if(card_grade(type(b[DRAW+b[TOP]+i]))==2) indices[n++]=i;
        for(int i=n-1;i>0;--i) {
            int j=random.index(i+1),tmp=indices[j];indices[j]=indices[i];indices[i]=tmp;
        }
        int take=min(10-b[NH],n);
        for(int i=0;i<take;++i) {
            b[HAND+b[NH]++]=effect_remove(b,DRAW+b[TOP],ND,indices[i]);
            for(int j=i+1;j<take;++j)indices[j]-=indices[j]>indices[i];
        }
        break;
    }
    case N_Automation:++b[S_AUTOMATE];break;
    case N_Bolas:dmg=3+u;break;
    case N_Calamity:++b[S_CALAMITY];break;
    case N_Discovery: case N_Abundance:{
        int count=inv_generate(r,b[H_ROLE],t==N_Abundance?3:0,3,I_OPTIONS);
        for(int j=0;j<count;++j)b[S_CACHE+j]=r[I_OPTIONS+j]+int(t==N_Abundance);
        if(count) s_offer(b,S_DISCOVER,c);break;
    }
    case N_Equilibrium:block=13+3*u;++r[I_RETAIN];break;
    case N_Fasten:b[S_FASTEN]+=4+2*u;break;
    case N_Fisticuffs:dmg=7+2*u;break;
    case N_JackOfAllTrades:case N_TheHierophant:
        {int count=inv_generate(r,6,t==N_JackOfAllTrades?-3:0,(t==N_TheHierophant?3:1)+u,1016);
        for(int j=0;j<count;++j)s_make(b,r[1016+j],1);}break;
    case N_Mayhem:++b[S_MAYHEM];break;
    case N_MyShinies:dmg=2+u;repeats=1+r[R_GOLD]/25;break;
    case N_Omnislice:dmg=8+3*u;break;
    case N_PanicButton:block=30+10*u;break;
    case N_PrepTime:b[S_PREP]+=4+2*u;break;
    case N_Prolong:b[C_NEXT_BLOCK]+=b[BLOCK];break;
    case N_Purity:s_offer(b,S_PURIFY,c,3+2*u);break;
    case N_Rend: {
        // Count distinct non-temporary debuff powers, including Slow
        // and negative Strength. Impaled and Skittish are not debuffs.
        int j=fx_slot(e);
        int count=(b[e+EXPOSED]>0)+(b[e+WEAK]>0)+(b[e+POWER]<0)+
            (r[I_POISON+j]>0)+(r[I_DOOM+j]>0)+(b[e+KIND]==M_BygoneEffigy)+
            (b[e+KIND]==M_TerrorEel && b[FX_STATUS+j]>0)+(b[NC_SIC+j]>0)+
            (b[SP_CONQUEROR+j]>0)+(b[SP_DISLIKE+j]>0)+(b[S_STRANGLE+j]>0);
        dmg=10+2*u+(5+3*u)*count;break;
    }
    case N_Restlessness:if(!b[NH]){b[ENERGY]+=2+u;extra=2+u;}break;
    case N_RollingBoulder:b[S_ROLL]+=5+5*u;break;
    case N_Salvo:dmg=10+4*u;++r[I_RETAIN];break;
    case N_SecretTechnique:s_offer(b,S_FETCH_S,c);break;
    case N_SecretWeapon:s_offer(b,S_FETCH_A,c);break;
    case N_TheBomb:{
        int slot=b[TURN]%3,i=b[S_BOMB_T+slot];
        if(i>=1024){b[X_CAPACITY]=70000+__LINE__;break;}
        int& bits=b[S_BOMB_BITS+32*slot+i/32];
        if(!(i&31))bits=0;
        bits|=int(unsigned(u)<<(i&31));++b[S_BOMB_T+slot];break;
    }
    case N_TheGambit:block=50+25*u;break;
    case N_ThinkingAhead:b.draw(2);s_offer(b,S_AHEAD,c);break;
    case N_ThrummingHatchet:dmg=11+3*u;break;
    case N_BrightestFlame:b[ENERGY]+=2+u;extra=2+u;r[R_MAXHP]=max(1,r[R_MAXHP]-2);b[HP]=min(b[HP],r[R_MAXHP]);break;
    case N_Debris:break;
    case N_DingyDagger:{int level=dagger_level(c);dmg=7+3*level+level*(level+1)/2;break;}
    case N_Distraction:if(inv_generate(r,b[H_ROLE],2,1,I_OPTIONS))s_make(b,r[I_OPTIONS]|(1<<24),1);break;
    case N_DualWield:s_offer(b,S_DUAL,c);break;
    case N_Enlightenment:for(int i=0;i<b[NH];++i) if(b.price(b[HAND+i])>1 && card_index[type(b[HAND+i])].cost!=-2)
        b[HAND+i]|=u?(1<<23):(2<<24);break;
    case N_FeedingFrenzy:b[STR]+=5+2*u;r[I_TMP_STR]+=5+2*u;break;
    case N_GodByrd:b[S_GOD]+=30+10*u;break;
    case N_HelloWorld:++b[S_GEN];break;
    case N_Judgement:if(b[e]<=30+10*u)inv_bypass(b,e,b[e]);break;
    case N_Luminesce:b[ENERGY]+=2+u;break;
    case N_Metamorphosis:
        // GetForCombat samples with replacement, unlike GetDistinctForCombat.
        for(int j=0;j<3+2*u;++j) {
            int k=b[H_ROLE]*16+1, size=0;
            for(int q=pool_boundary[k];q<pool_boundary[k+1];++q)size+=!ng_block[pool_id[q]];
            if (!size) break;
            int rank=r.roll_stream(R_COMBAT_CARD_GENERATION,size);
            for(int q=pool_boundary[k];q<pool_boundary[k+1];++q) {
                int id=pool_id[q];
                if(ng_block[id] || rank--)continue;
                if(!card_enabled(id)){r.unsupported(3,id);return;}
                s_make(b,(2*id+1)|I_FREE,1,DRAW);
                break;
            }
        } break;
    case N_MightyShield:block=20+5*u;s_make(b,2*Dazed+1,3,DRAW);break;
    case N_MightyWeapon:dmg=25+5*u;break;
    case N_MinionSacrifice:block=7+3*u;break;
    case N_MinionStrike:dmg=6+3*u;extra=1;break;
    case N_Relax:block=16+2*u;b[C_DRAW_NEXT]+=2+u;b[C_ENERGY_NEXT]+=2+u;break;
    case N_Soot:break;
    case N_Stack:block=b[NS]+3*u;break;
    case N_Temperance:block=20+5*u;break;
    case N_TheEmperor:b[ENERGY]+=3+u;break;
    case N_TheHangedMan:self=6-3*u;r[I_EXTRA_TURN]++;break;
    case N_TheHermit:s_offer(b,S_HERMIT,c);break;
    case N_TheHighPriestess:extra=4+u;break;
    case N_TheMoon:s_make(b,2*N_Shiv+1+u,10-b[NH]);break;
    case N_TheSun:extra=2+u;b[ENERGY]+=2+u;break;
    case N_MadScience:{
        int rider=(c>>16)&15;
        if(rider<=3){dmg=12;repeats=rider==2?3:1;
            if(rider==1)vuln=weak=2;
        } else if(rider<=6){
            block=8;
            if(rider==4)b[ENERGY]+=2;
            if(rider==5)extra=3;
            if(rider==6 && inv_generate(r,b[H_ROLE],0,1,I_OPTIONS))s_make(b,r[I_OPTIONS]|(1<<24),1);
        } else {
            power=true;
            if(rider==7){b[STR]+=2;r[I_DEX]+=2;}
            if(rider==8)++b[S_VITAL];
            if(rider==9)++r[936];
        }break;
    }
    case N_TheWorld:{
        Rng random;random.init(r.next_stream(R_COMBAT_CARD_SELECTION));
        PileWork indices{b};
        for(int j=0;j<b[NS];++j)indices[j]=j;
        for(int j=b[NS]-1;j>0;--j){int k=random.index(j+1),v=indices[k];indices[k]=indices[j];indices[j]=v;}
        int count=min(min(10-b[NH],5+2*u),b[NS]);
        for(int j=0;j<count;++j){
            b[HAND+b[NH]++]=effect_remove(b,DISCARD,NS,indices[j]);
            for(int k=j+1;k<count;++k)indices[k]-=indices[k]>indices[j];}
        break;
    }
    case N_WheelOfFortune:
        while(b[NH]){b[DISCARD+b[NS]++]=effect_remove(b,HAND,NH,0);inv_discard(b);}extra=7+2*u;break;
    case N_Wish:s_offer(b,S_FETCH_ANY,c);break;
    // END SKILL
    default:r.unsupported(3,t);break;
    }
}
