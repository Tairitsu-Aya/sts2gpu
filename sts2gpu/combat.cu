// NVRTC translation unit. catalog.py supplies card, encounter and move enums.
// One lane owns a complete battle. All arrays use [field, lane] layout.
using u64 = unsigned long long;
using byte = unsigned char;
#ifdef NATIVE_RUN
#define D __device__ inline
#define B_SLOW __device__ __noinline__
#else
#define D __device__ __forceinline__
#define B_SLOW D
#endif
enum Field {
    HP, BLOCK, ENERGY, TURN, PLAYED, STR, VULN, SHRINK, DEMON, BARRICADE, NO_DRAW, RINGING,
    NH, ND, NS, NX, ENCOUNTER, ASC, STEPS, ROARED,
    E0, E1=E0+11, HAND=E1+11,
#ifdef NATIVE_RUN
    // Logical pile addresses preserve the compact original snapshot prefix.
    PILE_CAP=16384, DRAW=PILE_CAP, DISCARD=DRAW+PILE_CAP, EXHAUST=DISCARD+PILE_CAP,
    PILE_INLINE=256, PAGE_ROW=1664+3*(PILE_INLINE-96)+PILE_INLINE,
    PAGE_FAILURE=PAGE_ROW+1, SX_PAGE=1315, C_PAGE=1316, S_PAGE=1317,
    LARGE_MENU=EXHAUST+PILE_CAP, AUTOPLAY_CARDS=1328, TOP=340, OUTCOME, STATE_SIZE,
    X_CAPACITY=STATE_SIZE+41
#else
    DRAW=HAND+10, DISCARD=DRAW+CAP, EXHAUST=DISCARD+CAP,
    TOP=EXHAUST+CAP, OUTCOME, STATE_SIZE
#endif
};
enum MonsterField { LIFE, MAX_HP, SHIELD, POWER, EXPOSED, WEAK, PLOW, KIND, MOVE, DAMAGE, HITS };
#ifndef NATIVE_RUN
static_assert(DRAW + 3*NC == OBS && STATE_SIZE == 54+CAP*3 && NA == 21, "schema mismatch");
#endif
#ifdef NATIVE_RUN
enum { Dazed=23, Wither=24 };
enum { H_Burn=76,H_Wound,H_Slimed,H_Void,H_Fear,H_Infection,H_FranticEscape,H_Beckon,H_Toxic };
D int enemy_slot(int j) { return j==0?E0:j==1?E1:STATE_SIZE+96+(j-2)*11; }
struct Battle;
D int ext_cap_loss(Battle&,int,int,bool);
D void ext_track_loss(Battle&,int,int);
D int ext_cost(Battle&,int,int);
D bool ext_stunned_after_attack(Battle&,int);
D int inv_enchantment(int);
D bool ext_target(Battle&,int);
D bool ext_playable(Battle&,int);
#ifdef NATIVE_RED
D int red_vulnerable(Battle&);
D int red_cost(Battle&,int,int);
D bool red_can(Battle&,int);
D void red_before(Battle&,int,int);
D void red_drawn(Battle&,int);
D void red_pause_draw(Battle&,int,bool);
D bool red_has_queued_draws(Battle&);
D void red_queue_no_draw(Battle&);
D bool red_card(int);
D void red_predraw(Battle&);
D void red_play(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&,int);
D void red_after(Battle&,int,int);
D bool red_force_exhaust(Battle&);
#endif
D int inv_x_bonus(Battle&);
D void inv_fire_exhaust(Battle&,int);
D bool inv_extra_turn(Battle&);
D void inv_finish_enemies(Battle&);
D void inv_begin_enemy_side(Battle&);
D void inv_end_exhausts(Battle&,int);
D bool inv_doomed(Battle&,int);
D bool inv_dies_before_intent(Battle&,int);
D void inv_summon(Battle&,int);
D int inv_deferred_card(Battle&,int);
D bool inv_survivor_discard(Battle&,int,bool);
D bool inv_is_delayed(Battle&);
D void special_melody_draw(Battle&);
D void ext_wither_after_play(Battle&);
D void inv_play_draws(Battle&,int,bool);
D void red_juggle(Battle&,int,int);
D void red_status_loss(Battle&,int);
D void red_on_hp_loss(Battle&);
D int played_kind(int);
D bool card_sly(Battle&,int);
#ifdef NATIVE_ENCHANT
D int inv_enchant_play(Battle&,int);
D bool effect_exhaust(Battle&,int,bool);
#endif
#ifdef NATIVE_FINAL
D bool final_card(int);
D bool final_stun(Battle&,int);
D void final_before(Battle&,int,int);
D void final_discard(Battle&,int);
D void final_loc_add(Battle&,int);
D void final_loc_drop(Battle&,int);
D int final_pending_plays(Battle&);
D void final_after(Battle&,int,int);
D void final_shuffle(Battle&);
D void final_play(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&,int);
#endif
D int inv_preserve_block(Battle&);
#ifdef NATIVE_SKILLS
D int skill_price(Battle&,int,int);
D void skill_before(Battle&,int,int);
D void skill_after(Battle&,int,int);
D void skill_peak(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&,int);
D void skill_predraw(Battle&);
D void skill_return_cards(Battle&);
D void inv_sandpit(Battle&);
D int inv_hand_draw_bonus(Battle&);
D int effect_hand_draw_bonus(Battle&);
D void effect_tick_debuffs(Battle&);
D bool skill_targets_one(Battle&,int);
D int skill_shiv_bonus(Battle&);
D bool phantom_retain(Battle&,int);
D void skill_hit(Battle&,int,int,int);
D void skill_drew(Battle&,int,bool);
D void skill_finish_draw(Battle&);
D int skill_block(Battle&,int,int);
D bool skill_no_block(Battle&);
D int skill_damage(Battle&,int,int);
D void skill_disposition(Battle&,int&);
D int skill_thrash_shiv_bonus(Battle&);
D int skill_get_strangle(Battle&,int);
D void skill_add_strangle(Battle&,int,int);
D void skill_mark_sly(Battle&,int&);
D void skill_finish_hermit(Battle&);
D int s_generate(Battle&,int,int,int);
D void skill_calamity(Battle&);
D void skill_finish_serpent(Battle&,int);
#endif
#ifdef NATIVE_SPECIAL
D void sp_unlock_arrow(Battle&,int);
D int special_damage(Battle&,int,int,long long=1,long long=1);
D int special_aim_bonus(Battle&);
D int special_local_cost(Battle&,int,int);
D int special_cost(Battle&,int,int);
D void sp_victims(Battle&,int,bool);
D bool special_card(int);
D bool special_can(Battle&,int);
D void special_play(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&,int);
D void special_before(Battle&,int,int);
D void special_after(Battle&,int,int);
#ifdef NATIVE_SPECIAL_CHOICES
D void special_predraw(Battle&);
D void special_drawn(Battle&,int);
#endif
#endif
#ifdef NATIVE_NECRO
D int necro_local_cost(Battle&,int,int);
D int necro_cost(Battle&,int,int,bool);
D int replay_handle(int);
D bool nc_counter(int);
D void hopper_tag_deck(Battle&);
D int assign_handle(int,int);
D bool nc_enlightened(Battle&,int);
D void nc_set_master_sly(Battle&,int&);
D int nc_max_osty(Battle&);
D int claw_birth(Battle&,int);
D int nc_osty_count(Battle&);
D void nc_reset_melancholy_baseline(Battle&,int&);
D bool necro_card(int);
D bool necro_can(Battle&,int);
D int necro_attack(Battle&,int,int);
D void necro_hit(Battle&,int,int);
D void nc_osty_hit(Battle&,int);
D int necro_drawn(Battle&,int);
D void necro_predraw(Battle&);
D void necro_before(Battle&,int,int);
D void necro_after(Battle&,int,int);
D void necro_play(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&,int);
#endif
#ifdef NATIVE_EFFECTS
D int effect_kw(int);
D int effect_cost(Battle&,int,int,bool);
D int effect_clone_card(Battle&,int);
D void discard_after_sly(Battle&,int);
D bool effect_can(Battle&,int);
D void effect_before(Battle&,int);
D void effect_notify_block(Battle&);
D void effect_delayed_block(Battle&,int);
B_SLOW void effect_play(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&,int);
B_SLOW void effect_after(Battle&,int,int);
D void effect_finish(Battle&,int,int);
D void effect_finish_deferred(Battle&,int);
D void effect_defer_stratagem(Battle&,bool,bool);
#endif
#ifdef NATIVE_ORBS
D bool orb_card(int);
D int orb_local_price(Battle&,int,int);
D int orb_price(Battle&,int,int,bool);
D bool orb_feral_take(Battle&,int);
D void orb_before_draw(Battle&);
D void orb_play(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&,int);
D void orb_after(Battle&,int,int);
#endif
D int fx_active_move(Battle&,int);
D bool fx_can_stun(Battle&,int);
D int fx_order(Battle&,int,int);
D void ext_after_card_played(Battle&,int);
D bool ext_preserve_dead(Battle&,int);
D bool ext_finished(Battle&);
D void ext_unpowered(Battle&,int);
#ifdef NATIVE_INVENTORY
struct Route;
D int inv_override(Battle&,int,int);
D int inv_stage2(Battle&,int,int);
D int inv_cost(Battle&,int,int,bool);
B_SLOW void inv_set_turn_cost(Battle&,int&,int,bool);
B_SLOW void inv_set_turn_free(Battle&,int&);
B_SLOW void inv_add_until_played(Battle&,int&,int);
B_SLOW void inv_set_enlighten_combat(Battle&,int&);
D void inv_clone_card_ext(Battle&,int,int,int);
D void inv_add_str(Battle&,int);
D void inv_after_side_turn_end(Battle&,Route&);
D bool inv_manual_play(Battle&);
D int inv_ext_read(Battle&,int,int,int);
D bool inv_enchant_disabled(Battle&,int);
D int inv_on_paid(Battle&,int);
D int inv_sort_suffix(int);
D int inv_sort_cost(Battle&,int);
D int inv_sort_suffix(Battle&,int);
D int inv_focus(Battle&);
D int inv_orb_capacity(Battle&);
D void inv_before_card(Battle&,int,int,int);
D bool inv_star_free(int);
D int inv_turn_free(int);
D void inv_record_play_outcome(Battle&);
D bool inv_finish_deferred_play(Battle&);
D void inv_try_top(Battle&);
D int inv_energy_spent(Battle&);
D void inv_claim_attack(Battle&);
D int inv_preserve_energy(Battle&,int);
D void inv_after_card(Battle&,int,int,bool,bool,int);
D int inv_block(Battle&,int,int);
D int inv_damage(Battle&,int,int);
D int inv_final_damage(Battle&,int,int);
D int inv_hp_floor(Battle&,int);
D int inv_intent_damage(Battle&,int,int,int);
D void inv_got_hit(Battle&,int,int);
D void inv_on_death(Battle&);
D void inv_broke_block(Battle&,int);
D void necro_pet_loss(Battle&,int);
D void necro_death(Battle&);
D void inv_enemy_action(Battle&,int);
D void inv_self_loss(Battle&,int,bool blockable=false);
D void inv_shuffle(Battle&);
D int inv_drawn(Battle&,int);
D bool inv_debuff(Battle&,int,int);
D void inv_dex(Battle&,int);
D bool inv_retain(Battle&);
#endif
D int ext_damage(Battle&, int e, int base);
D void ext_before(Battle&, int e);
D void ext_after(Battle&, int e);
D int ext_block(Battle&, int raw);
D void ext_debuff(Battle&, int e, int vuln, int weak);
D void nc_debuff_applied(Battle&,int);
D int inv_debuff_value(Battle&,int);
D int inv_debuff_value(Battle&,int,bool);
#endif
#ifdef NATIVE_HEROES
enum { H_Neutralize=25,H_Survivor,H_Zap,H_Dualcast,H_FallingStar,H_Venerate,
       H_Bodyguard,H_Unleash,H_FoolishShot };
D bool hero_target(int);
D int hero_cost(int,int,int);
D bool hero_can(Battle&,int);
D void hero_play(Battle&,int,int,int&,int&,int&,int&,int&,int&);
D int hero_absorb(Battle&,int);
D void hero_after_hit(Battle&,int,bool);
D bool pool_target(int);
D int pool_cost(int,int,int);
D bool pool_can(Battle&,int);
D void pool_play(Battle&,int,int,int&,int&,int&,int&,int&,int&,int&,bool&,bool&,bool&);
D bool pool_retain(int);
D bool pool_ethereal(int);
#endif
#ifdef NATIVE_RUN
// Counters on mutable cards must survive Transfigure. Reserve an unused
// interval of the 11-bit code space for the pair (base type, extra plays).
// Copy, move, exhaust, draw and reshuffle then preserve both independently.
enum { DAGGER_HANDLES=1008, DAGGER_MAX=15, REPLAY_FIRST=736, REPLAY_FAMILIES=16, REPLAY_MAX=17 };
// Route slots after the shared relic bitmap and before deck scratch.
// Distinguish powers that share a total in the damage/price fast paths.
// These are combat-local and never part of the policy observation.
enum { TEMP_LOSS=1208, COPIED_IMBALANCED=1239, TEMP_LOSS_HIGH=1256, TEMP_HOTFIX=1262, TEMP_SYNC,
       TEMP_HYPERBEAM, TEMP_FLEX, TEMP_SPEED, TEMP_FRENZY, TEMP_TRINKET,
       TEMP_ANTICIPATE, DAMPEN_ACTIVE, TORIC_TURNS, ATTACK_DEFERRED, TORIC_NEW,
       PREPARED_HP=1274, PREPARED_ENC=1278, ATTACK_CLAIMED=1279 };
static_assert(REPLAY_FIRST+REPLAY_FAMILIES*REPLAY_MAX==DAGGER_HANDLES);
static_assert(DAGGER_HANDLES+DAGGER_MAX<=1023);
static_assert(sizeof(card_index)/sizeof(CardMeta) <= REPLAY_FIRST);
__device__ __constant__ int replay_types[REPLAY_FAMILIES]={
    H_FranticEscape,N_TheScythe,N_Guilty,N_Thrash,N_SovereignBlade,N_Rampage,N_GeneticAlgorithm,
    N_KinglyKick,N_KinglyPunch,N_RocketPunch,N_ShowOff,N_UpMySleeve,N_Dowsing,N_MadScience,
    DefendIronclad,N_Modded
};
#endif
D int raw_type(int c) { return ((c&2047)-1)/2; }
#ifdef NATIVE_RUN
// Curse effects have already resolved in effect_end. Their cards enter
// discard before the ordinary hand, even under a retain effect.
D bool ends_in_hand(int t) {
    return t==N_Debt || t==N_Regret || t==N_Decay || t==N_BadLuck || t==N_Doubt || t==N_Shame;
}
#endif
D int type(int c) {
    int t=raw_type(c);
#ifdef NATIVE_RUN
    if(t>=DAGGER_HANDLES)return N_DingyDagger;
    if(t>=REPLAY_FIRST) return replay_types[(t-REPLAY_FIRST)%REPLAY_FAMILIES];
#endif
    return t;
}
#ifdef NATIVE_RUN
// The parity bit represents upgrade one. Dingy Dagger levels above one
// use the private counter byte. A second upgrade must never change model.
D int dagger_level(int c) {return (c&(1<<29)) && (c&1)?0:((c-1)&1)+((unsigned(c)>>16)&255);}
D bool can_level(int c) {
    return (c&1) || (type(c)==N_DingyDagger && dagger_level(c)<256);
}
D void level_up(int& c) {
    if(c&1)++c;
    else if(type(c)==N_DingyDagger && dagger_level(c)<256)c+=1<<16;
}
#endif
D int sort_key(int c) {
#ifdef NATIVE_RUN
    int kind=(card_order[type(c)]*2+((c-1)&1))*65536;
    if(type(c)==N_DingyDagger)
        return kind+(((c>>16)&255)<<8)+(inv_sort_suffix(c)>>8);
    return kind+inv_sort_suffix(c);
#else
    return c;
#endif
}
D int public_sort_key(int c) {
#ifdef NATIVE_RUN
    int kind=(public_card_order[type(c)]*2+((c-1)&1))*65536;
    if(type(c)==N_DingyDagger)
        return kind+(((c>>16)&255)<<8)+(inv_sort_suffix(c)>>8);
    return kind+inv_sort_suffix(c);
#else
    return c;
#endif
}

// CardModel.CompareTo can tie even when two instances have different
// per-turn history. Match List<T>.Sort (median of three, threshold 16,
// heap fallback), including its permutation of equal keys.
struct Battle;
#ifdef NATIVE_NECRO
D u64 replay_sort_value(Battle& b,int c,int k);
#endif
template<class Item,class Value>
B_SLOW void sort_models(int n,Item item,Value value_of,bool queen=false,Battle *owner=nullptr) {
    auto key=[&](int i) {
        int c=value_of(item(i)), k=sort_key(c);
        // Model, upgrade, enchantment, affliction, then price and counters.
        if(queen)k=((k>>11)<<12)+(((c>>29)&1)<<11)+(k&2047);
#ifdef NATIVE_NECRO
        if(owner)return replay_sort_value(*owner,c,k);
#endif
        return u64(k);
    };
    auto swap_at=[&](int i,int j){int tmp=item(i);item(i)=item(j);item(j)=tmp;};
    int lo=0,hi=n-1,depth=n?2*(32-__clz(n)):0;
    u64 pending[16];int top=0;
    while(true) {
        while(hi-lo+1>16 && depth) {
            --depth;
            int mid=(lo+hi)/2;
            if(key(lo)>key(mid))swap_at(lo,mid);
            if(key(lo)>key(hi))swap_at(lo,hi);
            if(key(mid)>key(hi))swap_at(mid,hi);
            auto pivot=key(mid);swap_at(mid,hi-1);
            int a=lo,b=hi-1;
            for(;;) {
                while(key(++a)<pivot) {}
                while(key(--b)>pivot) {}
                if(a>=b)break;
                swap_at(a,b);
            }
            swap_at(a,hi-1);
            // Process the smaller side immediately, bounding stack depth
            // by log2(PILE_CAP). Partitions are independent.
            if(a-lo<hi-a) {
                pending[top++]=(a+1)|(u64(hi)<<16)|(u64(depth)<<32);
                hi=a-1;
            } else {
                pending[top++]=lo|(u64(a-1)<<16)|(u64(depth)<<32);
                lo=a+1;
            }
        }
        if(hi-lo+1>16) {
            auto sink=[&](int atIndex,int count) {
                while(atIndex*2+1<count) {
                    int child=2*atIndex+1;
                    if(child+1<count && key(lo+child)<key(lo+child+1))++child;
                    if(key(lo+atIndex)>=key(lo+child))break;
                    swap_at(lo+atIndex,lo+child);atIndex=child;
                }
            };
            int count=hi-lo+1;
            for(int j=count/2-1;j>=0;--j)sink(j,count);
            while(count>1){swap_at(lo,lo+--count);sink(0,count);}
        } else if(hi-lo==2) {
            // List<T>.Sort handles a three-item partition with three
            // compare/swaps. A generic insertion sort keeps different
            // physical copies when a smaller third card precedes a tie.
            if(key(lo)>key(lo+1))swap_at(lo,lo+1);
            if(key(lo)>key(hi))swap_at(lo,hi);
            if(key(lo+1)>key(hi))swap_at(lo+1,hi);
        } else {
            for(int i=lo+1;i<=hi;++i) {
                int pos=i,v=item(i);auto value=key(i);
                while(pos>lo && key(pos-1)>value){item(pos)=item(pos-1);--pos;}
                item(pos)=v;
            }
        }
        if(!top)break;
        u64 part=pending[--top];lo=part&65535;hi=(part>>16)&65535;depth=part>>32;
    }
}

D u64 rot(u64 x, int k) { return (x << k) | (x >> (64-k)); }

// XXH64 for exactly 16 lowercase ASCII hex digits (seed.ToString("x16")).
D u64 seed_hash(u64 seed) {
    constexpr u64 p1=11400714785074694791ULL, p2=14029467366897019727ULL,
                  p3=1609587929392839161ULL, p4=9650029242287828579ULL, p5=2870177450012600261ULL;
    u64 h = p5 + 16;
    #pragma unroll
    for (int i=0; i<2; i++) {
        u64 word = 0;
        #pragma unroll
        for (int j=0; j<8; j++) {
            u64 nibble = (seed >> (60-32*i-4*j)) & 15;
            word |= (nibble + (nibble<10 ? 48 : 87)) << (8*j);
        }
        h = rot(h ^ (rot(word*p2,31)*p1),27)*p1 + p4;
    }
    h = (h ^ (h>>33))*p2;
    h = (h ^ (h>>29))*p3;
    return h ^ (h>>32);
}

struct Rng {
    u64 a,b,c,d;
    D static u64 mix(u64& x) {
        u64 z = (x += 0x9e3779b97f4a7c15ULL);
        z = (z ^ (z>>30))*0xbf58476d1ce4e5b9ULL;
        z = (z ^ (z>>27))*0x94d049bb133111ebULL;
        return z ^ (z>>31);
    }
    D void init(u64 seed) { a=mix(seed); b=mix(seed); c=mix(seed); d=mix(seed); }
    D u64 next() {
        u64 y=rot(b*5,7)*9, t=b<<17;
        c^=a; d^=b; b^=c; a^=d; c^=t; d=rot(d,45);
        return y;
    }
    D double uniform() { return double(next()>>11)*0x1p-53; }
    D int index(int count) { return int(uniform()*count); }
    D void save(u64* x, int n) { x[0]=a; x[n]=b; x[2*n]=c; x[3*n]=d; }
    D void load(u64* x, int n) { a=x[0]; b=x[n]; c=x[2*n]; d=x[3*n]; }
};

D int upgraded(int card) { return (card-1)&1; }
D bool targeted(int t) {
#ifdef NATIVE_HEROES
    if(t>=76) return card_index[t].aim==1;
    if(t>=40) return pool_target(t);
    if(t>=25) return hero_target(t);
#endif
    return t==StrikeIronclad || t==Bash || t==Bludgeon || t==BodySlam || t==FiendFire ||
           t==Hemokinesis || t==IronWave || t==PommelStrike || t==Tremble ||
           t==TwinStrike || t==Uppercut;
}
D int cost(int t, int u, int energy) {
#ifdef NATIVE_HEROES
    if(t>=76) return card_index[t].cost==-2?energy:u?card_index[t].plus:card_index[t].cost;
    if(t>=40) return pool_cost(t,u,energy);
    if(t>=25) return hero_cost(t,u,energy);
#endif
    switch (t) {
        case Whirlwind: return energy;
        case BattleTrance: case Bloodletting: case Offering: return 0;
        case BodySlam: return 1-u;
        case Bash: case FiendFire: case Impervious: case Uppercut: return 2;
        case Barricade: return 3-u;
        case DemonForm: case Bludgeon: return 3;
        default: return 1;
    }
}
D int positive(int x) { return x > 0 ? x : 0; }

struct Battle {
    int *s;
    u64 *rng; // episode seed, then two independent xoshiro256** states
    int n;
    int *inv=nullptr;
#ifdef NATIVE_RUN
    // A page contains four cold tails and selection scratch for one fight. Ownership is
    // lane-local. A bitmap word covers 32 pages and is updated atomically.
    int *arena=nullptr;
    D void release_tail() const {
        int page=s[u64(PAGE_ROW)*n]-1;
        if(page>=0) {
            atomicAnd(reinterpret_cast<unsigned*>(arena+1)+(page>>5),~(1u<<(page&31)));
            s[u64(PAGE_ROW)*n]=0;
        }
        s[u64(PAGE_FAILURE)*n]=0;
    }
    B_SLOW int& cold(int pile,int slot) const {
        int& owner=s[u64(PAGE_ROW)*n];
        int words=arena[0];
        if(!owner) {
            for(int j=0;j<words && !owner;++j) {
                unsigned *addr=reinterpret_cast<unsigned*>(arena+1)+j;
                unsigned bits=atomicAdd(addr,0u);
                while(~bits) {
                    unsigned pos=__ffs(~bits)-1, flag=1u<<pos;
                    bits=atomicOr(addr,flag);
                    if(!(bits&flag)){owner=1+32*j+pos;break;}
                }
            }
        }
        if(!owner || unsigned(pile)>5 || unsigned(slot)>=PILE_CAP) {
            s[u64(PAGE_FAILURE)*n]=1;
            // Never alias an adjacent lane, even on an exhausted pool.
            return s[u64(1664)*n];
        }
        constexpr int TAIL=PILE_CAP-PILE_INLINE;
        u64 base=1+words+u64(owner-1)*(4*TAIL+2*PILE_CAP);
        if(pile>=4) return arena[base+4*TAIL+(pile-4)*PILE_CAP+slot];
        return arena[base+pile*TAIL+slot-PILE_INLINE];
    }
#endif
    D int& operator[](int k) const {
#ifdef NATIVE_RUN
        // The common case stays in the original 96 rows per pile. Long
        // battles use a cold SoA tail. No clearing or copying that tail at
        // battle start. 64-bit offsets matter at >131k parallel games.
        if(k>=DRAW) {
            int pile=(k-DRAW)/PILE_CAP,slot=k&(PILE_CAP-1);
            if(pile<3 && slot<96)k=52+pile*96+slot;
            else if(slot>=PILE_INLINE)return cold(pile,slot);
            else {
                int index=pile<3?1664+pile*(PILE_INLINE-96)+slot-96:
                    1664+3*(PILE_INLINE-96)+slot;
                return s[u64(index)*n];
            }
        }
#endif
        return s[u64(k)*n];
    }
    D bool dead() {
#ifdef NATIVE_RUN
        if((*this)[ENCOUNTER]>=20) return ext_finished(*this);
#endif
        return !s[E0*n] && !s[E1*n];
    }
#ifdef NATIVE_RUN
    D bool free_play() {
        return (*this)[1149]>0 || (inv && (*this)[913]==5 && inv[1024ULL*n]);
    }
#endif
    D int local_price(int c) {
        int t=type(c),raw=cost(t,upgraded(c),(*this)[ENERGY]);
#ifdef NATIVE_RUN
        raw=inv_override(*this,c,raw);
        if(t==H_FranticEscape || t==N_Modded) raw+=
#ifdef NATIVE_NECRO
            nc_enlightened(*this,c)?min((c>>16)&255,inv_ext_read(*this,c,0,255)):
#endif
            ((c>>16)&255);
#ifdef NATIVE_EFFECTS
        if(t==N_Stomp) raw-=positive((*this)[STATE_SIZE+160]-inv_ext_read(*this,c,0,255));
#endif
#ifdef NATIVE_ORBS
        raw=orb_local_price(*this,c,raw);
#endif
#ifdef NATIVE_SPECIAL
        raw=special_local_cost(*this,c,raw);
#endif
#ifdef NATIVE_NECRO
        raw=necro_local_cost(*this,c,raw);
#endif
#ifdef NATIVE_SKILLS
        raw=skill_price(*this,c,raw);
#endif
#endif
        return positive(raw);
    }
    D int price(int c,bool hand_or_play=true) {
#ifdef NATIVE_RUN
        int t=type(c);
        if(card_index[t].cost==-2) {
#ifdef NATIVE_INVENTORY
            return inv_cost(*this,c,cost(t,upgraded(c),(*this)[ENERGY]),hand_or_play);
#else
            return cost(t,upgraded(c),(*this)[ENERGY]);
#endif
        }
#endif
        int raw=local_price(c);
#ifdef NATIVE_RUN
#ifdef NATIVE_INVENTORY
        raw=inv_stage2(*this,c,raw);
#endif
        raw=ext_cost(*this,c,raw);
#ifdef NATIVE_NECRO
        raw=necro_cost(*this,c,raw,hand_or_play);
#endif
#ifdef NATIVE_SPECIAL
        raw=special_cost(*this,c,raw);
#ifdef NATIVE_SPECIAL_CHOICES
        if(hand_or_play && free_play()) return 0;
#endif
#endif
#ifdef NATIVE_EFFECTS
        raw=effect_cost(*this,c,raw,hand_or_play);
#endif
#ifdef NATIVE_RED
        if(hand_or_play)raw=red_cost(*this,c,raw);
#endif
#ifdef NATIVE_INVENTORY
        raw=inv_cost(*this,c,raw,hand_or_play);
#endif
#endif
        return raw;
    }
    D bool tough() const { return (*this)[ASC]>=8; }
    D int hard() const { return (*this)[ASC]>=9; }

    B_SLOW void shuffle(bool first) {
        Battle& x=*this;
        if (!first) {
            // StableShuffle canonicalizes by model ID and upgrade before Fisher-Yates.
            x[ND]=x[NS]; x[NS]=0;
            for (int i=0;i<x[ND];++i)x[DRAW+i]=x[DISCARD+i];
            sort_models(x[ND],[&](int i)->int&{return x[DRAW+i];},[](int c){return c;},
#ifdef NATIVE_RUN
                x[STATE_SIZE+16]!=0,&x
#else
                false
#endif
            );
        }
        x[TOP]=0;
        Rng parent, child;
        parent.load(rng+n,n);
        child.init(parent.next());
        parent.save(rng+n,n);
        for (int i=x[ND]-1; i>0; --i) {
            int j=child.index(i+1), tmp=x[DRAW+i];
            x[DRAW+i]=x[DRAW+j]; x[DRAW+j]=tmp;
        }
#ifdef NATIVE_INVENTORY
        if(!first) inv_shuffle(x);
#ifdef NATIVE_FINAL
        if(!first) final_shuffle(x);
#endif
#endif
    }
    B_SLOW void draw(int count,bool hand_draw=false,bool resumed=false) {
        Battle& x=*this;
        if (x[NO_DRAW]) return;
#ifdef NATIVE_RUN
        if(!resumed && inv && hand_draw) {
            if(!x[HP] || dead())return;
            count+=inv_hand_draw_bonus(x)+effect_hand_draw_bonus(x);
        }
        if(!resumed && inv && inv[886*n]==182) {
            // Fiddle blocks non-hand draws only during its owner's side.
            if(!hand_draw && !inv[437ULL*n])return;
            if(hand_draw) count+=2;
        }
        if(hand_draw && !resumed && x[TURN]==1)count=min(10,max(count,x[530]));
#endif
#ifdef NATIVE_FINAL
        if(x[1280]==N_Stratagem){x[1281]+=positive(count);return;}
#endif
        while (count-- && x[NH]<10) {
            if (!x[ND]) {
                if (!x[NS] || dead()) break;
                shuffle(false);
#ifdef NATIVE_FINAL
                if(x[1280]) { x[1281]+=count+1; return; }
                if(!x[ND])break;
#endif
            }
            int c=x[DRAW+x[TOP]++];
            x[HAND+x[NH]++]=c;
            --x[ND];
#ifdef NATIVE_RUN
            ++x[STATE_SIZE+189]; // C_EARLY, full combat draw count including pre-relic draws
            if(!hand_draw) ++x[STATE_SIZE+164]; // C_EXTRA, live CountCardsDrawnOutsideHandDrawThisTurn
            if(type(c)==H_Void) x[ENERGY]=positive(x[ENERGY]-1);
#ifdef NATIVE_INVENTORY
            count+=inv_drawn(x,c);
#ifdef NATIVE_SKILLS
            skill_drew(x,c,hand_draw);
#endif
#ifdef NATIVE_NECRO
            count+=necro_drawn(x,c);
#endif
#ifdef NATIVE_SPECIAL_CHOICES
            special_drawn(x,c);
#endif
#ifdef NATIVE_RED
            red_drawn(x,c);
            if (x[800]) { red_pause_draw(x,count,hand_draw); return; }
#endif
#endif
#endif
        }
    }
    D void spawn(int e, int kind, int move, int low, int count, Rng& niche) {
        Battle& x=*this;
        int other = e==E1 ? x[E0+MAX_HP] : 0;
        bool skip=other>=low && other<low+count && count>1;
        int rolled=low+niche.index(count-int(skip));
        x[e+LIFE]=x[e+MAX_HP]=rolled+int(skip && rolled>=other);
        x[e+KIND]=kind; x[e+MOVE]=move;
    }
    D void reset(const int* deck, int size, int hp, int asc, int enc, u64 seed,
                 int stride=1, int initial_draw=5, Rng *prepared=nullptr) {
        Battle& x=*this;
        for(int k=0; k<HAND; ++k) x[k]=0;
        x[OUTCOME]=0; x[HP]=hp; x[TURN]=1; x[ENERGY]=3; x[ASC]=asc;
        rng[0]=seed;
        u64 h=seed_hash(seed);
        Rng parent,niche,ai;
        parent.init(h+0x2ad1d778c87c9714ULL); parent.save(rng+n,n);
        ai.init(h+0x5aceec82dac3a1a7ULL); ai.save(rng+5*n,n);
        niche.init(h+0x1713d477d45afac5ULL);
        if(prepared) {
            prepared[0].save(rng+n,n);
            prepared[1].save(rng+5*n,n);
            niche=prepared[2];
        }
        if (enc<0) enc=int(h % (-enc));
        x[ENCOUNTER]=enc;
        switch (enc) {
            case E_LoneNibbit: case E_Nibbits:
                spawn(E0,M_Nibbit,enc==E_Nibbits ? SLICE_MOVE : BUTT_MOVE,tough()?44:42,5,niche);
                if(enc==E_Nibbits) spawn(E1,M_Nibbit,HISS_MOVE,tough()?44:42,5,niche);
                break;
            case E_ShrinkerBeetle: case E_ShrinkerBeetleAndFuzzyWurmCrawler:
                spawn(E0,M_ShrinkerBeetle,SHRINKER_MOVE,tough()?40:38,3,niche);
                if(enc==E_ShrinkerBeetle) break;
                // fall through to the second slot
            case E_FuzzyWurmCrawler:
                spawn(enc==E_FuzzyWurmCrawler?E0:E1,M_FuzzyWurmCrawler,FIRST_ACID_GOOP,
                      tough()?58:55,tough()?2:3,niche);
                break;
            case E_Mawler: spawn(E0,M_Mawler,CLAW_MOVE,tough()?76:72,1,niche); break;
            case E_BygoneEffigy: spawn(E0,M_BygoneEffigy,SLEEP_MOVE,tough()?132:127,1,niche); break;
            case E_Byrdonis: spawn(E0,M_Byrdonis,SWOOP_MOVE,tough()?90:81,tough()?1:4,niche); break;
            case E_CeremonialBeast:
                spawn(E0,M_CeremonialBeast,STAMP_MOVE,tough()?262:252,1,niche); break;
        }
        if(prepared) prepared[2]=niche;
        x[ND]=size;
#ifdef NATIVE_NECRO
        int shows=0;
#endif
        for(int i=0;i<size;++i) {
            int offset=i;
#ifdef NATIVE_RUN
            if(prepared && i>=32)offset+=1056;
#endif
            int c=deck[u64(offset)*stride];
#ifdef NATIVE_NECRO
            if(prepared && type(c)==N_ShowOff) {
                if(++shows>REPLAY_MAX){x[X_CAPACITY]=60000+__LINE__;return;}
                c=assign_handle(c,shows);
                x.inv[u64(1097+shows)*n]=0;
            }
#endif
            x[DRAW+i]=c;
        }
#ifdef NATIVE_NECRO
        if(prepared && enc==E_ThievingHopperWeak) hopper_tag_deck(x);
#endif
        shuffle(true);
        if (initial_draw) draw(initial_draw);
    }

    D void intent(int e) {
        Battle& x=*this;
        int d=0, hits=1, h=hard();
        switch (x[e+MOVE]) {
            case BUTT_MOVE: d=12+h; break;
            case SLICE_MOVE: d=6+h; break;
            case FIRST_ACID_GOOP: case ACID_GOOP: d=4+2*h; break;
            case CHOMP_MOVE: d=7+h; break;
            case STOMP_MOVE: d=x[e+KIND]==M_ShrinkerBeetle?13+h:15+2*h; break;
            case RIP_AND_TEAR_MOVE: d=14+2*h; break;
            case CLAW_MOVE: d=4+h; hits=2; break;
            case SLASHES_MOVE: d=13+2*h; break;
            case PECK_MOVE: d=3+h; hits=3; break;
            case SWOOP_MOVE: d=17+2*h; break;
            case PLOW_MOVE: d=18+2*h; break;
            case CRUSH_MOVE: d=17+2*h; break;
            default: hits=0;
        }
#ifdef NATIVE_INVENTORY
        x[e+DAMAGE]=hits?inv_intent_damage(x,e,d,2):0;
#else
        x[e+DAMAGE]=hits ? positive(d+x[e+POWER]) * (x[e+WEAK]?3:4) * (x[VULN]?3:2) / 8 : 0;
#endif
        x[e+HITS]=hits;
    }
    D int mawler_next(int move) {
        Battle& x=*this;
        Rng ai; ai.load(rng+5*n,n);
        int rip=move!=RIP_AND_TEAR_MOVE, roar=!x[ROARED], claw=move!=CLAW_MOVE;
        float w=float(ai.uniform()*(rip+roar+claw));
        ai.save(rng+5*n,n);
        return w<=rip ? RIP_AND_TEAR_MOVE : w<=rip+roar ? ROAR_MOVE : CLAW_MOVE;
    }
    D void enemy_turn(int e) {
        Battle& x=*this;
        if (!x[e+LIFE] || !x[HP]) return;
#ifdef NATIVE_FINAL
        if(final_stun(x,e)) {
            x[e+SHIELD]=0;
            x[e+POWER]+=x[e+KIND]==M_Byrdonis;
            x[e+EXPOSED]=positive(x[e+EXPOSED]-1);
            x[e+WEAK]=positive(x[e+WEAK]-1);
            return;
        }
#endif
        x[e+SHIELD]=0;
#ifdef NATIVE_INVENTORY
        int planned=x[e+MOVE];
        inv_enemy_action(x,e);
        // A hit can interrupt the attacker's pending move (Plow).
        if(!x[e+LIFE])return;
        if(x[e+MOVE]!=planned) {
            x[e+EXPOSED]=positive(x[e+EXPOSED]-1);x[e+WEAK]=positive(x[e+WEAK]-1);return;
        }
#else
        int amount=x[e+DAMAGE]*x[e+HITS];
        int taken=positive(amount-x[BLOCK]);
#ifdef NATIVE_HEROES
        taken=hero_absorb(x,taken);
#endif
        x[HP]=positive(x[HP]-taken);
        x[BLOCK]=positive(x[BLOCK]-amount);
#endif
        if (!x[HP]) return;
        int &m=x[e+MOVE], &str=x[e+POWER];
        switch(m) {
            case BUTT_MOVE: m=SLICE_MOVE; break;
            case SLICE_MOVE: x[e+SHIELD]=5+tough(); m=HISS_MOVE; break;
            case HISS_MOVE: str+=2+hard(); m=BUTT_MOVE; break;
            case FIRST_ACID_GOOP: m=INHALE; break;
            case INHALE: str+=7; m=ACID_GOOP; break;
            case ACID_GOOP: m=FIRST_ACID_GOOP; break;
            case SHRINKER_MOVE: x[SHRINK]=-1; m=CHOMP_MOVE; break;
            case CHOMP_MOVE: m=STOMP_MOVE; break;
            case STOMP_MOVE: m=x[e+KIND]==M_ShrinkerBeetle?CHOMP_MOVE:CRUSH_MOVE; break;
            case CLAW_MOVE: case RIP_AND_TEAR_MOVE: case ROAR_MOVE:
                if (m==ROAR_MOVE) { x[VULN]+=3; x[ROARED]=1; }
#ifdef NATIVE_INVENTORY
                if(x.inv && inv_dies_before_intent(x,e==E1))break;
#endif
                m=mawler_next(m); break;
            case SLEEP_MOVE: m=WAKE_MOVE; break;
            case WAKE_MOVE: str+=10; m=SLASHES_MOVE; break;
            case SWOOP_MOVE: ++str; m=PECK_MOVE; break;
            case PECK_MOVE: ++str; m=SWOOP_MOVE; break;
            case STAMP_MOVE: x[e+PLOW]=hard()?160:150; m=PLOW_MOVE; break;
            case PLOW_MOVE: str+=2; break;
            case STUNNED: m=BEAST_CRY_MOVE; break;
            case BEAST_CRY_MOVE: x[RINGING]=1; m=STOMP_MOVE; break;
            case CRUSH_MOVE: str+=3+hard(); m=BEAST_CRY_MOVE; break;
        }
        x[e+EXPOSED]=positive(x[e+EXPOSED]-1);
        x[e+WEAK]=positive(x[e+WEAK]-1);
    }
    D void finish_turn() {
        Battle& x=*this;
        int retained=0,exhaustedBefore=x[NX];
#ifdef NATIVE_RUN
        for(int i=0;i<x[NH];++i) {
            int c=x[HAND+i];
            if((ends_in_hand(type(c)) || type(c)==Wither || type(c)==H_Burn ||
                type(c)==H_Toxic || type(c)==H_Infection) && !(effect_kw(c)&2))
                x[DISCARD+x[NS]++]=c;
        }
#endif
        for (int i=0;i<x[NH];++i) {
            int c=x[HAND+i];
#ifdef NATIVE_HEROES
            if(ends_in_hand(type(c)) && !(effect_kw(c)&2)) continue;
            if(type(c)==Wither || type(c)==H_Burn || type(c)==H_Toxic || type(c)==H_Infection) {
                int loss=type(c)==H_Burn?2:type(c)==H_Toxic?5:3;
                int unblocked=positive(loss-x[BLOCK]);
                x[BLOCK]=positive(x[BLOCK]-loss);
                int prior=x[HP];
                inv_self_loss(x,unblocked,true);
                red_status_loss(x,prior);
                if(pool_ethereal(c) || (effect_kw(c)&2)) x[EXHAUST+x[NX]++]=c;
                continue;
            }
            // Ethereal exhausts during the side-end hand effects, before Retain.
            if (pool_ethereal(c) || (effect_kw(c)&2) || type(c)==AscendersBane || type(c)==Dazed) { x[EXHAUST+x[NX]++]=c; continue; }
            if(type(c)==H_Void || type(c)==H_Fear) {x[EXHAUST+x[NX]++]=c;continue;}
            x[HAND+retained++]=c;continue;
#endif
            if (type(c)==AscendersBane || type(c)==23) x[EXHAUST+x[NX]++]=c;
            else x[DISCARD+x[NS]++]=c;
        }
        x[NH]=retained; x[RINGING]=0;
#ifdef NATIVE_SCHEDULER
        inv_end_exhausts(x,x[NX]-exhaustedBefore);
        x[NO_DRAW]=0;
        if(x[HP] && !x.dead() && inv_extra_turn(x)) return;
        inv_begin_enemy_side(x);
        if(!x[HP] || x.dead())return;
#else
        x[NO_DRAW]=0;
#endif
        // Incoming damage has already been computed with the current vulnerable duration.
        x[VULN]=positive(x[VULN]-1);
#ifdef NATIVE_RUN
        effect_tick_debuffs(x);
#endif
        enemy_turn(E0); enemy_turn(E1);
        if (!x[HP]) return;
#ifdef NATIVE_INVENTORY
        inv_finish_enemies(x);
        if(x.dead() || !x[HP])return;
        if(!x[BARRICADE]) x[BLOCK]=inv_preserve_block(x);
        skill_predraw(x);
#else
        if (!x[BARRICADE]) x[BLOCK]=0;
#endif
#ifdef NATIVE_INVENTORY
        ++x[TURN]; x[ENERGY]=inv_preserve_energy(x,3); x[PLAYED]=0;
#else
        ++x[TURN]; x[ENERGY]=3; x[PLAYED]=0;
#endif
#ifndef NATIVE_INVENTORY
        x[STR]+=x[DEMON];
#endif
#ifdef NATIVE_ORBS
        orb_before_draw(x);
#endif
#ifdef NATIVE_NECRO
        necro_predraw(x);
#endif
#ifdef NATIVE_RED
        red_predraw(x);
#endif
#ifdef NATIVE_SPECIAL_CHOICES
        special_predraw(x);
        if(x[1024]) x[1150]=5;
        else
#endif
        draw(5,true);
    }

    D void clear_dead(int e) {
        Battle& x=*this;
#ifdef NATIVE_RUN
        if(x[ENCOUNTER]>=20 && ext_preserve_dead(x,e))return;
#endif
        if(x[e+KIND]==M_ShrinkerBeetle)x[SHRINK]=0;
        for(int i=1;i<11;++i)x[e+i]=0;
    }
    // DamageResult.WasTargetKilled survives resurrection by AfterDeath.
    B_SLOW bool hit(int e,int base,int shrink,bool unpowered=false) {
        Battle& x=*this;
        if (!x[e+LIFE]) return false;
#ifdef NATIVE_INVENTORY
        if(!unpowered) base=inv_damage(x,e,base);
#ifdef NATIVE_SPECIAL
        if(!unpowered) base+=special_aim_bonus(x);
#endif
#ifdef NATIVE_NECRO
        if(!unpowered) base=necro_attack(x,e,base);
#endif
#endif
        int slow = x[e+KIND]==M_BygoneEffigy ? x[PLAYED] : 0;
#ifdef NATIVE_RUN
        if(x[e+KIND]==M_BygoneEffigy)slow+=x[1214];
#endif
#ifdef NATIVE_FINAL
        // Slow responds to completed card plays. A suspended parent
        // remains in Play until all its selected children finish.
        if(slow)slow=positive(slow-final_pending_plays(x));
#endif
        int damage = (base+x[STR]) * (x[e+EXPOSED]?3:2) * (shrink?7:10) * (10+slow) / 200;
#ifdef NATIVE_SPECIAL
        if(x[ENCOUNTER]<9 && !unpowered)
#ifdef NATIVE_RED
            damage=special_damage(x,e,base+x[STR],(long long)(x[e+EXPOSED]?red_vulnerable(x):100)*(shrink?7:10)*(10+slow)*(x[STATE_SIZE+6]?3:4),40000);
#else
            damage=special_damage(x,e,base+x[STR],(long long)(x[e+EXPOSED]?3:2)*(shrink?7:10)*(10+slow)*(x[STATE_SIZE+6]?3:4),800);
#endif
#endif
#ifdef NATIVE_RUN
        if(!unpowered && x[ENCOUNTER]>=9) {
            ext_before(x,e);
            damage=ext_damage(x,e,base);
        }
        if(unpowered) damage=base;
#ifdef NATIVE_INVENTORY
        else damage=skill_damage(x,e,inv_final_damage(x,e,damage));
#endif
#endif
#ifdef NATIVE_SPECIAL_CHOICES
        if(!unpowered && x[1026]) damage=x[1026];
#endif
        // Negative Strength cannot turn a hit into enemy block.
        damage=positive(damage);
        int loss=positive(damage-x[e+SHIELD]);
#ifdef NATIVE_RUN
        if(x[ENCOUNTER]>=20) loss=ext_cap_loss(x,e,loss,unpowered);
#ifdef NATIVE_INVENTORY
        if(!unpowered)loss=inv_hp_floor(x,loss);
        ext_track_loss(x,e,loss);
#endif
#endif
        // DamageResult.TotalDamage includes block and capped HP loss.
        int absorbed=min(x[e+SHIELD],damage);
        int applied=absorbed+min(x[e+LIFE],loss);
        bool broke_block=x[e+SHIELD]>0 && damage>=x[e+SHIELD];
        x[e+SHIELD]=positive(x[e+SHIELD]-damage);
        x[e+LIFE]=positive(x[e+LIFE]-loss);
        bool fatal_hit=!x[e+LIFE];
#ifdef NATIVE_NECRO
        if(fatal_hit)necro_death(x);
        // AfterDamageGiven precedes a lethal target's death listeners
        // and the removal of its temporary debuffs.
        if(!unpowered)nc_osty_hit(x,e);
#endif
#ifdef NATIVE_HEROES
        hero_after_hit(x,e,unpowered);
#endif
#ifdef NATIVE_RUN
        if(x[ENCOUNTER]>=9) {
            if(unpowered) ext_unpowered(x,e);
            else ext_after(x,e);
        }
#ifdef NATIVE_INVENTORY
        if(broke_block && x[e+LIFE])inv_broke_block(x,e);
        if(!unpowered) inv_got_hit(x,e,applied);
        if(fatal_hit) inv_on_death(x);
        // DamageResult.TotalDamage + OverkillDamage includes absorbed
        // block and the capped loss, even when the attack is lethal.
        if(!unpowered) skill_hit(x,e,absorbed+loss,fatal_hit?0:loss);
#ifdef NATIVE_NECRO
        if(!unpowered) necro_hit(x,e,applied);
#endif
#endif
#endif
        if (!x[e+LIFE]) {
            clear_dead(e);
        } else if (loss && x[e+LIFE]<=x[e+PLOW]) {
            x[e+PLOW]=x[e+POWER]=0;
#ifdef NATIVE_RUN
            int slot=e==E0?0:e==E1?1:2+(e-(STATE_SIZE+96))/11;
            if(x.inv) x.inv[u64(404+slot)*x.n]=0;
            x[TEMP_LOSS+slot]=x[TEMP_LOSS_HIGH+slot]=0;
#endif
            x[e+MOVE]=STUNNED;
            // A passive hit can break Plow after the last player decision,
            // with no intervening intent refresh before enemy_turn.
            x[e+DAMAGE]=x[e+HITS]=0;
        }
        return fatal_hit;
    }
    D bool playable(int c) {
        Battle& x=*this;
#ifdef NATIVE_SPECIAL
        if(!special_can(x,c)) return false;
#endif
#ifdef NATIVE_NECRO
        if(!necro_can(x,c)) return false;
#endif
#ifdef NATIVE_RED
        if(!red_can(x,c)) return false;
#endif
#ifdef NATIVE_EFFECTS
        if(!effect_can(x,c)) return false;
#endif
#ifdef NATIVE_HEROES
        if(type(c)>=76 && ((effect_kw(c)&16) || (!(
#ifdef NATIVE_INVENTORY
            inv_star_free(c)
#else
            (c&(1<<28))
#endif
        ) && !x.free_play() && x[STATE_SIZE+21]<card_index[type(c)].stars))) return false;
        if(type(c)>=40 && type(c)<76 && !pool_can(x,c)) return false;
        if(type(c)>=25 && type(c)<40 && !hero_can(x,c)) return false;
#endif
#ifdef NATIVE_RUN
        if(x[ENCOUNTER]>=20 && !ext_playable(x,c)) return false;
        if (type(c)==Dazed || type(c)==Wither || (x[STATE_SIZE+2] && x[PLAYED]>=3)) return false;
#endif
        return type(c)!=AscendersBane && !(x[RINGING] && x[PLAYED]) &&
            price(c)<=x[ENERGY];
    }
    B_SLOW void play(int slot,int e) {
        Battle& x=*this;
        int c=slot==10 && x.inv ? x.inv[447*x.n]:x[HAND+slot], t=type(c), u=upgraded(c);
#ifdef NATIVE_INVENTORY
        // A free execution is not a permanent price change on the instance.
        int beforePayment=c;
#ifdef NATIVE_EFFECTS
        x[952]=(c&(1<<28))?2:0;
#endif
        if(slot==10)c|=1<<28;
#endif
        int spend=price(c);
#ifdef NATIVE_INVENTORY
        // Autoplay uses the in-flight slot. A Confused card keeps its
        // combat price but doesn't spend energy during free execution.
        if(slot==10 && (c&(1<<28)) && card_index[t].cost!=-2)spend=0;
#endif
#ifdef NATIVE_INVENTORY
        // Starter and common pool card handlers charge stars during resolution.
        // Keep their original free-play flag even after the card leaves hand.
        int paidFlags=inv_star_free(c)?(1<<28):0;
        if(t>=85 && !inv_star_free(c) && !x.free_play() && t!=N_Stardust) x[STATE_SIZE+21]-=card_index[t].stars;
        inv_before_card(x,c,e,beforePayment);
        c=inv_on_paid(x,c);
#endif
        if(!(slot==10 && (c&(1<<28)))) x[ENERGY]-=spend;
        if(slot!=10) {
            --x[NH];
            for (int i=slot;i<x[NH];++i) x[HAND+i]=x[HAND+i+1];
        }
#ifdef NATIVE_EFFECTS
        effect_before(x,c);
        skill_before(x,c,e);
#endif
#ifdef NATIVE_SPECIAL
        special_before(x,c,e);
#endif
#ifdef NATIVE_FINAL
        final_before(x,c,e);
#endif
#ifdef NATIVE_RED
        red_before(x,c,e);
#endif
#ifdef NATIVE_NECRO
        necro_before(x,c,e);
#endif

        int dmg=-1, block=0, repeats=1, extra=0, vuln=0, weak=0, self=0;
        bool power=false, exhaust=false, aoe=false;
        switch (t) {
            case StrikeIronclad: dmg=6+3*u; break;
            case DefendIronclad: block=5+3*u; break;
            case Bash: dmg=8+2*u; vuln=2+u; break;
            case IronWave: block=dmg=5+2*u; break;
            case TwinStrike: dmg=5+2*u; repeats=2; break;
            case Bludgeon: dmg=32+10*u; break;
            case ShrugItOff: block=8+3*u; extra=1; break;
            case PommelStrike: dmg=9+u; extra=1+u; break;
            case BodySlam: dmg=x[BLOCK]; break;
            case Uppercut: dmg=13; weak=vuln=1+u; break;
            case Thunderclap: dmg=4+3*u; vuln=1; aoe=true; break;
            case Whirlwind: dmg=5+3*u; repeats=spend; aoe=true;
#ifdef NATIVE_INVENTORY
                repeats+=inv_x_bonus(x);
#endif
                break;
            case Tremble: vuln=3+u; exhaust=true; break;
            case Impervious: block=30+10*u; exhaust=true; break;
            case Inflame: power=true; x[STR]+=2+u; break;
            case DemonForm: power=true; x[DEMON]+=3+u; break;
            case Barricade: power=true; ++x[BARRICADE]; break;
            case BattleTrance: extra=3+u; break;
            case Bloodletting: self=3; x[ENERGY]+=2+u; break;
            case Offering: self=6; x[ENERGY]+=2; extra=3+2*u; exhaust=true; break;
            case Hemokinesis: self=2; dmg=15+5*u; break;
            case FiendFire:
                repeats=x[NH]; exhaust=true; dmg=7+3*u;
                for(int i=0;i<x[NH];++i) x[EXHAUST+x[NX]++]=x[HAND+i];
                x[NH]=0;
#ifdef NATIVE_INVENTORY
                inv_fire_exhaust(x,repeats);
#endif
                break;
#ifdef NATIVE_HEROES
            case H_Slimed: exhaust=true; extra=1; break;
            case H_Toxic: exhaust=true; break;
            case H_Beckon: break;
            case H_Fear: vuln=2+u; break;
            case H_FranticEscape: if(x[STATE_SIZE+60])++x[STATE_SIZE+60]; c+=65536; break;
            default:
                if(t>=85) {
                    auto spec=card_index[t];
                    aoe=spec.aim==2; power=spec.kind==3;
                    exhaust=(u?spec.up:spec.kw)&1;
#ifdef NATIVE_ORBS
                    if(orb_card(t)) orb_play(x,c,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe,spend);
                    else
#endif
#ifdef NATIVE_SPECIAL
                    if(special_card(t)) special_play(x,c,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe,spend);
                    else
#endif
#ifdef NATIVE_RED
                    if(red_card(t)) red_play(x,c,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe,spend);
                    else
#endif
#ifdef NATIVE_NECRO
                    if(necro_card(t)) necro_play(x,c,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe,spend);
                    else
#endif
#ifdef NATIVE_FINAL
                    if(final_card(t)) final_play(x,c,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe,spend);
                    else
#endif
                    if(skill_card[t]) skill_peak(x,c,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe,spend);
                    else effect_play(x,c,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe,spend);
                }
                else if(t>=40) pool_play(x,c|paidFlags,e,dmg,block,repeats,extra,vuln,weak,self,power,exhaust,aoe);
                else hero_play(x,t==H_Survivor?c:c|paidFlags,e,dmg,block,repeats,extra,vuln,weak);
                break;
#endif
        }
#ifdef NATIVE_RUN
#ifdef NATIVE_INVENTORY
        // Mirage always issues GainBlock, even when no enemy has Poison.
        // Dexterity and other modifiers still apply to that zero base.
        if(block>0 || t==N_Mirage) block=skill_block(x,c,inv_block(x,c,block));
        if (repeats>1 && (x.inv[435*x.n]&1) && played_kind(c)==1) ++repeats;
        if(t==N_Shiv) {
            dmg+=skill_shiv_bonus(x); aoe=!skill_targets_one(x,t);
            if(c&(1<<16)) weak=1;
        }
#endif
        if(x[ENCOUNTER]>=9) block=ext_block(x,block);
        else if(x[STATE_SIZE+7]) block=positive(block)*3/4;
#endif
        x[BLOCK]+=block;
#ifdef NATIVE_EFFECTS
        if(t==N_DodgeAndRoll)effect_delayed_block(x,block);
        effect_notify_block(x);
#endif
#ifdef NATIVE_INVENTORY
        if(self) inv_self_loss(x,self);
#else
        x[HP]=positive(x[HP]-self);
#endif
        if (x[HP]) {
#ifdef NATIVE_INVENTORY
            if (!dead() && (dmg>=0 || t==N_PreciseCut || t==N_FlakCannon)) inv_claim_attack(x);
#endif
            if (dmg>=0
#ifdef NATIVE_RUN
                || t==N_PreciseCut
#endif
            ) for (int i=0;i<repeats && !dead();++i) {
                int shrink=x[SHRINK];
#ifdef NATIVE_RUN
                if(aoe && x[ENCOUNTER]>=20) {
                    int victims=0,actors=x[STATE_SIZE+71];
                    for(int j=0;j<actors;++j) {
                        int k=fx_order(x,j,actors);
                        if(ext_target(x,enemy_slot(k))) victims|=1<<k;
                    }
                    for(int j=0;j<actors && !dead();++j) {
                        int k=fx_order(x,j,actors);
                        if(victims&(1<<k)) hit(enemy_slot(k),dmg,shrink);
                    }
                    continue;
                }
#endif
                hit(e,dmg,shrink);
                if (aoe) {
                    hit(E1,dmg,shrink);
                }
            }
#ifdef NATIVE_RUN
            if(t==N_GoForTheEyes)weak=x[e+HITS] && !ext_stunned_after_attack(x,e)?1+u:0;
            if(aoe && x[ENCOUNTER]>=9) {
                if(weak || vuln) {
                    int actors=x[ENCOUNTER]>=20?x[STATE_SIZE+71]:2;
                    for(int j=0;j<actors;++j) {
                        int slot=enemy_slot(fx_order(x,j,actors));
                        if(ext_target(x,slot)) ext_debuff(x,slot,vuln,weak);
                    }
                }
            } else {
                ext_debuff(x,e,vuln,weak);
                if (aoe && x[E1+LIFE]) ext_debuff(x,E1,vuln,weak);
            }
#else
            if (x[e+LIFE]) { x[e+EXPOSED]+=vuln; x[e+WEAK]+=weak; }
            if (aoe && x[E1+LIFE]) x[E1+EXPOSED]+=vuln;
#endif
#ifdef NATIVE_RUN
            if (extra && !dead()) draw(extra);
#ifdef NATIVE_RED
            if (t==BattleTrance) {
                if (red_has_queued_draws(x)) red_queue_no_draw(x);
#if defined(NATIVE_FINAL) && defined(NATIVE_EFFECTS)
                else if (x[1280]==N_Stratagem) effect_defer_stratagem(x,true,false);
#endif
                else ++x[NO_DRAW];
            }
#else
            if (t==BattleTrance) {
#if defined(NATIVE_FINAL) && defined(NATIVE_EFFECTS)
                if (x[1280]==N_Stratagem) effect_defer_stratagem(x,true,false);
                else
#endif
                ++x[NO_DRAW];
            }
#endif
#else
            if (extra && !dead()) draw(extra);
            if (t==BattleTrance) ++x[NO_DRAW];
#endif
        }
#ifdef NATIVE_ORBS
        if(t>=85 && orb_card(t)) orb_after(x,c,e);
#endif
#ifdef NATIVE_EFFECTS
        if(t>=85 && !x.dead()) effect_after(x,c,e);
        skill_after(x,c,e);
        skill_disposition(x,c);
        if(t==N_Rampage) { int add=5+5*u; if(((c>>16)&255)+add>255) x[X_CAPACITY]=10000+__LINE__; else c+=add<<16; }
        if(t==N_Modded) {
            if(((c>>16)&255)==255)x[X_CAPACITY]=10000+__LINE__;
            else c+=65536;
        }
        if(t==N_GeneticAlgorithm) c+=65536*(3+u);
        if(t==N_TheScythe) { int add=5+2*u; if(((c>>16)&255)+add>255) x[X_CAPACITY]=60000+__LINE__; else c+=add<<16; }
        if(t==N_Bombardment) c|=1<<16;
#ifdef NATIVE_RED
        exhaust=exhaust || red_force_exhaust(x);
#endif
        exhaust=!power && (effect_exhaust(x,c,exhaust) || (x.inv && (x.inv[417ULL*x.n]&2)));
#endif
#ifdef NATIVE_ENCHANT
        c=inv_enchant_play(x,c);
        special_melody_draw(x);
        // AfterCardPlayed runs player hooks while the card is in Play.
        // A returned attack or a Game Piece draw precedes Withering Presence.
        red_juggle(x,c,beforePayment);
        inv_play_draws(x,c,power);
        if(!x[STATE_SIZE+33] && !x[STATE_SIZE+178] && t!=N_TheFool && t!=N_TheDevil)
            ext_wither_after_play(x);
#endif
#ifdef NATIVE_INVENTORY
        if (slot==10 && !(beforePayment&(1<<28))) c&=~(1<<28);
#endif
        if (!x.inv || !x.inv[416*x.n]) {
          if (!pending_discard()) {
#ifdef NATIVE_ORBS
            if(orb_feral_take(x,c)) ; else
#endif
            if (exhaust) { x[EXHAUST+x[NX]++]=c;
#ifdef NATIVE_SPECIAL
                sp_unlock_arrow(x,c);
#endif
            } else if (!power && !pending_discard()) { x[DISCARD+x[NS]++]=c;
#ifdef NATIVE_SPECIAL
                sp_unlock_arrow(x,c);
#endif
            }
          } else if(!x.inv || (!x[STATE_SIZE+178] && !x[987] && !x[1024] && !x[1180] && !x[1280])) {
            if(exhaust) { x[EXHAUST+x[NX]++]=c;
#ifdef NATIVE_SPECIAL
                sp_unlock_arrow(x,c);
#endif
            }
          }
        }
#ifdef NATIVE_FINAL
        if(x[1280]==N_Stratagem && !x[1286] && !power && !x[STATE_SIZE+178] && !x[STATE_SIZE+33] &&
           !x[987] && !x[1024] && !x[1180] && (!x.inv || !x.inv[362*x.n])) {
            x[1286]=c;
#ifdef NATIVE_EFFECTS
            if(exhaust) effect_defer_stratagem(x,false,true);
#endif
        }
#endif
#ifdef NATIVE_INVENTORY
        inv_record_play_outcome(x);
#else
        ++x[PLAYED];
#endif
#ifdef NATIVE_EFFECTS
        effect_finish(x,c,e);
#endif
#ifdef NATIVE_SPECIAL
        special_after(x,c,e);
#endif
#ifdef NATIVE_FINAL
        final_after(x,c,e);
#endif
#ifdef NATIVE_RED
        red_after(x,c,e);
#endif
#ifdef NATIVE_NECRO
        necro_after(x,c,e);
#endif
#ifdef NATIVE_INVENTORY
        inv_after_card(x,c,e,exhaust,power,beforePayment);
        // A relic such as Joss Paper can draw after the earlier skill hooks.
        if(x[HP] && !x.dead()) skill_finish_draw(x);
#endif
    }

    D bool pending_discard() const {
#ifdef NATIVE_HEROES
        return (*this)[STATE_SIZE+33]!=0 || (*this)[STATE_SIZE+178]!=0 || (*this)[1024]!=0
            || (*this)[1180]!=0 || (*this)[987]!=0 || (*this)[1280]!=0;
#else
        return false;
#endif
    }

#ifndef NATIVE_RUN
    D void observe(float* obs, byte* mask) {
        Battle& x=*this;
        intent(E0); intent(E1);
        for(int k=0; k<HAND; ++k) obs[k*n]=float(x[k]);
        bool active=!x[OUTCOME];
        mask[0]=active;
        for(int j=0;j<10;++j) {
            int c=j<x[NH]?x[HAND+j]:0;
            obs[(HAND+j)*n]=float(c);
            bool ok=active && c && playable(c);
            bool aim=c && targeted(type(c));
            mask[(1+2*j)*n]=ok && (!aim || x[E0+LIFE]);
            mask[(2+2*j)*n]=ok && aim && x[E1+LIFE];
        }
        // Only multisets are public. Never publish shuffle state or the ordered draw pile.
        for(int k=DRAW;k<OBS;++k) obs[k*n]=0;
        for(int pile=0;pile<3;++pile) {
            int start=DRAW+pile*CAP+(pile?0:x[TOP]);
            for(int j=0;j<x[ND+pile];++j) obs[(DRAW+pile*NC+x[start+j]-1)*n]+=1;
        }
    }
#endif
};

#ifndef NATIVE_RUN
extern "C" __global__ void combat(
    int n, int *state, u64 *streams, const int *deck, int size, int hp, int asc, int enc,
    u64 seed, int limit, int autoreset, int mode, const long long *actions,
    float *obs, byte *mask, float *reward, byte *terminated, byte *truncated,
    byte *invalid, int *result, float *final_obs, byte *final_mask
) {
    int i=blockIdx.x*blockDim.x+threadIdx.x;
    if (i>=n) return;
    Battle b{state+i,streams+i,n};
    obs+=i; mask+=i;
    reward[i]=0; invalid[i]=0;
    if (mode==0) {
        b.reset(deck,size,hp,asc,enc,seed+i);
    } else if (mode==1 && !b[OUTCOME]) {
        long long a=actions[i];
        // Check the actual state, even if a caller has modified its mask view.
        bool ok=a==0;
        if (a>0 && a<NA && (a-1)/2<b[NH]) {
            int c=b[HAND+(a-1)/2];
            ok=b.playable(c) && (targeted(type(c)) ? b[(a&1)?E0:E1]>0 : (a&1));
        }
        if (!ok) {
            invalid[i]=1;
            reward[i]=-1;
        } else {
            int old_hp=b[HP], old_life=b[E0]+b[E1];
            if(a) b.play((a-1)/2,(a&1)?E0:E1);
            else b.finish_turn();
            ++b[STEPS];
            int outcome=!b[HP] ? -1 : b.dead() ? 1 : b[STEPS]>=limit ? 2 : 0;
            b[OUTCOME]=outcome;
            reward[i]=(b[HP]-old_hp)*0.0125f + (old_life-b[E0]-b[E1])*0.003f
                       + (outcome==1 ? 1.f : outcome==-1 ? -1.f : 0.f);
        }
    }
    int outcome=b[OUTCOME];
    terminated[i]=outcome==1 || outcome==-1;
    truncated[i]=outcome==2;
    result[i]=outcome; result[n+i]=b[HP]; result[2*n+i]=b[STEPS]; result[3*n+i]=b[ENCOUNTER];
    if (mode==1 && autoreset && outcome) {
        // For time-limit bootstrapping, expose the decision that would have followed.
        if (outcome==2) b[OUTCOME]=0;
        b.observe(final_obs+i,final_mask+i);
        b.reset(deck,size,hp,asc,enc,b.rng[0]+n);
    }
    b.observe(obs,mask);
}
#endif
