__device__ __noinline__ void ancient_start_actions(Battle& b,Route& r) {
    while(b[TURN]==1 && b[HP] && !b.dead() && !r[R_OUTCOME] && !r[I_PROMPT] &&
          !b.pending_discard() && !b[X_PENDING] && !b[C_PROMPT] && !b[S_SEL] &&
          !b[SX_PENDING] && !b[F_PICK] && !b[1148] && !b[F_AFTER_DRAW] && !r[R_DEFER_CROSSBOW]) {
        if(r[R_AUTO_SKILL]) {
            r[I_AUTO_INDEX]=0;r[I_AUTO_COUNT]=1;r[I_AUTO]=r[R_AUTO_SKILL];
            r[R_AUTO_SKILL]=0;inv_resume(b,r);
            continue;
        }
        if(r[R_WHISPER]>0) {
            if((r[R_ACT2_CHOSEN]==200 || r[R_ACT3_CHOSEN]==200) && b[PLAYED]>=6){r[R_WHISPER]=0;break;}
            int slot=0;
            for(;slot<b[NH] && !b.playable(b[HAND+slot]);++slot){}
            if(slot==b[NH]){r[R_WHISPER]=0;break;}
            int e=E0,actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
            for(int j=0;j<actors;++j) {
                int dst=enemy_slot(fx_order(b,j,actors));
                if(ext_target(b,dst)){e=dst;break;}
            }
            --r[R_WHISPER];
            int manually_played=b[913];
            inv_play(b,r,slot,e);b[913]=manually_played;
            inv_resume(b,r);
            // The relic installs VakuuCardSelector for this entire play.
            // Take the first available candidates up to the request maximum.
            for(int pass=0;pass<PILE_CAP && b[HP] && !b.dead();++pass) {
                auto first=[](u64 mask) {return (mask&~1ULL)?__ffsll(mask&~1ULL)-1:0;};
                if(b[F_PICK])final_select(b,first(final_mask(b)));
                else if(b[S_SEL])skill_select(b,first(skill_mask(b)));
                else if(b[SX_PENDING])special_choose(b,first(special_mask(b)));
                else if(necro_mask(b))necro_select(b,first(necro_mask(b)));
                else if(b[C_PROMPT]) {
                    u64 options=effect_mask(b);
                    if(options)effect_choose(b,first(options)-1);
                    else effect_close(b);
                    red_finish_choice(b);
                } else if(b[H_DISCARD] && b[NH])hero_select(b,1);
                else if(r[I_PROMPT]==I_HOLOGRAM || r[I_PROMPT]==I_SCAVENGE) {
                    u64 mask=inv_choice_mask(b,r);
                    if(mask&~1ULL) inv_choice(b,r,first(mask));
                    else { r[I_PROMPT]=0; break; }
                } else break;
                inv_resume(b,r);
            }
            continue;
        }
        if(r[R_PARADOX]<0) {
            r[R_PARADOX]=inv_generate(r,r[R_HERO],0,5,R_PARADOX_CHOICES);
            if(r[R_PARADOX])r[I_PROMPT]=I_PARADOX;
        }
        break;
    }
}

__device__ __noinline__ void Route::parasol() {
    Route& r=*this;
    // Visit the initial inventory once. Restocked items are for sale.
    while(r[R_PARASOL_INDEX]<13 && !r[R_OUTCOME]) {
        int step=r[R_PARASOL_INDEX]++;
        int index=step<5?step:step<7?11+step-5:step-2;
        int item=r[index<11?R_STOCK+index:R_COLOR+index-11];
        if(!item)continue;
        if(index<5 || index>=11)add(item);
        else if(index<8)obtain(item);
        else {int slot=free_slot();if(slot<0)continue;r[slot]=item;}
        restock(index);
        if(index>=5 && index<8){
            r[R_BACKUP+11]=r[R_PAID_COST];shop_pickup(item);
            if(r[R_PHASE]!=R_SHOP || inv_merchant_pending(r))return;
        }
    }
    if(removable() && r[R_PAID_COST])enter_selection(R_REMOVE,R_SHOP);
    else r[R_PARASOL]=0;
}
D void Route::remove_wax(int id) {
    // PotionBelt expands slots on acquisition. Melting only disables hooks.
    if(id==IR_Belt)melted_belt()=1;
    unsigned bit=1u<<(id&31);
    if(second_word(id)&bit) second_word(id)&=~bit;
    else (*this)[inv_word(id)]&=~bit;
    if(id>=0 && id<256) (*this)[R_MELTED_WAX+id/32]|=int(bit);
}
__device__ __noinline__ void Route::sea_glass() {
    Route& r=*this;r[R_STREAM]=R_REWARDS;
    for(int j=0;j<15;++j) {
        int t=roll_card(r[R_SEA_ROLE],j/5,0,R_ORO_CARDS,j);
        if(t<0){unsupported(3,t);return;}
        r[R_ORO_CARDS+j]=inv_augment(r,2*t+1,false,false);
        if(j%5==4) apply_late_card_modifiers(R_ORO_CARDS+j-4,5,false);
    }
    r[R_LATENT]=133;r[R_PHASE]=R_PICK;r[R_PICK_COUNT]=15;
}
__device__ __noinline__ void Route::prism_offer(int count,int room,int grade,int dest,bool from_victory,bool allow_upgrade_roll) {
    Route& r=*this;
    for(int i=0;i<count;++i) {
        int g=grade<0?roll_grade(room):grade,options=0;
        int pools=6+int(has(168));
        for(int j=0;j<pools;++j){
            int k=16*j+4*(g+1);options+=pool_boundary[k+1]-pool_boundary[k];
        }
        for(int j=0;j<i;++j)options-=card_grade(type(r[dest+j]))==g;
        int rank=roll(options),t=-1;
        // ModelDb.AllCharacters ordinal differs from the GPU role code.
        const int poolOrder[7]={0,1,3,4,2,5,6};
        for(int ix=0;ix<pools && t<0;++ix) {
            int j=poolOrder[ix];
            int k=16*j+4*(g+1);
            for(int pos=pool_boundary[k];pos<pool_boundary[k+1];++pos){
                int id=pool_id[pos];bool dup=false;
                for(int h=0;h<i;++h)dup|=type(r[dest+h])==id;
                if(!dup && rank--==0){t=id;break;}
            }
        }
        if(t<0){unsupported(3,t);return;}
        float chance=g==2?0.f:(r[R_ACT]-1)*(r[R_ASC]>=7?.125f:.25f);
        int c=2*t+1+(allow_upgrade_roll && float(uniform_stream(r[R_STREAM]))<=chance);
        r[dest+i]=inv_augment(r,c,from_victory,false);
    }
    if(dest==R_STOCK)r[R_COUNT]=count;
}
__device__ __noinline__ void Route::mark_fur() {
    Route& r=*this;
    int count=0;
    for(int x=0;x<7;++x)for(int y=1;y<=length();++y) {
        int room=tile(y,x);
        if(room==R_MONSTER || room==R_ELITE)r[R_SCRATCH+count++]=7*(y-1)+x;
    }
    Rng g;g.init(seed_hash(rng[0])+0x1aec5a643d318478ULL);
    route_shuffle(r,R_SCRATCH,count,g);
    r[R_FUR_ACT]=r[R_ACT];
    for(int j=0;j<4;++j)r[R_FUR_COORDS+j]=0;
    for(int i=0;i<min(count,8);++i) {
        int key=r[R_SCRATCH+i];
        r[R_FUR_COORDS+key/32]|=int(1u<<(key%32));
    }
}
__device__ __noinline__ void Route::coffer_slots() {
    Route& r=*this;
    int base=slots()-4;r[R_STREAM]=R_NONCOMBAT;
    for(int j=0;j<4;++j)
        r[inv_slot(base+j)]=inv_potion_excluding(r,false,0,base,j);
}

// First-floor options that can open nested rewards. They share the normal
// route state machine so no child choices are made on the host.
__device__ __noinline__ void Route::neow_bonus(int id) {
    Route& r=*this;
    obtain(id);
    r[R_STREAM]=R_NONCOMBAT;
    if(id==R_BONES) {
        const int allowed[]={R_CURSED_PEARL,R_DOWSING,R_HEFTY,R_LARGE,R_LEAFY,
            R_SACRIFICE_NEOW,R_SHEARS,R_SILKEN,R_CRUCIBLE,R_SCROLL,R_CONCH,
            R_FISHING,R_PEARL,R_KALEIDO,R_LEAD,R_COFFER,R_TORMENT,R_LEAF,
            R_HOLSTER,R_SCISSORS,R_SCROLL_BOXES,R_BOOTS,R_LAVA,R_TALISMAN,
            R_OYSTER,R_POMANDER,R_CAPSULE,R_STONE};
        int count=sizeof(allowed)/sizeof(int);
        for(int i=0;i<count;++i)r[R_SCRATCH+i]=allowed[i];
        Rng parent;restore_stream(R_NONCOMBAT,parent);
        route_shuffle(r,R_SCRATCH,count,parent);commit_stream(R_NONCOMBAT,parent);
        r[R_NESTED]=1;
        r[R_NESTED_FIRST]=r[R_SCRATCH];r[R_NESTED_SECOND]=r[R_SCRATCH+1];
    } else if(id==R_SACRIFICE_NEOW) {
        int slot=free_slot();if(slot>=0)r[slot]=IP_Ambergris;
        add(2*N_Guilty+1);
    } else if(id==R_SILKEN) {
        r[R_GOLD]=0;r[R_TRESS_USED]=0;
    } else if(id==R_HOLSTER) {
        int last=0;
        for(int k=0;k<2;++k) {
            int potion=inv_potion_excluding(r,false,last);
            int slot=free_slot();
            if(slot>=0 && potion)r[slot]=potion;
            last=potion;
        }
    } else if(id==R_KALEIDO) {
        const int order[]={2,5,0,4,3,1};
        for(int group=0;group<2;++group) {
            int count=0;
            for(int j=0;j<6;++j)if(order[j]!=r[R_HERO]) r[R_SCRATCH+count++]=order[j];
            Rng parent;restore_stream(R_NONCOMBAT,parent);
            route_shuffle(r,R_SCRATCH,count,parent);commit_stream(R_NONCOMBAT,parent);
            r[R_STREAM]=R_REWARDS;
            for(int i=0;i<3;++i) {
                int c=reward_card(r[R_SCRATCH+i],roll_grade(R_MONSTER,true),i,false,true,0,false);
                if(!c) return;
                r[R_STOCK+i]=inv_augment(r,c,false,false);
                apply_late_card_modifiers(R_STOCK+i,1,false);
            }
            finish_pack(R_STOCK,3);
            if(!group)for(int i=0;i<3;++i)r[R_EXTRA_CARDS+i]=r[R_STOCK+i];
        }
        r[R_COUNT]=3;r[R_QUEUED_CARDS]=1;r[R_PHASE]=R_REWARD;return;
    }
    complete_room();
}
