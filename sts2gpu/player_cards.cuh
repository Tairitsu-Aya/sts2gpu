// Combat-local fields. Each generated blade generation stores the forge total
// at its creation. Older blades in Exhaust keep all later increments.
enum SpecialField {
    SP_FORGED=640, SP_GENERATIONS, SP_FURNACE, SP_SEEK, SP_PARRY, SP_SAGE, SP_ENERGY,
    SP_STARS, SP_DRAW, SP_BLUEDOT, SP_BLUEDOT_PAID, SP_GENESIS, SP_HOLE, SP_CHILD,
    SP_THRONE, SP_SKILLS, SP_GAINED, SP_ARROWS, SP_AWAY, SP_MELODY, SP_FIRST,
    SP_ARCHERY, SP_SERRATED, SP_EXPLOSIVE, SP_HONING, SP_QUIETUS, SP_YAH, SP_TUNE,
    SP_LULLABY, SP_SONG, SP_VIOLENT, SP_SADNESS, SP_MONOLOGUE, SP_TEMP_STR,
    SP_PREV_STARS, SP_CURRENT, SP_ARROW_SHOT, SP_ARSENAL, SP_LAST_DAMAGE,
    SP_HITS=680, SP_CONQUEROR=686, SP_ATTACHED=692, SP_REMAIN=698, SP_DISLIKE=704,
    SP_BIRTH=710, SP_LAST=740, SP_STAR_X=953, SP_STAR_SPENT=954
};
static_assert(SP_STAR_SPENT==954,"player_cards slots 953..954");

// The upper six rows belong to the native host's end-turn and free-card
// controls. Candidate bindings are storage coordinates, never exposed to the
// policy. Only ordered public names and upgrades are copied into observations.
enum SpecialExtras {
    SX_PENDING=1024,SX_ORIGIN,SX_SPLASH,SX_N,SX_LEFT,SX_PILE,SX_DEFER,SX_PLAY3,
    SX_KEEP,SX_PILLAR,SX_HIDDEN,SX_CADENCE,SX_ECSTASY,SX_ENCORE,SX_ENNUI,
    SX_GAZE,SX_LOST,SX_MYTHIC,SX_SPECTRUM,SX_BLUNT,SX_ALL_WELL,SX_SADNESS,
    SX_SIMPLE,SX_SHOW,SX_VOID,SX_THORNS,SX_TYRANNY,SX_ROYALTIES,SX_ORBIT0,
    SX_ORBIT1,SX_ORBIT2,SX_ORBIT3,SX_FOREGONE,SX_GAZE_FLAG,SX_SOURCE,
    SX_AUTO,SX_LASTPLAY,SX_KIVERSE=1061,SX_REFLECT,SX_OPTIONS=1084,
    SX_END_STAGE=1147,SX_FORCE_END=1148,SX_FREE=1149,SX_DEFER_DRAW=1150
};
enum SpecialTarget { CH_HAND=1, CH_DRAW, CH_DISCARD, CH_GENERATED };
D void sp_generate(Battle&,int);
D void sp_victims(Battle&,int,bool);
D int sp_pile(Battle&,int);
D int sp_melody(int);
D int special_melody(int t) { return sp_melody(t); }
D bool sp_shoot_tag(int t) {
    switch(t) {
        case N_FoolishShot:case N_BlossomShot:case N_DivineShot:case N_HeavyShot:
        case N_HobblingShot:case N_MelodicShot:case N_QuickShot:case N_RainShot:
        case N_RepeatShot:case N_SkyShot:case N_TrickShot:case N_TwinShot:case N_TheShot:
            return true;
        default:return false;
    }
}
D void sp_unlock_arrow(Battle& b,int c) {
    if(!b[SP_ARROWS] && sp_shoot_tag(type(c))) b[SP_ARROWS]=1;
}
D int sx_remove(Battle& b,int pile,int i) {
    int start=sp_pile(b,pile);
    int c=b[start+i];
    for(int j=i+1;j<b[NH+pile];++j) b[start+j-1]=b[start+j];
    --b[NH+pile];
    if(!pile) b[X_BOUND]=(b[X_BOUND]&((1<<i)-1))|((b[X_BOUND]>>(i+1))<<i);
    return c;
}
D void sx_hand(Battle& b,int c) {
    sp_unlock_arrow(b,c);
    if(b[NH]<10) b[HAND+b[NH]++]=c;
    else b[DISCARD+b[NS]++]=c;
}
D void sx_top(Battle& b,int c) {
    sp_unlock_arrow(b,c);
    if(b[TOP]) --b[TOP];
    else for(int j=b[ND];j>0;--j) b[DRAW+j]=b[DRAW+j-1];
    b[DRAW+b[TOP]]=c; ++b[ND];
}
// Ki Chant restores the very same physical cards after shuffling the
// combined piles. Equal Strikes from discard are not interchangeable with
// the Strikes that were already in draw for this operation.
B_SLOW void sx_partial_shuffle(Battle& b) {
    int old=b[ND],top[4],pos[4];
    if(old+b[NS]>PILE_CAP){b[X_CAPACITY]=40000+__LINE__;return;}
    int original=b[NS];
    for(int k=0;k<old;++k)b[DISCARD+b[NS]++]=top[k]=b[DRAW+b[TOP]+k];
    // List.Sort is unstable above 16 items. Sort an index permutation
    // with the same comparison and pivot rules as the actual shuffle.
    if(old) {
        PileWork order{b};
        for(int j=0;j<b[NS];++j)order[j]=j;
        sort_models(b[NS],[&](int j)->int&{return order[j];},
                    [&](int j){return b[DISCARD+j];},b[X_CHAINS]!=0,&b);
        for(int j=0;j<b[NS];++j)if(order[j]>=original)pos[order[j]-original]=j;
    }
    // Track the permutation on a copy. Only Battle::shuffle commits the RNG.
    if(old) {
        Rng parent,child;
        parent.load(b.rng+b.n,b.n);
        child.init(parent.next());
        for(int i=b[NS]-1;i>0;--i) {
            int j=child.index(i+1);
            for(int k=0;k<old;++k)
                pos[k]=pos[k]==i?j:pos[k]==j?i:pos[k];
        }
    }
    b[ND]=0;b.shuffle(false);
    for(int k=old-1;k>=0;--k) {
        int slot=pos[k];
        if(slot>=b[ND] || b[DRAW+b[TOP]+slot]!=top[k]) {
            // A shuffle hook can move or remove a card.
            slot=old-1-k;
            while(slot<b[ND] && b[DRAW+b[TOP]+slot]!=top[k])++slot;
            if(slot>=b[ND])continue;
        }
        sx_top(b,sx_remove(b,1,slot));
        for(int j=0;j<k;++j)pos[j]+=pos[j]<slot;
    }
}
D void sx_auto(Battle& b,int card) {
    if(b[912]>=96) { b[X_CAPACITY]=40000+__LINE__; return; }
    b[AUTOPLAY_CARDS+b[912]++]=card;
}
D void sx_top_auto(Battle& b,int count) {
    int old=b[912];
    for(int i=0;i<min(count,CAP);++i) {
        if(!b[ND] && b[NS]) b.shuffle(false);
        if(!b[ND]) break;
        sx_auto(b,b[DRAW+b[TOP]++]); --b[ND];
    }
    for(int i=old,j=b[912]-1;i<j;++i,--j) {
        int tmp=b[AUTOPLAY_CARDS+i]; b[AUTOPLAY_CARDS+i]=b[AUTOPLAY_CARDS+j]; b[AUTOPLAY_CARDS+j]=tmp;
    }
}
D int& sx_binding(Battle& b,int j) {
    if(j<61)return b[SX_OPTIONS+j];
    return b.cold(5,j-61);
}
D int sx_slot(Battle& b,int j) {
    return b[SX_PILE]==CH_DISCARD?j:sx_binding(b,j);
}
D int sx_code(Battle& b,int j) {
    int pile=b[SX_PILE];
    int item=sx_slot(b,j);
    return pile==CH_GENERATED?item:b[sp_pile(b,pile-1)+item];
}
D int sx_sort_key(int c) {
    return (card_grade(type(c))+1)*100000000+sort_key(c);
}
D int sx_sort_key(Battle& b,int c) {
    int k=sort_key(c);
#ifdef NATIVE_INVENTORY
    if(type(c)!=N_DingyDagger) k=(k&~65535)|inv_sort_suffix(b,c);
#endif
    return (card_grade(type(c))+1)*100000000+k;
}
D u64 paged_choices(int n,int page) {
    int start=page*61;
    int count=min(61,positive(n-start));
    return ((2ULL<<count)-2ULL) | (u64(start>0)<<62) | (u64(start+count<n)<<63);
}
D u64 special_mask(Battle& b) {
    return paged_choices(b[SX_N],b[SX_PAGE]) | u64(b[SX_PENDING]==N_Quasar || b[SX_PENDING]==N_Guards);
}
D void special_selection_features(Battle& b,float* features) {
    features[32]=b[SX_PENDING]/800.f; features[33]=b[SX_LEFT]/10.f;
    int start=b[SX_PAGE]*61;
    for(int i=0;i<61;++i) features[34+i]=start+i<b[SX_N]?(sx_code(b,start+i)&2047)/1600.f:0;
    if(b[SX_N]>61)features[95]=b[SX_PAGE]/268.f;
}
D void special_turn(Battle&);
D void special_choose(Battle& b,int a) {
    if(a>=62){b[SX_PAGE]+=a==62?-1:1;return;}
    int t=b[SX_PENDING], u=upgraded(b[SX_ORIGIN]), idx=61*b[SX_PAGE]+a-1;
    if(a) {
        int slot=sx_slot(b,idx), c=sx_code(b,idx);
        bool removed=false;
        switch(t) {
            case N_Quasar: sp_generate(b,c); break;
            case N_Guards:b[HAND+slot]=2*N_MinionSacrifice+1+u;inv_generated(b,b[HAND+slot],true);break;
            case N_Begone:case N_Florescence:
                b[HAND+slot]=2*(t==N_Begone?N_MinionStrike:N_TheShot)+1+u;
                inv_generated(b,b[HAND+slot],true);break;
            case N_Charge:b[DRAW+b[TOP]+slot]=2*N_MinionDiveBomb+1+u;inv_generated(b,b[DRAW+b[TOP]+slot],true);break;
            case N_DecisionsDecisions:
                b[SX_PLAY3]=sx_remove(b,0,slot);break;
            case N_HeirloomHammer: sp_generate(b,c);break;
            case N_Glimmer:case N_PhotonCut: sx_top(b,sx_remove(b,0,slot));break;
            case N_WahKi:case N_CosmicIndifference: sx_top(b,sx_remove(b,2,slot)); break;
            case N_Tyranny:{
                int ex=sx_remove(b,0,slot);
                b[EXHAUST+b[NX]++]=ex;sp_unlock_arrow(b,ex);inv_fire_exhaust(b,1); removed=true; break;
            }
            case N_ForegoneConclusion:case N_LockedIn:case N_KiChant:
                sx_hand(b,sx_remove(b,1,slot));removed=true;
                if(t==N_KiChant) {
                    int rest=b[SX_N]-1;
                    for(int i=0;i<rest && b[ND];++i) {
                        int d=sx_remove(b,1,0);
                        b[DISCARD+b[NS]++]=d; sp_unlock_arrow(b,d);
                        inv_discard(b);
                    }
                }
                break;
        }
        if(b[SX_LEFT]>1 && b[SX_PILE]!=CH_DISCARD) {
            for(int i=0;i<b[SX_N];++i) if(removed && sx_binding(b,i)>slot) --sx_binding(b,i);
            for(int i=idx+1;i<b[SX_N];++i) sx_binding(b,i-1)=sx_binding(b,i);
        }
        --b[SX_N];
        if(b[SX_PAGE] && 61*b[SX_PAGE]>=b[SX_N])--b[SX_PAGE];
    }
    if(a && --b[SX_LEFT]>0 && b[SX_N]) return;
    b[SX_PENDING]=0;
    if(b[SX_DEFER]) {
        // Resolve the result pile from the played card before Razor
        // Tooth upgrades it. Locked In loses Exhaust on upgrade.
        int played=b[SX_DEFER]; b[SX_DEFER]=0;
        Route r=inv_route(b);
        bool exhausted=effect_exhaust(b,played,effect_kw(played)&1) || (r[I_REPLAY]&2);
        int card=inv_deferred_card(b,played);
        inv_finish_attack_selection(b,card);
        // Violent Chord is an AfterCardPlayed hook. Do not spend its
        // target roll until the last pending selection has resolved.
        if((b[SP_FIRST]&1) && b[SP_VIOLENT] && !b.dead() && b[HP]) {
            inv_random_damage(b,r,b[SP_VIOLENT]);
        }
        if(!r[I_DELAYED] && !orb_feral_take(b,card)) {
            if(exhausted) {
                b[EXHAUST+b[NX]++]=card; inv_exhausts(b,r,1);
            } else final_discard(b,card);
        }
        if(played_kind(card)==1) skill_calamity(b);
        if(inv_finish_deferred_play(b)) effect_finish_deferred(b,card);
        if(!(b[FX_CURRENT_CARD]>>16)) ext_after_card_played(b,card);
        if(!b[SX_DEFER_DRAW]) inv_try_top(b);
    }
    if(b[SX_DEFER_DRAW]) {
        int n=b[SX_DEFER_DRAW]; b[SX_DEFER_DRAW]=0;
        b.draw(n,true);
    }
}
// CardPoolFilters.IsVisuallyColorless includes event exceptions and all tokens.
D bool sx_colorless(int t) {
    if(card_role(t)==6) return true;
    switch(t) {
        case N_Abundance: case N_Apotheosis: case N_Apparition: case N_BrightestFlame:
        case N_ByrdSwoop: case N_DingyDagger: case N_Enlightenment: case N_Exterminate:
        case N_FeedingFrenzy: case N_GodByrd: case N_MadScience: case N_Maul:
        case N_Metamorphosis: case N_MightyShield: case N_MightyWeapon: case N_NeowsFury:
        case N_Peck: case N_Relax: case N_Squash: case N_ToricToughness:
        case N_Wish: case N_Whistle: case N_Death: case N_GiantRock:
        case N_Fuel: case N_Judgement: case N_Joy: case N_Justice:
        case N_Luminesce: case N_MinionStrike: case N_MinionSacrifice: case N_MinionDiveBomb:
        case N_Shiv: case N_SovereignBlade: case N_Soul: case N_Strength:
        case N_SweepingGaze: case N_Temperance: case N_TheChariot: case N_TheHermit:
        case N_TheMoon: case N_TheHangedMan: case N_TheMagician: case N_TheLovers:
        case N_TheFool: case N_TheEmpress: case N_TheHighPriestess: case N_TheEmperor:
        case N_TheHierophant: case N_TheDevil: case N_TheTower: case N_TheSun:
        case N_TheWorld: case N_TheStar: case N_TheShot: case N_WheelOfFortune:

            return true;
        default:return false;
    }
}
D void sx_offer(Battle& b,int t,int c,int pile,int n=1,int limit=PILE_CAP) {
    if(!b[HP] || b.dead()) return;
    b[SX_ORIGIN]=c; b[SX_PILE]=pile;
    b[SX_PAGE]=0;
    // Both discard retrieval actions accept any one card in public pile
    // order. No auxiliary permutation or 61-candidate limit is necessary.
    if(pile==CH_DISCARD)b[SX_N]=min(limit,b[NS]);
    else if(pile!=CH_GENERATED) {
        int start=sp_pile(b,pile-1),count=0;
        for(int i=0;i<min(limit,b[NH+pile-1]);++i) {
            int card=b[start+i],type_id=type(card);
            if(t==N_DecisionsDecisions && card_kind(type_id)!=2) continue;
            if(t==N_HeirloomHammer && !sx_colorless(type_id)) continue;
            if(t==N_LockedIn && !sp_shoot_tag(type_id)) continue;
            if(count==PILE_CAP) { b[X_CAPACITY]=40000+__LINE__;return; }
            int j=count++;
            // FromCombatPile preserves the physical order for a mandatory
            // whole-pile take. Only a selectable subset is sorted.
            if(pile==CH_DRAW && min(limit,b[ND])>n) {
                int key=sx_sort_key(b,card);
                while(j>0 && sx_sort_key(b,b[start+sx_binding(b,j-1)])>key) {
                    sx_binding(b,j)=sx_binding(b,j-1);--j;
                }
            }
            sx_binding(b,j)=i;
        }
        b[SX_N]=count;
    }
    if(!b[SX_N]) return;
    b[SX_LEFT]=min(b[SX_N],n); b[SX_PENDING]=t;
    if(t!=N_Quasar && t!=N_Guards && b[SX_N]<=n) {
        for(int i=0;i<n && b[SX_PENDING];++i) special_choose(b,1);
    } else if(c) b[SX_DEFER]=c;
}

D void sx_sample(Battle& b,int c,int count,bool shoot=false) {
    Route r=inv_route(b);
    int ids[128],n=0;
    if(shoot) {
        int pool[]={N_BlossomShot,N_HeavyShot,N_HobblingShot,N_MelodicShot,N_QuickShot,
                    N_RainShot,N_TwinShot,N_RepeatShot,N_SkyShot,N_TrickShot};
        for(int id:pool) ids[n++]=id;
    } else {
        // The unmodified content registry enumerates colorless types by name.
        for(int id=85;id<int(sizeof(card_index)/sizeof(CardMeta)) && n<128;++id)
            if(card_role(id)==6 && card_grade(id)>=0 && !ng_block[id]) ids[n++]=id;
    }
    if(!n) {r.unsupported(3,type(c));return;}
    Rng sample; sample.init(r.next_stream(R_COMBAT_CARD_GENERATION));
    for(int i=n-1;i>0;--i) {
        int k=sample.index(i+1),tmp=ids[k];ids[k]=ids[i];ids[i]=tmp;
    }
    b[SX_N]=0;
    for(int i=0;i<min(count,n);++i) {
        int id=ids[i], t=type(c);
        if(!card_enabled(id)) {r.unsupported(3,id);return;}
        int card=2*id+1+((t==N_Quasar || t==N_ManifestAuthority) && upgraded(c));
        if(shoot) card=inv_turn_free(card);
        if(t==N_Quasar) b[SX_OPTIONS+b[SX_N]++]=card;
        else sp_generate(b,card);
    }
    if(type(c)==N_Quasar) sx_offer(b,N_Quasar,c,CH_GENERATED);
}
D void special_control(Battle& b) {
    if(b[SX_KEEP] && !b[SX_PENDING] && !b[SX_DEFER_DRAW]) {
        b[SX_KEEP]=0;
        special_turn(b);
    }
    if (!b[SX_PLAY3] || b[SX_PENDING] || b.pending_discard() || !b[HP] || b.dead()) return;
    int c=b[SX_PLAY3]; b[SX_PLAY3]=0;
    Route r=inv_route(b);
    bool veto=(b[SX_BLUNT] && !b[SX_ENCORE]) || !ext_playable(b,c) ||
              (b[RINGING] && b[PLAYED]) || (b[X_SLOTH] && b[PLAYED]>=3) ||
              (type(c)==N_GrandFinale && b[ND]) ||
              ((r[R_ACT2_CHOSEN]==200 || r[R_ACT3_CHOSEN]==200) && b[PLAYED]>=6);
    if(b[PLAYED]>=3) for(int j=0;j<b[NH];++j) veto|=type(b[HAND+j])==N_Normality;
    int passes=veto?0:(b[SX_ENCORE]?min(3,b[SX_ENCORE]):3);
    int e=E0;
    if(passes && skill_targets_one(b,type(c))) {
        int n=0,actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
        for(int j=0;j<actors;++j) n+=ext_target(b,enemy_slot(j));
        if(!n) passes=0;
        else {
            int rank=r.roll_stream(R_COMBAT_TARGETS,n);
            for(int j=0;j<actors;++j) {
                e=enemy_slot(fx_order(b,j,actors));
                if(ext_target(b,e) && !rank--) break;
            }
        }
    }
    if(!passes) {
        if(effect_exhaust(b,c,effect_kw(c)&1)) {
            b[EXHAUST+b[NX]++]=inv_deferred_card(b,c);
            inv_exhausts(b,r,1);
        } else final_discard(b,inv_deferred_card(b,c));
        return;
    }
    r[I_SENTINEL]=c;
    if(card_index[type(c)].cost==-2) r[I_SKIPPED_COST]=b[ENERGY];
    inv_sequence(b,r,10,e,c,passes-1,0,false);
    r[I_SKIPPED_COST]=0;
}
D void special_drawn(Battle& b,int card) {
    if(!b[NH]) return;
    int& last=b[HAND+b[NH]-1];
    int t=type(last);
    if(t==N_KinglyPunch || t==N_KinglyKick) {
        int extra=t==N_KinglyKick?1:4+2*upgraded(last);
        if(((last>>16)&255)+extra>255) {b[X_CAPACITY]=40000+__LINE__;return;}
        last+=extra<<16;
    }
}
D void special_predraw(Battle& b) {
    if(b[SX_SPECTRUM]) sx_sample(b,2*N_SpectrumShift+1,b[SX_SPECTRUM]);
    for(int i=0;i<b[SX_SADNESS] && i<CAP;++i) sp_generate(b,2*N_Sadness+1);
    if (b[SX_MYTHIC]) {
        int tarot[]={N_Judgement,N_TheFool,N_TheHighPriestess,N_TheEmperor,N_TheEmpress,
            N_TheHangedMan,N_TheHierophant,N_TheChariot,N_Justice,N_TheMagician,N_TheMoon,N_TheTower,
            N_Strength,N_Death,N_Temperance,N_TheDevil,N_TheHermit,N_TheLovers,N_TheStar,N_TheSun,
            N_TheWorld,N_WheelOfFortune};
        Route r=inv_route(b);
        for(int i=0;i<min(CAP,b[SX_MYTHIC]);++i) {
            int id=tarot[r.roll_stream(R_COMBAT_CARD_SELECTION,22)];
            if (!card_enabled(id)) { r.unsupported(3,id);return; }
            sp_generate(b,2*id+1);
        }
    }
    for(int p=1;p<=3;++p) {
        int start=sp_pile(b,p);
        for(int i=0;i<b[NH+p] && b[NH]<10;) {
            int card=b[start+i];
            if(type(card)==N_Bounce && (card&65536)) sx_hand(b,sx_remove(b,p,i)&~65536);
            else ++i;
        }
    }
    skill_return_cards(b);
    if (b[SX_FOREGONE]) {
        if(!b[ND] && b[NS]) b.shuffle(false);
        sx_offer(b,N_ForegoneConclusion,0,CH_DRAW,b[SX_FOREGONE]);
        b[SX_FOREGONE]=0;
    }
}
D void special_victory(Battle& b,Route& r) {
    // CombatRoom.ResolveVictoryOnceAsync completes combat before
    // GenerateFor. ClearCombatForVictory removes combat powers first in
    // the pinned core. Only the interactive extension carries this power
    // into the reward hook. Other bonus rewards have separate lifetimes.
    int carried=r[R_INTERACTIVE] ? b[SX_ROYALTIES] : 0;
    b[SX_ROYALTIES]=0;
    if(carried)r[R_BONUS_GOLD]=carried;
}

D bool special_card(int t) {
    switch (t) {
        case N_Begone:
        case N_BundleOfJoy:
        case N_Charge:
        case N_CollisionCourse:
        case N_CosmicIndifference:
        case N_CrashLanding:
        case N_CrushUnder:
        case N_DecisionsDecisions:
        case N_DyingStar:
        case N_ForegoneConclusion:
        case N_Glimmer:
        case N_Glitterstream:
        case N_Guards:
        case N_GuidingStar:
        case N_HeavenlyDrill:
        case N_HeirloomHammer:
        case N_IAmInvincible:
        case N_KinglyKick:
        case N_KinglyPunch:
        case N_MakeItSo:
        case N_ManifestAuthority:
        case N_MeteorShower:
        case N_MonarchsGaze:
        case N_Orbit:
        case N_PhotonCut:
        case N_PillarOfCreation:
        case N_Quasar:
        case N_Reflect:
        case N_Resonance:
        case N_Royalties:
        case N_SpectrumShift:
        case N_Tyranny:
        case N_VoidForm:
        case N_AllIsWell:
        case N_BlotOutTheSky:
        case N_Bounce:
        case N_ChoBarbs:
        case N_ChoChorus:
        case N_Coda:
        case N_Ecstasy:
        case N_Encore:
        case N_Ennui:
        case N_Florescence:
        case N_HiddenRoots:
        case N_KiChant:
        case N_KiVerse:
        case N_LockedIn:
        case N_LostLute:
        case N_Motif:
        case N_MythicForm:
        case N_RainShot:
        case N_Rummage:
        case N_ShowOff:
        case N_Simpleton:
        case N_WahKi:
        case N_Debris:
        case N_MinionStrike:
        case N_MinionSacrifice:
        case N_SovereignBlade:
        case N_RefineBlade:
        case N_WroughtInWar:
        case N_TheSmith:
        case N_BeatIntoShape:
        case N_SummonForth:
        case N_SpoilsOfBattle:
        case N_BigBang:
        case N_Conqueror:
        case N_Bulwark:
        case N_Furnace:
        case N_SwordSage:
        case N_SeekingEdge:
        case N_Parry:
        case N_Genesis:
        case N_HiddenCache:
        case N_Glow:
        case N_Radiate:
        case N_ShiningStrike:
        case N_KnockoutBlow:
        case N_Hegemony:
        case N_LunarBlast:
        case N_ParticleWall:
        case N_Monologue:
        case N_PaleBlueDot:
        case N_BlackHole:
        case N_ChildOfTheStars:
        case N_TheSealedThrone:
        case N_CrescentSpear:
        case N_Arsenal:
        case N_NeutronAegis:
        case N_Convergence:
        case N_ArrowStab:
        case N_BlossomShot:
        case N_BowSmack:
        case N_Brace:
        case N_ChoFirm:
        case N_ChoReady:
        case N_DivineShot:
        case N_EpicRetrieval:
        case N_HeavyShot:
        case N_HobblingShot:
        case N_KiHop:
        case N_MelodicShot:
        case N_Nail:
        case N_Nock:
        case N_QuickShot:
        case N_Quiver:
        case N_Recall:
        case N_RepeatShot:
        case N_SkyShot:
        case N_TheShot:
        case N_TrickShot:
        case N_TwinShot:
        case N_Uproot:
        case N_WahHammer:
        case N_WhistlingArrows:
        case N_Wrest:
        case N_Archery:
        case N_ExplosiveArrows:
        case N_SerratedArrows:
        case N_Tune:
        case N_Yah:
        case N_Honing:
        case N_Quietus:
        case N_DislikeYou:
        case N_WahBlast:
        case N_WahSymphony:
        case N_KiWhip:
        case N_ChoKi:
        case N_ChoLimbs:
        case N_KiRest:
        case N_HarmonicShield:
        case N_RhythmStrike:
        case N_SteadyCadence:
        case N_DeepStretch:
        case N_Timber:
        case N_ViolentChord:
        case N_Lullaby:
        case N_SongPath:
        case N_Sadness:
        case N_Joy:
        case N_SorrowfulStrike:
        case N_Optimism:
        case N_Vitriol:
        case N_Jest:
        case N_BrightenUp:
        case N_MourningBlow:
        case N_PunchOfJoy:
        case N_Growth:
            return true;
        default:return false;
    }
}
D bool special_can(Battle& b,int c) {
    int t=type(c);
    if(b[SX_BLUNT] && !b[SX_ENCORE]) return false;
    return t!=N_Sadness && (b.free_play() || inv_star_free(c) || b[H_STARS]>=card_index[t].stars);
}
D int special_local_cost(Battle& b,int c,int raw) {
    if(type(c)==N_KinglyKick) return raw-(
#ifdef NATIVE_NECRO
        nc_enlightened(b,c)?min((c>>16)&255,inv_ext_read(b,c,0,255)):
#endif
        ((c>>16)&255));
    return raw;
}
D int special_cost(Battle& b,int c,int raw) {
    if(type(c)==N_Coda) return positive(raw-2*__popc(b[SP_MELODY]));
    if (type(c)==N_ChoLimbs && (b[SP_MELODY]&5)) return positive(raw-2);
    return raw;
}

D int sp_melody(int t) {
    switch(t) {
        case N_WahKi:return 5;
        case N_ChoBarbs:case N_ChoChorus:return 2;
        case N_KiChant:case N_KiVerse:return 4;
        case N_WahCho:return 3;
        case N_WahChoKi:return 7;
        case N_WahSweep:case N_WahTouch:case N_WahHammer:case N_WahBlast:case N_WahSymphony:return 1;
        case N_ChoKi:return 6;
        case N_ChoReady:case N_ChoFirm:case N_ChoLimbs:return 2;
        case N_KiWhip:case N_KiRest:case N_KiHop:return 4;
        default:return 0;
    }
}

D int sp_pile(Battle& b,int pile) {
    return pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
}
D int sp_count(Battle& b,int mode) {
    int count=0;
    for(int p=0;p<4;++p) {
        int start=sp_pile(b,p);
        for(int j=0;j<b[NH+p];++j) {
            int t=type(b[start+j]);
            if(mode==0) count+=t==N_SovereignBlade && p!=3;
            if(mode==1) count+=card_index[t].stars>0;
            if(mode==2) count+=(sp_melody(t)&6)!=0;
        }
    }
    return count;
}
D void sp_generate(Battle& b,int card) {
    if(!b[HP] || b.dead()) return;
    if(!Extension{b}.capacity(1)) return;
    if(b[NH]<10) b[HAND+b[NH]++]=card;
    else b[DISCARD+b[NS]++]=card;
    if(type(card)==N_Sadness) { ++b[SP_SADNESS]; {Route r=inv_route(b);effect_unpowered_block(b,r,b[SX_ALL_WELL]);} }
    inv_generated(b,card);
}
D void sp_retrieve(Battle& b,int slot,int t) {
    int start=sp_pile(b,slot), remain=0;
    for(int j=0;j<b[NH+slot];++j) {
        int c=b[start+j];
        if (type(c)==t && b[NH]<10) b[HAND+b[NH]++]=c;
        else b[start+remain++]=c;
    }
    b[NH+slot]=remain;
}
D void special_forge(Battle& b,int amount) {
    if (amount<=0 || !b[HP] || b.dead()) return;
    if(!sp_count(b,0)) {
        int generation=++b[SP_GENERATIONS];
        if (generation>SP_LAST-SP_BIRTH) { b[X_CAPACITY]=40000+__LINE__; return; }
        b[SP_BIRTH+generation]=b[SP_FORGED];
        sp_generate(b,(N_SovereignBlade*2+1)|(generation<<16));
    }
    b[SP_FORGED]+=amount;
}
D void sp_gain_block(Battle& b,int c,int base,int count=1) {
    if(!b[HP] || b.dead() || base<=0) return;
    Route r=inv_route(b);
    int stretch=r[I_STRETCH],vambrace=r[I_VAMBRACE];
    for(int i=0;i<count;++i) {
        r[I_STRETCH]=stretch;
        // Vambrace remains active for all block gains from its first card.
        r[I_VAMBRACE]=vambrace;
        int value=skill_block(b,c,inv_block(b,c,base));
        b[BLOCK]+=b[ENCOUNTER]>=9?ext_block(b,value):(b[X_FRAIL]?value*3/4:value);
        effect_notify_block(b);
    }
}
D void sp_victims(Battle& b,int damage,bool unpowered) {
    if(!damage) return;
    // All victims of one attack use the same pre-death Shrink modifier.
    int mask=0,shrink=b[SHRINK],actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
    for(int j=0;j<actors;++j) {
        int slot=fx_order(b,j,actors);
        if(ext_target(b,enemy_slot(slot))) mask|=1<<slot;
    }
    for(int j=0;j<actors && b[HP];++j) {
        int slot=fx_order(b,j,actors);
        if(mask&(1<<slot)) b.hit(enemy_slot(slot),damage,shrink,unpowered);
    }
}
D void sp_arrow_view(Battle& b) {
    b[H_ARROW_TARGET]=b[H_HITS_LEFT]=0;
    if(b[SP_AWAY]<b[SP_ARROWS]) return;
    for(int j=0;j<6;++j) if(b[SP_ATTACHED+j]) {
        b[H_ARROW_TARGET]=j+1;
        b[H_HITS_LEFT]=b[SP_REMAIN+j];
        return;
    }
}
D void sp_dislodge(Battle& b,int j,int count) {
    if (!count) return;
    b[SP_ATTACHED+j]-=count;
    b[SP_AWAY]-=count;
    b[SP_REMAIN+j]=b[SP_ATTACHED+j]?3:0;
    int t=type(b[SP_CURRENT]);
    int bonus=t==N_EpicRetrieval?3+upgraded(b[SP_CURRENT]):0;
    b[ENERGY]+=(b[SP_YAH]+bonus)*count;
    for(int k=0;k<count;++k) inv_dislodged(b);
    sp_arrow_view(b);
}
D void special_after_hit(Battle& b,int e,bool unpowered) {
    int j=fx_slot(e);
    if(!unpowered && !b[H_OSTY_ATTACK]) {
        ++b[SP_HITS+j];
        if(b[SX_GAZE] && !b.dead() && (b[e] || (b[ENCOUNTER]>=20 && ext_preserve_dead(b,e))) && !inv_artifact(b,j)) {
            b[e+POWER]-=b[SX_GAZE];Route owner=inv_route(b);inv_temp_loss(b,owner,j,b[SX_GAZE],TL_GAZE);
            nc_debuff_applied(b,e);
        }
    }
    if (b[SP_ATTACHED+j]) {
        if(!b[e+LIFE]) sp_dislodge(b,j,b[SP_ATTACHED+j]);
        else if(!unpowered && --b[SP_REMAIN+j]==0) sp_dislodge(b,j,1);
    }
    if(!b[e+LIFE]) {
        b[SP_CONQUEROR+j]=b[SP_DISLIKE+j]=0;
        b[SP_HITS+j]=0;
    }
}
D int special_aim_bonus(Battle& b) { return b[SP_ARROW_SHOT]>1 ? b[SP_ARROW_SHOT]-1 : 0; }
D int special_damage(Battle& b,int e,int base,long long scale,long long denom) {
    int j=fx_slot(e), t=type(b[SP_CURRENT]);
    long long num=base, sp_denom=1;
    if (t==N_Anguish) num+=(6+2*upgraded(b[SP_CURRENT]))*b[SP_SADNESS];
    if (t==N_SovereignBlade && b[SP_CONQUEROR+j]) num*=2;
    if (b[SP_ATTACHED+j] && t==N_WahHammer) num*=2;
    if (b[SP_ARROW_SHOT]) {
        num*=max(1,b[SP_QUIETUS]);
        if(b[SP_HONING]) { num*=100+b[SP_HONING]; sp_denom*=100; }
        if(b[SP_DISLIKE+j]) { num*=100+b[SP_DISLIKE+j]; sp_denom*=100; }
    }
    if(b[SP_ATTACHED+j] && b[SP_SERRATED]) { num*=100+b[SP_SERRATED]; sp_denom*=100; }
    b[SP_LAST_DAMAGE]=int(num/sp_denom);
    return int((num*scale)/(denom*sp_denom));
}

D bool special_shoot(Battle& b,int e,int damage,int repeats,int aim_multiplier) {
    if (!b[SP_ARROWS]) b[SP_ARROWS]=1;
    if (b[SP_AWAY]>=b[SP_ARROWS] || !b[e] || repeats<1) return false;
    int j=fx_slot(e);
    sp_retrieve(b,2,N_WhistlingArrows);
    if(repeats>1 && inv_has(inv_route(b),IR_Thumbscrew))++repeats;
    b[SP_ARROW_SHOT]=1+positive(b[H_AIM])*aim_multiplier;
    for(int hit=0;hit<repeats && b[e] && b[HP];++hit) b.hit(e,damage,b[SHRINK]);
    b[H_AIM]=b[SP_QUIETUS]=b[SP_DISLIKE+j]=b[SP_ARROW_SHOT]=0;
    if(b[SX_SHOW]) {
        Route r=inv_route(b);
        int handle=0;
        for(int i=0;i<r[R_SIZE];++i) {
            int &deck=r[R_DECK+i];
            if(type(deck)!=N_ShowOff)continue;
            if(++handle>REPLAY_MAX) {b[X_CAPACITY]=40000+__LINE__;break;}
            int &pending=r.show_pending(handle);
            if(!b[e+LIFE] && fatal_allowed(b,e) && pending) {
                int bonus=((deck>>16)&255)+pending;
                if(bonus>255)b[X_CAPACITY]=40000+__LINE__;
                else deck=(deck&~(255<<16))|(bonus<<16);
            }
            pending=0;
        }
        b[SX_SHOW]=0;
    }
    // RainShot copies the first DamageResult including modifiers and overkill.
    // The splash belongs to the same AttackContext, before AfterArrowImpaled.
    if(type(b[SP_CURRENT])==N_RainShot) {
        int splash=b[SP_LAST_DAMAGE];
        b[SX_SPLASH]=splash;
        for(int k=0;k<6;++k) {
            int enemy=enemy_slot(k);
            if(enemy!=e && b[enemy]) b.hit(enemy,splash,0);
        }
        b[SX_SPLASH]=0;
    }
    // RainShot disposes its outer AttackContext after ImpaleTarget.
    // Normal shots execute a nested AttackCommand before impalement.
    bool outer=type(b[SP_CURRENT])==N_RainShot;
    if(!outer)Extension{b}.finish_attack();
    ++b[SP_AWAY];
    if (!b[SP_ATTACHED+j]++) b[SP_REMAIN+j]=3;
    if (b[SP_EXPLOSIVE]) sp_victims(b,b[SP_EXPLOSIVE],true);
    if (!b[e+LIFE]) sp_dislodge(b,j,b[SP_ATTACHED+j]);
    if(outer)Extension{b}.finish_attack();
    sp_arrow_view(b);
    return true;
}

D void special_star_potion(Battle& b) {
    b[H_STARS]+=3;
    b[SP_GAINED]+=3;
    if(b[SP_HOLE])sp_victims(b,b[SP_HOLE],true);
}
D void special_start(Battle& b) {
    b[SP_ARROWS]=int(b[H_ROLE]==5);
    b[SP_GAINED]=b[H_STARS];
}
D void sp_transform_sadness(Battle&,int,int);
D void special_turn(Battle& b) {
    if(b[SX_DEFER_DRAW]) {b[SX_KEEP]=1; return;}
    b[SX_FORCE_END]=b[SX_BLUNT]=b[SX_ENCORE]=0;
    b[SX_FREE]=b[SX_VOID];
    b[SX_REFLECT]=positive(b[SX_REFLECT]-1);
    Route r=inv_route(b);
    r[I_STRETCH]+=b[SX_HIDDEN];
    if(b[SX_ECSTASY]) sp_transform_sadness(b,2*N_Joy+1,b[SX_ECSTASY]);
    b[SP_SKILLS]=b[SP_MELODY]=b[SP_BLUEDOT_PAID]=b[SP_FIRST]=0;
    for(int j=0;j<6;++j) b[SP_HITS+j]=0;
    b[ENERGY]+=b[SP_ENERGY]; b[SP_ENERGY]=0;
    b[SP_GAINED]=b[SP_GENESIS]+b[SP_STARS];
    b[H_STARS]+=b[SP_GAINED];
    if(b[SP_STARS]) sp_victims(b,b[SP_HOLE],true);
    if(b[SP_GENESIS]) sp_victims(b,b[SP_HOLE],true);
    b[SP_STARS]=0;
    if(b[SP_DRAW]) { b.draw(b[SP_DRAW]); b[SP_DRAW]=0; }
    if(b[SX_TYRANNY]) sx_offer(b,N_Tyranny,0,CH_HAND,b[SX_TYRANNY]);
    if(b[SP_FURNACE]) special_forge(b,b[SP_FURNACE]);
    b[H_AIM]+=b[SP_ARCHERY];
}
D void special_end(Battle& b) {
    Route r=inv_route(b);
    // Stage 1 waits for the earlier red-card hooks. Stages 2 and up encode
    // the number of Simpleton plays already issued plus two.
    int played=positive(b[SX_END_STAGE]-2);
    if(b[SX_END_STAGE]<2 && b[ND] && type(b[DRAW+b[TOP]])==N_IAmInvincible) {
        sx_top_auto(b,1);inv_resume(b,r);
    }
    while(played<min(CAP,b[SX_SIMPLE]) && !b.pending_discard() && !r[I_PROMPT]) {
        int best=999999, mask=0;
        for(int i=0;i<b[NH];++i) {
            int c=b[HAND+i], t=type(c);
            if(card_index[t].kw&16) continue;
            int cost=card_index[t].cost==-2?999999:b.price(c);
            if(cost<best) {mask=0;best=cost;}
            if(cost==best) mask|=1<<i;
        }
        if(!mask) break;
        int index=r.roll_stream(R_COMBAT_CARD_SELECTION,__popc(mask));
        // Simpleton samples first, then checks whether it can autoplay.
        if(!b[HP] || b.dead()){++played;continue;}
        for(int k=0;k<index;++k) mask&=mask-1;
        ++played;
        sx_auto(b,sx_remove(b,0,__ffs(mask)-1)); inv_resume(b,r);
    }
    if(b.pending_discard() || r[I_PROMPT]) {b[SX_END_STAGE]=2+played;return;}
    b[SX_END_STAGE]=0;
    b[SP_QUIETUS]=0;
    b[STR]-=b[SP_TEMP_STR];
    b[SP_MONOLOGUE]=b[SP_TEMP_STR]=0;
}
D void special_before(Battle& b,int c,int e) {
    Route r=inv_route(b);
    int spent=inv_energy_spent(b);
    if(spent>0) {
        int old[4];
        for(int j=0;j<4;++j){old[j]=b[SX_ORBIT0+j];b[SX_ORBIT0+j]=0;}
        for(int j=0;j<4;++j) if(old[j]) {
            int paid=j+spent;
            b[ENERGY]+=old[j]*(paid/4);b[SX_ORBIT0+paid%4]+=old[j];
        }
    }
    if(b[SX_ENCORE]) { --b[SX_ENCORE]; ++b[SX_BLUNT]; }
    b[SP_CURRENT]=c;
    int t=type(c), melody=sp_melody(t);
    if(!r[I_REPLAY]) {
        if(t==N_Stardust) {
            int stars_now=b[H_STARS];
            b[SP_STAR_X]=stars_now;
            if(inv_manual_play(b) && !r[I_COPY_ACTIVE]) {
                b[SP_STAR_SPENT]=stars_now; b[H_STARS]=0;
            } else b[SP_STAR_SPENT]=0;
        } else {
            b[SP_STAR_X]=0;
            int star_cost=t>=76?card_index[t].stars:(t>=40?pool_star_cost(t):(t==H_FallingStar?2:0));
            b[SP_STAR_SPENT]=(!inv_star_free(r[I_CURRENT]) && !b.free_play() && !r[I_COPY_ACTIVE])?star_cost:0;
        }
    }
    b[SP_FIRST]=melody&~b[SP_MELODY];
    b[SP_MELODY]|=melody;
    if (!r[I_REPLAY] && b[SP_CHILD] && b[SP_STAR_SPENT]>0) effect_unpowered_block(b,r,b[SP_CHILD]*b[SP_STAR_SPENT]);
    if(b[SP_THRONE]) {
        b[H_STARS]+=b[SP_THRONE];
        b[SP_GAINED]+=b[SP_THRONE];
        if(b[SP_HOLE] && !b.dead() && b[HP]) sp_victims(b,b[SP_HOLE],true);
    }
    b[SP_PREV_STARS]=b[H_STARS];
}

D void sp_transform_sadness(Battle& b,int replace,int limit) {
    int slots[10],count=0;
    for(int i=0;i<b[NH];++i)
        if(type(b[HAND+i])==N_Sadness) slots[count++]=i;
    if(!count) return;
    Route r=inv_route(b);
    Rng child; child.init(r.next_stream(R_COMBAT_CARD_SELECTION));
    for(int i=count-1;i>0;--i) {
        int j=child.index(i+1),tmp=slots[i]; slots[i]=slots[j]; slots[j]=tmp;
    }
    for(int i=0;i<min(count,limit);++i) {
        b[HAND+slots[i]]=replace;
        inv_generated(b,replace,true);
    }
}
D void special_play(Battle& b,int c,int e,int& dmg,int& block,int& repeats,
                    int& extra,int& vuln,int& weak,int& self,bool& power,bool& exhaust,
                    bool& aoe,int spend) {
    const int t=type(c), u=upgraded(c), j=fx_slot(e);
    const int attached=b[SP_ATTACHED+j], song=b[SP_MELODY];
    Route r=inv_route(b);
    power=card_kind(t)==3;
    exhaust=((u?card_index[t].up:card_index[t].kw)&1)!=0;
    switch(t) {
        case N_Begone:case N_Florescence:sx_offer(b,t,c,CH_HAND);break;
        case N_Charge:sx_offer(b,t,c,CH_DRAW,2);break;
        case N_BundleOfJoy:sx_sample(b,c,3+u);break;
        case N_CollisionCourse:b.hit(e,10+4*u,b[SHRINK]);sp_generate(b,2*N_Debris+1);break;
        case N_CosmicIndifference:sp_gain_block(b,c,6+3*u);sx_offer(b,t,c,CH_DISCARD);break;
        case N_CrashLanding:
            sp_victims(b,21+5*u,false);
            for(int i=b[NH];i<10;++i) sp_generate(b,2*N_Debris+1);
            break;
        case N_CrushUnder:case N_DyingStar:case N_Resonance: {
            int base_loss=t==N_CrushUnder?1+u:t==N_DyingStar?9+2*u:1;
            if(t==N_Resonance) b[STR]+=1+u;
            else sp_victims(b,t==N_CrushUnder?8+u:9+2*u,false);
            for(int k=0;k<6;++k) {
                int enemy=enemy_slot(k);
                if(b[enemy] && !inv_artifact(b,k)) {
                    int loss=inv_debuff_value(b,base_loss);
                    b[enemy+POWER]-=loss;
                    if(t!=N_Resonance) inv_temp_loss(b,r,k,loss,t==N_CrushUnder?TL_CRUSH:TL_STAR);
                    nc_debuff_applied(b,enemy);
                }
            }
            break;
        }
        case N_DecisionsDecisions:b.draw(3+2*u);sx_offer(b,t,c,CH_HAND);break;
        case N_ForegoneConclusion:b[SX_FOREGONE]+=2+u;break;
        case N_Glimmer:b.draw(3+u);sx_offer(b,t,c,CH_HAND);break;
        case N_Glitterstream:{
            int next_blk=skill_block(b,c,inv_block(b,c,5+2*u));
            next_blk=b[ENCOUNTER]>=9?ext_block(b,next_blk):(b[X_FRAIL]?next_blk*3/4:next_blk);
            r[I_NEXT_BLOCK]+=next_blk;
            block=11+2*u;
            break;
        }
        case N_Guards: {
            // Guards.OnPlay in sts2-sim 0.115 (#96) selects the empty
            // subset. It still pays, triggers skill hooks, and exhausts.
            // The interactive ruleset exposes all subsets, including zero.
            if(r[R_INTERACTIVE])sx_offer(b,t,c,CH_HAND,b[NH]);
            break;
        }
        case N_GuidingStar:dmg=12+u;b[STATE_SIZE+171]+=2+u;break;
        case N_HeavenlyDrill:
            spend+=inv_x_bonus(b);
            repeats=spend>=4?2*spend:spend;dmg=8+2*u;break;
        case N_HeirloomHammer:
            b.hit(e,20+5*u,b[SHRINK]);sx_offer(b,t,c,CH_HAND);break;
        case N_IAmInvincible:block=10+3*u;break;
        case N_KinglyKick:dmg=27+8*u;break;
        case N_KinglyPunch:dmg=8+2*u+((c>>16)&255);break;
        case N_MakeItSo:dmg=6+3*u;break;
        case N_ManifestAuthority:sp_gain_block(b,c,7+u);sx_sample(b,c,1);break;
        case N_MeteorShower:dmg=14+7*u;weak=vuln=2;aoe=true;break;
        case N_MonarchsGaze:++b[SX_GAZE];break;
        case N_Orbit:++b[SX_ORBIT0]; break;
        case N_PhotonCut:
            b.hit(e,10+3*u,b[SHRINK]);b.draw(1+u);sx_offer(b,t,c,CH_HAND);break;
        case N_PillarOfCreation:b[SX_PILLAR]+=2+u;break;
        case N_Quasar:sx_sample(b,c,3);break;
        case N_Reflect:block=15+5*u;++b[SX_REFLECT];break;
        case N_Royalties:b[SX_ROYALTIES]+=30+10*u;break;
        case N_SpectrumShift:++b[SX_SPECTRUM];break;
        case N_Tyranny:++b[SX_TYRANNY];break;
        case N_VoidForm:b[SX_VOID]+=2;b[SX_FORCE_END]=1;break;
        case N_MinionStrike:dmg=6+3*u;extra=1;break;
        case N_MinionSacrifice:block=7+3*u;break;
        case N_Debris:exhaust=true;break;
        case N_AllIsWell:b[SX_ALL_WELL]+=4+2*u;break;
        case N_BlotOutTheSky:sx_sample(b,c,1,true);break;
        case N_Bounce:r[I_STRETCH]+=8+3*u;break;
        case N_ChoBarbs:block=8+2*u;r[I_THORNS]+=2+u; b[SX_THORNS]+=2+u;break;
        case N_ChoChorus:
            sp_gain_block(b,c,10+4*u);
            // Keep the parent out of Discard until the last autoplay.
            if(!r[I_IN_FLIGHT]) {
                if(b[912]>=64){b[X_CAPACITY]=40000+__LINE__;break;}
                int pos=b[912]++;
                r[I_RETURN_MASK+pos/32]|=int(1u<<(pos%32));
                b[AUTOPLAY_CARDS+pos]=c;
                r[I_IN_FLIGHT]=1;
            }
            for(int k=b[NH]-1;k>=0;--k)
                if(sp_melody(type(b[HAND+k]))&5) sx_auto(b,sx_remove(b,0,k));
            break;
        case N_Coda:dmg=45+15*u;break;
        case N_Ecstasy:++b[SX_ECSTASY];break;
        case N_Encore:++b[ENERGY];extra=2+u;break;
        case N_Ennui:b[SX_ENNUI]+=2+u;++b[SX_SADNESS];break;
        case N_HiddenRoots:b[SX_HIDDEN]+=3+u;break;
        case N_KiChant: {
            int count=3+u;
            if(b[ND]<count && b[NS])sx_partial_shuffle(b);
            sx_offer(b,t,c,CH_DRAW,1,count);break;
        }
        case N_KiVerse:b[SX_KIVERSE]+=1+u;break;
        case N_LockedIn:sx_offer(b,t,c,CH_DRAW);break;
        case N_LostLute:++b[SX_LOST];break;
        case N_Motif:++b[SX_CADENCE];break;
        case N_MythicForm:++b[SX_MYTHIC];break;
        case N_RainShot:special_shoot(b,e,12+3*u,1,1);break;
        case N_Rummage:b.draw(3+u);sp_generate(b,2*N_Sadness+1);break;
        case N_ShowOff:{
            b[H_AIM]+=5+((c>>16)&255);b[SX_SHOW]+=3+u;
            int handle=raw_type(c)>=REPLAY_FIRST?(raw_type(c)-REPLAY_FIRST)/REPLAY_FAMILIES+1:0;
            if(handle && handle<=REPLAY_MAX)r.show_pending(handle)+=3+u;
            break;
        }
        case N_Simpleton:b[SX_SIMPLE]+=1+u;break;
        case N_WahKi:
            for(int k=0;k<2+int(inv_has(r,IR_Thumbscrew)) && b[e];++k)b.hit(e,3+u,b[SHRINK]);
            sx_offer(b,t,c,CH_DISCARD);
            break;
        case N_SovereignBlade: {
            // Bit 23 is the cost override from Enlightenment+, independent of forging.
            int group=(c>>16)&127;
            if (group>SP_LAST-SP_BIRTH) { b[X_CAPACITY]=40000+__LINE__; return; }
            int base=10+b[SP_FORGED]-b[SP_BIRTH+group];
            {
                // Replays are scheduled alongside Echo Form in inv_play.
                if(b[SP_SEEK]) sp_victims(b,base,false);
                else if(b[e]) b.hit(e,base,b[SHRINK]);
                if(b[SP_PARRY]) sp_gain_block(b,c,b[SP_PARRY]);
            }
            break;
        }
        case N_RefineBlade: special_forge(b,8+4*u); ++b[SP_ENERGY]; break;
        case N_WroughtInWar:
            b.hit(e,7+2*u,b[SHRINK]); special_forge(b,7+2*u); break;
        case N_TheSmith: special_forge(b,30+10*u); break;
        case N_BeatIntoShape: {
            int amount=5+2*u, hits=b[SP_HITS+j]+1;
            b.hit(e,amount,b[SHRINK]); special_forge(b,amount*hits); break;
        }
        case N_SummonForth:
            for(int pile=1;pile<4;++pile) sp_retrieve(b,pile,N_SovereignBlade);
            special_forge(b,8+3*u); break;
        case N_SpoilsOfBattle: special_forge(b,6+3*u); extra=2; break;
        case N_BigBang: b.draw(1); ++b[H_STARS]; ++b[ENERGY]; special_forge(b,5); break;
        case N_Conqueror:
            if(!inv_artifact(b,j)) { b[SP_CONQUEROR+j]+=inv_debuff_value(b,1); nc_debuff_applied(b,e); }
            special_forge(b,3+2*u); break;
        case N_Bulwark: block=12+3*u; special_forge(b,10+3*u); break;
        case N_Furnace: b[SP_FURNACE]+=5+2*u; break;
        case N_SwordSage: ++b[SP_SAGE]; break;
        case N_SeekingEdge: b[SP_SEEK]+=1+4*u; special_forge(b,7+4*u); break;
        case N_Parry: b[SP_PARRY]+=10+4*u; break;
        case N_Genesis: b[SP_GENESIS]+=2+u; break;
        case N_HiddenCache: ++b[H_STARS]; b[SP_STARS]+=3+u; break;
        case N_Glow: b[H_STARS]+=1+u; extra=1; ++b[STATE_SIZE+171]; break;
        case N_Radiate: dmg=3+u; repeats=b[SP_GAINED]; aoe=true; break;
        case N_ShiningStrike: dmg=8+3*u; b[H_STARS]+=2; break;
        case N_KnockoutBlow: if(b.hit(e,30+8*u,b[SHRINK])) b[H_STARS]+=5; break;
        case N_Hegemony: dmg=15+3*u; b[SP_ENERGY]+=2+u; break;
        case N_LunarBlast: dmg=4+u; repeats=b[SP_SKILLS]; break;
        case N_ParticleWall: block=9+3*u; break;
        case N_Monologue: ++b[SP_MONOLOGUE]; break;
        case N_PaleBlueDot: b[SP_BLUEDOT]+=1+u; break;
        case N_BlackHole: b[SP_HOLE]+=3+u; break;
        case N_ChildOfTheStars: b[SP_CHILD]+=2+u; break;
        case N_TheSealedThrone: ++b[SP_THRONE]; break;
        case N_CrescentSpear: dmg=8+(2+u)*(1+sp_count(b,1)); break;
        case N_Arsenal: ++b[SP_ARSENAL]; break;
        case N_NeutronAegis: r[I_PLATING]+=8+3*u; break;
        case N_Convergence: ++r[I_RETAIN]; ++b[SP_ENERGY]; b[SP_STARS]+=1+u; break;

        case N_ArrowStab: dmg=14+3*u; b[H_AIM]+=6+2*u; break;
        case N_BlossomShot:
            if(special_shoot(b,e,14+4*u,1,1)) r[I_STRETCH]+=b[SP_LAST_DAMAGE];
            break;
        case N_BowSmack: dmg=8+3*u; if(attached) ++b[ENERGY]; break;
        case N_Brace: b[H_AIM]+=(8+3*u)*(spend+inv_x_bonus(b)); break;
        case N_ChoFirm: sp_gain_block(b,c,5+2*u,1+(b[SP_AWAY]<b[SP_ARROWS])); break;
        case N_ChoReady: block=7+2*u; b[H_AIM]+=3+u; break;
        case N_DivineShot: special_shoot(b,e,40+10*u,1,1); break;
        case N_EpicRetrieval: dmg=16+5*u; break;
        case N_HeavyShot: special_shoot(b,e,16+u,1,3+u); break;
        case N_HobblingShot: if(special_shoot(b,e,12+2*u,1,1)) weak=vuln=1+u; break;
        case N_KiHop: dmg=7+u; if(attached) extra=2+u; break;
        case N_MelodicShot: special_shoot(b,e,12+2*u,1+__popc(song),1); break;
        case N_Nail: if(attached){ dmg=25+5*u; weak=vuln=2+u; } break;
        case N_Nock: b[H_AIM]+=5+2*u; break;
        case N_QuickShot: special_shoot(b,e,10+3*u,1,1); break;
        case N_Quiver: ++b[SP_ARROWS]; sp_arrow_view(b); break;
        case N_Recall: sp_dislodge(b,j,attached); break;
        case N_RepeatShot: special_shoot(b,e,13+3*u,spend+inv_x_bonus(b),1); break;
        case N_SkyShot: special_shoot(b,e,30+10*u,1,1); break;
        case N_TheShot: special_shoot(b,e,20+5*u,1,1); break;
        case N_TrickShot: if(special_shoot(b,e,13+2*u,1,1)) extra=2+u; break;
        case N_TwinShot: special_shoot(b,e,8+3*u,2,1); break;
        case N_Uproot: if(attached){ sp_dislodge(b,j,attached); vuln=3+u; } break;
        case N_WahHammer: dmg=9+2*u; break;
        case N_WhistlingArrows: block=3+u; break;
        case N_Wrest: if(attached){ sp_dislodge(b,j,attached); extra=2+u; } break;
        case N_Archery: b[SP_ARCHERY]+=6+2*u; break;
        case N_ExplosiveArrows: b[SP_EXPLOSIVE]+=8+3*u; break;
        case N_SerratedArrows: b[SP_SERRATED]+=50+25*u; break;
        case N_Tune: b[SP_TUNE]+=8+3*u; break;
        case N_Yah: ++b[SP_YAH]; break;
        case N_Honing: b[SP_HONING]+=100; break;
        case N_Quietus: b[SP_QUIETUS]+=2+u; break;
        case N_DislikeYou:
            b.hit(e,8+u,b[SHRINK]);
            if(b[e] && !inv_artifact(b,j)) {
                b[SP_DISLIKE+j]+=inv_debuff_value(b,50+25*u);
                nc_debuff_applied(b,e);
            }
            break;
        case N_WahBlast: dmg=14+4*u; repeats=1+bool(song&6); aoe=true; break;
        case N_WahSymphony: dmg=6+(4+2*u)*sp_count(b,2); aoe=true; break;
        case N_KiWhip: dmg=5+u; b[SP_ENERGY]+=2+u; break;
        case N_ChoKi: {
            int prev=r[I_STRETCH]; sp_gain_block(b,c,8+3*u); r[I_STRETCH]=prev*2; break;
        }
        case N_ChoLimbs: sp_gain_block(b,c,5+2*u,2); break;
        case N_KiRest: b[SP_ENERGY]+=4+u; if(song&3) ++r[I_RETAIN]; break;
        case N_HarmonicShield: sp_gain_block(b,c,5+2*u,1+__popc(song)); break;
        case N_RhythmStrike: dmg=4+u; repeats=1+__popc(song); break;
        case N_SteadyCadence: extra=__popc(song); b[SP_MELODY]=0; break;
        case N_DeepStretch: r[I_STRETCH]+=7+3*u; extra=1; break;
        case N_Timber:
            if(b.hit(e,22+5*u,b[SHRINK])) sp_victims(b,30+5*u,false);
            break;
        case N_ViolentChord: b[SP_VIOLENT]+=7+2*u; break;
        case N_Lullaby: b[SP_LULLABY]+=16+4*u; break;
        case N_SongPath: b[SP_SONG]+=4+2*u; break;
        case N_Joy: b[ENERGY]+=1+u; extra=1; break;
        case N_SorrowfulStrike:
            b.hit(e,13+4*u,b[SHRINK]); sp_generate(b,2*N_Sadness+1); break;
        case N_Optimism: {
            int count=b[NH],exhausted=0;
            for(int i=0;i<count;) {
                if(type(b[HAND+i])!=N_Sadness) { ++i; continue; }
                b[EXHAUST+b[NX]++]=sx_remove(b,0,i);
                --count; ++exhausted;
                inv_fire_exhaust(b,1);
            }
            extra=(1+u)*exhausted; break;
        }
        case N_Vitriol: weak=2+u;
            for(int i=0;i<2;++i) sp_generate(b,2*N_Sadness+1);
            break;
        case N_Jest: block=15+4*u; sp_generate(b,2*N_Sadness+1); break;
        case N_BrightenUp:
            for(int i=0;i<2;++i) sp_generate(b,2*N_Sadness+1);
            for(int i=0;i<2+u;++i) sp_generate(b,2*N_Joy+1);
            break;
        case N_MourningBlow: dmg=10+5*u; break;
        case N_PunchOfJoy:
            b.hit(e,14+2*u,b[SHRINK]); sp_transform_sadness(b,2*N_Joy+1,1+u); break;
        case N_Growth: block=9+3*u; sp_transform_sadness(b,effect_clone_card(b,c),1); break;
    }
}

D void special_melody_draw(Battle& b) {
    // Motif resolves while the played card is still outside the discard.
    int n=__popc(b[SP_FIRST])*b[SX_CADENCE];
    if(n && !b.dead() && b[HP])b.draw(n);
}
D void special_after(Battle& b,int c,int e) {
    int t=type(c),u=upgraded(c);
    if (!b[HP] || b.dead()) return;
    if(t==N_Encore) ++b[SX_ENCORE];
    if(t==N_Bounce && b[NS] && type(b[DISCARD+b[NS]-1])==t) b[DISCARD+b[NS]-1]|=65536;
    if(b[SX_FREE] && inv_manual_play(b) && !inv_route(b)[I_IN_FLIGHT]) --b[SX_FREE];
    if(card_kind(t)==2 && ++b[SP_SKILLS]%3==0)
        for(int p=1;p<4;++p) sp_retrieve(b,p,N_MakeItSo);
    int new_notes=__popc(b[SP_FIRST]);
    if(new_notes && b[SX_LOST]) sx_top_auto(b,new_notes*b[SX_LOST]);
    if (b[SP_MONOLOGUE]) {
        int bonus=b[SP_MONOLOGUE]-(t==N_Monologue);
        b[STR]+=bonus;
        b[SP_TEMP_STR]+=bonus;
    }
    if (b[SP_BLUEDOT] && b[PLAYED]>=5 && !b[SP_BLUEDOT_PAID]) {
        b[SP_BLUEDOT_PAID]=1; b[STATE_SIZE+171]+=b[SP_BLUEDOT];
    }
    // Skittish resolves before both Black Hole and Violent Chord.
    if(inv_attack(c) && (b[SP_HOLE] || b[SP_VIOLENT]))Extension{b}.finish_attack();
    int gained=b[H_STARS]-b[SP_PREV_STARS];
    if(t<85 && !inv_route(b)[I_REPLAY]) gained+=b[SP_STAR_SPENT];
    if (gained>0) {
        b[SP_GAINED]+=gained;
        if(b[SP_HOLE]) sp_victims(b,b[SP_HOLE],true);
    }
    if (b[SP_STAR_SPENT]>0 && !inv_route(b)[I_IN_FLIGHT] && b[SP_HOLE]) sp_victims(b,b[SP_HOLE],true);
    if(b[SP_FIRST]&4) b[H_AIM]+=b[SP_TUNE];
    if(b[SP_FIRST]&2) {Route r=inv_route(b);effect_unpowered_block(b,r,b[SP_SONG]);}
    if((b[SP_FIRST]&1) && b[SP_VIOLENT] && !b[SX_DEFER]) {
        // A shuffle can suspend the draw on a Stratagem prompt. The
        // Wah listener belongs after the interrupted play is resolved.
        if(b[1280]==N_Stratagem)b[SP_FIRST]|=8;
        else {Route r=inv_route(b);inv_random_damage(b,r,b[SP_VIOLENT]);}
    }
    if(b[SP_FIRST] && b[SP_MELODY]==7) {Route r=inv_route(b);effect_unpowered_block(b,r,b[SP_LULLABY]);}
    if (!inv_route(b)[I_IN_FLIGHT] && (t==N_ParticleWall || t==N_ShiningStrike || t==N_MourningBlow) && b[NS] &&
        type(b[DISCARD+b[NS]-1])==t) {
        int used=b[DISCARD+--b[NS]];
        if (t==N_ShiningStrike) {
            if(!b[TOP]) {
                for(int i=b[ND];i>0;--i) b[DRAW+i]=b[DRAW+i-1];
            } else --b[TOP];
            b[DRAW+b[TOP]]=used; ++b[ND];
        } else {
            if (t==N_MourningBlow) sp_generate(b,2*N_Sadness+1);
            else if (b[NH]<10) b[HAND+b[NH]++]=used;
            else b[DISCARD+b[NS]++]=used;
        }
    }
    b[SP_CURRENT]=0;
}
