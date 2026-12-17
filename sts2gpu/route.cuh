// Device-only single-player campaign. Included after combat.cu.
// State is SoA; all indices below refer to rows, not byte offsets. No RNG words
// or scratch cells are policy inputs. The campaign is an explicit subset:
// * Both first-act biomes share the StandardActMap topology. Generation and
//   repair use the act-specific stream independently from the strategic RNGs.
// * A result of 3 records the first unimplemented decision or content ID.
// * Up to 53 deck selections in one mask. Actions 54..61 are potion controls.
//   When a pool runs dry use Circlet. Never overwrite a full deck or potion belt.
enum R_Field {
    R_HP, R_MAXHP, R_GOLD, R_ACT, R_FLOOR, R_PHASE, R_ENC, R_SIZE, R_RELICS, R_POTION,
    R_OUTCOME=12, R_ASC, R_ROW, R_COL, R_ROOM, R_REMOVALS, R_NORMALS, R_EVENT,
    R_VALUE, R_POT_ODDS, R_RARE, R_MONSTER_ODDS, R_TREASURE_ODDS, R_SHOP_ODDS,
    R_SACRIFICE, R_COUNT, R_RGOLD, R_RRELIC, R_RPOTION, R_RETURN, R_DECK=1088,
    R_STOCK=64, R_PRICE=75, R_PICK_COUNT=86, R_USED_RELICS, R_LAST_EVENT,
    R_LAST_ENC, R_PAID_COST, R_CANCELLED, R_SELECTED, R_SKIPPED, R_SEEN_EVENTS, R_STAGE,
    R_TYPES=96, R_EDGES=112, R_SCRATCH=128,
    R_HERO=250, R_BIOME=256, R_FAIL, R_STREAM, R_FAIL_ID, R_ELITES, R_ACT_EVENT,
    R_ANCIENT_ID, R_BOSS_ID, R_BOSS2_ID, R_RNG=512, R_ROSTER=640,
    R_CHILD_ORDER=750, R_EVENT_ORDER=780, R_VISITED=878,
    R_BOOTS_USED=880, R_FISH_COUNT, R_CRUCIBLE_COUNT, R_CHEST_COUNT, R_LAVA_GIFT,
    R_ACT2_CHOSEN,R_ACT3_CHOSEN,R_LATENT,R_COST2,R_PREV_ROLE,R_BUNDLES,R_REWARD_RELIC_ORDER,
    R_COLOR=892, R_COLOR_PRICE=894,R_EXTRA_POTION=896,R_STAGE_SLOT=897,
    R_RECOVERED_CARD=901,R_BONUS_GOLD,R_CANDY_SEEN,R_BONE_TEA,R_EMBER_TEA,
    R_DISCOURTESY,R_PAEL_BLOOD,R_COCOA,R_PAEL_FLESH,
    R_NESTED=910,R_NESTED_FIRST,R_NESTED_SECOND,R_TRESS_USED,R_EXTRA_BELT,R_BELT_OPEN=919,
    R_POISON=920,R_SAI,R_SEAL,R_KINDLE,R_ECTOPLASM,R_WONGO_POINTS,
    R_OFFER_REMAINING,R_DISH,R_DISH_COUNT,R_BUNDLE_STAGE,
    R_REST_USED,R_QUEUED_CARDS,R_BUY_FLOW,R_POTIONS_LEFT,R_DOLLY,R_GRIMOIRE,
    R_IMPROVE,R_HUNT,R_SWOOPS,R_HUNT_MASK,R_SPOILS,R_DUMMY_TIMEOUT,R_EXTRA_RELICS,
    R_WONGO_TICKET,R_FRESNEL,R_SPHERE_BATCHES,R_SPHERE_COUNT,R_SPHERE_FAILED,
    R_WUPPY,R_MAX_WUPPY,
    R_EXTRA_CARDS=950,R_BACKUP=955,R_HUNT_CARDS=970,R_FAKE_RELICS=994,
    R_SPHERE_REVEALS=265,R_BING=1004,R_DREAM,R_MAW,R_MELTED_WAX,R_THERMAE_RELIC=1015,
    R_PACK_REROLL_USED=1020,R_PACK_ALT_MENU,R_REROLL_KIND,R_HUNT_META,
    R_SCARF=1024,R_GLITTER,R_FUR_ACT,R_FUR_COORDS,R_FUR_ACTIVE=1031,
    R_LEGION,R_LEGION_TRIGGER,R_SEA_ROLE,R_ORO_CARDS,R_ORO_INDEX=1050,
    R_TOOTH_COUNT,R_TOOTH_CARDS,R_TOY_COUNT=1057,R_TOYS,R_MELT=1063,
    R_REROLL,R_REROLL_SOURCE,R_REROLL_ROLE,R_REROLL_RARITY,R_REROLL_USED,
    R_MAULED,R_MAULED_HI,R_MUSIC,R_WHISPER,R_AUTO_SKILL,R_PARADOX,R_FIDDLE,
    R_PARASOL,R_PARASOL_INDEX,R_PARADOX_CHOICES,
    R_DECK_PAGE=1248,R_MAUL_EXT,R_BRIDGE_SKIP=1253,R_RETURNED_GOLD=1258,R_CIRCLET_EXTRA=1259,
    R_MENU_GOLD=1086,R_CAMP_OPTIONS=1087,R_SHARED_SEEDS=1260,R_SHARED_REMOVED=1266,R_DECK_WORK=1280,
    R_TRADE_COUNT=1440,R_TRADE_ORDER=1441,R_CURSE_TICK=1477,R_DEFER_CROSSBOW,R_INTERACTIVE
};
static_assert(R_REWARD_RELIC_ORDER==891 && R_COLOR==892,"reward relic order slot");
static_assert(R_MELTED_WAX==1007 && R_THERMAE_RELIC==1015,"melted wax / thermae slots");
static_assert(R_PACK_REROLL_USED==1020 && R_PACK_ALT_MENU==1021 && R_REROLL_KIND==1022 && R_HUNT_META==1023 && R_SCARF==1024,"pack alt slots");
enum R_Continuation {
    R_AFTER_GUILTY=250,R_AFTER_NORMALITY,R_AFTER_SPORE,R_AFTER_GRAFTER,R_AFTER_ZEN,R_AFTER_AMALGAMATE,
    R_AFTER_COOK,R_AFTER_CONVEYOR,R_AFTER_WOOD,R_AFTER_ENCHANT
};
enum R_Phase {
    R_FIGHT, R_ANCIENT, R_MAP, R_REWARD, R_SHOP, R_REST, R_TREASURE, R_EVENT_MENU,
    R_SMITH, R_REMOVE, R_PICK, R_TRANSFORM
};
enum R_Room {
    R_NONE, R_UNKNOWN, R_MERCHANT, R_CHEST, R_CAMP, R_MONSTER, R_ELITE, R_BOSS, R_START
};
enum R_Relic {
    R_BURNING, R_ANCHOR, R_VAJRA, R_LANTERN, R_VIAL, R_BAG, R_BERRY, R_PEAR, R_MANGO,
    R_PILLOW, R_COIN, R_TICKET, R_HAT, R_JUZU, R_FEATHER, R_CHEESE, R_STONE, R_WING,
    R_PEARL, R_SCISSORS, R_CAPSULE, R_SCROLL, R_CIRCLET, R_POMANDER, R_LEAF,
    R_BIG_MUSHROOM, R_FRAGRANT_MUSHROOM, R_SCROLL_BOXES,
    R_CURSED_PEARL=96, R_DOWSING, R_HEFTY, R_LARGE, R_LEAFY, R_BONES,
    R_SACRIFICE_NEOW, R_SHEARS, R_SILKEN, R_CRUCIBLE, R_CONCH, R_FISHING,
    R_KALEIDO, R_LEAD, R_COFFER, R_TORMENT, R_HOLSTER, R_BOOTS, R_LAVA, R_OYSTER, R_TALISMAN
};
enum R_Event {
    R_AROMA=1, R_JUNGLE, R_MORPHIC, R_TABLET, R_HOLLOW, R_BRIDGE, R_RANWID, R_TRADER, R_MUSHROOMS
};

#define R_SLOW __device__ __noinline__
enum R_Stream {
    R_UPFRONT, R_REWARDS, R_SHOPS, R_TRANSFORMATIONS, R_NONCOMBAT, R_TREASURE_RNG,
    R_EVENT_RNG, R_NICHE, R_SHUFFLE, R_MONSTER_AI, R_COMBAT_TARGETS, R_COMBAT_CARD_GENERATION,
    R_COMBAT_POTION_GENERATION, R_COMBAT_CARD_SELECTION, R_COMBAT_ENERGY_COSTS, R_COMBAT_ORBS
};
// XxHash64 of the names in RunRngType/PlayerRngType after StringHelper.SnakeCase.
// The event stream is rebound to the active event ID when the room opens.
__device__ __constant__ u64 route_stream_keys[] = {
    0x1a8a7b60da243e80ULL,
    0x20f3bf5504146bb3ULL,
    0xda13890c3383cb6bULL,
    0xb8623d6522d877f5ULL,
    0xb19cddd49c062d88ULL,
    0x5e4180a0a992aed6ULL,
    0x19989cba53b05e6dULL,
    0x1713d477d45afac5ULL,
    0x2ad1d778c87c9714ULL,
    0x5aceec82dac3a1a7ULL,
    0x5ff62452ac6b3ac2ULL,
    0xa2a21eef44216b8eULL,
    0x9ea3163cfeb05ac2ULL,
    0x54a326ec000e7a0aULL,
    0xb2aee0c22bb1887fULL,
    0x917d243addb36d52ULL
};
// Physical deck positions stay stable when the player opens a second or
// third page. Each page has 53 positions. Actions 54..61 remain potion controls.
enum { PAGE_CARDS=53, DECK_LIMIT=159 };
struct DeckBits {
    u64 low=0, middle=0, high=0;
    D u64& part(int i) {return i==0?low:i==1?middle:high;}
    D void set(int j) {part(j/PAGE_CARDS)|=2ULL<<(j%PAGE_CARDS);}
    D void clear(int j) {if(j>=0)part(j/PAGE_CARDS)&=~(2ULL<<(j%PAGE_CARDS));}
    D bool has(int j) {return (part(j/PAGE_CARDS)&(2ULL<<(j%PAGE_CARDS)))!=0;}
    D explicit operator bool() const {return (low|middle|high)!=0;}
    D int count() const {return __popcll(low)+__popcll(middle)+__popcll(high);}
    D DeckBits operator&(DeckBits o)const{return {low&o.low,middle&o.middle,high&o.high};}
    D u64 menu(int page) const {
        if(page)return page==1?middle:high;
        return low|(u64(middle!=0)<<62)|(u64(high!=0)<<63);
    }
    D int at(int rank) {
        int page=0;
        while(page<2 && rank>=__popcll(part(page)))rank-=__popcll(part(page++));
        u64 m=part(page);
        while(rank-->0)m&=m-1;
        return page*PAGE_CARDS+__ffsll(m)-2;
    }
};
// Transient permutation storage, disjoint from active choice lists, RNGs and
// campaign counters. The first 160 entries reuse the idle deck-work region.
struct PileWork {
    Battle& b;
    D int& operator[](int i) const {
        if(unsigned(i)<160)return b.inv[u64(R_DECK_WORK+i)*b.n];
        return b.cold(4,i);
    }
};
struct Route;
#ifdef NATIVE_INVENTORY
D bool inv_has(const Route&,int);
D void inv_event_damage(Route&,int);
D void inv_event_lose_hp(Route&,int);
D void inv_lose_max_hp(Route&,int);
D void inv_obtain(Route&,int);
D int inv_tradable(Route&);
D void inv_trade_away(Route&,int);
D bool is_ember(int);
D int inv_relic(Route&,bool);
D int inv_relic_rarity(Route&,int,bool,bool fromFront=false);
D void inv_room(Route&,int);
D void inv_add(Route&,int);
D void inv_gold(Route&,int);
D int inv_augment(Route&,int,bool,bool apply_fresnel=true);
D int inv_potion(Route&,bool);
D int inv_shop_price(Route&,int);
D int inv_relic_price(Route&,int);
D int inv_potion_price(Route&,int);
D int inv_slots(const Route&);
D int inv_slot(int);
D int inv_potion_chance(const Route&,int);
D void inv_after_battle(Route&);
D void inv_bags(Route&);
__device__ __noinline__ int inv_chest(Route&);
D u64 inv_strategic_mask(const Route&);
D void inv_strategic_use(Route&,int);
D u64 inv_merchant_menu(const Route&);
D bool inv_merchant_pending(const Route&);
D void inv_merchant_step(Route&,int);
D void inv_card_rewards(Route&,int,int base=R_STOCK);
D void inv_wing_reward(Route&,int,int base=R_STOCK);
#endif
D void route_record_reward_relic(Route&,int);
D int route_fresnel(const Route&,int);
D bool route_gains_block(int c) {
    switch(type(c)) {
        case N_Armaments:case N_Backflip:case N_BloodWall:case N_Blur:
        case N_BoneShards:case N_BoostAway:case N_BootSequence:case N_ChargeBattery:
        case N_ChoBarbs:case N_ChoChorus:case N_ChoFirm:case N_ChoKi:
        case N_ChoLimbs:case N_ChoReady:case N_CloakAndDagger:case N_Colossus:
        case N_Compact:case N_CosmicIndifference:case N_Dash:case N_DeathsDoor:
        case N_DefendDefect:case N_DefendFool:case N_DefendIronclad:case N_DefendNecrobinder:
        case N_DefendRegent:case N_Deflect:case N_Defy:case N_Delay:
        case N_DemonicShield:case N_DodgeAndRoll:case N_Entrench:case N_Equilibrium:
        case N_EscapePlan:case N_EvilEye:case N_ExpectAFight:case N_FightThrough:
        case N_Fisticuffs:case N_FlameBarrier:case N_GeneticAlgorithm:case N_Glacier:
        case N_Glasswork:case N_Glitterstream:case N_GraveWarden:case N_Growth:
        case N_HandTrick:case N_HarmonicShield:case N_Hologram:case N_IAmInvincible:
        case N_Impervious:case N_IronWave:case N_Jest:case N_Leap:
        case N_LegSweep:case N_LightningRod:case N_ManifestAuthority:case N_Melancholy:
        case N_MightyShield:case N_MinionSacrifice:case N_Mirage:case N_NegativePulse:
        case N_PanicButton:case N_ParticleWall:case N_PullAggro:case N_Relax:
        case N_Sacrifice:case N_SecondWind:case N_ShadowShield:case N_ShrugItOff:
        case N_Stack:case N_Survivor:case N_Taunt:case N_Temperance:
        case N_ToricToughness:case N_TrueGrit:case N_Undeath:case N_Untouchable:
        case N_WahCho:case N_WahChoKi:case N_WhistlingArrows:
        case N_Bulwark:case N_CloakOfStars:case N_Finesse:case N_GatherLight:
        case N_Patter:case N_Reflect:case N_TheGambit:case N_UltimateDefend:
            return true;
        case N_MadScience:return ((c>>16)&15)>=4 && ((c>>16)&15)<=6;
        default:return false;
    }
}
struct Route {
    int *s;
    u64 *rng;
    int n;
    // Preserve the public snapshot's first 32 card rows. Extra cards use
    // high rows, never STOCK, PRICE, or event registers.
    D int& operator[](int k) const {
        return s[u64(unsigned(k-R_DECK)<32 ? 32+k-R_DECK:k)*n];
    }
    // The first 32 logical deck rows are stored at 32..63. Physical
    // 1088..1095 are therefore free even with a full 159-card deck.
    // One configured copy can coexist with the sole draw from the bag.
    D int& second_word(int id) const { return s[u64(R_DECK+id/32)*n]; }
    // More unused physical rows under the remapped deck prefix. These
    // cannot alias PREPARED_HP at 1274 or the persistent deck itself.
    D int& melted_belt() const {return s[u64(R_DECK+8)*n];}
    D int& show_pending(int h) const {return s[u64(R_DECK+9+h)*n];}
    D bool has(int id) const {
#ifdef NATIVE_INVENTORY
        return inv_has(*this,id);
#else
        return id>=0 && id<31 && ((*this)[R_RELICS] & (1<<id));
#endif
    }
    D bool golden_path() const { return (*this)[R_ACT]==2 && (*this)[R_ACT2_CHOSEN]==156; }
    D int length() const { return golden_path()?16:16-(*this)[R_ACT]; }
    D int transcend(int t) const {
        switch(t) {
            case Bash:return N_Break;
            case N_Neutralize:return N_Suppress;
            case N_Dualcast:return N_Quadcast;
            case N_FallingStar:return N_MeteorShower;
            case N_Unleash:return N_Protector;
            case N_FoolishShot:return N_DivineShot;
            default:return -1;
        }
    }
    R_SLOW void extra_ancient(int id);
    R_SLOW void neow_bonus(int id);
    R_SLOW void mark_fur();
    R_SLOW void coffer_slots();
    R_SLOW void sea_glass();
    D void remove_wax(int id);
    D bool clone_marker(int c) const {
        int t=type(c);
        return ((c>>11)&15)==((t==StrikeIronclad || t==DefendIronclad)?11:7);
    }
    R_SLOW void parasol();
    R_SLOW void prism_offer(int count,int room,int grade,int dest=R_STOCK,bool from_victory=false,bool allow_upgrade_roll=true);
    D int find_card(int t) const {
        for(int j=0;j<(*this)[R_SIZE];++j) if(type((*this)[R_DECK+j])==t) return R_DECK+j;
        return 0;
    }
    D void consume(int position) {
        Route& r=*this;
        for(int j=position+1;j<R_DECK+r[R_SIZE];++j) r[j-1]=r[j];
        r[R_DECK+--r[R_SIZE]]=0;
    }
    D void unsupported(int code,int id) {
        if((*this)[R_OUTCOME]==3) return;
        (*this)[R_OUTCOME]=3; (*this)[R_FAIL]=code; (*this)[R_FAIL_ID]=id;
    }
    D u64 word(int j) const {
        return u64(unsigned((*this)[j])) | (u64(unsigned((*this)[j+1]))<<32);
    }
    D void set_word(int j,u64 value) {
        (*this)[j]=int(value); (*this)[j+1]=int(value>>32);
    }
    D void restore_stream(int stream,Rng& g) const {
        int k=R_RNG+8*stream;
        g.a=word(k); g.b=word(k+2); g.c=word(k+4); g.d=word(k+6);
    }
    D void commit_stream(int stream,Rng& g) {
        int k=R_RNG+8*stream;
        set_word(k,g.a); set_word(k+2,g.b); set_word(k+4,g.c); set_word(k+6,g.d);
    }
    D u64 next_stream(int stream) {
        Rng g; restore_stream(stream,g); u64 v=g.next(); commit_stream(stream,g); return v;
    }
    D double uniform_stream(int stream) { return double(next_stream(stream)>>11)*0x1p-53; }
    D int roll_stream(int stream,int count) {
        if(count<=0) { unsupported(6,count); return 0; }
        return int(uniform_stream(stream)*count);
    }
    D int roll(int count) { return roll_stream((*this)[R_STREAM],count); }
    D int slots() const {
#ifdef NATIVE_INVENTORY
        return inv_slots(*this);
#else
        return 3-((*this)[R_ASC]>=4);
#endif
    }
    D int free_slot() const {
        if((*this)[R_ACT2_CHOSEN]==198 || (*this)[R_ACT3_CHOSEN]==198) return -1;
        for(int i=0; i<slots(); ++i) if(!(*this)[inv_slot(i)]) return inv_slot(i);
        return -1;
    }
    D void heal(int amount) { Route& r=*this; r[R_HP]=min(r[R_MAXHP],r[R_HP]+amount); }
    D void grow(int amount) { (*this)[R_MAXHP]+=amount; heal(amount); }
    D void gain(int amount) {
        if((*this)[R_ECTOPLASM]) return;
        int gold=has(R_HAT)?(amount*5/4):amount;
        (*this)[R_GOLD]+=gold;
        inv_gold(*this,gold);
    }
    D int rest_amount() const { return 3*(*this)[R_MAXHP]/10 + 15*has(R_PILLOW); }
    D void obtain(int id) {
#ifdef NATIVE_INVENTORY
        inv_obtain(*this,id);
#else
        (*this)[R_RELICS]|=1<<id;
        if(id==R_BERRY || id==R_PEAR || id==R_MANGO) grow(id==R_BERRY?7:id==R_PEAR?10:14);
        if(id==R_COIN || id==R_PEARL) gain(id==R_COIN?300:150);
#endif
    }
    D int bitpick(int mask) {
        int rank=roll(__popc(mask));
        while(rank-->0) mask&=mask-1;
        return __ffs(mask)-1;
    }
    D int relic(bool merchant=false) {
#ifdef NATIVE_INVENTORY
        return inv_relic(*this,merchant);
#else
        Route& r=*this;
        const int common=0x7e|(1<<R_PILLOW)|(1<<R_TICKET)|(1<<R_JUZU);
        const int uncommon=(1<<R_PEAR)|(1<<R_HAT)|(1<<R_FEATHER);
        const int rare=(1<<R_MANGO)|(1<<R_COIN);
        int exclude=r[R_USED_RELICS]|r[R_RELICS]|(merchant?((1<<R_HAT)|(1<<R_COIN)):0);
        int draw=roll(100), mask=(draw<50?common:draw<83?uncommon:rare)&~exclude;
        if(!mask) mask=(common|uncommon|rare)&~exclude;
        if(!mask) return R_CIRCLET;
        int id=bitpick(mask);
        r[R_USED_RELICS]|=1<<id;
        return id;
#endif
    }
    D int potion_drop(bool merchant=false) {
#ifdef NATIVE_INVENTORY
        return inv_potion(*this,merchant);
#else
        return 1+roll(5);
#endif
    }
    D int discount(int price) {
#ifdef NATIVE_INVENTORY
        return inv_shop_price(*this,price);
#else
        return price;
#endif
    }

    // Packed 7-column map. 0 means absent, 7 means unassigned until the last
    // pass. Each edge triple means left/same/right in the following row.
    D int tile(int y,int x) const { return ((*this)[R_TYPES+y-1]>>(3*x))&7; }
    D int edge(int y,int x) const { return ((*this)[R_EDGES+y-1]>>(3*x))&7; }
    D void put(int y,int x,int t) {
        int& row=(*this)[R_TYPES+y-1];
        row=(row&~(7<<(3*x))) | (t<<(3*x));
    }
    D int exits(int y,int x) const {
        if(!y) {
            int cols=0;
            for(int j=0;j<7;++j) if(tile(1,j)) cols|=1<<j;
            return cols;
        }
        if(y>=length()) return 1<<3;
        return (edge(y,x)<<x)>>1;
    }
    D int neighbor_types(int y,int columns) const {
        int present=0;
        while(columns) {
            int x=__ffs(columns)-1;
            present|=1<<tile(y,x);
            columns&=columns-1;
        }
        return present;
    }
    D int forbidden(int y,int x) const {
        int family=0, parents=0;
        for(int j=max(0,x-1); j<=min(6,x+1); ++j) {
            int siblings=exits(y-1,j);
            if(siblings&(1<<x)) {
                parents|=1<<tile(y-1,j);
                family|=siblings;
            }
        }
        int adjacent=parents|neighbor_types(y+1,exits(y,x));
        return (adjacent&~(1<<R_UNKNOWN)) | neighbor_types(y,family);
    }
    __device__ __noinline__ void finish_map(Rng& g,int rests,int shops,int elites,int unknowns);
    D int gaussian(Rng& g,int mean,int lo,int hi) {
        int v,attempts=0;
        do {
            if(++attempts>128) { unsupported(5,501);return lo; }
            double mag=sqrt(-2.*log(1.-g.uniform()));
            v=__double2int_rn(mean + mag*sin(6.283185307179586*(1.-g.uniform())));
        } while(v<lo || v>hi);
        return v;
    }
    R_SLOW void generate_map() {
        Route& r=*this;
        int act=r[R_ACT], rows=length();
        Rng g; g.init(seed_hash(rng[0])+(act==1?0x0ffb9c396e72be02ULL:
            act==2?0x99340b7c8e70b466ULL:0x9fcfc55e1de92c3dULL));
        // SpoilsActMap has its own independent stream and restricts each
        // row's columns. The rest of the assignment/pruning rules are shared.
        bool spoils=act==2 && find_card(N_SpoilsMap);
        r[R_SPOILS]=spoils;
        if(spoils)g.init(seed_hash(rng[0])+0x4a8eeb4df5358d74ULL);
        int rest=act==3?5+g.index(2):gaussian(g,act==1?7:6,6,7);
        int unknown=gaussian(g,12,10,14)-(act>1);
        int shop=3, elite=r[R_ASC]>=1?8:5;
        int rests=rest, unknowns=unknown;
        for(int i=0;i<15;++i) {
            r[R_TYPES+i]=r[R_EDGES+i]=0;
            set_word(R_CHILD_ORDER+i*2,0);
        }
        // StandardActMap: seven walks, with at least two starting nodes.
        #pragma unroll 1
        for(int walk=0;walk<7;++walk) {
            int x=g.index(7);
            int trials=0;
            while(walk==1 && tile(1,x)) {
                if(++trials>64) { unsupported(5,502);return; }
                x=g.index(7);
            }
            put(1,x,R_MONSTER);
            #pragma unroll 1
            for(int y=1;y<rows;++y) {
                int first,second,third, dist=rows-6-y;
                if(spoils && dist>0 && dist<=3) {
                    first=x<3?1:x>3?-1:0;
                    second=x==3?-1:0;third=x==3?1:-first;
                } else {
                    Rng child; child.init(g.next());
                    int a=child.index(3), b=child.index(2);
                    first=a==0?1:-1; second=a==1?1:0; third=a-1;
                    if(!b) { int tmp=first;first=second;second=tmp; }
                }
                int width=spoils?min(3,min(abs(dist-1),rows-y)):3;
                int nx=x;bool found=false;
                for(int j=0;j<3;++j) {
                    int dx=(j==0?first:j==1?second:third);
                    nx=min(6,max(0,x+dx));
                    if(abs(nx-3)>width) continue;
                    if(nx==x || !(edge(y,nx)&(1<<(1-dx)))) {found=true;break;}
                }
                if(!found) {
                    nx=min(3+width,max(3-width,x+(x<3)-(x>3)));
                    if(nx!=x && (edge(y,nx)&(1<<(1+x-nx)))) nx=min(3+width,max(3-width,x));
                }
                int prev=edge(y,x);
                if(!(prev&(1<<(1+nx-x)))) {
                    int k=R_CHILD_ORDER+2*(y-1);
                    int off=2*(3*x+1+nx-x);
                    set_word(k,word(k) | (u64(__popc(prev))<<off));
                    r[R_EDGES+y-1]|=1<<(3*x+1+nx-x);
                }
                x=nx;
                put(y+1,x,y+1==rows?R_CAMP:y+1==rows-6?R_CHEST:7);
            }
        }
        // Unassigned candidates are sorted by MapCoord (column then row).
        for(int pass=0;pass<3 && rest+shop+elite+unknown;++pass) {
            int count=0;
            for(int x=0;x<7;++x) for(int y=2;y<rows;++y)
                if(tile(y,x)==7) r[R_SCRATCH+count++]=8*y+x;
            Rng child; child.init(g.next());
            for(int i=count-1; i>0; --i) {
                int j=child.index(i+1), tmp=r[R_SCRATCH+i];
                r[R_SCRATCH+i]=r[R_SCRATCH+j]; r[R_SCRATCH+j]=tmp;
            }
            for(int i=0;i<count && rest+shop+elite+unknown;++i) {
                int p=r[R_SCRATCH+i], y=p>>3, x=p&7;
                int deny=forbidden(y,x);
                if(rest && y>=5 && y<rows-2 && !(deny&(1<<R_CAMP))) {
                    put(y,x,R_CAMP); --rest;
                } else if(shop && !(deny&(1<<R_MERCHANT))) {
                    put(y,x,R_MERCHANT); --shop;
                } else if(elite && y>=6 && !(deny&(1<<R_ELITE))) {
                    put(y,x,R_ELITE); --elite;
                } else if(unknown && !(deny&(1<<R_UNKNOWN))) {
                    put(y,x,R_UNKNOWN); --unknown;
                }
            }
        }
        for(int y=2;y<rows;++y)
            for(int x=0;x<7;++x) if(tile(y,x)==7) put(y,x,R_MONSTER);
        finish_map(g,rests,3,r[R_ASC]>=1?8:5,unknowns);
    }
    // Stable sampling without replacement. The compiler provides one table
    // per (character, rarity, kind). Excluding offers before the one RNG draw
    // preserves the reference's draw count even for repeated card rarities.
    R_SLOW int roll_card(int role,int grade,int kind,int offset,int used,int ban=-1,bool allow_rug=false) {
        Route& r=*this;
        int k=16*role+4*(grade+1)+max(0,kind);
        int lo=pool_boundary[k], hi=pool_boundary[k+1];
        bool rug=allow_rug && role<6 && has(168);
        int extra=96+4*(grade+1)+max(0,kind);
        int end=hi+(rug?pool_boundary[extra+1]-pool_boundary[extra]:0);
        int count=end-lo;
        // Translate exclusions to the original pool ranks, then select the
        // same ordinal among remaining ranks. Duplicates use just one bit.
        u64 skip0=0,skip1=0,skip2=0;
        int where=2*int(grade>=0)+int(kind>0);
        for(int j=-int(ban>=0);j<used;++j) {
            if(j>=0 && r[offset+j]<=0)continue;
            int t=j<0?ban:type(r[offset+j]);
            CardMeta m=card_index[t];
            if((m.role!=role && !(rug && m.role==6)) ||
               (kind>0 && kind!=m.kind) || (grade>=0 && grade!=m.grade))continue;
            int p=int(pool_inverse[4*t+where])-1;
            if(p<0)continue;
            if(m.role!=role)p+=hi-lo;
            if(p<64)skip0|=1ULL<<p;
            else if(p<128)skip1|=1ULL<<(p-64);
            else skip2|=1ULL<<(p-128);
        }
        count-=__popcll(skip0)+__popcll(skip1)+__popcll(skip2);
        if(count<=0)return -1;
        int ordinal=roll(count);
        while(skip0 && __ffsll(skip0)<=ordinal+1) {++ordinal;skip0&=skip0-1;}
        while(skip1 && __ffsll(skip1)+64<=ordinal+1) {++ordinal;skip1&=skip1-1;}
        while(skip2 && __ffsll(skip2)+128<=ordinal+1) {++ordinal;skip2&=skip2-1;}
        int p=lo+ordinal;
        return pool_id[p<hi?p:pool_boundary[extra]+p-hi];
    }
    D int roll_grade(int room,bool fixed=false) {
        Route& r=*this;
        bool scarce=r[R_ASC]>=7, shop=room==R_MERCHANT, elite=room==R_ELITE;
        float rare=shop?(scarce?.045f:.09f):elite?(scarce?.05f:.10f):(scarce?.0149f:.03f);
        if(room==R_BOSS) rare=1.f;
        else if(room && !fixed) rare+=r[R_RARE]*.0001f;
        float v=float(uniform_stream(r[R_STREAM]));
        int grade=v<rare?2:v<rare+(elite?.4f:.37f)?1:0;
        if(!shop && room && !fixed) r[R_RARE]=grade==2?-500:min(4000,r[R_RARE]+(scarce?50:100));
        return grade;
    }
    D int reward_card(int role,int grade,int i,bool allowRarityFallback=false,bool upgrade=true,int kind=0,bool allow_rug=false) {
        Route& r=*this;
#ifndef NATIVE_STRICT
        allowRarityFallback=true;
#endif
        int t=roll_card(role,grade,kind,R_STOCK,i,-1,allow_rug);
        if(allowRarityFallback && t<0 && grade>=0) {
            for(int j=1;j<=2 && t<0;++j) t=roll_card(role,(grade+j)%3,kind,R_STOCK,i,-1,allow_rug);
        }
        if(t<0) { unsupported(3,-1);return 0; }
        bool plus=false;
        if(upgrade) {
            float odds=card_grade(t)==2?0.f:(r[R_ACT]-1)*(r[R_ASC]>=7?.125f:.25f);
            plus=float(uniform_stream(r[R_STREAM]))<=odds;
        }
        return 2*t+1+plus;
    }
    D bool upgrade_roll(int room) const {
        // CardCreationOptions.ForNonCombatWith*Odds sets NoUpgradeRoll.
        // Explicit constructors (Lost Coffer, Lead Paperweight, Orrery and
        // Colorful Philosophers) retain the roll even outside combat.
        int id=(*this)[R_EVENT];
        return room!=0 || !(id==13 || id==34 || id==53 ||
            (*this)[R_BUNDLE_STAGE] || (*this)[R_LATENT]==R_HEFTY);
    }
    D void apply_glam(int base,int count) {
        Route& r=*this;
        for(int i=0;i<count;++i) {
            int& c=r[base+i], kind=played_kind(c);
            if(c && kind>=1 && kind<=3 && !(c&0xf800) && !(unsigned(c)>>31))
                c|=(kind==3?8:10)<<11;
        }
    }
    D void apply_late_card_modifiers(int base,int count,bool is_card_reward) {
        Route& r=*this;
        if(is_card_reward && has(R_SILKEN) && !r[R_TRESS_USED]) {
            apply_glam(base,count);
            r[R_TRESS_USED]=1;
        }
        if(r[R_FRESNEL]&2) {
            for(int i=0;i<count;++i) r[base+i]=route_fresnel(r,r[base+i]);
            if(r[R_GLITTER]) apply_glam(base,count);
        } else {
            if(r[R_GLITTER]) apply_glam(base,count);
            if(r[R_FRESNEL]) for(int i=0;i<count;++i) r[base+i]=route_fresnel(r,r[base+i]);
        }
        inv_wing_reward(r,count,base);
    }
    D void finish_pack(int base,int count) {
        Route& r=*this;
        if(has(R_CRUCIBLE) && r[R_CRUCIBLE_COUNT]<3) {
            for(int i=0;i<count;++i)if(can_level(r[base+i]))level_up(r[base+i]);
            ++r[R_CRUCIBLE_COUNT];
        }
        apply_late_card_modifiers(base,count,true);
    }
    R_SLOW void generate_pack(int base,int count,int room,int role,int grade,
                              bool is_card_reward,bool allow_pool_mods,
                              bool allow_upgrade_roll,bool from_victory,int rng_stream) {
        Route& r=*this;
        int prev_stream=r[R_STREAM];
        r[R_STREAM]=rng_stream;
        bool use_prism=allow_pool_mods && is_card_reward && r[R_ACT2_CHOSEN]==132 && role<6 && r[R_EVENT]!=16;
        if(use_prism) prism_offer(count,room,grade,base,from_victory,allow_upgrade_roll);
        else {
            bool allow_fallback=!room && grade<0;
#ifndef NATIVE_STRICT
            allow_fallback=true;
#endif
            int kind=(base==R_STOCK && (r[R_REROLL_KIND]&8))?(r[R_REROLL_KIND]&7):0;
            bool allow_rug=allow_pool_mods && is_card_reward && !kind;
            for(int i=0;i<count;++i) {
                int g=grade<0?roll_grade(room):grade;
                int t=roll_card(role,g,kind,base,i,-1,allow_rug);
                if(allow_fallback && t<0 && g>=0) {
                    for(int j=1;j<=2 && t<0;++j) t=roll_card(role,(g+j)%3,kind,base,i,-1,allow_rug);
                }
                if(t<0) { unsupported(3,-1); r[R_STREAM]=prev_stream; return; }
                bool plus=false;
                if(allow_upgrade_roll) {
                    float odds=card_grade(t)==2?0.f:(r[R_ACT]-1)*(r[R_ASC]>=7?.125f:.25f);
                    plus=float(uniform_stream(r[R_STREAM]))<=odds;
                }
                r[base+i]=inv_augment(r,2*t+1+plus,from_victory,false);
            }
        }
        r[R_STREAM]=prev_stream;
    }
    R_SLOW void offer(int count,int room=R_MONSTER,int role=-1,int grade=-1) {
        Route& r=*this;
        r[R_STREAM]=R_REWARDS;
        int who=role<0?r[R_HERO]:role;
        // Brain Leech's five direct choices are not a CardReward. Its
        // alternative colorless reward still passes through the late hooks.
        bool is_card_reward=r[R_LATENT]!=R_HEFTY && r[R_LATENT]!=R_LEAD &&
            !(room==0 && (r[R_EVENT]==34 || (r[R_EVENT]==13 && count==5)));
        r[R_REROLL_SOURCE]=room;r[R_REROLL_ROLE]=who;r[R_REROLL_RARITY]=grade;
        r[R_REROLL_KIND]=0;
        r[R_REROLL]=r[R_ACT2_CHOSEN]==135 && !(r[R_PACK_REROLL_USED]&1);
        bool crucible=is_card_reward && has(R_CRUCIBLE) && r[R_CRUCIBLE_COUNT]<3;
        bool allow_pool=is_card_reward && r[R_EVENT]!=16 && !r[R_BUNDLE_STAGE];
        generate_pack(R_STOCK,count,room,who,grade,is_card_reward,allow_pool,upgrade_roll(room),
                      r[R_ROOM]>=R_MONSTER && (room==R_MONSTER || room==R_ELITE || room==R_BOSS),R_REWARDS);
        if(r[R_OUTCOME]) return;
        r[R_COUNT]=count;
        // Hefty Tablet uses ForNonCombatWithUniformOdds, without the
        // IsCardReward flag that enables Silken Tress.
        if(is_card_reward && room>=R_MONSTER && r[R_ROOM]>=R_MONSTER && has(160) &&
           (r[R_CANDY_SEEN]&1))append_power(crucible);
        if(is_card_reward)finish_pack(R_STOCK,r[R_COUNT]);
        else apply_late_card_modifiers(R_STOCK,count,false);
    }
    D void add(int card,bool copy=false) {
        Route& r=*this;
        if(!card || !card_enabled(type(card))) { unsupported(3,card?type(card):-1);return; }
        if(r[R_SIZE]>=DECK_LIMIT) { unsupported(7,r[R_SIZE]);return; }
        if(r[R_ACT]) card=inv_augment(r,card,false);
        r[R_DECK+r[R_SIZE]++]=card;
        if(r[R_ACT]) inv_add(r,card);
        // The BingBong clone has a non-null source, so it cannot recurse.
        if(!copy && r[R_FLOOR] && r[R_BING]) {
            if(r[R_SIZE]>=DECK_LIMIT){unsupported(7,r[R_SIZE]+1);return;}
            r[R_DECK+r[R_SIZE]++]=card;
            inv_add(r,card);
        }
    }
    D int shop_price(int t,bool sale=false) {
        int grade=card_grade(t), base=grade==2?150:grade==1?75:50;
        if(card_role(t)==6) base=__float2int_rn(base*1.15f);
        float factor=float(.95f+uniform_stream(R_SHOPS)*double(1.05f-.95f));
        return discount(__float2int_rn(base*factor)/(sale?2:1));
    }
    R_SLOW void merchant() {
        Route& r=*this;
        r[R_STREAM]=R_SHOPS;
        r[R_PHASE]=R_SHOP;
        if(has(R_TICKET)) heal(15);
        for(int i=0;i<11;++i) r[R_STOCK+i]=r[R_PRICE+i]=0;
        float first=float(uniform_stream(R_SHOPS)),second=float(uniform_stream(R_SHOPS));
        for(int i=0;i<3;++i) {
            float v=i?second:first;
            int id=inv_relic_rarity(r,i==2?200:v<.5f?175:v<.83f?225:275,true);
            if(r[R_OUTCOME]) return;
            r[R_STOCK+5+i]=id;
            r[R_PRICE+5+i]=inv_relic_price(r,id);
        }
        for(int i=0;i<3;++i) r[R_STOCK+8+i]=potion_drop(true);
        if(r[R_OUTCOME]) return;
        for(int i=0;i<3;++i) r[R_PRICE+8+i]=inv_potion_price(r,r[R_STOCK+8+i]);
        int count=0;
        for(int i=0;i<5;++i) {
            int k=i<2?1:i<4?2:3, grade=roll_grade(R_MERCHANT), t=-1;
            for(int j=0;j<3 && t<0;++j) t=roll_card(r[R_HERO],(grade+j)%3,k,R_STOCK,count);
            if(t<0) continue; // MerchantInventory skips a genuinely empty slot
            next_stream(R_SHOPS); // merchant upgrade roll, even at negative chance
            r[R_STOCK+count]=inv_augment(r,t*2+1,false);
            r[R_PRICE+count++]=shop_price(t);
        }
        for(int i=0;i<2;++i) {
            int t=roll_card(6,i+1,0,R_COLOR,i);
            r[R_COLOR+i]=r[R_COLOR_PRICE+i]=0;
            if(t<0) continue;
            next_stream(R_SHOPS);
            r[R_COLOR+i]=inv_augment(r,2*t+1,false); r[R_COLOR_PRICE+i]=shop_price(t);
        }
        if(count) {
            int slot=roll(count);
            r[R_PRICE+slot]=shop_price(type(r[R_STOCK+slot]),true);
        }
        r[R_PAID_COST]=discount(r[R_ASC]>=6?100+50*r[R_REMOVALS]:75+25*r[R_REMOVALS]);
        r[R_COUNT]=11; r[R_CANCELLED]=0;
    }
    R_SLOW void restock(int index) {
        Route& r=*this;
        r[R_STREAM]=R_SHOPS;
        bool color=index>=11;
        int idx=color?R_COLOR+index-11:R_STOCK+index;
        int pidx=color?R_COLOR_PRICE+index-11:R_PRICE+index;
        if(!has(166)) {r[idx]=0;return;}
        if(index<5 || color) {
            int grade=color?card_grade(type(r[idx])):roll_grade(R_MERCHANT);
            int kind=color?0:played_kind(r[idx]), who=color?6:r[R_HERO], t=-1;
            for(int pass=0;pass<2 && t<0;++pass)
                for(int g=0;g<(color?1:3) && t<0;++g)
                    t=roll_card(who,(grade+g)%3,kind,color?R_COLOR:R_STOCK,pass?0:color?2:5);
            if(t<0)t=type(r[idx]);
            next_stream(R_SHOPS);
            r[idx]=inv_augment(r,t*2+1,false);r[pidx]=shop_price(t);
        } else if(index<8) {
            r[idx]=relic(true);r[pidx]=inv_relic_price(r,r[idx]);
        } else {
            r[idx]=potion_drop();r[pidx]=inv_potion_price(r,r[idx]);
        }
    }
    D u64 camp_actions() const {
        const Route& r=*this;
        int m=targets(true)?3:1;
        int clone_bit=0;
        if(r[R_ACT2_CHOSEN]==145)
            for(int j=0;j<r[R_SIZE];++j)if(clone_marker(r[R_DECK+j])){clone_bit=512;break;}
        if(r[R_CAMP_OPTIONS] && has(170)) {
            // Only Smith refreshes after another action in this visit, and
            // Clone drops if Cook removed the last Clone-marked card.
            return ((r[R_CAMP_OPTIONS]&~514)|(m&2)|clone_bit)&~r[R_REST_USED];
        }
        if(r[R_ACT2_CHOSEN]==157) m|=4;
        if(r[R_ACT3_CHOSEN]==173 && targets(false).count()>=2)m|=8;
        if(has(162) && r[336]<3)m|=16;
        if(has(163))m|=32;
        if(find_card(N_ByrdonisEgg))m|=64;
        if(has(250) && r[R_SWOOPS]>=6)m|=128;
        if(r[R_WUPPY]<r[R_MAX_WUPPY])m|=256;
        m|=clone_bit;
        return m&~r[R_REST_USED];
    }
    R_SLOW void multi_offer(int role,int packs,bool glass,bool fixedGrade) {
        // One RewardsSet. Populate every pack before any choice or skip.
        Route& r=*this;
        r[R_BUNDLE_STAGE]=glass;
        r[R_HUNT_META]=0;
        for(int k=0;k<packs;++k) {
            int grade=glass?k/2:fixedGrade?k:-1;
            if(k && grade>=0) r[R_HUNT_META]|=(grade+1)<<(2*k);
            offer(3,0,role,grade);
            if(r[R_OUTCOME])return;
            for(int i=0;i<3;++i)r[R_HUNT_CARDS+3*k+i]=r[R_STOCK+i];
        }
        for(int i=0;i<3;++i)r[R_STOCK+i]=r[R_HUNT_CARDS+i];
        r[R_REROLL_RARITY]=fixedGrade || glass?0:-1;
        r[R_HUNT_MASK]=(1<<packs)-2;
        r[R_PHASE]=R_REWARD;
    }
    R_SLOW void shop_pickup(int item) {
        Route& r=*this;
        if(item!=167 && item!=169 && item!=171)return;
        r[R_BUY_FLOW]=item;
        for(int i=0;i<11;++i) r[R_BACKUP+i]=r[R_STOCK+i];
        r[R_STREAM]=R_REWARDS;r[R_COUNT]=0;
        if(item==169) {
            // Dolly accepts all non-quest cards, including Eternal ones.
            // Its mandatory one-card selection resolves inside the purchase.
            int available=0,only=-1;
            for(int j=0;j<r[R_SIZE];++j)if(played_kind(r[R_DECK+j])!=0){++available;only=j;}
            if(available<=1) {
                if(only>=0)add(r[R_DECK+only],true);
                complete_room();
            } else {
                r[R_DOLLY]=1;r[R_PICK_COUNT]=1;r[R_RETURN]=R_MAP;r[R_PHASE]=R_TRANSFORM;
            }
            return;
        }
        r[R_PHASE]=R_REWARD;
        if(item==167) {
            r[R_POTIONS_LEFT]=31;
            for(int i=0;i<5;++i) r[R_STOCK+i]=potion_drop();
            r[R_COUNT]=5;
        } else multi_offer(r[R_HERO],5,false,false);
    }
    R_SLOW void start_act() {
        Route& r=*this;
        ++r[R_ACT]; ++r[R_FLOOR];
        if(r[R_MAW]==1)gain(12);
        if(r[R_ACT]>1) r[R_BIOME]=r[R_ACT];
        r[R_STREAM]=R_EVENT_RNG;
        r[R_NORMALS]=r[R_ROW]=r[R_LAST_EVENT]=0;
        r[R_COL]=3; r[R_ROOM]=R_START; r[R_PHASE]=R_ANCIENT; r[R_LAST_ENC]=-1;
        r[R_MONSTER_ODDS]=10; r[R_TREASURE_ODDS]=2; r[R_SHOP_ODDS]=3;
        heal((r[R_MAXHP]-r[R_HP])*(r[R_ASC]>=2?4:5)/5);
        generate_map();
        if(r[R_OUTCOME]) return;
        begin_ancient();
    }
    R_SLOW void begin_ancient();
    D int ancient_inventory(int id) const {
        // Local event choice IDs and inventory model IDs use distinct orders.
        switch(id) {
            case 142:return 234;case 146:return 233;case 155:return 242;
            case 160:return 226;case 162:return 228;case 163:return 229;
            case 167:return 232;case 168:return 239;case 171:return 227;
            case 172:return 230;case 175:return 240;case 177:return 241;
            case 180:return 236;case 189:return 231;case 195:return 237;
            case 196:return 255;case 199:return 235;
            default:return -1;
        }
    }
    D bool ancient_enabled(int id) const {
        if(ancient_inventory(id)>=0) return id!=180 || card_enabled(N_Enthralled);
        const Route& r=*this;
        int base=16*r[R_HERO];
        bool rare=pool_boundary[base+13]>pool_boundary[base+12];
        switch(id) {
            case R_SCISSORS:case R_CAPSULE:case R_PEARL:case R_POMANDER:case R_LEAF:
            case R_BONES:case R_SACRIFICE_NEOW:case R_SILKEN:case R_KALEIDO:case R_HOLSTER:
            case 132:case 133:case 135:case 144:case 153:case 158:case 170:
            case 130:case 143:case 145:case 179:case 181:case 182:case 186:case 187:case 188:
            case 134:case 136:case 138:case 139:case 141:case 148:case 152:
            case 154:case 156:case 161:case 164:case 165:case 166:case 176:
            case 183:case 185:case 190:case 192:case 198:case 200:case 201:
            case R_STONE:case R_WING:case R_LARGE:case R_SHEARS:case R_LEAFY:
            case R_CRUCIBLE:case R_CONCH:case R_FISHING:case R_COFFER:case R_BOOTS:
            case 140:case 147:case 150:case 157:case 159:case 173:case 174:case 197:
            case R_LAVA:case R_OYSTER:case R_TALISMAN:case 137:case 151:case 167:
            case 168:case 169:case 178:case 191:case 193:case 194:return true;
            case R_CURSED_PEARL:return card_enabled(N_Greed);
            case R_DOWSING:return card_enabled(N_Dowsing) && card_enabled(N_Abundance);
            case R_TORMENT:return card_enabled(N_NeowsFury);
            case R_SCROLL:return rare;
            case R_HEFTY:return rare && card_enabled(N_Injury);
            case R_LEAD:return pool_boundary[97]-pool_boundary[96]>=2;
            case R_SCROLL_BOXES:return pool_boundary[base+5]-pool_boundary[base+4]>=4 &&
                pool_boundary[base+9]-pool_boundary[base+8]>=2 && (r[R_HERO]!=2 || card_enabled(N_Claw));
            case 184:return card_enabled(N_Wish);
            default:return false;
        }
    }
    R_SLOW void later_ancient(Rng& g);
    R_SLOW void generate_rooms();
    D bool event_eligible(int id,int trades,int potions);
    R_SLOW int pull_event(int trades,int potions);
    D u64 event_mask() const;
    D DeckBits event_targets(int enchant) const;
    D void event_enchant(int enchant,int count=1);
    D bool potion_locked() const;
    D int uniform_potion(int grade=-1);
    R_SLOW void setup_extra(int id);
    R_SLOW void extra_choice(int a);
    D DeckBits removable() const;
    D void arm_card_grid(int count,int minimum);
    D u64 pick_mask() const;
    D void resolve_grid(int a);
    D void complete_event();
    D void next_dish();
    D void downgrade_random(int n);
    R_SLOW void reset(u64 seed,int asc,int role=0) {
        Route& r=*this;
        for(int j=0;j<96;++j) r[j]=0;
        r[R_HERO]=role;
        rng[0]=seed;
        u64 hash=seed_hash(seed);
        for(int j=R_BIOME;j<=R_BOSS2_ID;++j) r[j]=0;
        for(int j=R_VISITED;j<R_COLOR_PRICE+2;++j) r[j]=0;
        for(int j=R_EXTRA_POTION;j<920;++j) r[j]=0;
        for(int j=R_POISON;j<=R_MAX_WUPPY;++j) r[j]=0;
        r[R_BING]=r[R_DREAM]=r[R_MAW]=r[R_RETURNED_GOLD]=0;
        r[R_REWARD_RELIC_ORDER]=r[R_THERMAE_RELIC]=0;
        for(int j=R_MELTED_WAX;j<R_THERMAE_RELIC;++j) r[j]=0;
        for(int j=R_PACK_REROLL_USED;j<=R_HUNT_META;++j) r[j]=0;
        #pragma unroll 1
        for(int i=0;i<16;++i) {
            Rng g; g.init(hash+route_stream_keys[i]); commit_stream(i,g);
        }
        Rng select; select.init(hash+0x79a5d5299dc62d50ULL);
        r[R_BIOME]=select.index(2);
        Rng unknown; unknown.init(seed_hash(seed)+0x9800ef3164594356ULL);
        unknown.save(rng+2*n,n);
        r[R_ASC]=asc; r[R_MAXHP]=80; r[R_GOLD]=99; r[R_RELICS]=1<<R_BURNING;
        r[R_POT_ODDS]=400; r[R_RARE]=-500;
        for(int i=0;i<10;++i) add(2*(i<5?StrikeIronclad:i<9?DefendIronclad:Bash)+1);
        if(asc>=5) add(2*AscendersBane+1);
#ifdef NATIVE_INVENTORY
        inv_bags(r);
#else
        for(int i=0;i<10;++i) next_stream(R_UPFRONT);
#endif
        generate_rooms();
        if(r[R_OUTCOME]) return;
        start_act();
    }
    D void complete_room() {
        Route& r=*this;
        if(r[R_OUTCOME]==3) return;
        if(r[R_EVENT]==19 && r[R_STAGE]==2 && r[R_PHASE]==R_REWARD) {
            r[R_STAGE]=1;r[R_COUNT]=r[R_VALUE]=r[R_RPOTION]=r[R_EXTRA_POTION]=0;
            r[R_PHASE]=R_EVENT_MENU;r[R_STREAM]=R_EVENT_RNG;return;
        }
        if(r[R_EVENT]==55 && r[R_STAGE] && r[R_PHASE]==R_REWARD && find_card(N_LanternKey)) {
            r[R_PHASE]=R_EVENT_MENU;r[R_STREAM]=R_EVENT_RNG;
            r[R_RRELIC]=r[R_LAVA_GIFT]=r[R_RPOTION]=r[R_EXTRA_POTION]=0;
            return;
        }
        if(r[R_LATENT]==R_AFTER_CONVEYOR) {
            r[R_LATENT]=r[R_SELECTED]=r[R_PICK_COUNT]=r[R_RETURN]=r[R_RPOTION]=0;
            r[R_PHASE]=R_EVENT_MENU;r[R_STREAM]=R_EVENT_RNG;
            next_dish();return;
        }
        if(r[R_LATENT]>=R_AFTER_GUILTY) complete_event();
        if(r[R_OUTCOME]==3) return;
        if(r[R_LATENT]==R_SHEARS) inv_event_damage(r,16);
        if(r[R_LATENT]==183) add(2*N_Folly+1);
        r[R_REROLL]=r[R_REROLL_USED]=0;
        r[R_PACK_REROLL_USED]=r[R_PACK_ALT_MENU]=r[R_REROLL_KIND]=r[R_HUNT_META]=0;
        r[R_MAULED]=r[R_MAULED_HI]=0;
        for(int k=0;k<4;++k)r[R_MAUL_EXT+k]=0;
        r[R_DECK_PAGE]=0;
        r[R_BUNDLES]=r[R_EXTRA_POTION]=r[R_RECOVERED_CARD]=r[R_BONUS_GOLD]=r[R_RETURNED_GOLD]=0;
        r[R_LATENT]=r[R_LAVA_GIFT]=0;
        r[R_COUNT]=r[R_RGOLD]=r[R_RRELIC]=r[R_RPOTION]=r[R_EVENT]=r[R_VALUE]=0;
        r[R_SELECTED]=r[R_SKIPPED]=r[R_STAGE]=0;
        r[R_DISH_COUNT]=r[R_DISH]=r[R_OFFER_REMAINING]=r[R_BUNDLE_STAGE]=0;
        r[R_MENU_GOLD]=0;
        r[R_CANCELLED]=r[R_RETURN]=r[R_PICK_COUNT]=r[R_PAID_COST]=0;
        if(r[R_HP]<=0) { r[R_HP]=0; r[R_OUTCOME]=-1; return; }
        if(r[R_BUY_FLOW]) {
            for(int i=0;i<11;++i) r[R_STOCK+i]=r[R_BACKUP+i];
            r[R_PAID_COST]=r[R_BACKUP+11];
            r[R_STREAM]=R_SHOPS;r[R_COUNT]=11;r[R_PHASE]=R_SHOP;
            r[R_BUY_FLOW]=r[R_DOLLY]=r[R_POTIONS_LEFT]=0;return;
        }
        r[R_GRIMOIRE]=r[R_QUEUED_CARDS]=0;
        r[R_HUNT]=r[R_HUNT_MASK]=r[R_DUMMY_TIMEOUT]=r[R_EXTRA_RELICS]=0;
        r[R_POTIONS_LEFT]=0;
        if(r[R_NESTED]) {
            // Nested offers may open a card grid or another reward screen.
            // Resume only after that child has been fully resolved.
            if(r[R_NESTED_FIRST] || r[R_NESTED_SECOND]) {
                if(!r[R_NESTED_FIRST]) {
                    r[R_NESTED_FIRST]=r[R_NESTED_SECOND];r[R_NESTED_SECOND]=0;
                }
                r[R_STOCK]=r[R_NESTED_FIRST];r[R_STOCK+1]=r[R_NESTED_SECOND];
                r[R_COUNT]=1+int(r[R_NESTED_SECOND]!=0);r[R_PHASE]=R_ANCIENT;return;
            }
            const int curses[]={N_Clumsy,N_Debt,N_Decay,N_Doubt,N_Guilty,N_Injury,
                                N_Normality,N_Regret,N_Shame,N_Writhe};
            r[R_NESTED]=0;add(2*curses[roll_stream(R_NONCOMBAT,10)]+1);
        }
        if(r[R_ROOM]==R_CAMP && has(170) && camp_actions()) { r[R_PHASE]=R_REST;return; }
        if(r[R_ROOM]==R_BOSS && !(r[R_ASC]>=10 && r[R_ACT]==3 && r[R_ROW]==length()+1)) {
            if(r[R_ACT]==3) r[R_OUTCOME]=1;
            else start_act();
        } else r[R_PHASE]=R_MAP;
    }
    D int resolve_unknown(int y,int x) {
        Route& r=*this;
        Rng g; g.load(rng+2*n,n);
        float v=float(g.uniform())*100.f;
        g.save(rng+2*n,n);
        if(golden_path()) return R_UNKNOWN;
        bool canFight=!has(R_JUZU);
        for(int i=0;i<r[R_SIZE];++i) {
            int c=r[R_DECK+i];
            if(type(c)==N_Dowsing && ((c>>16)&3)==3) canFight=false;
            if(type(c)==N_LanternKey && r[R_ACT]==3) return R_UNKNOWN;
        }
        bool canShop=r[R_ROOM]!=R_MERCHANT && neighbor_types(y+1,exits(y,x))!=(1<<R_MERCHANT);
        int m=canFight?r[R_MONSTER_ODDS]:0, t=m+r[R_TREASURE_ODDS];
        int room=canFight && v<=m?R_MONSTER:v<=t?R_CHEST:canShop && v<=t+r[R_SHOP_ODDS]?R_MERCHANT:R_UNKNOWN;
        if(canFight) r[R_MONSTER_ODDS]=room==R_MONSTER?10:r[R_MONSTER_ODDS]+10;
        if(canShop) r[R_SHOP_ODDS]=room==R_MERCHANT?3:r[R_SHOP_ODDS]+3;
        r[R_TREASURE_ODDS]=room==R_CHEST?2:r[R_TREASURE_ODDS]+2;
        return room;
    }
    R_SLOW void encounter(int room);
    D void bridge_card() {
        Route& r=*this;
        DeckBits all=targets(false), options;
        int previous=r[R_SELECTED]?type(r[R_DECK+r[R_SELECTED]-1]):-1;
        for(int j=0;j<r[R_SIZE];++j) {
            int t=type(r[R_DECK+j]);
            bool basic=t==StrikeIronclad || t==DefendIronclad || t==Bash || (t>=25 && t<=33);
            if((previous<0?!basic:t!=previous) && all.has(j) &&
               !(unsigned(r[R_BRIDGE_SKIP+j/32])&(1u<<(j%32))))options.set(j);
        }
        if(!options)options=all;
        int slot=options.at(roll(options.count()));
        r[R_SELECTED]=slot+1;r[R_BRIDGE_SKIP+slot/32]|=int(1u<<(slot%32));
        r[R_STOCK]=r[R_DECK+slot]; r[R_COUNT]=1;
    }
    R_SLOW void enter_event() {
        Route& r=*this;
        r[R_STREAM]=R_EVENT_RNG;
        // Selecting the event occurs before this room enters the reference
        // history. The bridge needs >6 previous floors and a removable card.
        int trades=r[R_ACT]>1?inv_tradable(r):0;
        int potions=0;
        for(int i=0;i<slots();++i) if(r[inv_slot(i)]) potions|=1<<i;
        int id=pull_event(trades,potions);
        int pre_planisphere_hp=r[R_HP];
        // Planisphere heals after the event eligibility test.
        inv_room(r,R_UNKNOWN);
        advance_dowsing();
        if(id<1) { unsupported(2,id); return; }
        // Eligibility precedes AfterRoomEntered, including Maw Bank income.
        int opening_gold=r[R_GOLD];
        if(r[R_MAW]==1)gain(12);
        r[R_EVENT]=r[R_LAST_EVENT]=id; r[R_PHASE]=R_EVENT_MENU;
        r[R_STAGE]=r[R_SKIPPED]=r[R_SELECTED]=r[R_COUNT]=r[R_VALUE]=0;
        if(id==57)r[R_VALUE]=opening_gold;
        if(id==61)r[R_VALUE]=pre_planisphere_hp/20;
        r[R_MENU_GOLD]=opening_gold+1;
        for(int j=0;j<5;++j)r[R_BRIDGE_SKIP+j]=0;
        if(id>9) { setup_extra(id);return; }
        switch(id) {
            case R_JUNGLE:{
                // The event displays integral amounts, but applies Bowler Hat
                // to the unrounded value. Keep both original samples.
                float solo=150.f+(-15.f+30.f*float(uniform_stream(r[R_STREAM])));
                float join=50.f+(-15.f+30.f*float(uniform_stream(r[R_STREAM])));
                r[R_VALUE]=int(solo);r[R_STOCK]=int(join);r[R_COUNT]=1;
                r[R_STOCK+1]=int(solo*1.25f);r[R_STOCK+2]=int(join*1.25f);
                break;
            }
            case R_TABLET: r[R_VALUE]=3; break;
            case R_HOLLOW: r[R_VALUE]=26+roll(19); break;
            case R_BRIDGE: r[R_VALUE]=3; bridge_card(); break;
            case R_RANWID:
                r[R_SELECTED]=bitpick(potions); r[R_STOCK]=r[inv_slot(r[R_SELECTED])];
                r[R_STOCK+1]=r[R_DECK_WORK+roll(trades)]; r[R_COUNT]=2; break;
            case R_TRADER: {
                // StableShuffle first canonicalizes by model then consumes
                // exactly one parent value for a private Fisher-Yates shuffle.
                for(int i=1;i<trades;++i) {
                    int j=i,v=r[R_DECK_WORK+i];
                    while(j && gpu_trade_rank[r[R_DECK_WORK+j-1]]>gpu_trade_rank[v]) {
                        r[R_DECK_WORK+j]=r[R_DECK_WORK+j-1];--j;
                    }
                    r[R_DECK_WORK+j]=v;
                }
                Rng picks;picks.init(next_stream(R_EVENT_RNG));
                for(int i=trades-1;i>0;--i) {
                    int j=picks.index(i+1),v=r[R_DECK_WORK+i];
                    r[R_DECK_WORK+i]=r[R_DECK_WORK+j];r[R_DECK_WORK+j]=v;
                }
                for(int i=0;i<3;++i)r[R_STOCK+2*i]=r[R_DECK_WORK+i];
                for(int i=0;i<3;++i)r[R_STOCK+2*i+1]=relic();
                r[R_COUNT]=6; break;
            }
        }
    }
    D void advance_dowsing() {
        Route& r=*this;
        for(int i=0;i<r[R_SIZE];++i) {
            int& c=r[R_DECK+i];
            if(type(c)!=N_Dowsing)continue;
            if(((c>>16)&3)!=3){c+=65536;continue;}
            // CreateAndTransform removes the quest, then appends the
            // replacement at the bottom of the persistent deck.
            consume(R_DECK+i);--i;add(2*N_Abundance+1);
        }
    }
    R_SLOW void travel(int x) {
        Route& r=*this;
        if(has(R_BOOTS) && !(exits(r[R_ROW],r[R_COL])&(1<<x))) ++r[R_BOOTS_USED];
        int y=++r[R_ROW]; r[R_COL]=x; ++r[R_FLOOR];
        int room=y>length()?R_BOSS:tile(y,x);
        if(room!=R_UNKNOWN)inv_room(r,room);
        if(room==R_UNKNOWN) {
            room=resolve_unknown(y,x);
            if(room!=R_UNKNOWN)inv_room(r,R_UNKNOWN);
            if(room!=R_UNKNOWN)advance_dowsing();
        }
        r[R_ROOM]=room;
        if(room!=R_UNKNOWN && r[R_MAW]==1)gain(12);
        if(room>=R_MONSTER) encounter(room);
        else if(room==R_CAMP) {
            r[R_REST_USED]=0;
            if(has(R_FEATHER)) heal(3*(r[R_SIZE]/5));
            r[R_CAMP_OPTIONS]=0;r[R_CAMP_OPTIONS]=camp_actions();
            r[R_PHASE]=R_REST;
        } else if(room==R_MERCHANT) {
            merchant();
            if(r[R_ACT3_CHOSEN]==188 && !r[R_OUTCOME]){
                r[R_PARASOL]=1;r[R_PARASOL_INDEX]=0;parasol();
            }
        }
        else if(room==R_CHEST) {
            if(r[R_SPOILS] && r[R_ACT]==2 && y==8 && x==3) {
                for(int i=r[R_SIZE]-1;i>=0;--i) if(type(r[R_DECK+i])==N_SpoilsMap) {
                    gain(600);consume(R_DECK+i);
                }
            }
            if(has(R_CRUCIBLE) && !r[R_CHEST_COUNT]++) { complete_room();return; }
            gain((42+roll_stream(R_REWARDS,11))*(r[R_ASC]>=3?3:4)/4);
            r[R_STREAM]=R_TREASURE_RNG;
            r[R_RRELIC]=inv_chest(r); r[R_PHASE]=R_TREASURE;
        } else enter_event();
    }
    // Lasting Candy's counter advances at BeforeCombatRewardOffered, after
    // modification of this reward. Thus combat offers 2,4,... receive it.
    R_SLOW void append_power(bool crucible) {
        Route& r=*this;
        int role=r[R_HERO];
        bool use_prism=r[R_ACT2_CHOSEN]==132 && role<6;
        bool use_rug=role<6 && has(168);
        int grade=roll_grade(r[R_ROOM],true);
        int card=-1;
        if(use_prism) {
            int pools=6+int(use_rug);
            const int poolOrder[7]={0,1,3,4,2,5,6};
            int power_count=0, existing=0;
            for(int j=0;j<pools;++j) power_count+=pool_boundary[16*j+4]-pool_boundary[16*j+3];
            if(!power_count) return;
            for(int i=0;i<r[R_COUNT];++i) existing+=played_kind(r[R_STOCK+i])==3;
            int used=existing==power_count?0:r[R_COUNT];
            for(int d=0;d<3 && card<0;++d) {
                int g=(grade+d)%3, options=0;
                for(int j=0;j<pools;++j) options+=pool_boundary[16*j+4*(g+1)+3+1]-pool_boundary[16*j+4*(g+1)+3];
                for(int j=0;j<used;++j) {
                    int c=r[R_STOCK+j], t=type(c);
                    options-=c>0 && played_kind(c)==3 && card_grade(t)==g;
                }
                if(options<=0) continue;
                int rank=roll(options);
                for(int ix=0;ix<pools && card<0;++ix) {
                    int k=16*poolOrder[ix]+4*(g+1)+3;
                    for(int pos=pool_boundary[k];pos<pool_boundary[k+1];++pos) {
                        int id=pool_id[pos]; bool dup=false;
                        for(int h=0;h<used;++h) dup|=type(r[R_STOCK+h])==id;
                        if(!dup && rank--==0){card=id;break;}
                    }
                }
            }
        } else {
            int k=16*role+3;
            int power_count=pool_boundary[k+1]-pool_boundary[k]+(use_rug?pool_boundary[100]-pool_boundary[99]:0);
            if(!power_count) return;
            int existing=0;
            for(int i=0;i<r[R_COUNT];++i) existing+=played_kind(r[R_STOCK+i])==3;
            int used=existing==power_count?0:r[R_COUNT];
            for(int i=0;i<3 && card<0;++i) card=roll_card(role,(grade+i)%3,3,R_STOCK,used,-1,use_rug);
        }
        if(card<0) return;
        bool rare=card_grade(card)==2;
        float chance=rare?0.f:(r[R_ACT]-1)*(r[R_ASC]>=7?.125f:.25f);
        int code=2*card+1+(float(uniform_stream(R_REWARDS))<=chance);
        if(crucible) code+=!upgraded(code);
        r[R_STOCK+r[R_COUNT]++]=inv_augment(r,code,true,false);
    }
    R_SLOW void after_battle(int remainingHp,int escapeGold) {
        Route& r=*this;
        r[R_STREAM]=R_REWARDS;
        r[R_HP]=remainingHp;
#ifdef NATIVE_INVENTORY
        inv_after_battle(r);
        if(r[R_TOOTH_COUNT] && remainingHp>0) {
            int idx=roll_stream(R_REWARDS,r[R_TOOTH_COUNT]);
            int c=r[R_TOOTH_CARDS+idx];
            --r[R_TOOTH_COUNT];
            for(int j=idx;j<r[R_TOOTH_COUNT];++j)r[R_TOOTH_CARDS+j]=r[R_TOOTH_CARDS+j+1];
            if(can_level(c)) level_up(c);
            add(c);
        }
        if(r[R_ACT2_CHOSEN]==158 && r[R_MELT]<15 && ++r[R_MELT]%3==0) {
            while(r[R_TOY_COUNT]) {
                int id=r[R_TOYS];
                --r[R_TOY_COUNT];
                for(int j=0;j<r[R_TOY_COUNT];++j)r[R_TOYS+j]=r[R_TOYS+j+1];
                if(has(id)) {remove_wax(id);break;}
            }
        }
#endif
        if(has(R_CHEESE)) grow(1);
        if(has(R_BURNING)) heal(r[R_ACT2_CHOSEN]==138?12:6);
        if(r[R_IMPROVE]) {
            r[R_STREAM]=R_COMBAT_CARD_SELECTION;upgrade_random(r[R_IMPROVE]);
            r[R_IMPROVE]=0;r[R_STREAM]=R_REWARDS;
        }
        // AfterCombatEnd also runs for event combats with custom rewards.
        if(r[R_KINDLE]>0) --r[R_KINDLE];
        if(has(R_FISHING) && r[R_ROOM]==R_MONSTER && ++r[R_FISH_COUNT]%3==0) {
            r[R_STREAM]=R_NONCOMBAT; upgrade_random(1); r[R_STREAM]=R_REWARDS;
        }
        if(r[R_EVENT]==12 && r[R_ENC]>=83 && r[R_ENC]<=85) {
            r[R_PHASE]=R_REWARD;r[R_COUNT]=0;
            if(r[R_DUMMY_TIMEOUT]) {complete_room();return;}
            if(r[R_ENC]==83) r[R_RPOTION]=uniform_potion();
            if(r[R_ENC]==84) {stable_upgrade(2,R_EVENT_RNG);complete_room();return;}
            if(r[R_ENC]==85) {r[R_STREAM]=R_EVENT_RNG;r[R_RRELIC]=relic();}
            return;
        }
        if(r[R_ACT3_CHOSEN]==178 && r[R_ROOM]==R_ELITE) stable_upgrade(4);
        bool boss=r[R_ROOM]==R_BOSS, elite=r[R_ROOM]==R_ELITE, poor=r[R_ASC]>=3;
        // CombatRoom.IsFinalActBoss applies to BOTH act-three bosses.
        // Ordinary rewards are never rolled. Extra rewards below still
        // resolve before the transition to the second boss or victory.
        bool finalBoss=boss && r[R_ACT]==3;
        if(!finalBoss) {
            int lo=boss?100:elite?35:10, hi=boss?100:elite?45:20;
            if(poor) { lo=lo*3/4; hi=hi*3/4; }
            if(escapeGold==2){lo=__double2int_rn(.5*lo);hi=__double2int_rn(.5*hi);}
            float threshold=(r[R_POT_ODDS]+125*elite)*.001f;
            bool force=has(56);
            bool got=force || float(uniform_stream(R_REWARDS))<threshold;
            if(!force) r[R_POT_ODDS]+=got?-100:100;
            // GoldReward omits the slot entirely at zero gold proportion.
            r[R_RGOLD]=escapeGold==1?0:r[R_EVENT]==24?300+roll(1):lo+roll(hi-lo+1);
            r[R_RPOTION]=got?potion_drop():0;
            offer(3,r[R_ROOM]);
            if(!r[R_OUTCOME] && has(160))++r[R_CANDY_SEEN];
            r[R_RRELIC]=elite?relic():0;
        }
        if(r[R_EVENT]==47)r[R_RECOVERED_CARD]=2*N_LanternKey+1;
        if(r[R_EVENT]==32){r[R_RRELIC]=relic();r[R_EXTRA_POTION]=potion_drop();}
        // Populate PendingExtraRewards (The Hunt, Heist gold) before ModifyRewards.
        if(r[R_HUNT]>8) {unsupported(7,r[R_HUNT]);return;}
        r[R_HUNT_META]=0;
        for(int k=0;k<r[R_HUNT];++k) {
            int offset=R_HUNT_CARDS+3*k;
            generate_pack(offset,3,r[R_ROOM],r[R_HERO],-1,true,true,true,true,R_REWARDS);
            if(r[R_OUTCOME])return;
            finish_pack(offset,3);
            r[R_HUNT_MASK]|=1<<k;
        }
        // Fixed Heist gold is a populated extra reward. GoldReward.Populate
        // still draws an integer when the inclusive bounds are equal.
        if(r[R_RETURNED_GOLD]) next_stream(R_REWARDS);
        // RoyaltiesPower precedes Relics in ModifyRewards; Relics run in acquisition order.
        if(r[R_BONUS_GOLD]) next_stream(R_REWARDS);
        auto run_reward_relic=[&](int tag) {
            if(tag==1 && has(R_LAVA) && boss && r[R_ACT]==1) {
                r[R_RRELIC]=relic();r[R_LAVA_GIFT]=relic();
            } else if(tag==2 && has(158) && !finalBoss) {
                if(r[R_BONUS_GOLD]) {
                    int off=__popc(r[R_EXTRA_RELICS]);
                    if(off>=9){unsupported(7,off);return;}
                    r[R_FAKE_RELICS+off]=-15;r[R_EXTRA_RELICS]|=1<<off;
                } else r[R_BONUS_GOLD]=15;
            } else if(tag==3 && has(164) && r[R_ROOM]==R_MONSTER) {
                generate_pack(R_EXTRA_CARDS,3,R_MONSTER,r[R_HERO],-1,true,true,true,true,R_REWARDS);
                if(r[R_OUTCOME])return;
                finish_pack(R_EXTRA_CARDS,3);
                r[R_QUEUED_CARDS]=1;
            } else if(tag==4 && has(165) && elite) {
                generate_pack(R_EXTRA_CARDS,3,R_BOSS,r[R_HERO],-1,true,true,true,true,R_REWARDS);
                if(r[R_OUTCOME])return;
                finish_pack(R_EXTRA_CARDS,3);
                r[R_QUEUED_CARDS]=1;
            } else if(tag==5 && r[R_WONGO_TICKET]>0 && !--r[R_WONGO_TICKET]) {
                int offset=__popc(r[R_EXTRA_RELICS]);
                for(int j=0;j<3;++j) {
                    if(offset>=9){unsupported(7,offset);return;}
                    r[R_FAKE_RELICS+offset]=relic();r[R_EXTRA_RELICS]|=1<<offset++;
                }
                r[R_WONGO_TICKET]=-1;
            } else if(tag==6 && elite && (r[R_ACT2_CHOSEN]==191 || r[R_ACT3_CHOSEN]==191)) {
                r[R_LAVA_GIFT]=relic();
            }
        };
        int seen_relic_tags=0, order=r[R_REWARD_RELIC_ORDER];
        for(int shift=0;shift<18;shift+=3) {
            int tag=(order>>shift)&7;
            if(!tag) break;
            seen_relic_tags|=1<<tag;
            run_reward_relic(tag);
            if(r[R_OUTCOME]) return;
        }
        for(int tag=1;tag<=6;++tag) {
            if(seen_relic_tags&(1<<tag)) continue;
            run_reward_relic(tag);
            if(r[R_OUTCOME]) return;
        }
        if(finalBoss && (r[R_HUNT_MASK] || r[R_QUEUED_CARDS]) && has(160)) ++r[R_CANDY_SEEN];
        if(finalBoss && !(r[R_HUNT_MASK] || r[R_EXTRA_RELICS] || r[R_RETURNED_GOLD] ||
           r[R_RECOVERED_CARD] || r[R_EXTRA_POTION] || r[R_BONUS_GOLD] ||
           r[R_QUEUED_CARDS] || r[R_GRIMOIRE] || r[R_LAVA_GIFT])) {
            complete_room();
            return;
        }
        r[R_PHASE]=R_REWARD;
    }
    D DeckBits targets(bool upgrade) const {
        Route const& r=*this;
        DeckBits mask;
        for(int i=0;i<r[R_SIZE];++i) {
            int c=r[R_DECK+i];
            int t=type(c);
            if(t!=AscendersBane && (upgrade || (!(card_index[t].kw&64) && !is_ember(c))) &&
               (!upgrade || (can_level(c) && card_kind(t)>=1 && card_kind(t)<=3))) mask.set(i);
        }
        return mask;
    }
    D u64 legal() const {
        if((*this)[R_BELT_OPEN])return inv_strategic_mask(*this);
        if(!(*this)[R_OUTCOME] && inv_merchant_pending(*this)) return inv_merchant_menu(*this);
        u64 mask=menu_mask();
#ifdef NATIVE_INVENTORY
        int phase=(*this)[R_PHASE];
        if(!(*this)[R_OUTCOME] && phase && phase<=R_EVENT_MENU &&
           !potion_locked() &&
           !(phase==R_ANCIENT && (*this)[R_NESTED] && (*this)[R_COUNT]==1))
            mask|=inv_strategic_mask(*this);
#endif
        return mask;
    }
    D DeckBits transform_targets() const {
        const Route& r=*this;
        DeckBits m=targets(false);
        for(int j=0;j<r[R_SIZE];++j) {
            int t=type(r[R_DECK+j]);
            if(t==N_Dowsing || t==N_ByrdonisEgg || t==N_LanternKey || t==N_SpoilsMap)m.clear(j);
        }
        return m;
    }
    D DeckBits claw_targets() const {
        DeckBits m=transform_targets();
        m.low&=~word(R_MAULED);m.middle&=~word(R_MAUL_EXT);m.high&=~word(R_MAUL_EXT+2);
        return m;
    }
    D DeckBits wood_targets() const {
        const Route& r=*this;
        DeckBits m=transform_targets();
        for(int j=0;j<r[R_SIZE];++j) {
            int t=type(r[R_DECK+j]);
            if(t!=StrikeIronclad && t!=DefendIronclad && t!=Bash && !(t>=25 && t<=33)) m.clear(j);
        }
        return m;
    }
    D int active_packs() const {
        const Route& r=*this;
        return ((!r[R_POTIONS_LEFT] && r[R_COUNT])?1:0) |
               (r[R_QUEUED_CARDS]?2:0) |
               ((r[R_HUNT_MASK]&0xff)<<2);
    }
    R_SLOW void sacrifice_pack(int pack) {
        Route& r=*this;
        if(!pack) r[R_COUNT]=0;
        else if(pack==1) r[R_QUEUED_CARDS]=0;
        else r[R_HUNT_MASK]&=~(1<<(pack-2));
        if((++r[R_SACRIFICE]&1)==0) {
            int prev=r[R_STREAM]; r[R_STREAM]=R_REWARDS;
            obtain(relic());
            r[R_STREAM]=prev;
        }
    }
    R_SLOW void reroll_pack(int pack) {
        Route& r=*this;
        r[R_PACK_REROLL_USED]|=1<<pack;
        if(!pack) {
            r[R_REROLL_USED]=1;
            r[R_REROLL]=0;
            if(r[R_REROLL_KIND]&8) {
                generate_pack(R_STOCK,3,0,r[R_REROLL_ROLE],r[R_REROLL_RARITY],true,false,false,false,R_REWARDS);
                if(r[R_OUTCOME]) return;
                finish_pack(R_STOCK,3);
                r[R_COUNT]=3;
                return;
            }
            offer(3,r[R_REROLL_SOURCE],r[R_REROLL_ROLE],r[R_REROLL_RARITY]);
            return;
        }
        if(pack==1) {
            int room=r[R_ROOM]==R_ELITE?R_BOSS:R_MONSTER;
            generate_pack(R_EXTRA_CARDS,3,room,r[R_HERO],-1,true,true,true,true,R_REWARDS);
            if(r[R_OUTCOME]) return;
            finish_pack(R_EXTRA_CARDS,3);
            return;
        }
        int k=pack-2, offset=R_HUNT_CARDS+3*k;
        int grade=((r[R_HUNT_META]>>(2*k))&3)-1;
        bool sphere=r[R_EVENT]==18;
        int room=sphere || r[R_EVENT]==16 || r[R_EVENT]==53 || r[R_ROOM]==R_MERCHANT || r[R_ROOM]==R_START ? 0 : r[R_ROOM];
        int role=r[R_EVENT]==16?r[R_REROLL_ROLE]:r[R_HERO];
        bool allow_pool=sphere || (r[R_EVENT]!=16 && !r[R_BUNDLE_STAGE]);
        bool allow_upg=sphere || upgrade_roll(room);
        bool from_vic=!sphere && room>=R_MONSTER;
        int stream=sphere?R_EVENT_RNG:R_REWARDS;
        generate_pack(offset,3,room,role,grade,true,allow_pool,allow_upg,from_vic,stream);
        if(r[R_OUTCOME]) return;
        finish_pack(offset,3);
    }
    D u64 menu_mask() const {
        Route const& r=*this;
        if(r[R_OUTCOME]) return 0;
        int phase=r[R_PHASE], size=r[R_SIZE];
        bool space=size<DECK_LIMIT;
        if(phase==R_MAP) {
            int m=exits(r[R_ROW],r[R_COL]);
            if(has(R_BOOTS) && r[R_BOOTS_USED]<3 && r[R_ROW]<length())
                for(int i=0;i<7;++i) if(tile(r[R_ROW]+1,i)) m|=1<<i;
            return m;
        }
        int page=r[R_DECK_PAGE];
        if(phase==R_SMITH) {
            DeckBits eligible=targets(true);
            for(int i=0;i<r[R_SKIPPED];++i) eligible.clear(r[R_DECK_WORK+i]);
            return eligible.menu(page);
        }
        if(phase==R_TRANSFORM) {
            if(r[R_LATENT]==170)return claw_targets().menu(page)|1;
            if(r[R_LATENT]==R_AFTER_ENCHANT) {
                DeckBits eligible=event_targets(r[R_STAGE]);
                for(int i=0;i<r[R_SKIPPED];++i) eligible.clear(r[R_DECK_WORK+i]);
                return eligible.menu(page);
            }
            if(r[R_DOLLY]) {
                DeckBits eligible;
                for(int j=0;j<r[R_SIZE];++j)
                    if(played_kind(r[R_DECK+j])!=0)eligible.set(j);
                return eligible.menu(page);
            }
            DeckBits eligible=transform_targets();
            eligible.clear(r[R_SELECTED]-1);
            if(r[R_LATENT]==190)eligible.clear(r[R_SKIPPED]-1);
            if(r[R_LATENT]==R_AFTER_WOOD) return wood_targets().menu(page);
            return eligible.menu(page);
        }
        if(phase==R_REMOVE) {
            DeckBits all_rem=removable(), raw=all_rem;
            for(int i=0;i<r[R_SKIPPED];++i) raw.clear(r[R_DECK_WORK+i]);
            DeckBits eligible;
            if(!remove_curse_first()) eligible=raw;
            else {
                int k=0;
                for(int j=0;j<size;++j)
                    if(all_rem.has(j) && card_kind(type(r[R_DECK+j]))==4) {
                        if(raw.has(j)) eligible.set(k);
                        ++k;
                    }
                for(int j=0;j<size;++j)
                    if(!(all_rem.has(j) && card_kind(type(r[R_DECK+j]))==4)) {
                        if(raw.has(j)) eligible.set(k);
                        ++k;
                    }
            }
            return eligible.menu(page)|((r[R_RETURN]==R_SHOP && !r[R_PARASOL]) || r[R_LATENT]==R_AFTER_COOK);
        }
        if(phase==R_REST) return camp_actions();
        if(phase==R_TREASURE) return 3;
        if(phase==R_EVENT_MENU) {
            return event_mask();
        }
        u64 mask=0;
        if(phase==R_PICK) return pick_mask();
        if(phase==R_ANCIENT) {
            for(int i=0;i<r[R_COUNT];++i) {
                int v=r[R_STOCK+i];
                if(v==R_SCROLL_BOXES && size>DECK_LIMIT-3) continue;
                if((v==R_SCISSORS && !targets(false)) || (v==R_SCROLL && !space)) continue;
                mask|=1ULL<<i;
            }
            return mask?mask:1;
        }
        bool slot=free_slot()>=0;
        if(phase==R_REWARD) {
            if(r[R_PACK_ALT_MENU]) {
                int choices=r[R_PACK_ALT_MENU]==1?active_packs():(active_packs()&~r[R_PACK_REROLL_USED]);
                return 1ULL|(u64(choices)<<1);
            }
            mask=(!r[R_RECOVERED_CARD]) | (r[R_RGOLD]?2:0) | (r[R_RRELIC]?4:0) | (slot&&r[R_RPOTION]?8:0);
            if(slot && (r[R_EVENT]==R_HOLLOW || r[R_EVENT]==31 || r[R_ROOM]==R_CAMP) && r[R_VALUE]) mask|=1<<11;
            if(r[R_BONUS_GOLD]) mask|=1<<15;
            // Slot 63 remains independent of eight possible Hunt packs.
            if(r[R_RETURNED_GOLD]) mask|=1ULL<<63;
            if(slot && r[R_EXTRA_POTION]) mask|=1<<14;
            if(r[R_RECOVERED_CARD]) mask|=1<<13;
            // Cauldron uses STOCK for potions. Neither Lasting Candy nor The
            // Hunt may interpret the fourth or fifth potion as a card.
            if(space && !r[R_POTIONS_LEFT] && r[R_COUNT]>=4) mask|=1<<16;
            if(r[R_GRIMOIRE] && removable()) mask|=1<<17;
            int packs=active_packs();
            if(r[R_ACT2_CHOSEN]==135 && (packs&~r[R_PACK_REROLL_USED]))mask|=1ULL<<62;
            if(r[R_LAVA_GIFT]) mask|=1<<12;
            if(r[R_POTIONS_LEFT]) { if(slot) mask|=u64(r[R_POTIONS_LEFT])<<18; }
            else if(r[R_COUNT]) mask|=(space?112:0);
            if(has(R_WING) && packs) mask|=128;
            if(!r[R_POTIONS_LEFT] || r[R_HUNT_MASK]) {
                if(r[R_QUEUED_CARDS] && space) mask|=7ULL<<18;
                for(int i=0;i<8 && space;++i) if(r[R_HUNT_MASK]&(1<<i))mask|=7ULL<<(21+3*i);
            }
            mask|=u64(r[R_EXTRA_RELICS])<<45;
        } else if(phase==R_SHOP) {
            mask=1;
            for(int i=0;i<11;++i)
                if(r[R_STOCK+i] && r[R_PRICE+i]<=r[R_GOLD] && (i<5?space:i<8||slot))
                    mask|=2ULL<<i;
            if(r[R_PAID_COST] && r[R_PAID_COST]<=r[R_GOLD] && targets(false))
                mask|=1<<12;
            for(int i=0;i<2;++i)
                if(space && r[R_COLOR+i] && r[R_COLOR_PRICE+i]<=r[R_GOLD]) mask|=1ULL<<(16+i);
        } else return 0;
        if(!potion_locked())for(int i=0;i<3;++i) if(r[R_POTION+i]) mask|=1ULL<<(i+(phase==R_SHOP?13:8));
        return mask;
    }
    D bool remove_curse_first() const {
        const Route& r=*this;
        return r[R_RETURN]==R_SHOP || (r[R_RETURN]==R_REWARD && r[R_GRIMOIRE]) ||
               r[R_LATENT]==R_AFTER_GUILTY || r[R_LATENT]==R_AFTER_NORMALITY ||
               r[R_LATENT]==R_AFTER_SPORE || r[R_LATENT]==R_AFTER_ZEN ||
               r[R_LATENT]==R_AFTER_AMALGAMATE || r[R_LATENT]==R_SHEARS || r[R_LATENT]==153;
    }
    D int remove_phys_slot(int logical_idx) const {
        const Route& r=*this;
        if(!remove_curse_first()) return logical_idx;
        DeckBits pool=removable();
        int size=r[R_SIZE], rem=logical_idx;
        for(int j=0;j<size;++j)
            if(pool.has(j) && card_kind(type(r[R_DECK+j]))==4 && !rem--) return j;
        for(int j=0;j<size;++j)
            if(!(pool.has(j) && card_kind(type(r[R_DECK+j]))==4) && !rem--) return j;
        return logical_idx;
    }
    D void pick_remove(int slot) {
        Route& r=*this;
        int pos=R_DECK+slot;
        if(r[R_PICK_COUNT]>1 || r[R_SKIPPED]) {
            int n=r[R_SKIPPED]++;
            r[R_DECK_WORK+n]=slot;
            if(--r[R_PICK_COUNT]>0) return;
            int total=n+1;
            if(r[R_LATENT]==144) {
                for(int k=0;k<total;++k) {
                    int c=r[R_DECK+r[R_DECK_WORK+k]],i=r[R_TOOTH_COUNT]++;
                    while(i && card_order[type(r[R_TOOTH_CARDS+i-1])]>card_order[type(c)]) {
                        r[R_TOOTH_CARDS+i]=r[R_TOOTH_CARDS+i-1];--i;
                    }
                    r[R_TOOTH_CARDS+i]=c;
                }
            }
            for(int k=0;k<total;++k) {
                int best=k;
                for(int m=k+1;m<total;++m)
                    if(r[R_DECK_WORK+m]>r[R_DECK_WORK+best]) best=m;
                int tmp=r[R_DECK_WORK+k];
                r[R_DECK_WORK+k]=r[R_DECK_WORK+best];
                r[R_DECK_WORK+best]=tmp;
            }
            for(int k=0;k<total;++k) {
                int s=r[R_DECK_WORK+k];
                for(int j=s+1;j<r[R_SIZE];++j) r[R_DECK+j-1]=r[R_DECK+j];
                r[R_DECK+--r[R_SIZE]]=0;
            }
            r[R_SKIPPED]=0;
            complete_room();
            return;
        }
        if(r[R_LATENT]==144) {
            int c=r[pos],i=r[R_TOOTH_COUNT]++;
            while(i && card_order[type(r[R_TOOTH_CARDS+i-1])]>card_order[type(c)]) {
                r[R_TOOTH_CARDS+i]=r[R_TOOTH_CARDS+i-1];--i;
            }
            r[R_TOOTH_CARDS+i]=c;
        }
        for(int j=slot+1;j<r[R_SIZE];++j) r[R_DECK+j-1]=r[R_DECK+j];
        r[R_DECK+--r[R_SIZE]]=0;
        if(r[R_RETURN]==R_SHOP) {
            if(r[R_PARASOL]){
                r[R_PARASOL]=0;r[R_PAID_COST]=0;++r[R_REMOVALS];
                r[R_PHASE]=R_SHOP;r[R_RETURN]=r[R_PICK_COUNT]=0;return;
            }
            if(r[R_MAW]==1 && r[R_PAID_COST])r[R_MAW]=-1;
            r[R_GOLD]-=r[R_PAID_COST]; r[R_PAID_COST]=0; ++r[R_REMOVALS];
            r[R_PHASE]=R_SHOP; r[R_RETURN]=r[R_PICK_COUNT]=0; return;
        }
        if(r[R_RETURN]==R_REWARD && r[R_GRIMOIRE]) {
            --r[R_GRIMOIRE];
            r[R_PHASE]=R_REWARD; r[R_RETURN]=r[R_PICK_COUNT]=0; return;
        }
        if(--r[R_PICK_COUNT]<=0) complete_room();
    }
    // CardSelectCmd.SelectCardsAsync selects the whole mandatory set
    // automatically. Optional or cancellable menus must remain visible.
    D void auto_pick() {
        Route& r=*this;
        int phase=r[R_PHASE], count=r[R_PICK_COUNT];
        if(r[R_OUTCOME] || !count || r[R_SELECTED] || r[R_LATENT]==R_AFTER_COOK ||
           r[R_LATENT]==170 || r[R_LATENT]==R_AFTER_ENCHANT ||
           ((phase==R_SMITH || phase==R_REMOVE) && r[R_SKIPPED]) ||
           (r[R_RETURN]==R_SHOP && !r[R_PARASOL]))return;
        if(phase==R_SMITH && r[R_ROOM]!=R_CAMP) {
            DeckBits pool=targets(true);
            if(pool.count()!=count)return;
            for(int i=0;i<count;++i)level_up(r[R_DECK+pool.at(i)]);
            complete_room();
        } else if(phase==R_TRANSFORM && !r[R_DOLLY]) {
            DeckBits pool=r[R_LATENT]==R_AFTER_WOOD?wood_targets():transform_targets();
            if(pool.count()!=count)return;
            for(int i=0;i<count && r[R_PHASE]==phase;++i)pick_card(pool.at(i)+1,phase);
        } else if(phase==R_REMOVE) {
            DeckBits pool=removable();
            if(pool.count()!=count)return;
            if(remove_curse_first()) {
                for(int j=0;j<r[R_SIZE] && r[R_PHASE]==phase;++j)
                    if(pool.has(j) && card_kind(type(r[R_DECK+j]))==4) pick_remove(j);
                for(int j=0;j<r[R_SIZE] && r[R_PHASE]==phase;++j)
                    if(pool.has(j) && card_kind(type(r[R_DECK+j]))!=4) pick_remove(j);
            } else {
                for(int i=0;i<count && r[R_PHASE]==phase;++i)pick_remove(pool.at(i));
            }
        }
    }
    D void enter_selection(int phase, int next=R_MAP,int count=1) {
        Route& r=*this;
        r[R_PHASE]=phase; r[R_RETURN]=next; r[R_PICK_COUNT]=count;
        if(phase==R_SMITH || phase==R_REMOVE) r[R_SKIPPED]=0;
        if(phase==R_SMITH || phase==R_REMOVE || phase==R_TRANSFORM) {
            DeckBits candidates=phase==R_REMOVE?removable():phase==R_TRANSFORM?
                (r[R_LATENT]==R_AFTER_ENCHANT?event_targets(r[R_STAGE]):
                 r[R_LATENT]==R_AFTER_WOOD?wood_targets():transform_targets()):targets(true);
            r[R_PICK_COUNT]=min(count,candidates.count());
            if(!r[R_PICK_COUNT])complete_room();
        }
    }
    D void pick_card(int a,int phase) {
        Route& r=*this;
        if(phase==R_PICK) { resolve_grid(a);return; }
        if(r[R_LATENT]==R_AFTER_COOK) {
            // Cook is cancelable until both original deck slots are committed.
            if(!a){r[R_LATENT]=0;complete_room();return;}
            if(!r[R_SELECTED]){r[R_SELECTED]=a;--r[R_PICK_COUNT];return;}
            consume(R_DECK+r[R_SELECTED]-1);
            if(a>r[R_SELECTED])--a;
            r[R_SELECTED]=0;
        }
        if(r[R_LATENT]==170) {
            if(a) {
                int page=(a-1)/PAGE_CARDS, row=page?R_MAUL_EXT+(page-1)*2:R_MAULED;
                set_word(row,word(row)|(2ULL<<((a-1)%PAGE_CARDS)));
                r[R_STOCK+r[R_SELECTED]++]=a-1;
                if(--r[R_PICK_COUNT] && claw_targets())return;
            }
            // CardCmd.Transform removes the selected originals in request
            // order, then appends replacements sorted by index at removal.
            int index[6], cards[6], count=r[R_SELECTED];
            for(int i=0;i<count;++i) {
                int slot=r[R_STOCK+i],c=r[R_DECK+slot],j=i;
                consume(R_DECK+slot);
                for(int k=i+1;k<count;++k)r[R_STOCK+k]-=r[R_STOCK+k]>slot;
                while(j && index[j-1]>slot){index[j]=index[j-1];cards[j]=cards[j-1];--j;}
                index[j]=slot;
                int tag=(c>>11)&31;
                if(clone_marker(c)) tag=7;
                else if(tag==7 || tag==11 || tag==25 || (tag==8 && type(c)==DefendIronclad) ||
                        (tag==6 && played_kind(c)==2) || (tag==9 && played_kind(c)!=1))tag=0;
                else if(tag==10 && played_kind(c)==3)tag=21;
                else if(tag==8 && played_kind(c)==3)tag=10;
                cards[j]=(2*N_Maul+1+upgraded(c))|(tag<<11)|(tag==16?int(1u<<31):0);
            }
            for(int i=0;i<count;++i)add(cards[i]);
            r[R_SELECTED]=0;complete_room();
            return;
        }
        if(!a) {
            r[R_PHASE]=r[R_RETURN]; r[R_RETURN]=r[R_PICK_COUNT]=0;
            if(phase==R_SMITH || phase==R_REMOVE || (phase==R_TRANSFORM && r[R_LATENT]==R_AFTER_ENCHANT)) r[R_SKIPPED]=0;
            return;
        }
        int pos=R_DECK+a-1;
        if(phase==R_SMITH) {
            if(r[R_PICK_COUNT]>1 || r[R_SKIPPED]) {
                int n=r[R_SKIPPED]++;
                r[R_DECK_WORK+n]=a-1;
                if(--r[R_PICK_COUNT]>0) return;
                for(int i=0;i<=n;++i) level_up(r[R_DECK+r[R_DECK_WORK+i]]);
                r[R_SKIPPED]=0;
                complete_room();
                return;
            }
            level_up(r[pos]);
        }
        else if(phase==R_TRANSFORM) {
            if(r[R_LATENT]==R_AFTER_ENCHANT) {
                int enchant=r[R_STAGE];
                auto apply=[&](int slot) {
                    int p=R_DECK+slot;
                    if(enchant==18)r[p]|=6<<11;
                    else if(enchant==19)r[p]|=(type(r[p])==StrikeIronclad || type(r[p])==DefendIronclad?11:7)<<11;
                    else if(enchant==20)r[p]|=9<<11;
                    else if(enchant==16)r[p]|=int(1u<<31)|32768; // Steady and its Retain keyword
                    else r[p]|=enchant<<11;
                };
                if(r[R_PICK_COUNT]>1 || r[R_SKIPPED]) {
                    int n=r[R_SKIPPED]++;
                    r[R_DECK_WORK+n]=a-1;
                    if(--r[R_PICK_COUNT]>0) return;
                    for(int i=0;i<=n;++i) apply(r[R_DECK_WORK+i]);
                    r[R_SKIPPED]=0;
                } else {
                    apply(a-1);
                }
                if(enchant==12)roll(100);
                complete_room();
                return;
            }
            if(r[R_DOLLY]) {add(r[pos],true);complete_room();return;}
            if(r[R_LATENT]==R_AFTER_WOOD) {
                int t=r[R_VALUE];
                if(!card_enabled(t)) { unsupported(3,t);return; }
                consume(pos);add(2*t+1);complete_room();return;
            }
            if(r[R_PICK_COUNT]>1) {
                // Collect both indices before revealing either transformation.
                if(r[R_LATENT]==190 && r[R_SELECTED])r[R_SKIPPED]=r[R_SELECTED];
                r[R_SELECTED]=a; --r[R_PICK_COUNT]; return;
            }
            int third=r[R_LATENT]==190?r[R_SKIPPED]:0;
            int selected[3]={third,r[R_SELECTED],a};
            for(int j=third?0:r[R_SELECTED]?1:2;j<3;++j) {
                // Single-card transforms append to the persistent pile.
                // Later choices still refer to their pre-removal positions.
                int slot=R_DECK+selected[j]-1;
                int old=type(r[slot]);
                int role=card_role(old);
                r[R_STREAM]=r[R_ROOM]==R_START?R_TRANSFORMATIONS:R_EVENT_RNG;
                int replacement=-1;
                if(card_kind(old)==4) {
                    const int curses[]={N_AscendersBane,N_BadLuck,N_Clumsy,N_CurseOfTheBell,N_Debt,
                        N_Decay,N_Doubt,N_Enthralled,N_Folly,N_Greed,N_Guilty,N_Injury,N_Normality,
                        N_PoorSleep,N_Regret,N_Shame,N_SporeMind,N_Writhe};
                    int choices=0;
                    for(int j=0;j<18;++j) {
                        if(curses[j]==old) continue;
#ifndef NATIVE_STRICT
                        if(!card_enabled(curses[j])) continue;
#endif
                        choices|=1<<j;
                    }
                    if(choices) replacement=curses[bitpick(choices)];
                } else {
                    if(role==7) role=6;
                    if(role<0 || old==StrikeIronclad || old==DefendIronclad) role=r[R_HERO];
                    replacement=roll_card(role,-1,0,0,0,old);
                }
                if(replacement<0 || !card_enabled(replacement)) { unsupported(3,replacement);return; }
                consume(slot);
                for(int k=j+1;k<3;++k)selected[k]-=selected[k]>selected[j];
                add(2*replacement+1+(r[R_LATENT]==190 && card_kind(replacement)<=3));
            }
            if(r[R_EVENT]==R_HOLLOW) inv_event_damage(r,9);
        } else {
            pick_remove(remove_phys_slot(a-1));
            return;
        }
        if(--r[R_PICK_COUNT]<=0) complete_room();
    }
    D void bracelet() {
        Route& r=*this;int count=0;
        DeckBits available=event_targets(14);
        for(int i=0;i<r[R_SIZE];++i)if(available.has(i))r[R_DECK_WORK+count++]=R_DECK+i;
        Rng child;child.init(next_stream(R_NONCOMBAT));
        for(int i=count-1;i>0;--i) {
            int j=child.index(i+1),v=r[R_DECK_WORK+i];
            r[R_DECK_WORK+i]=r[R_DECK_WORK+j];r[R_DECK_WORK+j]=v;
        }
        // Swift with magnitude two applies to all card types here. The
        // ordinary event code 10 is shared with Glam outside powers.
        for(int i=0;i<min(4,count);++i)r[r[R_DECK_WORK+i]]|=(5<<11)|32768;
    }
    D void stable_upgrade(int count,int stream=R_NONCOMBAT) {
        Route& r=*this;
        DeckBits pool=targets(true);int n=0;
        for(int i=0;i<r[R_SIZE];++i) if(pool.has(i))r[R_DECK_WORK+n++]=i;
        sort_models(n,[&](int i)->int&{return r[R_DECK_WORK+i];},
                        [&](int slot){return r[R_DECK+slot];});
        Rng child; child.init(next_stream(stream));
        for(int i=n-1;i>0;--i) {
            int j=child.index(i+1), tmp=r[R_DECK_WORK+j];
            r[R_DECK_WORK+j]=r[R_DECK_WORK+i];r[R_DECK_WORK+i]=tmp;
        }
        for(int i=0;i<min(n,count);++i) level_up(r[R_DECK+r[R_DECK_WORK+i]]);
    }
    D void upgrade_random(int count) {
        Route& r=*this;
        DeckBits pool=targets(true);
        while(pool && count-->0) {
            int j=pool.at(roll(pool.count()));pool.clear(j);level_up(r[R_DECK+j]);
        }
    }
    R_SLOW void event_action(int a) {
        Route& r=*this;
        if(r[R_EVENT]>9) { extra_choice(a);return; }
        switch(r[R_EVENT]) {
            case R_AROMA:
                enter_selection(a?R_SMITH:R_TRANSFORM); return;
            case R_JUNGLE:
                if(!a) inv_event_lose_hp(r,18);
                if(has(R_HAT) && !r[R_ECTOPLASM] && r[R_STOCK+1+a]) {
                    int gold=r[R_STOCK+1+a];r[R_GOLD]+=gold;inv_gold(r,gold);
                } else gain(a?r[R_STOCK]:r[R_VALUE]);
                break;
            case R_MORPHIC:
                if(!a) { r[R_GOLD]=0; enter_selection(R_TRANSFORM,R_MAP,2); return; }
                grow(5);
                break;
            case R_TABLET:
                if(a) { if(!r[R_STAGE]) heal(20); break; }
                if(r[R_VALUE]>=r[R_MAXHP]) {
                    if(r[R_MAXHP]>1) inv_lose_max_hp(r,r[R_MAXHP]-1);
                    inv_event_lose_hp(r,r[R_HP]);
                    if(r[R_HP]<=0) break;
                    if(++r[R_STAGE]==5) break;
                    r[R_VALUE]=r[R_STAGE]==4?r[R_MAXHP]-1:r[R_VALUE]*2;
                    return;
                }
                inv_lose_max_hp(r,r[R_VALUE]);
                upgrade_random(r[R_STAGE]==4?DECK_LIMIT:1);
                if(++r[R_STAGE]==5) break;
                r[R_VALUE]=r[R_STAGE]==4?r[R_MAXHP]-1:r[R_VALUE]*2;
                return;
            case R_HOLLOW:
                if(a) {
                    if(transform_targets()) { enter_selection(R_TRANSFORM); return; }
                    inv_event_damage(r,9); break;
                }
                r[R_GOLD]-=r[R_VALUE]; r[R_STREAM]=R_REWARDS;
                r[R_RPOTION]=potion_drop(); r[R_VALUE]=potion_drop();
                r[R_PHASE]=R_REWARD; return;
            case R_BRIDGE:
                if(a) {
                    inv_event_damage(r,r[R_VALUE]++);
                    if(r[R_HP]>0) { bridge_card(); return; }
                    break;
                }
                enter_selection(R_REMOVE); pick_card(r[R_SELECTED],R_REMOVE); return;
            case R_RANWID:
                if(!a) r[inv_slot(r[R_SELECTED])]=0;
                else if(a==1) r[R_GOLD]-=100;
                else { inv_trade_away(r,r[R_STOCK+1]); obtain(relic()); }
                r[R_STREAM]=R_EVENT_RNG;
                obtain(relic());
                break;
            case R_TRADER:
                inv_trade_away(r,r[R_STOCK+2*a]); obtain(r[R_STOCK+2*a+1]);
                break;
            case R_MUSHROOMS:
                if(a) { obtain(R_FRAGRANT_MUSHROOM);inv_event_damage(r,15);stable_upgrade(2); }
                else { obtain(R_BIG_MUSHROOM); grow(20); }
                break;
        }
        complete_room();
    }
    R_SLOW void step(int a) {
        Route& r=*this; int phase=r[R_PHASE];
#ifdef NATIVE_INVENTORY
        bool merchant_selection=inv_merchant_pending(r);
        if(!r[R_BELT_OPEN] && (phase==R_SMITH || phase==R_REMOVE || phase==R_TRANSFORM || merchant_selection)) {
            if(a>=62){r[R_DECK_PAGE]=a-61;return;}
            if(a<=PAGE_CARDS) {
                if(a)a+=PAGE_CARDS*r[R_DECK_PAGE];
                r[R_DECK_PAGE]=0;
                if(merchant_selection){inv_merchant_step(r,a);return;}
                pick_card(a,phase);return;
            }
        }
        if(r[R_BELT_OPEN] || (a>=54 && a<=61)) { inv_strategic_use(r,a); return; }
#endif
        switch(phase) {
            case R_MAP: travel(a); return;
            case R_ANCIENT: {
                int id=r[R_STOCK+a];
                if(r[R_NESTED]) r[R_NESTED_FIRST+a]=0;
                r[R_COUNT]=0;
                if(r[R_ACT]==2) r[R_ACT2_CHOSEN]=id;
                if(r[R_ACT]==3) r[R_ACT3_CHOSEN]=id;
                if(id>=R_CURSED_PEARL) {
                    if(id==R_BONES || id==R_SACRIFICE_NEOW || id==R_SILKEN ||
                       id==R_KALEIDO || id==R_HOLSTER) {neow_bonus(id);return;}
                    if(ancient_inventory(id)>=0) obtain(ancient_inventory(id));
                    else if(id==R_OYSTER) { obtain(id); grow(11); }
                    else if(id==R_DOWSING) {obtain(id);add(2*N_Dowsing+1);}
                    else if(id==R_TALISMAN) {
                        obtain(id);
                        bool atk=false,def=false;
                        for(int j=r[R_SIZE]-1;j>=0;--j) {
                            int& c=r[R_DECK+j]; int t=type(c);
                            if((t==StrikeIronclad && !atk) || (t==DefendIronclad && !def)) {
                                atk|=t==StrikeIronclad;def|=t==DefendIronclad;c+=!upgraded(c);
                            }
                        }
                    }
                    else if(id==R_LARGE) {
                        obtain(id); r[R_STREAM]=R_REWARDS; obtain(relic()); obtain(relic());
                        add(2*StrikeIronclad+1); add(2*DefendIronclad+1);
                    }
                    else if(id==R_SHEARS) {
                        obtain(id); r[R_LATENT]=id; enter_selection(R_REMOVE,R_MAP,2); return;
                    }
                    else if(id==R_BOOTS || id==R_FISHING || id==R_CRUCIBLE || id==R_CONCH || id==R_LAVA) obtain(id);
                    else if(id==R_CURSED_PEARL) { obtain(id);add(2*N_Greed+1);gain(333); }
                    else if(id==R_TORMENT) { obtain(id);add(2*N_NeowsFury+1); }
                    else if(id==R_HEFTY || id==R_LEAD) {
                        obtain(id);r[R_LATENT]=id;
                        if(id==R_HEFTY) offer(3,0,r[R_HERO],2);
                        else offer(2,0,6);
                        arm_card_grid(id==R_HEFTY?3:2,0);return;
                    }
                    else if(id==R_LEAFY) {
                        obtain(id);
                        inv_lose_max_hp(r,12);
                        r[R_STREAM]=R_TRANSFORMATIONS;
                        for(int k=0;k<2;++k) for(int j=0;j<r[R_SIZE];++j) {
                            int &c=r[R_DECK+j];
                            if(type(c)!=(k?DefendIronclad:StrikeIronclad)) continue;
                            int t=roll_card(r[R_HERO],-1,0,0,0,type(c));
                            if(!card_enabled(t)) {unsupported(3,t);return;}
                            consume(R_DECK+j);add(2*t+1);break;
                        }
                    }
                    else if(id==R_COFFER) {
                        obtain(id);r[R_STREAM]=R_REWARDS;offer(3,0);
                        r[R_RPOTION]=potion_drop();r[R_PHASE]=R_REWARD;return;
                    }
                    else if(id==131) {
                        multi_offer(r[R_HERO],5,true,false);return;
                    }
                    else if(id==137) stable_upgrade(6);
                    else if(id==140) r[R_PAEL_FLESH]=1;
                    else if(id==141) { add(2*N_Relax+1);add(2*N_Relax+1); }
                    else if(id==147) r[R_PAEL_BLOOD]=1;
                    else if(id==150) r[R_COCOA]=1;
                    else if(id==151) { enter_selection(R_SMITH,R_MAP,4); return; }
                    else if(id==157) r[R_KINDLE]+=5;
                    else if(id==159) r[R_SEAL]=1;
                    else if(id==166) add(2*N_Apotheosis+1);
                    else if(id==169) bracelet();
                    else if(id==191) route_record_reward_relic(r,6);
                    else if(id==173 || id==178) { /* Cook or after combat victory */ }
                    else if(id==174) r[R_SAI]=1;
                    else if(id==184) {
                        inv_lose_max_hp(r,9);
                        for(int j=0;j<3;++j) add(2*N_Wish+1);
                    }
                    else if(id==193) { enter_selection(R_REMOVE,R_MAP,2); return; }
                    else if(id==197) r[R_ECTOPLASM]=1;
                    else if(id==194) {
                        r[R_STREAM]=R_TRANSFORMATIONS;
                        int original=r[R_SIZE];
                        for(int j=0;j<original;) {
                            int t=type(r[R_DECK+j]);
                            if((t!=StrikeIronclad && t!=DefendIronclad) || is_ember(r[R_DECK+j])) {++j;continue;}
                            int id=roll_card(r[R_HERO],-1,0,0,0,t);
                            if(!card_enabled(id)) { unsupported(3,id);return; }
                            consume(R_DECK+j);--original;add(2*id+1);
                        }
                    }
                    else { extra_ancient(id); return; }
                    break;
                }
                obtain(id);
                if(id==R_SCISSORS) { enter_selection(R_REMOVE); return; }
                if(id==R_POMANDER) { enter_selection(R_SMITH); return; }
                if(id==R_LEAF) { enter_selection(R_TRANSFORM); return; }
                if(id==R_SCROLL_BOXES) {
                    r[R_STREAM]=R_REWARDS;
                    for(int j=0;j<6;++j) {
                        if(j%3==0 && r[R_HERO]==2 && roll(100)<1) {
                            for(int k=0;k<3;++k) r[R_STOCK+j+k]=2*N_Claw+1;
                            j+=2; continue;
                        }
                        int card=roll_card(r[R_HERO],j%3==2?1:0,0,R_STOCK,j);
                        if(card<0) { unsupported(3,-1);return; }
                        r[R_STOCK+j]=card*2+1;
                    }
                    r[R_COUNT]=6; r[R_BUNDLES]=1; enter_selection(R_PICK); return;
                }
                if(id==R_SCROLL) {
                    r[R_STREAM]=R_REWARDS; r[R_STOCK]=inv_augment(r,reward_card(r[R_HERO],2,0,false,false,0,false),false,false);apply_late_card_modifiers(R_STOCK,1,false);add(r[R_STOCK]);
                }
                if(id==R_CAPSULE) { r[R_STREAM]=R_REWARDS;r[R_RRELIC]=relic(); r[R_PHASE]=R_REWARD; return; }
                break;
            }
            case R_REWARD:
                if(r[R_PACK_ALT_MENU]) {
                    if(!a) { r[R_PACK_ALT_MENU]=0; return; }
                    int mode=r[R_PACK_ALT_MENU]; r[R_PACK_ALT_MENU]=0;
                    if(mode==2) { reroll_pack(a-1); return; }
                    sacrifice_pack(a-1);
                } else {
                    if(!a) break;
                    if(a==62) {
                        int packs=active_packs()&~r[R_PACK_REROLL_USED];
                        if(__popc(packs)>1) r[R_PACK_ALT_MENU]=2;
                        else if(packs) reroll_pack(__ffs(packs)-1);
                        return;
                    }
                    if(a==63) { gain(r[R_RETURNED_GOLD]); r[R_RETURNED_GOLD]=0; }
                    else if(a>=45) {
                        int acquired=r[R_FAKE_RELICS+a-45];
                        if(r[R_LATENT]==158 && acquired>0 && r[R_TOY_COUNT]<5)
                            r[R_TOYS+r[R_TOY_COUNT]++]=acquired;
                        if(acquired<0)gain(-acquired);else obtain(acquired);
                        r[R_EXTRA_RELICS]&=~(1<<(a-45));
                    }
                    else if(a>=18 && (r[R_POTIONS_LEFT]&(1u<<(a-18)))) {
                        r[free_slot()]=r[R_STOCK+a-18];r[R_POTIONS_LEFT]&=~(1<<(a-18));
                        if(!r[R_POTIONS_LEFT])r[R_COUNT]=0;
                    }
                    else if(a>=21) {add(r[R_HUNT_CARDS+a-21]);r[R_HUNT_MASK]&=~(1<<((a-21)/3));}
                    else if(a>=18) { add(r[R_EXTRA_CARDS+a-18]);r[R_QUEUED_CARDS]=0; }
                    else if(a==17) { enter_selection(R_REMOVE,R_REWARD); return; }
                    else if(a==16) { add(r[R_STOCK+3]); r[R_COUNT]=0; }
                    else if(a==15) { gain(r[R_BONUS_GOLD]);r[R_BONUS_GOLD]=0; }
                    else if(a==13) { add(r[R_RECOVERED_CARD]);r[R_RECOVERED_CARD]=0; }
                    else if(a==14) { r[free_slot()]=r[R_EXTRA_POTION];r[R_EXTRA_POTION]=0; }
                    else if(a==12) { obtain(r[R_LAVA_GIFT]); r[R_LAVA_GIFT]=0; }
                    else if(a==11) { r[free_slot()]=r[R_VALUE]; r[R_VALUE]=0; }
                    else if(a>=8) { r[R_POTION+a-8]=0; return; }
                    else if(a==1) { gain(r[R_RGOLD]); r[R_RGOLD]=0; }
                    else if(a==2) { obtain(r[R_RRELIC]); r[R_RRELIC]=0; }
                    else if(a==3) { r[free_slot()]=r[R_RPOTION]; r[R_RPOTION]=0; }
                    else if(a==7) {
                        int packs=active_packs();
                        if(__popc(packs)>1) { r[R_PACK_ALT_MENU]=1; return; }
                        if(packs) sacrifice_pack(__ffs(packs)-1);
                    } else {
                        add(r[R_STOCK+a-4]);
                        r[R_COUNT]=0;
                    }
                }
                if(r[R_COUNT]||r[R_RGOLD]||r[R_RRELIC]||r[R_RPOTION]||r[R_VALUE]||r[R_LAVA_GIFT]||
                   r[R_HUNT_MASK]||r[R_EXTRA_RELICS]||r[R_RETURNED_GOLD]||
                   r[R_RECOVERED_CARD]||r[R_EXTRA_POTION]||r[R_BONUS_GOLD]||r[R_QUEUED_CARDS]||r[R_GRIMOIRE]) return;
                break;
            case R_SHOP:
                if(!a) break;
                if(r[R_MAW]==1 && (a<=11 || a>=16))r[R_MAW]=-1;
                if(a>=16) {
                    int index=a-16;
                    r[R_GOLD]-=r[R_COLOR_PRICE+index];
                    add(r[R_COLOR+index]);restock(11+index);r[R_CANCELLED]=0;
                } else if(a>=13) r[R_POTION+a-13]=0;
                else if(a==12) enter_selection(R_REMOVE,R_SHOP);
                else {
                    int id=r[R_STOCK+a-1];
                    r[R_GOLD]-=r[R_PRICE+a-1];
                    if(a<=5) add(id);
                    else if(a<=8) obtain(id);
                    else r[free_slot()]=id;
                    if(r[R_OUTCOME])return;
                    restock(a-1); r[R_CANCELLED]=0;
                    if(a>=6 && a<=8) { r[R_BACKUP+11]=r[R_PAID_COST];shop_pickup(id); }
                }
                return;
            case R_REST:
                r[R_REST_USED]|=1<<a;
                if(a==9){
                    int count=r[R_SIZE];
                    for(int j=0;j<count;++j)if(clone_marker(r[R_DECK+j]))add(r[R_DECK+j]);
                    break;
                }
                if(a==8){r[R_WUPPY]=r[R_MAX_WUPPY];break;}
                if(a==6 || a==7) {
                    if(a==7)r[435]&=~(1<<26);
                    obtain(a==6?250:251);
                    for(int i=0;i<r[R_SIZE];) {
                        int card=r[R_DECK+i];
                        if(type(card)!=(a==6?N_ByrdonisEgg:N_ByrdSwoop)){++i;continue;}
                        consume(R_DECK+i);
                        add(a==6?2*N_ByrdSwoop+1:2*N_GodByrd+1+upgraded(card));
                    }
                    break;
                }
                if(a==4){++r[336];break;}
                if(a==5){r[R_STREAM]=R_REWARDS;obtain(relic());break;}
                if(a==2) { r[R_KINDLE]+=5;break; }
                if(a==3) { r[R_LATENT]=R_AFTER_COOK;enter_selection(R_REMOVE,R_MAP,2);return; }
                if(a) { enter_selection(R_SMITH); return; }
                heal(rest_amount()); if(has(R_STONE)) grow(5);
                // Rest-site reward hooks follow relic acquisition order.
                // Both consume Rewards, so Tiny Mailbox can precede Dream Catcher.
                if(r[R_DREAM]==1)offer(3,R_MONSTER);
                if(has(159)) {
                    r[R_STREAM]=R_REWARDS;r[R_RPOTION]=potion_drop();r[R_VALUE]=potion_drop();
                    if(r[R_DREAM]==2)offer(3,R_MONSTER);
                    r[R_PHASE]=R_REWARD;return;
                }
                if(r[R_DREAM]) {r[R_PHASE]=R_REWARD;return;}
                break;
            case R_TREASURE:
                if(a) { next_stream(R_TREASURE_RNG);obtain(r[R_RRELIC]); }
                break;
            case R_EVENT_MENU: event_action(a); return;
            default: pick_card(a,phase); return;
        }
        complete_room();
    }
    D void features(float* f) const {
        Route const& r=*this;
        int p=r[R_PHASE];
        f[0]=r[R_HP]/100.f; f[1]=r[R_MAXHP]/100.f; f[2]=r[R_GOLD]/300.f;
        f[3]=r[R_ACT]/3.f; f[4]=r[R_FLOOR]/50.f; f[5]=p/12.f;
        f[6]=r[R_SIZE]/32.f; f[7]=__popc(r[R_RELICS])/16.f;
        f[8]=r[R_ASC]/10.f; f[9]=r[R_ROW]/16.f; f[10]=r[R_COL]/6.f; f[11]=r[R_ROOM]/8.f;
        f[12]=r[R_POTION]/5.f; f[13]=r[R_POTION+1]/5.f; f[14]=r[R_POTION+2]/5.f;
        f[15]=r[R_EVENT]/9.f; f[16]=r[R_VALUE]/100.f;
        f[17]=r[R_RGOLD]/100.f; f[18]=r[R_RRELIC]/24.f; f[19]=r[R_RPOTION]/5.f;
        if(p==R_SHOP) {
            f[15]=r[R_COLOR]/46.f; f[16]=r[R_COLOR+1]/46.f;
            f[17]=r[R_COLOR_PRICE]/250.f; f[18]=r[R_COLOR_PRICE+1]/250.f;
        }
        if(p==R_REWARD && r[R_LAVA_GIFT]) f[16]=r[R_LAVA_GIFT]/24.f;
        if(p==R_PICK && r[R_LATENT]==133)
            for(int j=11;j<15;++j)f[6+j]=r[R_ORO_CARDS+j]/1500.f;
        f[20]=p==R_SHOP?r[R_PAID_COST]/150.f:r[R_COUNT]/11.f;
        if(p==R_MAP && r[R_ROW]<length()) {
            for(int i=0;i<7;++i) f[21+i]=tile(r[R_ROW]+1,i)/6.f;
            for(int i=28;i<32;++i) f[i]=0.f;
        } else {
            for(int i=0;i<11;++i) f[21+i]=i<r[R_COUNT]?r[R_STOCK+i]/46.f:0.f;
        }
        if(p==R_PICK && r[R_LATENT]==133)
            for(int j=0;j<11;++j)f[21+j]=r[R_ORO_CARDS+j]/1500.f;
        if(p==R_EVENT_MENU && r[R_EVENT]==24)
            for(int i=0;i<6;++i) f[i==5?27:16+i]=r[R_PRICE+i]/100.f;
        if(p==R_REWARD) {
            if(r[R_QUEUED_CARDS]) for(int i=0;i<3;++i) f[25+i]=r[R_EXTRA_CARDS+i]/46.f;
            else if(r[R_HUNT_MASK]) {
                int pos=R_HUNT_CARDS+3*(__ffs(r[R_HUNT_MASK])-1);
                for(int i=0;i<3;++i) f[25+i]=r[pos+i]/46.f;
            }
            f[28]=r[R_GRIMOIRE];
            f[29]=r[R_RECOVERED_CARD]/46.f;
            f[30]=(r[R_BONUS_GOLD]+r[R_RETURNED_GOLD])/15.f;
            f[31]=r[R_EXTRA_POTION]/5.f;
        }
    }
    // Two cells per float. Low 10 bits encode revealed/kind/offset flags
    // independently of private item order. No hidden placement is exposed.
    D void sphere_features(float* f) const {
        const Route& r=*this;
        for(int j=0;j<61;++j) {
            int pair=0;
            for(int k=0;k<2;++k) {
                int cell=2*j+k;
                if(cell>=121)break;
                int value=r[R_SCRATCH+cell],public_cell=(value>>16)&1;
                if(value&(1<<17)) {
                    int item=((value&255)-1)%15;
                    int kind=item==2?1:item>=13?9:item>=8?8:item;
                    public_cell|=(kind+1)<<1;
                    public_cell|=(cell/11-((value>>8)&15))<<5;
                    public_cell|=(cell%11-((value>>12)&15))<<7;
                    public_cell|=((value>>18)&1)<<9;
                }
                pair|=public_cell<<(12*k);
            }
            f[32+j]=float(pair);
        }
        f[93]=r[R_STAGE]-2;f[94]=r[R_VALUE];f[95]=r[R_SPHERE_FAILED];
    }
};
D void route_record_reward_relic(Route& r,int tag) {
    int v=r[R_REWARD_RELIC_ORDER];
    for(int shift=0;shift<18;shift+=3) {
        int cur=(v>>shift)&7;
        if(!cur){r[R_REWARD_RELIC_ORDER]=v|(tag<<shift);return;}
        if(cur==tag)return;
    }
}
D int route_fresnel(const Route& r,int c) {
    if(!c || !r[R_FRESNEL] || (c&0xf800) || !route_gains_block(c))return c;
    // Keep Nimble distinct from Instinct on attacks which also give block.
    return c|((played_kind(c)==1?25:9)<<11);
}
#undef R_SLOW
