// Choices use rank in a public option list. Slots remain private so the
// observations never disclose the order of the draw pile.
enum LastFields {
 F_PICK=1280,F_REMAIN,F_HUNT,F_COUNT,F_LEFT,F_PILE,F_HELD,F_ENTROPY,F_STRAT,F_REBOUND,
 F_NOSTALGIA,F_PLAYED,F_RETURN,F_ELIGIBLE,F_TORIC0,F_TORIC1,F_BLOCK,F_KNIVES,
 F_VICTIM,F_UP,F_FOOL,F_CATA,F_CATA_HELD,F_STUN=1304,F_PAGE=1310,F_AFTER_DRAW,F_OPTIONS=LARGE_MENU
};
// Nested Catastrophes resolve depth first. Each suspended parent owns
// both a physical card and its remaining number of attempts. Two frames
// occupy the gap between red and orb registers. The last 61 words in
// cold pile 5 are disjoint from sx_binding's 61 inline candidate slots.
enum { F_DEPTH=890, F_FRAME=891, F_INLINE=2, F_LIMIT=32, F_RET_N=955, F_RET_WAIT=956 };
static_assert(F_DEPTH>=RED_QUEUE+RED_LIMIT && F_FRAME+F_INLINE*2<=D_CREATIVE);
static_assert(F_RET_WAIT+4<=960,"final_cards slots 955..959");
static_assert(2*(F_LIMIT-F_INLINE)<=61);
D int final_pending_plays(Battle& b) {
    int pending=b[F_DEPTH]+int(b[F_CATA_HELD]!=0);
    // Slow counts completed plays, excluding parents awaiting their children.
    Route r=inv_route(b);
    for(int i=0;i<min(64,b[D_AUTO_COUNT]);++i)
        if((unsigned(r[I_RETURN_MASK+i/32])>>(i%32))&1)
            pending+=type(b[AUTOPLAY_CARDS+i])!=H_Survivor;
    return pending;
}
D int& f_frame(Battle& b,int depth,int field) {
    if(depth<F_INLINE)return b[F_FRAME+2*depth+field];
    return b.cold(5,PILE_CAP-1-2*(depth-F_INLINE)-field);
}
// IllusionPower removes non-temporary debuffs on death. Clearing them only
// at revival would let the next turn's death hooks see a stale Doom value.
D void clear_illusion_debuffs(Battle& b,int j) {
    Route r=inv_route(b);
    b[COPIED_IMBALANCED]&=~(1<<j);
    r[I_POISON+j]=r[I_DOOM+j]=r[I_DEMISE+j]=r[I_SHRINK+j]=0;
    b[NC_SIC+j]=b[NC_OBLIVION+j]=b[NC_DEBILITATE+j]=b[S_STRANGLE+j]=b[NC_HANG+j]=0;
}
// Reusing a vacant coordinate does not transfer debuffs from the dead
// creature. Resurrection, which preserves identity, bypasses summon().
D void clear_summon_status(Battle& b,int j) {
    Route r=inv_route(b);
    b[COPIED_IMBALANCED]&=~(1<<j);
    r[I_POISON+j]=r[I_DOOM+j]=r[I_DEMISE+j]=r[I_SHRINK+j]=r[I_SHACKLE+j]=0;
    b[TEMP_LOSS+j]=b[TEMP_LOSS_HIGH+j]=0;
    b[NC_SIC+j]=b[NC_OBLIVION+j]=b[NC_PRIMED+j]=b[NC_HANG+j]=0;
    b[NC_DEBILITATE+j]=b[S_STRANGLE+j]=b[F_STUN+j]=0;
    b[SP_DISLIKE+j]=b[SP_HITS+j]=b[SP_CONQUEROR+j]=0;
    if(j<5) {
        b[FX_STATUS+j]=b[FX_ART+j]=b[FX_REPEATS+j]=b[FX_EXTRA+j]=0;
        b[FX_AGE+j]=b[FX_STACK+j]=b[FX_LAST+j]=0;
    } else b[FX_ART6]=b[FX_STATUS6]=0;
}
D int final_replays(Battle& b,int c) {
 return replay_record(b,c)&3;
}
D bool final_card(int t) {
 switch(t) {
 case N_BeatDown:case N_Catastrophe:case N_Entropy:case N_HiddenGem:case N_Jackpot:
 case N_KnifeTrap:case N_Nostalgia:case N_Rebound:case N_SeekerStrike:case N_Stratagem:
 case N_TheDevil:case N_TheFool:case N_TheHunt:case N_TheLovers:case N_TheMagician:
 case N_ToricToughness:case N_Whistle:case N_Splash:case N_NeowsFury:return true;
 default:return false;
 }
}
D int f_item(Battle& b,int i) {
 int j=b[F_OPTIONS+i];
 return b[F_PILE]==4?j:b[sp_pile(b,b[F_PILE])+j];
}
D u64 final_mask(Battle& b) {
 int t=b[F_PICK];
 int start=b[F_PAGE]*60;
 int count=min(60,positive(b[F_COUNT]-start));
 return ((2ULL<<count)-2ULL)|u64(t==N_Splash || t==N_NeowsFury)|
        (u64(start>0)<<62)|(u64(start+count<b[F_COUNT])<<63);
}
D void final_features(Battle& b,float* f) {
 f[32]=b[F_PICK]/800.f;f[33]=b[F_LEFT]/10.f;
 int start=b[F_PAGE]*60;
 for(int i=0;i<min(60,b[F_COUNT]-start);++i)f[34+i]=(f_item(b,start+i)&2047)/1600.f;
 f[94]=b[F_PAGE];f[95]=b[F_COUNT]/4096.f;
}
B_SLOW int f_pool(Battle& b,int t,int ban= -1) {
 Route r=inv_route(b);
 int ids[600],n=0;
 // ModelDb.AllCharacters differs from the policy's choice index order.
 const int order[]={0,1,3,4,2,5,6};
 int source=r[R_HERO];
 if(t==N_Entropy) {
    source=min(6,int(card_role(ban)));
    if(ban==N_StrikeIronclad || ban==N_DefendIronclad)source=r[R_HERO];
    if(card_kind(ban)==4 || card_kind(ban)==5) {
        source=-1;
        const int candidates[]={N_AscendersBane,N_BadLuck,N_Clumsy,N_CurseOfTheBell,N_Debt,
            N_Decay,N_Doubt,N_Enthralled,N_Folly,N_Greed,N_Guilty,N_Injury,N_Normality,
            N_PoorSleep,N_Regret,N_Shame,N_SporeMind,N_Writhe,N_Beckon,N_Burn,N_Dazed,
            N_Debris,N_FranticEscape,N_Infection,N_Wither,N_Sadness,N_Slimed,N_Soot,
            N_Toxic,N_Void,N_Wound};
        for(int id:candidates)
            if(card_kind(id)==card_kind(ban) && id!=ban && !ng_block[id])ids[n++]=id;
    }
 }
 for(int index=0;index<7;++index) {
    int role=order[index];
    if(t==N_Entropy || t==N_Jackpot) {if(role!=source)continue;}
    else if(role==r[R_HERO] || role==6)continue;
    int k=16*role+int(t==N_Splash);
    for(int i=pool_boundary[k];i<pool_boundary[k+1];++i) {
        int id=pool_id[i];
        if(id==ban || ng_block[id] || (t==N_Jackpot && card_index[id].cost!=0)) continue;
        ids[n++]=id;
    }
 }
 if(!n)return 0;
 int count=t==N_Jackpot?3:t==N_TheLovers?10-b[NH]:t==N_Splash?min(3,n):1;
 if(t==N_Splash) {
    Rng g;g.init(r.next_stream(R_COMBAT_CARD_GENERATION));
    for(int i=n-1;i>0;--i) {int j=g.index(i+1),v=ids[i];ids[i]=ids[j];ids[j]=v;}
    b[F_COUNT]=count;
 }
 for(int i=0;i<count;++i) {
    int id=ids[t==N_Splash?i:r.roll_stream(R_COMBAT_CARD_GENERATION,n)];
    if(!card_enabled(id)){r.unsupported(3,id);return 0;}
    if(t==N_Entropy)return generated_card(b,2*id+1);
    int c=2*id+1+b[F_UP];
    if(t==N_Splash)b[F_OPTIONS+i]=inv_turn_free(c);
    else sp_generate(b,generated_card(b,c));
 }
 return count;
}
D void f_take(Battle& b,int i) {
 int slot=b[F_OPTIONS+i],t=b[F_PICK],c=f_item(b,i),pile=b[F_PILE];
 if(t==N_Splash)sp_generate(b,generated_card(b,c));
 else if(t==N_Entropy) {
    int replacement=f_pool(b,t,type(c));
    if(replacement) { b[HAND+slot]=replacement; inv_generated(b,replacement,true); }
 } else sx_hand(b,sx_remove(b,pile,slot));
 for(int j=0;j<b[F_COUNT];++j) {
    int& p=b[F_OPTIONS+j];
    if(pile==1 || pile==2) p-=p>slot;
    if(j>i)b[F_OPTIONS+j-1]=p;
 }
 --b[F_COUNT];--b[F_LEFT];
}
D void f_offer(Battle&,int,int,int,int);
D bool final_pop_return(Battle& b,int t) {
    for(int i=b[F_RET_N]-1;i>=0;--i) {
        if(b[F_RET_WAIT+i]==t) {
            for(int j=i+1;j<b[F_RET_N];++j) b[F_RET_WAIT+j-1]=b[F_RET_WAIT+j];
            --b[F_RET_N];
            return true;
        }
    }
    return false;
}
D void final_discard(Battle& b,int card) {
    if(final_pop_return(b,type(card))) {
        sx_top(b,card);
        return;
    }
#ifdef NATIVE_ORBS
    if(orb_feral_take(b,card)) return;
#endif
    b[DISCARD+b[NS]++]=card;
}
D void final_select(Battle& b,int a) {
 if(a>=62){b[F_PAGE]+=a==62?-1:1;return;}
 if(a) {
    f_take(b,60*b[F_PAGE]+a-1);
    if(b[F_PAGE] && 60*b[F_PAGE]>=b[F_COUNT])--b[F_PAGE];
    if(b[F_COUNT] && b[F_LEFT])return;
 }
 b[F_PICK]=0;
 if(b[F_REMAIN]) {int n=b[F_REMAIN];b[F_REMAIN]=0;b.draw(n,false,true);}
 if((b[C_DEFER_TURN]&64) && !b[F_PICK]) {
    b[C_DEFER_TURN]&=~64;
#ifdef NATIVE_RED
    if(red_has_queued_draws(b)) red_queue_no_draw(b);
    else
#endif
    ++b[NO_DRAW];
 }
 bool force_exhaust=(b[C_DEFER_TURN]&128)!=0; b[C_DEFER_TURN]&=~128;
 if(b[F_HELD]) {
    Route owner=inv_route(b);
    bool exhausted=force_exhaust || effect_exhaust(b,b[F_HELD],effect_kw(b[F_HELD])&1) || (owner[I_REPLAY]&2);
    if(inv_enchantment(b[F_HELD])==IE_CORRUPTED)inv_self_loss(b,2);
    int c=inv_deferred_card(b,b[F_HELD]);b[F_HELD]=0;
    inv_club_after_play(b,owner);
    inv_finish_attack_selection(b,c);
    if(b[SP_FIRST]&8) {
        b[SP_FIRST]&=7;
        if(b[HP] && !b.dead())inv_random_damage(b,owner,b[SP_VIOLENT]);
    }
    if(!owner[I_DELAYED]) {
        if(exhausted) {
            b[EXHAUST+b[NX]++]=c;
            inv_exhausts(b,owner,1);
        } else if(played_kind(c)!=3)final_discard(b,c);
    }
    if(played_kind(c)==1) skill_calamity(b);
    if(inv_finish_deferred_play(b)) effect_finish_deferred(b,c);
    if(!(b[FX_CURRENT_CARD]>>16)) ext_after_card_played(b,c);
    // A draw-pile choice is still part of the card play. Unceasing Top
    // sees the resolved hand, never the temporarily empty one.
    inv_try_top(b);
 }
 if(!b[F_PICK] && b[F_AFTER_DRAW]) {
    int amount=b[F_AFTER_DRAW];b[F_AFTER_DRAW]=0;f_offer(b,N_Entropy,0,0,amount);
 }
}
D int f_prepare(Battle& b,int pile,int t) {
 int n=0,base=sp_pile(b,pile);
 for(int i=0;i<b[NH+pile];++i) {
    int c=b[base+i],k=played_kind(c);
    if(t==N_BeatDown && k!=1)continue;
    if(t==N_HiddenGem && (k<1 || k>3 || replay_record(b,c)))continue;
    if(t!=N_SeekerStrike && (effect_kw(c)&16))continue;
    b[F_OPTIONS+n++]=i;
 }
 if(t!=N_HiddenGem) {
    Route r=inv_route(b);
    if(t==N_Catastrophe && !n) {
        // The empty filtered shuffle also spends one seed.
        r.next_stream(R_COMBAT_CARD_SELECTION);
        for(int i=0;i<b[ND];++i)b[F_OPTIONS+n++]=i;
    }
    sort_models(n,[&](int i)->int&{return b[F_OPTIONS+i];},[&](int i){return b[base+i];},b[X_CHAINS]!=0,&b);
    Rng g;g.init(r.next_stream(R_COMBAT_CARD_SELECTION));
    for(int i=n-1;i>0;--i) {
        int j=g.index(i+1),v=b[F_OPTIONS+i];b[F_OPTIONS+i]=b[F_OPTIONS+j];b[F_OPTIONS+j]=v;
    }
 }
 return n;
}
D void f_offer(Battle& b,int t,int card,int pile,int amount) {
 if(!amount || b.dead() || !b[HP])return;
 if(b[F_PICK]) {
    if(t==N_Entropy){b[F_AFTER_DRAW]+=amount;return;}
    b[X_CAPACITY]=90000+__LINE__;return;
 }
 b[F_PAGE]=0;
 int n=0;
 if(t==N_Splash)n=f_pool(b,t);
 else if(t==N_SeekerStrike)n=min(3,f_prepare(b,pile,t));
 else {n=b[NH+pile];for(int i=0;i<n;++i)b[F_OPTIONS+i]=i;}
 if(!n)return;
 if(n>PILE_CAP){b[X_CAPACITY]=90000+__LINE__;return;}
 b[F_COUNT]=n;b[F_PILE]=pile;b[F_PICK]=t;b[F_LEFT]=min(n,amount);
 if(pile==1)for(int i=1;i<n;++i) {
    int slot=b[F_OPTIONS+i],j=i,key=sx_sort_key(b,f_item(b,i));
    // FromCombatPile filters first, then stable-sorts by rarity and model.
    // Preserve the draw pile order of ties even after sampling candidates.
    while(j) {
        int prior=sx_sort_key(b,f_item(b,j-1));
        if(prior<key || (prior==key && b[F_OPTIONS+j-1]<slot))break;
        b[F_OPTIONS+j]=b[F_OPTIONS+j-1];--j;
    }
    b[F_OPTIONS+j]=slot;
 }
 if(t!=N_NeowsFury && t!=N_Splash && n<=amount) {
    for(int i=0;i<n;++i)f_take(b,0);
    b[F_PICK]=0;
 } else b[F_HELD]=card;
}
D void final_shuffle(Battle& b) {
 if(b[F_STRAT])f_offer(b,N_Stratagem,0,1,b[F_STRAT]);
}
D void final_loc_add(Battle& b,int id) {
 int v=b[F_RETURN], shift=0;
 for(; shift<16 && ((v>>shift)&15); shift+=4)
     if(((v>>shift)&15)==id) return;
 if(shift<16) b[F_RETURN]|=id<<shift;
}
D void final_loc_drop(Battle& b,int id) {
 int v=b[F_RETURN], out=0, dst=0;
 for(int s=0; s<16 && ((v>>s)&15); s+=4) {
     int k=(v>>s)&15;
     if(k!=id) { out|=k<<dst; dst+=4; }
 }
 b[F_RETURN]=out;
}
D void final_before(Battle& b,int c,int e) {
 Route r=inv_route(b);
 b[F_BLOCK]=b[BLOCK];b[F_UP]=upgraded(c);
 if(r[I_REPLAY]) return;
 int k=played_kind(c), t=type(c);
 bool self_move=t==N_ParticleWall || t==N_ShiningStrike;
 bool played_inc=k==1 || k==2;
 if(!r[I_COPY_ACTIVE] && !self_move && k!=3) {
    int loc=((effect_kw(c)&1) || inv_enchantment(c)==IE_GOOPY)?1:0;
    bool feral=b[D_RETURN] || (r[I_IN_FLIGHT] && !r[I_PAID] && k==1 && b[D_FERAL] && b[D_ZERO]<b[D_FERAL]);
    for(int m=b[F_RETURN]; m; m>>=4) {
        switch(m&15) {
            case 1: if(feral) loc=3; break;
            case 2: if(!loc && b[F_REBOUND]>0) { loc=2; if(!--b[F_REBOUND]) final_loc_drop(b,2); } break;
            case 3: if(!loc && played_inc && b[F_PLAYED]<b[F_NOSTALGIA]) loc=2; break;
            case 4: if(k==2 && b[C_CORRUPTION]) loc=1; break;
        }
    }
    if(loc==2) {
        if(b[F_RET_N]<4) b[F_RET_WAIT+b[F_RET_N]++]=t;
        else b[X_CAPACITY]=90000+__LINE__;
    }
 }
 b[F_PLAYED]+=played_inc;
}
D void final_after(Battle& b,int c,int e) {
 int t=type(c);
 Route r=inv_route(b);
 if(t==N_ToricToughness) {
    int gain=positive(b[BLOCK]-b[F_BLOCK]);b[F_TORIC0]+=gain;b[F_TORIC1]+=gain;
 }
 if(b[F_PICK] && !b[F_HELD])b[F_HELD]=c;
 if(!r[I_IN_FLIGHT] && !b.pending_discard()) {
    if(b[NS] && type(b[DISCARD+b[NS]-1])==t && final_pop_return(b,t)) {
        int card=b[DISCARD+--b[NS]];
        // Nostalgia and Rebound move the played instance. Its upgrade must
        // follow it to Draw instead of searching the old discard position.
        if(t==N_Fetch)card|=1<<16;
        sx_top(b,inv_deferred_card(b,card));
    } else final_pop_return(b,t);
 }
 if(t==N_Rebound){if(!b[F_REBOUND])final_loc_add(b,2);++b[F_REBOUND];}
 if(t==N_Whistle && b[e])final_apply_stun(b,e);
 if(t==N_Jackpot && b[HP])f_pool(b,t);
}
D void final_apply_stun(Battle& b,int e) {
    if(!fx_can_stun(b,e)) return;
    int j=fx_slot(e);
    if(!b[F_STUN+j])b[F_STUN+j]=b[e+MOVE]+1;
    b[e+MOVE]=STUNNED;b[e+DAMAGE]=b[e+HITS]=0;
}
D bool final_stun(Battle& b,int e) {
 int& next=b[F_STUN+fx_slot(e)];
 if(!next)return false;
 // Interruptions such as a phase change supersede the saved intent.
 if(b[e+MOVE]!=STUNNED){next=0;return false;}
 b[e+MOVE]=next-1;next=0;return true;
}
D bool defer_loop(Battle& b) {
    if(!(b[C_DEFER_TURN]&4))return false;
    b[C_DEFER_TURN]|=8;
    return true;
}
D void final_turn(Battle& b) {
 {Route owner=inv_route(b);effect_unpowered_block(b,owner,b[F_TORIC0]);}b[F_TORIC0]=b[F_TORIC1];b[F_TORIC1]=0;
 // Each instance loses a turn independently, including zero-block instances.
 b[TORIC_TURNS]=b[TORIC_NEW];b[TORIC_NEW]=0;
 if(b[F_ENTROPY]) {
    if(b[SX_DEFER_DRAW]) b[F_AFTER_DRAW]+=b[F_ENTROPY];
    else f_offer(b,N_Entropy,0,0,b[F_ENTROPY]);
 }
}
D void final_end(Battle& b) {b[F_PLAYED]=b[F_REBOUND]=b[F_RET_N]=0;final_loc_drop(b,2);}
D void final_victory(Battle& b,Route& r) {r[937]+=b[F_HUNT];b[F_HUNT]=0;}

// BeatDown's snapshot contains card references. A preceding nested attack
// can still select a later candidate, e.g. move it to draw with Headbutt.
D int take_reserved_card(Battle& b,int key) {
    for(int p=0;p<4;++p) {
        int base=sp_pile(b,p);
        for(int j=0;j<b[NH+p];++j) {
            int c=b[base+j];
            if(((type(c)<<5)|replay_handle(c))==key)return sx_remove(b,p,j);
        }
    }
    return 0;
}
B_SLOW void final_play(Battle& b,int c,int e,int& dmg,int& block,int& repeats,int& extra,
 int& vuln,int& weak,int& self,bool& power,bool& exhaust,bool& aoe,int spend) {
 int t=type(c),u=upgraded(c);
 Route r=inv_route(b);
 switch(t) {
 case N_BeatDown:{
    int n=min(3+u,f_prepare(b,2,t)),cards[4];
    for(int i=0;i<n;++i){
        int& picked=b[DISCARD+b[F_OPTIONS+i]];
        add_card_replay(b,picked,0);
        if(b[X_CAPACITY])return;
        // Zero low bits distinguish an instance reference from a card word.
        cards[i]=((type(picked)<<5)|replay_handle(picked))<<11;
    }
    if(n && !r[I_IN_FLIGHT]) {
        int pos=b[912];
        if(pos>=64) { b[X_CAPACITY]=90000+__LINE__;return; }
        r[I_RETURN_MASK+pos/32]|=int(1u<<(pos%32));
        sx_auto(b,c);
        r[I_IN_FLIGHT]=1;
    }
    for(int i=n-1;i>=0;--i)sx_auto(b,cards[i]);
    break;
 }
 case N_Catastrophe: case N_TheFool:
    if(!r[I_IN_FLIGHT]) {
        if(b[F_CATA_HELD]) {
            int d=b[F_DEPTH];
            if(d>=F_LIMIT){b[X_CAPACITY]=90000+__LINE__;break;}
            f_frame(b,d,0)=b[F_CATA_HELD];
            f_frame(b,d,1)=b[F_CATA]|(b[F_FOOL]<<16);
            ++b[F_DEPTH];b[F_CATA]=b[F_FOOL]=0;
        }
        b[F_CATA_HELD]=c;r[I_IN_FLIGHT]=1;
    }
    b[t==N_TheFool?F_FOOL:F_CATA]+=2+u;
    break;
 case N_Entropy:
    if(!b[F_ENTROPY] && (b[RED_INFERNO_HP] || b[RED_MANTLE_HP]))b[C_DEFER_TURN]|=2;
    if(!b[F_ENTROPY] && !b[O_LOOP])b[C_DEFER_TURN]|=4;
    ++b[F_ENTROPY];break;
 case N_HiddenGem:{
    int n=f_prepare(b,1,t);
    if(n) {
        int& picked=b[DRAW+b[TOP]+b[F_OPTIONS+r.roll_stream(R_COMBAT_CARD_SELECTION,n)]];
        add_card_replay(b,picked,2+u);
    }
    break;
 }
 case N_Jackpot:dmg=25+5*u;break;
 case N_KnifeTrap:
    b[F_VICTIM]=e;b[F_KNIVES]=0;
    for(int i=0;i<b[NX];++i)if(type(b[EXHAUST+i])==N_Shiv) {
        ++b[F_KNIVES];
        if(u && !upgraded(b[EXHAUST+i]))++b[EXHAUST+i];
    }
    break;
 case N_Nostalgia:if(!b[F_NOSTALGIA])final_loc_add(b,3);++b[F_NOSTALGIA];break;
 case N_Rebound:dmg=9+3*u;break;
 case N_SeekerStrike:
    b.hit(e,9+3*u,b[SHRINK]);
    if(b.dead()||!b[HP]){if(b[HP])inv_route(b).next_stream(R_COMBAT_CARD_SELECTION);break;}
    f_offer(b,t,c,1,1);
    break;
 case N_Stratagem:++b[F_STRAT];break;
 case N_TheDevil:{
    // Preload children in Play. Resolve the parent after their result piles.
    if(!r[I_IN_FLIGHT]) {
        if(b[912]>=64){b[X_CAPACITY]=90000+__LINE__;break;}
        int k=b[912]++;
        r[I_RETURN_MASK+k/32]|=int(1u<<(k%32));
        b[AUTOPLAY_CARDS+k]=c;
        r[I_IN_FLIGHT]=1;
    }
    int count=b[NH],old=b[912];
    while(b[NH]) { b[EXHAUST+b[NX]++]=sx_remove(b,0,0); inv_fire_exhaust(b,1); }
    sx_top_auto(b,count);
    if(u)for(int j=old;j<b[912];++j) {
        int& card=b[AUTOPLAY_CARDS+j];
        int k=played_kind(card);
        if(k>=1 && k<=3)level_up(card);
    }
    break;
 }
 case N_TheHunt:{
    bool fatal=fatal_allowed(b,e);
    if(b.hit(e,10+5*u,b[SHRINK]) && fatal)++b[F_HUNT];
    break;
 }
 case N_TheLovers:f_pool(b,t);break;
 case N_TheMagician:
    orb_resize(b,3+u);
    for(int i=0;i<3+u;++i)orb_channel(b,1+r.roll_stream(R_COMBAT_ORBS,5),1);
    break;
 case N_ToricToughness:++b[TORIC_NEW];b[TORIC_TURNS]+=2;block=5+2*u;break;
 case N_Whistle:dmg=33+11*u;break;
 case N_Splash:f_offer(b,t,c,4,1);break;
 case N_NeowsFury:
    // A kill can fill the hand through Gremlin Horn before retrieval.
    b.hit(e,10+4*u,b[SHRINK]);
    f_offer(b,t,c,2,min(10-b[NH],2+u));break;
 }
}
B_SLOW void final_control(Battle& b) {
 Route r=inv_route(b);
 for(int pass=0;pass<192 && b[HP] && !b.dead() && !r[R_OUTCOME];++pass) {
    if(b.pending_discard() || r[I_PROMPT] || b[X_PENDING])return;
    if(b[F_KNIVES]) {
        int e=b[F_VICTIM],i=0;
        while(i<b[NX] && type(b[EXHAUST+i])!=N_Shiv)++i;
        if(i==b[NX] || !ext_target(b,e)){b[F_KNIVES]=0;continue;}
        --b[F_KNIVES];
        int card=b[EXHAUST+i];
        bool veto=(b[SX_BLUNT] && !b[SX_ENCORE]) || !ext_playable(b,card) ||
                  (b[RINGING] && b[PLAYED]) || (b[X_SLOTH] && b[PLAYED]>=3) ||
                  ((r[R_ACT2_CHOSEN]==200 || r[R_ACT3_CHOSEN]==200) && b[PLAYED]>=6);
        if(!veto && b[PLAYED]>=3) for(int j=0;j<b[NH];++j) veto|=type(b[HAND+j])==N_Normality;
        if(veto) { inv_exhausts(b,r,1); continue; }
        int c=sx_remove(b,3,i);r[I_SENTINEL]=c;
        inv_play(b,r,10,e);
        if(!(c&I_FREE) && b[NX] && type(b[EXHAUST+b[NX]-1])==N_Shiv)b[EXHAUST+b[NX]-1]&=~I_FREE;
    } else if(b[F_CATA] || b[F_FOOL]) {
        int pile=b[F_FOOL]?0:1;
        int& left=b[pile?F_CATA:F_FOOL];
        if(!f_prepare(b,pile,pile?N_Catastrophe:N_TheFool)){--left;continue;}
        --left;
        int slot=b[F_OPTIONS];
        bool bound=!pile && ((b[X_BOUND]>>slot)&1);
        int card=sx_remove(b,pile,slot);
        if(bound && b[X_USED_BOUND]) {
            if(effect_exhaust(b,card,effect_kw(card)&1)){b[EXHAUST+b[NX]++]=card;inv_fire_exhaust(b,1);}
            else final_discard(b,card);
            continue;
        }
        bool encore_veto=b[SX_BLUNT] && !b[SX_ENCORE];
        if(bound && !encore_veto)b[X_USED_BOUND]=1;
        sx_auto(b,card);
        inv_resume(b,r);
    } else if(b[F_CATA_HELD]) {
        int card=b[F_CATA_HELD];b[F_CATA_HELD]=0;
        inv_rainbow(b,r,card);
        if(type(card)==N_TheFool) {
            inv_club_after_play(b,r);
            ext_wither_after_play(b);
        }
        ext_after_card_played(b,card);
        if(inv_has(r,IR_Razor) && inv_upgradeable(card))level_up(card);
        if(effect_kw(card)&1){b[EXHAUST+b[NX]++]=card;inv_exhausts(b,r,1);}
        else final_discard(b,card);
        if(b[F_DEPTH]) {
            int d=--b[F_DEPTH];
            b[F_CATA_HELD]=f_frame(b,d,0);
            b[F_CATA]=f_frame(b,d,1)&65535;
            b[F_FOOL]=f_frame(b,d,1)>>16;
        }
    } else return;
 }
 if(b[HP] && !b.dead() && !r[R_OUTCOME])b[X_CAPACITY]=90000+__LINE__;
}

// Catastrophe and The Fool still choose on the remaining attempts
// after lethal. The terminal check prevents moving the chosen card or
// targeting a creature, but follows the stable shuffle in the reference.
D void finish_terminal_selections(Battle& b) {
    Route r=inv_route(b);
    bool any=false;
    for(int j=0;j<b[ND] && !any;++j)any=!(effect_kw(b[DRAW+b[TOP]+j])&16);
    int draws=b[F_CATA]*(any?1:2)+b[F_FOOL];
    for(int d=0;d<b[F_DEPTH];++d) {
        int pending=f_frame(b,d,1);
        draws+=(pending&65535)*(any?1:2)+(pending>>16);
    }
    for(int j=0;j<draws;++j)r.next_stream(R_COMBAT_CARD_SELECTION);
    b[F_CATA]=b[F_FOOL]=b[F_DEPTH]=0;
}

// A generated sentinel is free only for its own execution. An interactive
// choice may have retained the card outside the normal result stacks.
D void clear_sentinel_cost(Battle& b,int t) {
    const int slots[]={H_DISCARD,C_PENDING,NC_PENDING,F_HELD,S_CHOICE,D_PICK_CARD,SX_ORIGIN,SX_DEFER,F_CATA_HELD};
    for(int j=0;j<int(sizeof(slots)/sizeof(slots[0]));++j) {
        int& held=b[slots[j]];
        if(held && type(held)==t)held&=~I_FREE;
    }
}

