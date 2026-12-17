// Native run driver. No host decisions or event lookup. Threads may occupy
// different rooms, turns and acts simultaneously. All pointers are SoA lane bases.
static_assert(STATE_SIZE==342 && CAP==192, "Native battle ABI");
enum { N_FIGHTS=252, N_STEPS, N_LO, N_HI };

struct Campaign {
    Battle b;
    Route r;
    B_SLOW u64 mask() {
        if (r[R_OUTCOME]) return 0;
        if (r[R_PHASE]) return r.legal();
        if (b[S_SEL]) return skill_mask(b);
#ifdef NATIVE_FINAL
        if(b[1280]) return final_mask(b);
#endif
#ifdef NATIVE_SPECIAL_CHOICES
        if(b[1024]) return special_mask(b);
#endif
#ifdef NATIVE_NECRO
        u64 necro=necro_mask(b);
        if (necro) return necro;
#endif
        if(b[C_PROMPT]) return effect_mask(b);
        if(b[STATE_SIZE+159]) return b[STATE_SIZE+159];
        u64 choices=inv_choice_mask(b,r);
        if(choices) return choices;
        if (b[X_PENDING]) return 3;
#ifdef NATIVE_HEROES
        if (b[STATE_SIZE+33]) return (2ULL<<b[NH])-2;
#endif
        if (b[SX_FORCE_END] || b[SX_END_STAGE]) return 1;
        u64 m=1;
        if((r[R_ACT2_CHOSEN]==200 || r[R_ACT3_CHOSEN]==200) && b[PLAYED]>=6)
            return m|inv_potion_mask(b,r);
        for (int slot=0;slot<b[NH];++slot) {
            int c=b[HAND+slot];
            if(!b.playable(c)) continue;
            if (b[ENCOUNTER]==E_QueenBoss && b[X_USED_BOUND] && ((b[X_BOUND]>>slot)&1)) continue;
            bool aim=type(c)==N_MadScience?((c>>16)&15)<=3:skill_targets_one(b,type(c));
            int targets=aim ? int(b[E0]>0)+2*int(b[E1]>0) : 1;
            if(aim && b[ENCOUNTER]>=20) {
                targets=int(ext_target(b,E0))+2*int(ext_target(b,E1));
                for(int j=2;j<5;++j)
                    if(ext_target(b,enemy_slot(j))) m|=1ULL<<(30+(j-2)*10+slot);
                if(ext_target(b,enemy_slot(5))) m|=1ULL<<63;
            }
            m|=u64(targets)<<(1+2*slot);
        }
        return m|inv_potion_mask(b,r);
    }
    B_SLOW int phase() {
#ifdef NATIVE_FINAL
        if(!r[R_PHASE] && b[1280]) return 20;
#endif
        if (!r[R_PHASE] && b[S_SEL]) return 19;
#ifdef NATIVE_SPECIAL_CHOICES
        if (!r[R_PHASE] && b[1024]) return 17;
#endif
#ifdef NATIVE_NECRO
        if (!r[R_PHASE] && necro_mask(b)) return 18;
#endif
        if(!r[R_PHASE] && b[C_PROMPT]) return 15;
        if(!r[R_PHASE] && b[STATE_SIZE+159]) return 16;
        if(!r[R_PHASE] && inv_choice_mask(b,r)) return 14;
#ifdef NATIVE_HEROES
        if(!r[R_PHASE] && b[STATE_SIZE+33]) return 13;
#endif
        return !r[R_PHASE] && b[X_PENDING] ? 12 : r[R_PHASE];
    }
    __device__ __noinline__ void open_battle(u64 seed) {
        int enc=r[R_ENC], relic=r[R_RELICS];
        if(!fight_supported(enc) || r[R_SIZE]<1 || r[R_SIZE]>DECK_LIMIT) {
            r[R_OUTCOME]=3; r[R_FAIL]=1; r[R_FAIL_ID]=enc;
            return;
        }
        for (int k=0;k<1664-STATE_SIZE;++k) b[STATE_SIZE+k]=0;
        int healed=r[R_HP]; // Blood Vial is a late turn-start hook.
        Rng streams[3];
        r.restore_stream(R_SHUFFLE,streams[0]);
        r.restore_stream(R_MONSTER_AI,streams[1]);
        r.restore_stream(R_NICHE,streams[2]);
        b.reset(&r[R_DECK],r[R_SIZE],healed,r[R_ASC],enc,seed,r.n,0,streams);
        if(enc>=9) {
            b[STATE_SIZE+156]=int(r.rng[0]);
            b[STATE_SIZE+157]=int(r.rng[0]>>32);
            Extension{b}.spawn(enc,streams[2]);
        }
        r.commit_stream(R_NICHE,streams[2]);
        r[R_HP]=healed;
        b[BLOCK]+=10*inv_instances(r,R_ANCHOR);
        b[STR]+=inv_instances(r,R_VAJRA);
        b[ENERGY]+=inv_instances(r,R_LANTERN);
#ifdef NATIVE_HEROES
        b[STATE_SIZE+32]=r[R_HERO];
        // AfterRoomEntered runs on the shuffled draw pile before Innate.
        if(inv_has(r,IR_Cracker)) inv_upgrade_two(r,&b,b[ND],0);
        // Power Cell runs before innate and bottom-of-pile arrangement.
        if(inv_has(r,IR_PowerCell))orb_power_cell(b,r);
        effect_enter(b);
        hero_enter(b);
#endif
        inv_start(b,r);
        inv_early_flowers(b,r);
        special_start(b);
#ifdef NATIVE_NECRO
        necro_start(b);
#endif
#ifdef NATIVE_RED
        red_start(b);
#endif
        if(r[R_ACT2_CHOSEN]==136)inv_hand(b,r,2*N_Luminesce+1);
        int ring=(b[H_ROLE]==1 && !r[319])?2:0;
        b.draw(5+2*inv_instances(r,R_BAG)+ring-((relic&(1<<25))?2:0),true);
        inv_opened(b,r);
        if(r[R_AUTO_SKILL] || r[R_WHISPER] || r[R_PARADOX]) {
            intents();
            ancient_start_actions(b,r);
        }
        r[R_HP]=b[HP];
    }
    __device__ __noinline__ void start(u64 seed,int level,int enc,const int *deck,int size,int hp,int role) {
        b.release_tail();
        if(role<0) role=int(seed%6);
        inv_reset(r);
        r[R_DECK_PAGE]=0;
        for(int k=0;k<4;++k)r[R_MAUL_EXT+k]=0;
        r[319]=deck[size+7];
        if(enc<0) r.reset(seed,level,role);
        else {
            r.rng[0]=seed;
            for (int k=0;k<96;++k) r[k]=0;
            for (int k=256;k<319;++k) r[k]=0;
            for (int k=878;k<1024;++k) r[k]=0;
            r[R_STREAM]=R_REWARDS;
            r[R_FAIL]=r[R_FAIL_ID]=0;
            for(int j=0;j<16;++j) {
                Rng g; g.init(seed_hash(seed)+route_stream_keys[j]);r.commit_stream(j,g);
            }
            r[R_ASC]=level; r[R_ENC]=enc; r[R_HP]=80; r[R_MAXHP]=80; r[R_HERO]=role;
            r[R_ACT]=fight_act(enc); r[R_GOLD]=99;
            // Isolated combats still enter a room. Reuse the three elite
            // and three boss entries of each campaign pool for start hooks.
            r[R_ROOM]=R_MONSTER;
            for(int biome=0;biome<4;++biome) {
                const RoomPool& pool=room_pools[biome];
                int begin=pool.weak+pool.regular;
                for(int j=0;j<6;++j) if(pool.ids[begin+j]==enc)
                    r[R_ROOM]=j<3?R_ELITE:R_BOSS;
            }
            r[R_SIZE]=10+(level>=5);
            for(int j=0;j<11;++j) r[R_DECK+j]=2*(j<5?StrikeIronclad:j<9?DefendIronclad:j==9?Bash:AscendersBane)+1;
        }
#ifdef NATIVE_HEROES
        if(role) {
            int maxhp=role==1?70:role==4?66:role==5?77:75;
            r[R_MAXHP]=maxhp;
            r[R_HP]=(enc<0 && level>=2)?maxhp*4/5:maxhp;
            r[R_RELICS]=0;
            int strikes=role==1 || role==5 ? 5 : 4;
            int defends=role==1 ? 5 : 4;
            r[R_SIZE]=0;
            for(int i=0;i<strikes;i++) r.add(2*StrikeIronclad+1);
            for(int i=0;i<defends;i++) r.add(2*DefendIronclad+1);
            int first=H_Neutralize+2*(role-1);
            r.add(2*first+1);
            if(role!=5) r.add(2*(first+1)+1);
            if(level>=5) r.add(2*AscendersBane+1);
        }
        b[STATE_SIZE+33]=0;
#endif
        if (size) {
            r[R_SIZE]=size;
            for (int j=0;j<size;++j) r[R_DECK+j]=deck[j];
        }
        if (hp) r[R_HP]=hp;
        inv_load(r,deck+size);
        // Fixed for the lifetime of a campaign, including automatic resets.
        r[R_INTERACTIVE]=deck[size+14];
        r[R_CIRCLET_EXTRA]=deck[size+15];
        r[N_STEPS]=r[N_FIGHTS]=0;
        // A new campaign may spend several selections outside combat.
        // Keep the diagnostic turn independent of memory reused by CUDA.
        b[TURN]=0;
        b[X_PENDING]=0;
        b[STATE_SIZE+159]=0;
        b[C_PROMPT]=0;
        if(!r[R_PHASE]) open_battle(seed);
    }
    D void potion(int a) {
        if(a>=27) { r[R_POTION+a-27]=0; return; }
        int &slot=r[R_POTION+(a-21)/2];
        int p=slot;
        slot=0;
        if (p==2) b[BLOCK]+=12;
        if (p==3) b[STR]+=2;
        if (p==5) b[ENERGY]+=2;
        if (p==1 || p==4) {
            int target=(a&1)?E0:E1;
            for(int e=E0;e<=E1;e+=11) if(b[e] && (e==target || p==4)) {
                b.hit(e,p==1?20:10,0,true);
                if (b[ENCOUNTER]>=9) Extension{b}.after_external_damage(e);
            }
        }
    }
    B_SLOW void intents() {
        if(r[R_PHASE] || r[R_OUTCOME]) return;
        if (b[ENCOUNTER]>=9) {
            Extension x{b}; x.intent(E0); x.intent(E1);
            for(int j=2;j<6;++j) if(b[enemy_slot(j)]) x.intent(enemy_slot(j));
        } else {
            b.intent(E0); b.intent(E1);
        }
    }
    D int life() {
        int sum=0;
        for(int j=0;j<6;++j) {
            int hp=b[enemy_slot(j)]; if(hp<99999999) sum+=hp;
        }
        return sum;
    }
    D float finish_victory() {
        Rng g;
        g.load(b.rng+b.n,b.n); r.commit_stream(R_SHUFFLE,g);
        g.load(b.rng+5*b.n,b.n); r.commit_stream(R_MONSTER_AI,g);
        effect_victory(b,r);
#ifdef NATIVE_FINAL
        final_victory(b,r);
#endif
#ifdef NATIVE_SPECIAL_CHOICES
        special_victory(b,r);
#endif
        if(b[PAGE_FAILURE]){r[R_OUTCOME]=2;return 0;}
        b.release_tail();
        r.after_battle(b[HP],b[FX_ESCAPE_GOLD]);
        return .25f;
    }
    __device__ __noinline__ float advance_room(int action) {
        int previous=r[R_FLOOR],act=r[R_ACT];
        float bonus=0.f;
        r.step(action);
        if(r[R_PARASOL] && r[R_PHASE]==R_SHOP && !r[R_OUTCOME] && !inv_merchant_pending(r))
            r.parasol();
        r.auto_pick();
        if(!r[R_OUTCOME] && !r[R_PHASE]) {
            // Reproducible independent encounter streams. Never consume a policy draw.
            u64 seed=r.rng[0]+0x9e3779b97f4a7c15ULL*(r[N_FIGHTS]+1);
            open_battle(seed_hash(seed));
            // Entry effects can kill every enemy before the first command.
            // Never expose a fictitious decision to end such a combat.
            if(!r[R_OUTCOME]) {
                if(b[X_CAPACITY])r[R_OUTCOME]=2;
                else if(!b[HP])r[R_OUTCOME]=-1;
                else if(b.dead()){++r[N_FIGHTS];bonus=finish_victory();}
            }
        }
        return bonus+.05f*positive(r[R_FLOOR]-previous)+positive(r[R_ACT]-act);
    }
    __device__ __noinline__ void end_player_turn() {
#ifdef NATIVE_RED
            if(!b[SX_END_STAGE]) red_end(b);
#endif
            if(b.pending_discard() || r[I_PROMPT] || b[1024] || b[C_PROMPT]) {
                // Keep the current hand while a mandatory end-of-turn autoplay
                // decision is pending. Only finish the turn when resolved.
                if(!b[SX_END_STAGE])b[SX_END_STAGE]=1;
            } else {
            if(b[SX_END_STAGE]<2) {
#ifdef NATIVE_FINAL
            final_end(b);
#endif
            skill_end(b);
            }
            special_end(b);
            // An end-of-turn autoplay can change Weak and the cached intent.
            if(b[SX_SIMPLE] || b[RED_STAMPEDE])intents();
            if(b[SX_END_STAGE])return;
#ifdef NATIVE_NECRO
            necro_end(b);
#endif
            inv_end(b,r);
            // CombatEngine.DoTurnEndAsync runs hand effects after passive orbs.
            int end_hand=b[NH];
            if(b[HP] && !b.dead())effect_end(b);
            if(b[HP] && b[NC_SELF_DOOM]>=b[HP]) { b[HP]=0;inv_rescue(b,r); }
#ifdef NATIVE_HEROES
            hero_end(b);
            if (!b.dead() && b[HP])
#endif
            {
            if (b[ENCOUNTER]>=9) Extension{b}.finish_turn(end_hand);
            else b.finish_turn();
            }
            }
    }
    B_SLOW float act(int a,bool isolated,int decision_phase) {
        ++r[N_STEPS];
        if (r[R_PHASE]) return advance_room(a);
        // UI navigation must not resume a suspended effect, consume RNG,
        // execute an autoplay or count as a sampled gameplay decision.
        if(a>=62 && decision_phase>=15 && decision_phase<=20 && decision_phase!=16) {
            int row=decision_phase==15?C_PAGE:decision_phase==17?SX_PAGE:
                decision_phase==18?NC_PAGE:decision_phase==19?S_PAGE:F_PAGE;
            b[row]+=a==62?-1:1;
            return 0;
        }
        if(decision_phase==14 && (a==7 || a==8) &&
           (r[I_PROMPT]==IP_Droplet || r[I_PROMPT]==IP_Memory || r[I_PROMPT]==I_HOLOGRAM)) {
            r[I_PAGE]+=a==7?-1:1;
            return 0;
        }
        int hp=b[HP],before=life();
#ifdef NATIVE_HEROES
        int old_turn=b[TURN];
        bool resuming_end=b[SX_END_STAGE]!=0;
#ifdef NATIVE_FINAL
        if (b[1280]) final_select(b,a); else
#endif
        if(b[S_SEL]) skill_select(b,a);else
#ifdef NATIVE_SPECIAL_CHOICES
        if (b[1024]) special_choose(b,a); else
#endif
#ifdef NATIVE_NECRO
        if (necro_mask(b)) necro_select(b,a); else
#endif
        if (b[C_PROMPT]) {
            effect_choose(b,a-1);
#ifdef NATIVE_RED
            red_finish_choice(b);
#endif
        } else if (b[STATE_SIZE+159]) {
            b[STATE_SIZE+159]=0;
            inv_play(b,r,a,enemy_slot(5));
        } else if(a==63) {
            int m=0;
            for(int j=0;j<b[NH];++j) if (b.playable(b[HAND+j]) && (type(b[HAND+j])==N_MadScience?((b[HAND+j]>>16)&15)<=3:skill_targets_one(b,type(b[HAND+j])))) m|=1<<j;
            b[STATE_SIZE+159]=m;
        } else if (inv_choice_mask(b,r)) inv_choice(b,r,a);
        else if (b[STATE_SIZE+33]) hero_select(b,a);
        else
#endif
        if (b[X_PENDING]) Extension{b}.choose(a);
        else if ((a>=21 && a<30) || a>=60) inv_use(b,r,a);
        else if (a==0) {
            end_player_turn();
        } else {
            int slot=(a-1)/2, e=(a&1)?E0:E1;
            if(a>=30) {slot=(a-30)%10; e=enemy_slot(2+(a-30)/10);}
            inv_play(b,r,slot,e);
            if(b[1148] && !b.dead() && b[HP] && !b.pending_discard()) {
                b[1148]=0;
                end_player_turn();
            }
        }
        if(!b.pending_discard() && !r[I_PROMPT] && !b[S_HERMIT_DEFER] &&
           !b[912] && !r[I_COPY] && r[I_AUTO_INDEX]>=r[I_AUTO_COUNT]) {
            while(r[I_SKILL_PENDING]>0){--r[I_SKILL_PENDING];inv_skill_counters(b,r);}
            while(r[I_TURN_FLAGS]&TF_SURV_MASK) inv_finish_deferred_play(b);
        }
        if(resuming_end && b[SX_END_STAGE] && b[HP] && !b.dead() && !b.pending_discard() && !r[I_PROMPT]) {
            inv_resume(b,r);
            if(!b.dead() && b[HP] && !b.pending_discard() && !r[I_PROMPT])end_player_turn();
        }
        // BeforeSideTurnStart / AfterPlayerTurnStartEarly (HappyFlower, FakeHappyFlower)
        // run when the turn advances, even if HandDraw (Stratagem/Hellraiser) pauses or ends combat.
        if(b[TURN]!=old_turn && b[HP]) inv_early_flowers(b,r);
        // HandDraw and any Hellraiser Strikes triggered by it complete
        // before AfterPlayerTurnStart / AfterSideTurnStart (Demon Form).
#ifdef NATIVE_RED
        if(((b[C_DEFER_TURN]&32) || b[TURN]!=old_turn) && b[HP] && !b.dead() &&
           !b.pending_discard() && !r[I_PROMPT] && !b[X_PENDING] && red_queued(b))
            red_resume(b);
#endif
#ifdef NATIVE_EFFECTS
        bool hand_draw_paused = b.pending_discard() || r[I_PROMPT] || b[X_PENDING]
#ifdef NATIVE_FINAL
            || b[F_REMAIN]
#endif
#ifdef NATIVE_RED
            || red_queued(b)
#endif
            ;
        if(b[TURN]!=old_turn && b[HP] && !b.dead() && hand_draw_paused) b[C_DEFER_TURN]|=32;
        bool run_turn_start = (b[TURN]!=old_turn && !(b[C_DEFER_TURN]&32)) ||
            ((b[C_DEFER_TURN]&32) && b[HP] && !b.dead() && !hand_draw_paused);
        if(run_turn_start) b[C_DEFER_TURN]&=~32;
#else
        bool run_turn_start = b[TURN]!=old_turn;
#endif
#ifdef NATIVE_HEROES
        if (run_turn_start && b[HP] && !b.dead()) hero_start(b);
#endif
        if (run_turn_start && b[HP] && !b.dead()) { inv_turn(b,r); special_turn(b); effect_turn(b); }
        if (run_turn_start && b[HP] && !b.dead()) skill_turn(b);
#ifdef NATIVE_FINAL
        if (run_turn_start && b[HP] && !b.dead()) final_turn(b);
        if(b[HP] && !b.dead() && !b.pending_discard())final_control(b);
#endif
#ifdef NATIVE_NECRO
        if (run_turn_start && b[HP] && !b.dead()) necro_turn(b);
#endif
#ifdef NATIVE_RED
        if (run_turn_start && b[HP] && !b.dead()) {
            // Entropy pauses AfterPlayerTurnStart. Later damage hooks
            // cannot fire before its last mandatory choice.
            if(b[F_PICK]==N_Entropy && !(b[C_DEFER_TURN]&2))b[C_DEFER_TURN]|=1;
            else red_turn(b);
        } else if((b[C_DEFER_TURN]&1) && !b[F_PICK] && b[HP] && !b.dead()) {
            b[C_DEFER_TURN]&=~1;
            red_turn(b);
        }
#endif
        if(r[R_DEFER_CROSSBOW]==2 && !b[F_PICK] && b[HP] && !b.dead()) {
            r[R_DEFER_CROSSBOW]=0;
            if(inv_generate(r,r[R_HERO],1,1,I_OPTIONS))inv_hand(b,r,generated_card(b,inv_turn_free(r[I_OPTIONS])));
        }
        if(!b[HP]) inv_rescue(b,r);
#ifdef NATIVE_SKILLS
        if(b[HP] && !b.dead()) skill_finish_hermit(b);
#endif
        if(b[HP] && !b.dead()) inv_resume(b,r);
        if(!b.pending_discard() && !r[I_PROMPT] && !b[S_HERMIT_DEFER] &&
           !b[912] && !r[I_COPY] && r[I_AUTO_INDEX]>=r[I_AUTO_COUNT]) {
            while(r[I_SKILL_PENDING]>0){--r[I_SKILL_PENDING];inv_skill_counters(b,r);}
            while(r[I_TURN_FLAGS]&TF_SURV_MASK) inv_finish_deferred_play(b);
        }
#ifdef NATIVE_SKILLS
        if(b[HP] && !b.dead()) {
            skill_finish_hermit(b);
            if(r[I_DELAYED] && b[HP] && !b.dead()) inv_resume(b,r);
        }
#endif
        if(r[R_AUTO_SKILL] || r[R_WHISPER] || r[R_PARADOX]) { intents(); ancient_start_actions(b,r); }
#ifdef NATIVE_SPECIAL_CHOICES
        if(b[HP] && !b.dead() && !b[1024]) special_control(b);
        if(b[F_AFTER_DRAW] && !b[SX_PENDING] && !b[SX_DEFER_DRAW] && !b[F_PICK]) {
            int count=b[F_AFTER_DRAW];b[F_AFTER_DRAW]=0;
            f_offer(b,N_Entropy,0,0,count);
        }
        if((b[C_DEFER_TURN]&8) && !b[F_PICK] && !b[F_AFTER_DRAW]) {
            b[C_DEFER_TURN]&=~8;
            if(b[HP] && !b.dead())run_loop(b);
        }
#endif
#ifdef NATIVE_RED
        if(b[HP] && !b.dead() && !b.pending_discard() && !b[X_PENDING] && !r[I_PROMPT]) red_resume(b);
        if((b[C_DEFER_TURN]&16) && b[HP] && !b.dead() && !b.pending_discard() && !r[I_PROMPT] && !b[X_PENDING] &&
           !b[F_AFTER_DRAW] && !b[912] && !r[I_COPY] && r[I_AUTO_INDEX]>=r[I_AUTO_COUNT] && !red_queued(b)) {
            b[C_DEFER_TURN]&=~16;
            if(b[DEMON]) inv_add_str(b,b[DEMON]);
        }
#endif
        if((b.dead() || !b[HP]) && (b[F_CATA] || b[F_FOOL] || b[F_DEPTH]))
            finish_terminal_selections(b);
        // Right Hand Hand and end-of-play effects can move a candidate
        // after the prompt was created. Never publish a stale discard slot.
        if(b[NC_CHOICE] && !necro_mask(b))nc_finish_choice(b);
        // An on-play draw can shuffle every Headbutt candidate before
        // control returns to the policy. Close an empty choice exactly once.
        if(b[C_PROMPT] && !effect_mask(b)){effect_close(b);red_finish_choice(b);}
        if(b[X_CHAINS])Extension{b}.sync_bound_hand();
        r[R_HP]=b[HP];
        float reward=(b[HP]-hp)*.0125f + (before-life())*.003f;
        if(r[R_OUTCOME]) return reward;
        if (b[X_CAPACITY]) r[R_OUTCOME]=2;
        else if (!b[HP]) r[R_OUTCOME]=-1;
        else if (b.dead()) {
            ++r[N_FIGHTS];
            if (isolated) r[R_OUTCOME]=1;
            else reward+=finish_victory();
        }
        return reward;
    }

    B_SLOW void observe(float *f) {
        r.features(f);
        f[5]=phase()/20.f;
        if(r[R_PHASE] || r[R_OUTCOME]) {
            for(int j=0;j<32;j++) f[32+j]=j<r[R_SIZE] ? (r[R_DECK+j]&2047)/1500.f : 0;
            for(int j=0;j<11;j++) f[64+j]=(r[R_PHASE]==R_SHOP||r[R_EVENT]==24)?r[R_PRICE+j]/250.f:0;
            for(int j=0;j<12;j++) f[75+j]=float(r[R_PHASE]==j);
            for(int j=0;j<6;j++) f[87+j]=float(r.has(j));
            f[93]=r[R_HERO]/5.f; f[94]=r[R_REMOVALS]/5.f; f[95]=r[R_SACRIFICE]/10.f;
            if(r[R_PHASE]==R_SMITH || r[R_PHASE]==R_TRANSFORM || r[R_PHASE]==R_REMOVE || inv_merchant_pending(r)) {
                int base=r[R_DECK_PAGE]*PAGE_CARDS;
                for(int j=base?0:32;j<PAGE_CARDS;++j)
                    f[32+j]=base+j<r[R_SIZE]?(r[R_DECK+base+j]&2047)/1500.f:0.f;
                f[86]=r[R_DECK_PAGE]*.5f;
            }
            if(r[R_PHASE]==R_PICK && r[R_LATENT]==133)
                for(int j=0;j<15;++j)f[32+j]=r[R_ORO_CARDS+j]/1500.f;
            if(r[R_BELT_OPEN])
                for(int j=5;j<inv_slots(r);++j)f[64+j]=r[inv_slot(j)]/67.f;
            if(r[R_PHASE]==R_EVENT_MENU && r[R_EVENT]==18 && r[R_STAGE])r.sphere_features(f);
            return;
        }
        f[32]=b[ENERGY]/3.f; f[33]=b[BLOCK]/30.f; f[34]=b[STR]/10.f;
        f[35]=b[PLAYED]/5.f; f[36]=b[TURN]/10.f; f[37]=b[VULN]/3.f;
        f[38]=b[X_PLAYER_WEAK]/3.f; f[39]=b[X_FRAIL]/3.f;
        f[40]=b[SHRINK]; f[41]=b[NO_DRAW]; f[42]=b[RINGING]; f[43]=b[X_PENDING]/3.f;
        f[44]=b[NH]/10.f; f[45]=b[ND]/32.f; f[46]=b[NS]/32.f; f[47]=b[NX]/32.f;
        int incoming=0;
        #pragma unroll
        for (int i=0;i<2;i++) {
            int e=i?E1:E0,k=48+i*8;
            int amount=b[e+DAMAGE]*b[e+HITS];
            f[k]=b[e+LIFE]/100.f; f[k+1]=b[e+SHIELD]/20.f; f[k+2]=b[e+POWER]/10.f;
            f[k+3]=b[e+EXPOSED]/3.f; f[k+4]=b[e+WEAK]/3.f; f[k+5]=b[e+MOVE]/64.f;
            f[k+6]=amount/30.f; f[k+7]=b[e+HITS]/3.f;
            incoming+=amount;
        }
        #pragma unroll 2
        for (int i=0;i<10;i++) {
            int c=i<b[NH]?b[HAND+i]:0, t=type(c);
            bool defend=t==DefendIronclad || t==ShrugItOff || t==Impervious;
            bool attack=(targeted(t) && t!=Tremble) || t==Whirlwind || t==Thunderclap;
            f[64+i*3]=c?(2*t+1+upgraded(c))/1500.f:0;
            // GetWithModifiers exposes canonical cost zero on X cards.
            // The actual expenditure still captures the player's energy.
            int observed_cost=c && card_index[t].cost==-1 ? -1 : b.price(c);
            if(c && b[NC_VEIL] && (effect_kw(c)&2)) observed_cost=0;
            if(observed_cost<0 && (b[NC_BORROW] || b.free_play()))
                observed_cost=b.free_play()?0:positive(observed_cost+b[NC_BORROW]);
            f[65+i*3]=c && t==N_Cascade ? -1.f/3.f :
                c && card_index[t].cost!=-2 ? observed_cost/3.f:0;
            f[66+i*3]=!c?0:defend?-1.f:attack?1.f:0.f;
        }
        f[94]=incoming/30.f;
        f[95]=(incoming-b[BLOCK])/30.f;
        f[20]=r[R_ENC]/19.f;
        f[21]=r[R_HERO]/5.f;
        for (int k=0;k<6;k++) f[22+k]=b[STATE_SIZE+21+k]/8.f;
        f[28]=b[BARRICADE]; f[29]=b[DEMON]/5.f;
        f[30]=b[X_ARTIFACT]/3.f; f[31]=b[X_DISINTEGRATION]/10.f;
#ifdef NATIVE_ORBS
        orb_features(b,f);
#endif
        inv_features(b,r,f);
        if(b[C_PROMPT]==SEL_DISCARD_TOP) {
            int start=61*b[C_PAGE];
            for(int j=0;j<61;++j)
                f[34+j]=start+j<b[NS]?(b[DISCARD+start+j]&2047)/1600.f:0;
            f[95]=b[C_PAGE]/268.f;
        }
        if(b[S_SEL]==S_FETCH_A || b[S_SEL]==S_FETCH_S || b[S_SEL]==S_FETCH_ANY || b[S_SEL]==S_SEEKER)
            skill_choice_features(b,f);
#ifdef NATIVE_SPECIAL_CHOICES
        if(b[1024]) special_selection_features(b,f);
#endif
#ifdef NATIVE_FINAL
        if(b[1280]) final_features(b,f);
        if(b[NC_CHOICE]==NC_TAKE_DISCARD || b[NC_CHOICE]==NC_CLEANSE || b[NC_CHOICE]==NC_SEANCE) {
            int n=nc_live_candidates(b),start=60*b[NC_PAGE];
            f[32]=b[NC_CHOICE];f[33]=b[NC_CHOOSE_LEFT];
            for(int i=0;i<min(60,n-start);++i) {
                int slot=b[NC_CHOICE]==NC_TAKE_DISCARD?DISCARD+start+i:
                    DRAW+b[TOP]+nc_draw_index(b,start+i);
                f[34+i]=(b[slot]&2047)/1500.f;
            }
            f[94]=b[NC_PAGE];f[95]=n/4096.f;
        }
#endif
    }
};

extern "C" __global__ void run_step(int n, int* state, int* route, u64* rng, const int* deck,
    float* features, u64* legal, float* rewards, byte* flags, int* result, int size, int hp, int level,
    int limit, int autoreset, int enc, int role, u64 seed, int mode, const long long* actions,
    int* reset_jobs,int* arena) {
    int i=blockIdx.x*blockDim.x+threadIdx.x;
    if(i>=n) return;
    // Training-only restart schedule. The simulator retains its own source
    // seed while a branch is live. Natural games use a disjoint counter.
    bool deferred=mode==4 && !reset_jobs;
    int* restart=(mode==6 || mode==7)?reset_jobs:nullptr;
    if(restart) {mode=mode==7?4:1;reset_jobs=nullptr;}
    if(mode==5) {
        if(i>=reset_jobs[0])return;
        i=reset_jobs[1+i];
    }
    // Mode 4 traverses a permutation of the lanes. The second row is built by
    // sorting device-side keys. State, RNG, actions and results stay in seed order.
    if(mode==4) { i=int(actions[n+i]); mode=1; }
    Battle b{state+i,rng+i,n,route+i,arena};
    Route r{route+i,rng+i+9*n,n};
    Campaign env{b,r};
    u64& policy=rng[17*n+i];
    if(mode==5) {
        u64 next_seed=r.rng[0]+n;
        env.start(next_seed,level,enc,deck,size,hp,role);
        policy=seed_hash(next_seed)^0x4d595df4d0f33173ULL;
        env.intents();
        u64 next=env.mask();
        r[N_LO]=int(next);
        r[N_HI]=int(next>>32);
        legal[i]=next;
        env.observe(features+i*96);
        return;
    }
    if(mode==0) {
        result[8*n+i]=0;
        env.start(seed+i,level,enc,deck,size,hp,role);
        policy=seed_hash(seed+i)^0x4d595df4d0f33173ULL;
    }
    int act=r[R_ACT], phase=env.phase(), battle=!r[R_PHASE] ? r[R_ENC] : -1;
    bool actionMode=mode==1 || mode==2, invalid=false;
    float reward=0;
    int decision=-1;
    u64 bits=actionMode?(u64(unsigned(r[N_LO])) | (u64(unsigned(r[N_HI]))<<32)):0;
    if(actionMode && !r[R_OUTCOME]) {
        long long a;
        if(mode==1) a=actions[i];
        else {
            // Uniform rank among set bits. No action CPU tensors.
            int rank=__umulhi(unsigned(Rng::mix(policy)>>32),unsigned(__popcll(bits)));
            u64 candidates=bits;
            while(rank-->0) candidates&=candidates-1;
            a=__ffsll(candidates)-1;
        }
        invalid=(a<0 || a>=64 || !((bits>>a)&1));
        if(!invalid) {
            decision=int(a);
            bool page=(a>=62 && ((r[R_PHASE] && (r[R_PHASE]==R_SMITH || r[R_PHASE]==R_REMOVE ||
                r[R_PHASE]==R_TRANSFORM || inv_merchant_pending(r))) ||
                (!r[R_PHASE] && phase>=15 && phase<=20 && phase!=16))) ||
                (phase==14 && (a==7 || a==8) &&
                (r[I_PROMPT]==IP_Droplet || r[I_PROMPT]==IP_Memory || r[I_PROMPT]==I_HOLOGRAM));
            reward=env.act(int(a),enc>=0,phase);
            if(page)phase=21;
            if(r[R_OUTCOME]==0 && r[N_STEPS]>=limit) r[R_OUTCOME]=2;
            if(r[R_OUTCOME]==1) reward+=1;
            if(r[R_OUTCOME]==-1) reward-=1;
        } else reward=-1;
    }
    env.intents();
    u64 next=env.mask();
    if(b[PAGE_FAILURE]) { b[X_CAPACITY]=100001;r[R_OUTCOME]=2;next=0; }
    if(!next && !r[R_OUTCOME]) r[R_OUTCOME]=2;
    int outcome=r[R_OUTCOME];
    if (outcome>=2 && actionMode && decision>=0) {
        // Latch structural failures across subsequent autoresets until reset().
        int err=!r[R_PHASE] && b[X_CAPACITY]?2:r[N_STEPS]>=limit?1:3;
        if(outcome==3) err=10+r[R_FAIL];
        // All saved fields describe the same transition, including reason.
        result[8*n+i]=err; result[9*n+i]=r[N_STEPS];
        result[10*n+i]=act; result[11*n+i]=r[R_FLOOR];
        result[12*n+i]=phase; result[13*n+i]=battle; result[14*n+i]=b[TURN];
        result[15*n+i]=r[R_HP]; result[16*n+i]=b[NH]+b[ND]+b[NS]+b[NX];
        result[17*n+i]=r[R_HERO]; result[18*n+i]=int(r.rng[0]); result[19*n+i]=int(r.rng[0]>>32);
        result[20*n+i]=err==2?b[X_CAPACITY]:r[R_FAIL_ID];result[21*n+i]=r[R_EVENT];result[22*n+i]=decision;result[23*n+i]=outcome;
        result[24*n+i]=env.phase();result[25*n+i]=b[1024];result[26*n+i]=b[S_SEL];
        result[27*n+i]=b[1280];result[28*n+i]=b[C_PROMPT];result[29*n+i]=r[I_PROMPT];
        for(int j=0;j<10;++j)result[(30+j)*n+i]=j<b[NH]?b[HAND+j]:0;
    }
    rewards[i]=reward;
    flags[i]=outcome==1 || outcome==-1; flags[n+i]=outcome>=2; flags[2*n+i]=invalid;
    result[i]=outcome; result[n+i]=phase; result[2*n+i]=act; result[3*n+i]=r[R_FLOOR];
    result[4*n+i]=r[N_STEPS]; result[5*n+i]=r[R_HP]; result[6*n+i]=__popcll(actionMode?bits:next);
    result[7*n+i]=battle;
    if(outcome && autoreset && actionMode) {
        u64 next_seed=r.rng[0]+n;
        if(restart) {
            int room=r[R_ROOM];
            int scene=room==R_BOSS?3:room==R_ELITE?2:room==R_MONSTER?1:0;
            restart[2*n+i]=12*r[R_HERO]+4*(act-1)+scene;
            next_seed=seed+i+u64(n)*unsigned(++restart[i]);
            if(restart[n+i]>=0){b.release_tail();return;} // restored by restart_apply
        }
        // Keep the terminal result intact. Rebuild only the live state, RNG,
        // observations and mask in the second launch on this stream.
        if(reset_jobs) {
            reset_jobs[1+atomicAdd(reset_jobs,1)]=i;
            return;
        }
        env.start(next_seed,level,enc,deck,size,hp,role);
        policy=seed_hash(next_seed)^0x4d595df4d0f33173ULL;
        env.intents();
        next=env.mask();
    }
    r[N_LO]=int(next);
    r[N_HI]=int(next>>32);
    legal[i]=next;
    if(!deferred)env.observe(features+i*96);
}

// After a grouped transition, write the public observations in physical
// lane order. Plain resets, snapshots and curriculum branches publish inline.
extern "C" __global__ void run_observe(int n,int* state,int* route,u64* rng,
        float* features,int* arena) {
    int i=blockIdx.x*blockDim.x+threadIdx.x;
    if(i<n) {
        Battle b{state+i,rng+i,n,route+i,arena};
        Route r{route+i,rng+i+9*n,n};
        Campaign{b,r}.observe(features+i*96);
    }
}
