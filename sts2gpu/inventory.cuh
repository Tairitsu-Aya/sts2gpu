// Device inventory. Route rows 320..511 are private to this extension.
// Low ownership word and three potion slots keep the original route ABI.
enum InventoryRow {
    I_HIGH=320, I_USED=323, I_NIB=326, I_NUNCHAKU, I_FLOWER, I_LIZARD,
    I_PENDULUM, I_FORK, I_BOOK, I_TEA, I_JOSS, I_DUST,
    I_FAKE_TEA=337, I_CLUB, I_POLLEN, I_SWORD, I_ROBES, I_FAKE_FLOWER, I_FIRST_BOSS,
    I_TURN=344, I_DEX, I_TMP_DEX, I_TMP_STR, I_REGEN, I_THORNS, I_RITUAL,
    I_PLATING, I_BUFFER, I_INTANGIBLE, I_CLARITY, I_RADIANCE, I_RETAIN, I_NEXT_BLOCK,
    I_GIANT, I_CURRENT, I_ATTACKS, I_SKILLS, I_PUZZLE, I_VAMBRACE, I_VIGOR,
    I_DOUBLE, I_SKULL, I_PROMPT, I_SELECTED, I_ARTIFACT, I_DRAW_COUNT,
    I_FOCUS, I_ORBS, I_PERMA, I_STRETCH, I_RETAINED_ENERGY, I_POCKET, I_OLD_STARS, I_OLD_EXHAUST,
    I_POISON=380, I_DOOM=386, I_DEMISE=392, I_SHRINK=398, I_SHACKLE=404,
    I_OPTIONS=410, I_OPTION_COUNT=413, I_PAGE=414, I_DUPLICATE, I_IN_FLIGHT=416,
    I_REPLAY, I_STEW, I_X_CAPTURE, I_SKIPPED_COST, I_ECHO, I_EXTRA_TURN, I_EXTRA_ACTIVE,
    I_AUTO_COUNT, I_AUTO_INDEX, I_AUTO, I_FIGHT_END=429,
    I_OWNERSHIP=432, I_GENERATED=436, I_ENEMY_SIDE, I_TONGUE, I_RAINBOW,
    I_REMAINING, I_PAID, I_DAMAGED, I_CURRENT_HP, I_OLD_ARROW, I_SENTINEL=447,
    I_BELT, I_DELAYED=450, I_DELAYED_CARD, I_DELAYED_TARGET, I_DELAYED_X,
    I_BUCKLE=454,I_MINI,I_HELM,I_LAST_STR,I_BATON,I_STICK,I_TOOLBOX_DRAW,
    I_LAMP,I_OLD_DEBUFF=462,I_FIRST_TRIGGER=468,I_SAVE,
    I_RETURN_MASK=470,I_BAG=472,I_ENCHANT=505,I_TO_PICK=506,I_MOMENTUM=507,
    I_HISTORY=508,I_HISTORY_TURN=509,I_COPY=510,I_COPY_ACTIVE=511
};
#ifdef NATIVE_SPECIAL
D void special_forge(Battle&,int);
#endif
#ifdef NATIVE_SPECIAL_CHOICES
D int special_melody(int);
#endif
#ifdef NATIVE_NECRO
D int necro_replays(Battle&,int);
#endif
#ifdef NATIVE_FINAL
D int final_replays(Battle&,int);
#endif
#ifdef NATIVE_ORBS
D void orb_before_draw(Battle&);
D int orb_on_draw(Battle&,int);
D int generated_attack(Battle&,int);
D int claw_birth(Battle&,int);
D int orb_price(Battle&,int,int,bool);
D void orb_paid(Battle&,int,int);
D void orb_generated(Battle&,int);
D int orb_replays(Battle&,int);
D void orb_choice_finished(Battle&,int);
D void orb_start(Battle& b,Route& r);
D void orb_turn(Battle& b,Route& r);
D void orb_end(Battle& b,Route& r);
D void orb_after_card(Battle& b,int c,bool power);
D void orb_essence(Battle& b);
D void orb_hurt(Battle& b);
#endif
enum InvRelicId {
    IR_Akabe=28, IR_Marbles, IR_Bronze, IR_Puzzle, IR_Smooth, IR_RedMask,
    IR_Dummy, IR_Skull, IR_Flower, IR_Horn, IR_Cleat, IR_Kusari, IR_Letter,
    IR_Hourglass, IR_Nunchaku, IR_Orichalcum, IR_Fan, IR_Panto, IR_Parry,
    IR_Nib, IR_Toad, IR_Trinket, IR_Clay, IR_Funnel, IR_Vambrace, IR_Kunai,
    IR_Shuriken, IR_Rod, IR_Statue, IR_Calendar, IR_Meat, IR_Abacus, IR_Membership,
    IR_Waffle, IR_Wheel, IR_Lizard,
    IR_Disk=64, IR_Cables, IR_Capacitor, IR_Pendulum, IR_Candelabra, IR_Gorget, IR_Festive,
    IR_Perma, IR_Fork, IR_Ripple, IR_Rouge, IR_Cannon, IR_Art, IR_Bellows, IR_Book,
    IR_Planisphere, IR_Tea, IR_Fysh, IR_DragonFruit, IR_WarPaint, IR_Whetstone, IR_Cracker,
    IR_Charon, IR_Joss, IR_ClayClasp, IR_Pocket, IR_Ice, IR_SkullPoison,
    IR_Strength, IR_Galactic, IR_Brimstone, IR_Exercise,
    IR_Virus=122, IR_Emotion, IR_Metronome, IR_PowerCell, IR_Flute, IR_Knife,
    IR_Regalite=128,IR_Funerary,IR_Ocarina,IR_Whittling,IR_Fencing,IR_Chemical,
    IR_Mummified,IR_Tongue,IR_Helmet,IR_Rainbow,IR_Fertilizer,IR_Ivory,
    IR_Ninja,IR_Flagon,IR_Bread,IR_Chandelier,IR_Remnant,IR_GamePiece,IR_Razor,
    IR_Top,IR_Lunar,IR_Tingsha,IR_Bandages,IR_Phrog,IR_Krane,IR_Twine,
    IR_Frozen,IR_Molten,IR_Toxic,IR_LavaLamp,IR_Amethyst,IR_Mailbox,
    IR_Candy,IR_Belt, IR_Girya,IR_Shovel,IR_Prayer,IR_WhiteStar,IR_Courier,
    IR_Cauldron,IR_DingyRug,IR_Mirror,IR_Tent,IR_Orrery,
    IR_Chip,IR_Clamp,IR_Vexing,IR_Ruined,IR_Helical,IR_Mini,IR_Dough,IR_BigHat,
    IR_Bookmark,IR_Baton,IR_Buckle,IR_Lamp,IR_Sticks,IR_Ghost,IR_Ringing,
    IR_Toolbox,IR_Undying,IR_Vitruvian,IR_Unsettling,
    IR_BoneTea,IR_EmberTea,IR_Discourtesy,IR_Blood,IR_Cocoa,IR_Flesh,IR_Royal,
    IR_Sai,IR_Seal,IR_Candle,IR_Ectoplasm,
    IR_Robes,IR_Towel,IR_Periapt,IR_Wind,IR_FakeAnchor,IR_FakeVial,
    IR_FakeFlower,IR_FakeWaffle,IR_FakeMango,IR_FakeOri,IR_FakeDummy,IR_FakeTea,
    IR_Forgotten,IR_Drill,IR_Wisp,IR_Wings,IR_Struggles,IR_Vice,IR_Pollen,
    IR_Jade,IR_Stone,IR_Boot,IR_Thumbscrew,IR_Collar,IR_Antler,IR_Crossbow,
    IR_Frond,IR_Diadem,IR_Club,IR_Jeweled,IR_Looming,IR_Eye,IR_Tears,IR_Philo,
    IR_Rose,IR_Pyramid,IR_Sand,IR_Signet,IR_Spiked,IR_Axe,IR_Mittens,IR_WarHammer,
    IR_Kifuda,IR_Gnarled,IR_Mystic,IR_Punch,IR_RoyalStamp,IR_Wing,
    IR_Byrdpip,IR_Byrdine,IR_History,IR_FakeSnecko,IR_Rug,IR_Snecko
};
enum InventoryEnchant {
    IE_ADROIT=1,IE_SHARP,IE_MOMENTUM,IE_ROYAL,IE_SWIFT,IE_CORRUPTED,IE_SPIRAL,
    IE_SHARP_TWO,IE_NIMBLE,IE_SWIFT_TWO,IE_SOULS,IE_VIGOR,IE_SLITHER,IE_FIT,IE_SOWN
};
// Swift(2) is exclusive to powers and Sharp(2) to attacks. Use the
// disjoint card kinds to encode Glam while preserving mutable counters.
enum { IE_GLAM=17,IE_IMBUED,IE_GOOPY,IE_INSTINCT };
D bool is_ember(int c) { return (c&0xf800)==((IE_SHARP<<11)|32768); }
D int inv_enchantment(int c) {
    int e=(unsigned(c)>>11)&15;
    if(e==IE_SWIFT && (c&32768))return IE_SWIFT_TWO;
    if(e==IE_NIMBLE && played_kind(c)==1)return IE_INSTINCT;
    if(e==IE_CORRUPTED && played_kind(c)==2)return IE_IMBUED;
    if(e==IE_SHARP_TWO && type(c)==DefendIronclad)return IE_GOOPY;
    if((e==IE_SWIFT_TWO && played_kind(c)!=3) ||
       (e==IE_SHARP_TWO && played_kind(c)==3))return IE_GLAM;
    return e;
}
D bool inv_basic_strike_defend(int c) {
    return type(c)==StrikeIronclad || type(c)==DefendIronclad;
}
// A consumed one-shot enchantment is still an enchantment for Mystic
// Lighter. In combat only, use an inert code excluded by that card's type:
// Spiral is restricted to basic Strikes/Defends; those never print Exhaust.
D int inv_spent_enchant(int c) {
    int disabled=inv_basic_strike_defend(c)?IE_SOULS:IE_SPIRAL;
    return (c&~(15<<11))|(disabled<<11);
}
enum { I_TOOLBOX=73,I_MITTENS=74,I_PARADOX=75 };
enum InvPotionId {
    IP_Fire=1, IP_Block, IP_Strength, IP_Explosive, IP_Energy, IP_Weak,
    IP_Vulnerable, IP_Swift, IP_Flex, IP_Dex, IP_Speed, IP_Blood, IP_Poison,
    IP_Doom, IP_Star, IP_Precision, IP_Forge, IP_Clarity, IP_CureAll, IP_Fortifier,
    IP_Fysh, IP_Heart, IP_LiquidBronze, IP_Binding, IP_Demise, IP_Radiant,
    IP_Regen, IP_Serum, IP_Bone, IP_Ashwater, IP_Gambler, IP_Beetle, IP_Fairy,
    IP_Juice, IP_Giant, IP_Lucky, IP_Mazaleth, IP_Shackling, IP_Ship, IP_Ghost,
    IP_Rock, IP_Glow, IP_Foul, IP_Potential, IP_Entropic, IP_Focus, IP_Capacity, IP_Snecko,
    IP_Touch, IP_Memory, IP_Droplet, IP_Attack, IP_Skill, IP_Power, IP_Colorless, IP_Acid, IP_Cosmic,
    IP_Essence, IP_Cunning, IP_Ghouls, IP_Euphoria, IP_Duplicate, IP_Stew,
    IP_Ambergris, IP_Song, IP_Chaos, IP_KingsCourage
};
D Route inv_route(Battle& b) { return Route{b.inv,b.rng+9*b.n,b.n}; }
D bool inv_doomed(Battle& b,int slot) { return inv_route(b)[I_DOOM+slot]>=b[enemy_slot(slot)+LIFE]; }
D bool inv_dies_before_intent(Battle& b,int j) {
    if(inv_doomed(b,j))return true;
    int e=enemy_slot(j),k=b[e+KIND],loss=inv_route(b)[I_DEMISE+j];
    if(!loss)return false;
    if(k==M_Exoskeleton)loss=min(loss,9);
    if((k==M_Inklet || k==M_Vantom) && b[FX_STATUS+j])loss=min(loss,1);
    if(k==M_SkulkingColony)loss=min(loss,positive(20-b[FX_HARDENED]));
    if((k==M_SoulFysh && (b[e+MOVE]==fx_first(k)+4 || b[FX_STATUS])) ||
       (k==M_TestSubject && b[FX_STATUS]))loss=min(loss,1);
    return loss>=b[e];
}
D int inv_focus(Battle& b) { return inv_route(b)[I_FOCUS]; }
D int inv_orb_capacity(Battle& b) { return min(10,inv_route(b)[I_ORBS]); }
D int inv_word(int id) { return id<32?R_RELICS:id<128?I_HIGH-1+id/32:I_OWNERSHIP-4+id/32; }
D bool inv_has(const Route& r,int id) { return unsigned(id)<INVENTORY_RELICS && ((unsigned(r[inv_word(id)])>>(id&31))&1); }
D int inv_incoming_cap(Battle& b,int raw) {
    return inv_route(b)[I_INTANGIBLE]?min(raw,1):raw;
}
D void inv_event_damage(Route& r,int damage) {
    if(!r[R_HP])return;
    r[R_HP]=positive(r[R_HP]-positive(damage-int(inv_has(r,IR_Rod))));
    if(r[R_HP])return;
    // ShouldDie runs for run-state damage as well as combat damage.
    // The card battle's temporary stats are not active between rooms.
    for(int j=0;j<inv_slots(r);++j) if(r[inv_slot(j)]==IP_Fairy) {
        r[inv_slot(j)]=0;
        r[R_HP]=max(1,r[R_MAXHP]*3/10);
        return;
    }
    if(inv_has(r,IR_Lizard) && !r[I_LIZARD]) {
        r[I_LIZARD]=1;r[R_HP]=max(1,r[R_MAXHP]/2);
    }
}
D void inv_record_trade(Route& r,int id) {
    if(!gpu_trade_rank[id])return;
    int pos=r[R_TRADE_COUNT];
    if(pos>=144){r.unsupported(7,pos);return;}
    int& word=r[R_TRADE_ORDER+pos/4];
    int shift=8*(pos%4);
    word=int(((shift?unsigned(word):0u)&~(255u<<shift))|(unsigned(id)<<shift));
    ++r[R_TRADE_COUNT];
}
D int inv_tradable(Route& r) {
    int n=0;
    for(int i=0;i<r[R_TRADE_COUNT];++i) {
        int id=(unsigned(r[R_TRADE_ORDER+i/4])>>(8*(i%4)))&255;
        if(!inv_has(r,id) || (id==IR_Lizard && r[I_LIZARD]))continue;
        r[R_DECK_WORK+n++]=id;
    }
    return n;
}
D void inv_trade_away(Route& r,int id) {
    if(unsigned(id)>=INVENTORY_RELICS || !gpu_trade_rank[id]) {r.unsupported(9,id);return;}
    r[inv_word(id)]&=~(1u<<(id&31));
}
D bool inv_cables(Battle& b) { return inv_has(inv_route(b),IR_Cables); }
D void inv_reset(Route& r) {
    r[R_TRADE_COUNT]=0;
    for(int k=1024;k<1088;++k)r[k]=0;
    for(int k=I_HIGH;k<I_FIGHT_END;++k) r[k]=0;
    for(int k=I_OWNERSHIP;k<I_BAG;++k) r[k]=0;
    for(int k=904;k<=909;++k) r[k]=0;
    for(int k=920;k<=924;++k) r[k]=0;
    r[948]=r[949]=0;
    r[1004]=r[1005]=r[1006]=0;
    for(int k=I_ENCHANT;k<512;++k) r[k]=0;
}
D void inv_load(Route& r,const int* items) {
    if(!items) return;
    if(r[319]) r[R_RELICS]=items[0];
    else r[R_RELICS]|=items[0];
    for(int j=0;j<3;++j) { r[I_HIGH+j]|=items[1+j]; r[R_POTION+j]=items[4+j]; }
    for(int j=0;j<4;++j) r[I_OWNERSHIP+j]|=items[8+j];
    if(r[319])for(int id=0;id<INVENTORY_RELICS;++id)if(inv_has(r,id))inv_record_trade(r,id);
    r[I_BELT]=items[12]; r[I_BELT+1]=items[13];
    for(int i=0;i<6;++i) if(inv_has(r,IR_BoneTea+i)) r[904+i]=(i==1?5:1);
    // Equipping a pre-existing Candle does not replay AfterObtained.
    // Choosing it in an Ancient room and rekindling at camp add charges.
    for(int i=0;i<5;++i) if(i!=3 && inv_has(r,IR_Royal+i)) r[920+i]=1;
}
D bool inv_attack(int);
D bool inv_merchant_pending(const Route& r) { return r[I_ENCHANT]!=0; }
D u64 inv_merchant_menu(const Route& r) {
    int enchant=r[I_ENCHANT];
    DeckBits mask;
    for(int i=0;i<r[R_SIZE];++i) {
        int card=r[R_DECK+i], kind=played_kind(card);
        if(inv_enchantment(card) || kind<1 || kind>3) continue;
        if((enchant==IE_SHARP || enchant==IE_MOMENTUM) && kind!=1) continue;
        if(enchant==IE_ROYAL && kind==3) continue;
        mask.set(i);
    }
    return mask.menu(r[R_DECK_PAGE])|int(enchant==IE_ADROIT || enchant==IE_SHARP);
}
D void inv_merchant_step(Route& r,int a) {
    if(a) {
        r[R_DECK+a-1]|=r[I_ENCHANT]<<11;
        --r[I_TO_PICK];
    }
    if(!a || !r[I_TO_PICK] || !(inv_merchant_menu(r)&~1ULL)) r[I_ENCHANT]=r[I_TO_PICK]=0;
}
D void inv_merchant_begin(Route& r,int enchant) {
    if(enchant==IE_ROYAL) r.next_stream(R_NONCOMBAT);
    r[I_ENCHANT]=enchant;
    r[I_TO_PICK]=(enchant==IE_ADROIT || enchant==IE_SHARP)?3:1;
    u64 m=inv_merchant_menu(r);
    if(!(m&~1ULL)) r[I_ENCHANT]=r[I_TO_PICK]=0;
    else if(__popcll(m)==1 && !(m>>62)) inv_merchant_step(r,__ffsll(m)-1);
}
D void inv_card_rewards(Route& r,int count) {
    if((inv_has(r,R_SILKEN) && !r[R_TRESS_USED]) || r[R_GLITTER]) {
        for(int i=0;i<count;++i) {
            int& c=r[R_STOCK+i];int kind=played_kind(c);
            if(c && kind>=1 && kind<=3 && !inv_enchantment(c) && !(unsigned(c)>>31))
                c|=(kind==3?IE_SHARP_TWO:IE_SWIFT_TWO)<<11;
        }
        r[R_TRESS_USED]=1;
    }
    inv_wing_reward(r,count);
}
D void inv_wing_reward(Route& r,int count) {
    if(!inv_has(r,IR_Wing)) return;
    int mask=0;
    for(int i=0;i<count;++i) {
        int c=r[R_STOCK+i],type_id=type(c);
        if(c && !inv_enchantment(c) && card_kind(type_id)>=1 && card_kind(type_id)<=3)
            mask|=1<<i;
    }
    if(!mask) return;
    int rank=r.roll_stream(R_REWARDS,__popc(mask));
    while(rank-->0) mask&=mask-1;
    r[R_STOCK+__ffs(mask)-1]|=IE_SWIFT<<11;
}
D bool inv_upgradeable(int c) {
    int t=type(c);
    return c && can_level(c) && card_kind(t)>=1 && card_kind(t)<=3;
}
D int inv_augment(Route& r,int card,bool fromVictory) {
    card=route_fresnel(r,card);
    if(!card || !inv_upgradeable(card)) return card;
    int kind=played_kind(card);
    bool upgrade=(kind==1 && inv_has(r,IR_Molten)) ||
                 (kind==2 && inv_has(r,IR_Toxic)) ||
                 (kind==3 && inv_has(r,IR_Frozen)) ||
                 (fromVictory && inv_has(r,IR_LavaLamp) && !r[I_DAMAGED]);
    if(upgrade)level_up(card);
    return card;
}
__device__ __noinline__ void inv_upgrade_two(Route& r,Battle* battle,int size,int filter,int limit=2) {
    int ids[DECK_LIMIT],n=0;
    auto at=[&](int i)->int& {return filter?r[R_DECK+i]:(*battle)[DRAW+(*battle)[TOP]+i];};
    for(int i=0;i<size && n<DECK_LIMIT;++i) {
        int c=at(i), t=type(c);
        if(!inv_upgradeable(c)) continue;
        if(filter==1 && !inv_attack(c)) continue;
        if(filter==2 && card_kind(t)!=2) continue;
        ids[n++]=i;
    }
    sort_models(n,[&](int i)->int&{return ids[i];},[&](int slot){return at(slot);});
    Rng g; g.init(r.next_stream(filter?R_NONCOMBAT:R_COMBAT_CARD_SELECTION));
    for(int i=n-1;i>0;--i) {
        int j=g.index(i+1),swap=ids[i]; ids[i]=ids[j]; ids[j]=swap;
    }
    for(int j=0;j<min(n,limit);++j) level_up(at(ids[j]));
}
D void inv_room(Route& r,int tile) {
    if(tile==R_UNKNOWN && inv_has(r,IR_Planisphere) && r[R_HP]>0) r.heal(5);
    if(tile==R_CAMP && inv_has(r,IR_Tea)) r[I_TEA]=1;
    if(tile==R_CAMP && inv_has(r,IR_FakeTea)) r[I_FAKE_TEA]=1;
}
D void inv_add(Route& r,int card) {
    if(inv_has(r,IR_Periapt) && played_kind(card)==4) r.grow(6);
    if(inv_has(r,IR_Book) && ++r[I_BOOK]==5) { r[I_BOOK]=0; if(r[R_HP]) r.heal(20); }
    if(inv_has(r,IR_Fysh)) r.gain(15);
}
D void inv_gold(Route& r,int amount) { if(amount>0 && inv_has(r,IR_DragonFruit)) r.grow(1); }
D void inv_obtain(Route& r,int id) {
    if(id<0 || id>=INVENTORY_RELICS) { r.unsupported(9,id); return; }
    if(!inv_has(r,id))inv_record_trade(r,id);
    r[inv_word(id)]|=int(1u<<(id&31));
    if(r[R_PHASE]==R_REWARD && (id==IR_Frozen || id==IR_Molten || id==IR_Toxic)) {
        // The active reward set refreshes when an egg is taken before a card.
        int kind=id==IR_Frozen?3:id==IR_Toxic?2:1;
        auto refresh=[&](int& c) { if(inv_upgradeable(c) && played_kind(c)==kind) level_up(c); };
        if(!r[R_POTIONS_LEFT]) for(int j=0;j<r[R_COUNT];++j)refresh(r[R_STOCK+j]);
        if(r[R_QUEUED_CARDS])for(int j=0;j<3;++j)refresh(r[R_EXTRA_CARDS+j]);
        for(int i=0;i<8;++i)if(r[R_HUNT_MASK]&(1<<i))
            for(int j=0;j<3;++j)refresh(r[R_HUNT_CARDS+3*i+j]);
    }
    if(id==IR_Kifuda) inv_merchant_begin(r,IE_ADROIT);
    if(id==IR_Gnarled) inv_merchant_begin(r,IE_SHARP);
    if(id==IR_Punch) inv_merchant_begin(r,IE_MOMENTUM);
    if(id==IR_RoyalStamp) inv_merchant_begin(r,IE_ROYAL);
    if(id==R_BERRY || id==R_PEAR || id==R_MANGO) r.grow(id==R_BERRY?7:id==R_PEAR?10:14);
    if(id==R_COIN || id==R_PEARL) r.gain(id==R_COIN?300:150);
    if(id==IR_Waffle) { r.grow(7); r[R_HP]=r[R_MAXHP]; }
    if(id==IR_FakeWaffle) r.heal(r[R_MAXHP]/10);
    if(id==IR_FakeMango) r.grow(3);
    if(id==IR_Looming) r.grow(31);
    if(id==IR_Signet) r.gain(888);
    if(id==IR_Sand) inv_upgrade_two(r,nullptr,r[R_SIZE],3,6);
    if(id==IR_Rose) r.add(2*N_Enthralled+1);
    if(id==IR_WarPaint || id==IR_Whetstone) inv_upgrade_two(r,nullptr,r[R_SIZE],id==IR_WarPaint?2:1);
    if(id==IR_Membership && r[R_PHASE]==R_SHOP) {
        for(int j=0;j<11;++j) r[R_PRICE+j]/=2;
        for(int j=0;j<2;++j) r[R_COLOR_PRICE+j]/=2;
        r[R_PAID_COST]/=2;
    }
    if(id==IR_Courier && r[R_PHASE]==R_SHOP) {
        for(int j=0;j<11;++j) r[R_PRICE+j]=r[R_PRICE+j]*4/5;
        for(int j=0;j<2;++j) r[R_COLOR_PRICE+j]=r[R_COLOR_PRICE+j]*4/5;
        r[R_PAID_COST]=r[R_PAID_COST]*4/5;
    }
}
D int inv_slot(int i) { return i<3?R_POTION+i:i<5?I_BELT+i-3:R_EXTRA_BELT+i-5; }
D int inv_slots(const Route& r) {
    return 3+2*int(inv_has(r,IR_Belt))-(r[R_ASC]>=4)+int(inv_has(r,R_HOLSTER))
           +4*int(r[R_ACT2_CHOSEN]==134);
}
D int inv_potion_chance(const Route& r,int odds) { return inv_has(r,IR_Statue)?1000:odds; }
D int inv_shop_price(Route& r,int price) {
    return price*(inv_has(r,IR_Membership)?1:2)*(inv_has(r,IR_Courier)?4:5)/10;
}
D int inv_relic_base(int id) {
    int g=gpu_relic_grade[id];
    return g==0?225:g==1?175:g==2?275:200;
}
D int inv_relic_price(Route& r,int id) {
    return inv_shop_price(r,__float2int_rn(inv_relic_base(id)*float(.85f+r.uniform_stream(R_SHOPS)*double(1.15f-.85f))));
}
D int inv_potion_price(Route& r,int id) {
    int base=50+25*gpu_potion_grade[id];
    return inv_shop_price(r,__float2int_rn(base*float(.95f+r.uniform_stream(R_SHOPS)*double(1.05f-.95f))));
}
D void inv_after_battle(Route& r) {
    if(inv_has(r,IR_Meat) && r[R_HP]>0 && r[R_HP]*2<=r[R_MAXHP]) r.heal(12);
    if(r[R_ROOM]==R_ELITE) {
        if(inv_has(r,IR_Stone) && ++r[I_SWORD]>=5) {
            r[inv_word(IR_Stone)]&=~(1u<<(IR_Stone&31)); inv_obtain(r,IR_Jade);
        }
        if(inv_has(r,IR_WarHammer)) inv_upgrade_two(r,nullptr,r[R_SIZE],3,4);
    }
}
// Chests use the shared bag even in solo runs. Cache its child seeds, avoiding
// a second full bag shuffle on every reset. The parent still advances six times.
D int inv_bag_read(Route& r,int i) { return (unsigned(r[I_BAG+i/4])>>(8*(i%4)))&255; }
D void inv_bag_write(Route& r,int i,int id) {
    int &w=r[I_BAG+i/4], shift=8*(i%4);
    w=int((unsigned(w)&~(255u<<shift))|(unsigned(id)<<shift));
}
D void inv_bags(Route& r) {
    for(int i=0;i<6;++i) {
        u64 seed=r.next_stream(R_UPFRONT);
        if(i<3)r.set_word(R_SHARED_SEEDS+2*i,seed);
    }
    for(int i=0;i<8;++i)r[R_SHARED_REMOVED+i]=0;
    for(int i=0;i<32;++i) r[I_BAG+i]=0;
    int pos=0;
    for(int group=0;group<4;++group) {
        int start=pos;
        for(int part=0;part<2;++part) {
            int k=7*group+(part?1+r[R_HERO]:0);
            for(int i=gpu_relic_bounds[k];i<gpu_relic_bounds[k+1];++i) {
                int id=gpu_relic_ids[i];
#ifndef NATIVE_STRICT
                if(id>=INVENTORY_RELICS) continue;
#endif
                inv_bag_write(r,pos++,id);
            }
        }
        Rng g; g.init(r.next_stream(R_UPFRONT));
        for(int i=pos-1;i>start;--i) {
            int j=start+g.index(i-start+1), v=inv_bag_read(r,j);
            inv_bag_write(r,j,inv_bag_read(r,i)); inv_bag_write(r,i,v);
        }
    }
    r[I_BAG+32]=pos;
}
D int inv_relic_rarity(Route& r,int tier,bool merchant,bool fromFront) {
    for(int k=0;k<4 && tier;++k) {
        for(int t=0;t<r[I_BAG+32];++t) {
            int j=merchant && !fromFront?r[I_BAG+32]-t-1:t, id=inv_bag_read(r,j);
            if(!id || inv_has(r,id) || (merchant && (gpu_relic_flags[id]&1))) continue;
            if(r[R_FLOOR]>=41 && (gpu_relic_flags[id]&2)) continue;
            if(inv_relic_base(id)!=tier) continue;
            inv_bag_write(r,j,0);
            r[R_SHARED_REMOVED+id/32]|=int(1u<<(id%32));
            return id;
        }
        tier=tier==200?175:tier==275?0:tier+50;
    }
    return R_CIRCLET;
}
D int inv_relic(Route& r,bool merchant) {
    float p=float(r.uniform_stream(r[R_STREAM]));
    return inv_relic_rarity(r,p<.5f?175:p<.83f?225:275,merchant);
}
__device__ __noinline__ int inv_chest(Route& r) {
    float chance=float(r.uniform_stream(R_TREASURE_RNG));
    // Canonical bucket insertion order is uncommon, common, rare, shop,
    // event, ancient. A failed chest draw advances common -> uncommon -> rare.
    for(int tier=chance<.5f?0:chance<.83f?1:2;tier<3;++tier) {
        int group=tier==2?2:1-tier;
        int lo=gpu_relic_bounds[7*group],hi=gpu_relic_bounds[7*group+1];
        for(int i=lo;i<hi;++i)r[R_DECK_WORK+i-lo]=gpu_relic_ids[i];
        Rng g;g.init(r.word(R_SHARED_SEEDS+2*group));
        for(int j=hi-lo-1;j>0;--j) {
            int k=g.index(j+1),tmp=r[R_DECK_WORK+k];
            r[R_DECK_WORK+k]=r[R_DECK_WORK+j];r[R_DECK_WORK+j]=tmp;
        }
        for(int j=0;j<hi-lo;++j) {
            int id=r[R_DECK_WORK+j];
            unsigned bit=1u<<(id%32);
            int& removed=r[R_SHARED_REMOVED+id/32];
            if((unsigned(removed)&bit) || inv_has(r,id))continue;
            if(r[R_FLOOR]>=41 && (gpu_relic_flags[id]&2))continue;
            removed|=int(bit);
            return id;
        }
    }
    return R_CIRCLET;
}
D int inv_potion_excluding(Route& r,bool merchant,int exclude,int start=-1,int length=0) {
    float roll=float(r.uniform_stream(r[R_STREAM]));
    int grade=roll<=.10f?2:roll<=.35f?1:0;
    unsigned eligible=0;
    int base=7*grade;
    // Character item first, then the shared items of this rarity.
    for(int i=0;i<=gpu_potion_bounds[base+1]-gpu_potion_bounds[base];++i) {
        int p=gpu_potion_ids[i?gpu_potion_bounds[base]+i-1:gpu_potion_bounds[base+1+r[R_HERO]]];
#ifndef NATIVE_STRICT
        if(p>=128) continue;
#ifndef NATIVE_SPECIAL
        if(p==IP_KingsCourage) continue;
#endif
#ifndef NATIVE_SCHEDULER
        if(p==IP_Chaos) continue;
#endif
        if(p==IP_Cunning && !card_enabled(N_Shiv)) continue;
        if(p==IP_Ghouls && !card_enabled(N_Soul)) continue;
        if(p==IP_Euphoria && (!card_enabled(N_Joy) || !card_enabled(N_Sadness))) continue;
        int pool=16*r[R_HERO];
        if(p>=IP_Attack && p<=IP_Power) {
            int start=pool+(p-IP_Attack)+1;
            if(pool_boundary[start+1]==pool_boundary[start]) continue;
        }
        if((p==IP_Colorless || p==IP_Cosmic) && pool_boundary[96]==pool_boundary[97]) continue;
        if(p==IP_Acid && (pool_boundary[pool+1]==pool_boundary[pool+2] ||
            pool_boundary[pool+2]==pool_boundary[pool+3] || pool_boundary[pool+3]==pool_boundary[pool+4])) continue;
#endif
        if(p==exclude || (merchant && (r[R_STOCK+8]==p || r[R_STOCK+9]==p || r[R_STOCK+10]==p))) continue;
        bool dup=false;
        for(int k=0;k<length;++k)dup|=r[inv_slot(start+k)]==p;
        if(dup)continue;
        eligible|=1u<<i;
    }
    if(!eligible) return 0;
    int k=r.bitpick(eligible);
    return gpu_potion_ids[k?gpu_potion_bounds[base]+k-1:gpu_potion_bounds[base+1+r[R_HERO]]];
}
D int inv_potion(Route& r,bool merchant) { return inv_potion_excluding(r,merchant,0); }
D void inv_entropic(Route& r) {
    if(r[R_ACT2_CHOSEN]==198)return;
    int stream=r[R_STREAM]; r[R_STREAM]=R_NONCOMBAT;
    for(int j=0;j<inv_slots(r);++j) if(!r[inv_slot(j)]) r[inv_slot(j)]=inv_potion(r,false);
    r[R_STREAM]=stream;
}
D u64 inv_strategic_mask(const Route& r) {
    bool open=r[R_BELT_OPEN];
    u64 bits=open?1:0;
    for(int i=0;i<inv_slots(r);++i) {
        int p=r[inv_slot(i)];
        if(!p || (open && i<5))continue;
        if(!open && i>=5){bits|=1ULL<<61;continue;}
        if(i>=3) bits|=1ULL<<(open?i+1:59+i-3);
        if(p==IP_Blood || p==IP_Juice || p==IP_Entropic || p==IP_Ambergris ||
           (p==IP_Foul && r[R_PHASE]==R_SHOP))
            bits|=1ULL<<(open?i+11:54+i);
    }
    return bits;
}
D void inv_strategic_use(Route& r,int a) {
    if(a==61){r[R_BELT_OPEN]=1;return;}
    bool open=r[R_BELT_OPEN];r[R_BELT_OPEN]=0;
    if(!a)return;
    if(open && a<=10){r[inv_slot(a-1)]=0;return;}
    if(!open && a>=59) { r[I_BELT+a-59]=0; return; }
    int& p=r[inv_slot(open?a-11:a-54)];
    if(p==IP_Blood) r.heal(r[R_MAXHP]/5);
    if(p==IP_Ambergris) r.heal(r[R_MAXHP]/2);
    if(p==IP_Juice) r.grow(5);
    if(p==IP_Foul) r.gain(100);
    int brew=p==IP_Entropic; p=0;
    if(brew) inv_entropic(r);
}
D int played_kind(int c) {
    int t=type(c);
    if(t==N_MadScience){int rider=(c>>16)&15;return rider<=3?1:rider<=6?2:3;}
    return card_kind(t);
}
D bool inv_attack(int c) {return played_kind(c)==1;}
D bool inv_minion(int c) {
    int t=type(c);
    return t==N_MinionStrike || t==N_MinionDiveBomb || t==N_MinionSacrifice;
}
D void inv_buckle(Route& r) {
    if(!inv_has(r,IR_Buckle)) return;
    bool empty=true;
    for(int i=0;i<inv_slots(r);++i) if(r[inv_slot(i)]) empty=false;
    r[I_DEX]+=2*(int(empty)-r[I_BUCKLE]); r[I_BUCKLE]=empty;
}
D void inv_helmet(Battle& b,Route& r) {
    if(inv_has(r,IR_Ruined) && !r[I_HELM] && b[STR]>r[I_LAST_STR]) {
        b[STR]+=b[STR]-r[I_LAST_STR]; r[I_HELM]=1;
    }
    r[I_LAST_STR]=b[STR];
}
D bool inv_strike(int c) {
    switch(type(c)) {
        case N_StrikeIronclad: case N_TwinStrike: case N_PommelStrike: case N_SolarStrike:
        case N_AdaptiveStrike: case N_AshenStrike: case N_BlightStrike: case N_FocusedStrike:
        case N_LeadingStrike: case N_MeteorStrike: case N_MinionStrike: case N_MomentumStrike:
        case N_PerfectedStrike: case N_RhythmStrike: case N_SculptingStrike: case N_SeekerStrike:
        case N_SetupStrike: case N_ShiningStrike: case N_SorrowfulStrike: case N_UltimateStrike:
            return true;
        default:return false;
    }
}
D void inv_aoe(Battle& b,int damage) {
    // Capture the targets before the first death can summon new ones.
    int mask=0;
    for(int j=0;j<6;++j)if(ext_target(b,enemy_slot(j)))mask|=1<<j;
    // Damage to both crabs resolves before the surviving crab gains
    // block from its partner's death. Defer the lethal hit in this batch.
    if(b[ENCOUNTER]==E_KaiserCrabBoss && (mask&3)==3) {
        bool first=damage>=b[E0]+b[E0+SHIELD],second=damage>=b[E1]+b[E1+SHIELD];
        if(first) {
            b.hit(E1,damage,0,true);
            if(second)b[E0+SHIELD]=positive(b[E0+SHIELD]-99);
            b.hit(E0,damage,0,true);
            return;
        }
    }
    int actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
    for(int i=0;i<actors;++i) {
        int j=fx_order(b,i,actors);
        if(mask&(1<<j))b.hit(enemy_slot(j),damage,0,true);
    }
}
D void inv_sync_skull(Battle& b,Route& r) {
    int active=inv_has(r,IR_Skull) && b[HP]*2<=r[R_MAXHP];
    b[STR]+=3*(active-r[I_SKULL]); r[I_SKULL]=active;
    inv_helmet(b,r);
}
D void inv_rescue(Battle& b,Route& r) {
    if(!b[HP]) {
        for(int j=0;j<inv_slots(r);++j) if(r[inv_slot(j)]==IP_Fairy) {
            r[inv_slot(j)]=0; inv_buckle(r); b[HP]=max(1,r[R_MAXHP]*3/10);
            if(inv_has(r,IR_Trinket)){b[STR]+=3;r[I_TMP_STR]+=3;}
            break;
        }
        if(!b[HP] && inv_has(r,IR_Lizard) && !r[I_LIZARD]) {
            r[I_LIZARD]=1; b[HP]=max(1,r[R_MAXHP]/2);
        }
    }
    inv_sync_skull(b,r);
}
D void skill_unblocked_hit(Battle& b);
D void effect_unpowered_block(Battle& b,Route& r,int value);
D void effect_record_loss(Battle& b);
D void inv_self_loss(Battle& b,int loss) {
    if(loss<=0) return;
    Route r=inv_route(b);
    if(r[I_INTANGIBLE]) loss=1;
    if(inv_has(r,IR_Rod)) --loss;
    if(inv_has(r,IR_Remnant)) loss=min(loss,positive(20-r[I_REMAINING]));
    if(!loss) return;
    if(r[I_BUFFER]) { --r[I_BUFFER]; return; }
#ifdef NATIVE_ORBS
    orb_hurt(b);
#endif
    // DamageHistory records unblocked hits, even if a later hook heals them.
    if(b[HP])effect_record_loss(b);
    r[I_REMAINING]+=loss;
    if(r[I_ENEMY_SIDE]) r[I_DAMAGED]=1;
    b[HP]=positive(b[HP]-loss);
    if(r[I_ENEMY_SIDE] && b[HP])skill_unblocked_hit(b);
    inv_rescue(b,r);
    if(!b[HP]) return;
    if(!r[I_ENEMY_SIDE] && !r[I_TONGUE] && inv_has(r,IR_Tongue)) {
        r[I_TONGUE]=1; b[HP]=min(r[R_MAXHP],b[HP]+loss);
        inv_sync_skull(b,r);
    }
    if(inv_has(r,IR_Clay)) r[I_NEXT_BLOCK]+=3;
    if(inv_has(r,IR_Puzzle) && !r[I_PUZZLE]) { r[I_PUZZLE]=1; b.draw(3); }
}
D bool inv_debuff(Battle& b,int which,int amount) {
    Route r=inv_route(b);
    if(amount && r[I_ARTIFACT]) { --r[I_ARTIFACT]; return true; }
    return false;
}
D void inv_dex(Battle& b,int delta) { inv_route(b)[I_DEX]+=delta; }
// Bits 24..26 hold one plus the temporary cost, 27 free until played,
// 28 permanent free. The lower 24 bits are the host's card representation.
enum { I_TEMP=7<<24, I_FREE_ONCE=1<<27, I_FREE=1<<28, I_TURN_FREE=I_FREE|I_TEMP };
__device__ __constant__ unsigned char enchant_order[21]={
    0,1,12,8,11,18,3,16,12,9,18,14,20,13,10,15,0,4,6,5,7
};
D int inv_sort_suffix(int c) {
    // CardModel.CompareTo orders equal models and upgrades by enchantment
    // ModelId (null first). Two magnitudes of an enchantment share the Id.
    // The low byte is a counter tiebreaker, not a full CardModel comparison.
    // Compare equal models by cost before their counters. A card made
    // permanently free by Touch of Insanity sorts before a paid copy.
    int t=type(c),price=upgraded(c)?card_index[t].plus:card_index[t].cost;
    if(!(c&~2047))return min(7,positive(price))<<8;
    int enchant=is_ember(c)?19:enchant_order[inv_enchantment(c)];
    if(c&I_TEMP)price=((c&I_TEMP)>>24)-1;
    if((c&I_FREE) || ((c&I_FREE_ONCE) && !(c&I_TEMP)) || is_ember(c))price=0;
    // Play history (e.g. Fetch) and identity handles have no comparison value.
    // Sly is a keyword and isn't a Defend comparison variable.
    int counter=nc_counter(t) && t!=DefendIronclad?((c>>16)&255):0;
    return (enchant<<11)+(min(7,positive(price))<<8)+counter;
}
D int inv_clear_turn_cost(int card) {
    // Free this turn waives both stars and energy. Use a distinct combination
    // of flags so a zero energy override never waives stars by itself.
    // Snecko Oil may replace the energy portion of a turn-only
    // zero-energy and zero-star effect. Its star waiver must also expire.
    if((card&I_FREE) && (card&I_TEMP) && !(card&I_FREE_ONCE))card&=~I_FREE;
    return card&~I_TEMP;
}
D int inv_on_paid(Battle& b,int card) {
    if(type(card)==N_RocketPunch) card&=~(255<<16);
    // Confused's override is combat-long until the next draw.
    if((card&I_FREE_ONCE) && (card&I_TEMP) && (inv_has(inv_route(b),IR_Snecko) || inv_has(inv_route(b),IR_FakeSnecko)))return card;
    return inv_clear_turn_cost(card)&~I_FREE_ONCE;
}
D int inv_cost(Battle& b,int c,int raw,bool hand_or_play) {
    Route r=inv_route(b);
    if(is_ember(c))raw=0;
    if(r[I_REPLAY] && c==r[I_SENTINEL]) return card_index[type(c)].cost==-2?r[I_X_CAPTURE]:0;
    if(r[I_SKIPPED_COST] && card_index[type(c)].cost==-2) return r[I_SKIPPED_COST];
    if(card_index[type(c)].cost==-2) return raw;
#ifdef NATIVE_SPECIAL_CHOICES
    if(hand_or_play && b.free_play())return 0;
#endif
#ifdef NATIVE_ORBS
    raw=orb_price(b,c,raw,hand_or_play);
#endif
    // Last absolute energy override wins. A prior zero-star modifier
    // remains attached, even when Snecko Oil changes the energy cost.
    if((c&I_TEMP) && ((c&I_TEMP)!=I_TEMP || !(c&I_FREE) || (c&I_FREE_ONCE)))
        return ((c&I_TEMP)>>24)-1;
    if(c&(I_FREE|I_FREE_ONCE)) return 0;
    if(played_kind(c)==3 && inv_has(r,IR_Spiked)) ++raw;
    return raw;
}
D bool inv_retain(Battle& b) {
    Route r=inv_route(b);
    return r[I_RETAIN]>0 || inv_has(r,IR_Pyramid);
}
D int inv_preserve_block(Battle& b) {
    if(b[965]>0) { --b[965]; return b[BLOCK]; }
    if(inv_has(inv_route(b),IR_Clamp)) return min(10,b[BLOCK]);
    return 0;
}
D bool sp_shoot_tag(int);
D int inv_hand_draw_bonus(Battle& b) {
    Route r=inv_route(b);
    if(!inv_has(r,IR_Pendulum))return 0;
    r[I_PENDULUM]=(r[I_PENDULUM]+1)%3;
    return !r[I_PENDULUM];
}
D int inv_drawn(Battle& b,int c) {
    Route r=inv_route(b);
    // Off-class Shoot cards grant the first slot when they enter a live
    // combat pile. The initial, precombat deck copy is not a live addition.
    if(!b[657] && sp_shoot_tag(type(c)))b[657]=1;
    if(b[X_CHAINS] && !r[I_ENEMY_SIDE] && !(c&(1<<29)) && b[X_BOUND_COUNT]<b[X_CHAINS]) {
        c|=1<<29;
        ++b[X_BOUND_COUNT];
        b[HAND+b[NH]-1]=c;
    }
    if(b[X_CHAINS] && (c&(1<<29)))b[X_BOUND]|=1<<(b[NH]-1);
    ++r[I_DRAW_COUNT];
    // Confused tests canonical energy, rolls once, then checks CostsX.
    // Cascade is the X card with negative canonical cost in the pinned core.
    int base=card_index[type(c)].cost;
    if((inv_has(r,IR_FakeSnecko)||inv_has(r,IR_Snecko)) && (base>=0 || (base==-2 && type(c)!=N_Cascade))) {
        int drawn=r.roll_stream(R_COMBAT_ENERGY_COSTS,4);
        if(base!=-2)b[HAND+b[NH]-1]=(c&~I_TEMP)|I_FREE_ONCE|((drawn+1)<<24);
    }
    if(inv_enchantment(c)==IE_SLITHER) {
        int value=r.roll_stream(R_COMBAT_ENERGY_COSTS,4);
        b[HAND+b[NH]-1]=(c&~I_TEMP)|I_FREE_ONCE|((value+1)<<24);
    }
#ifdef NATIVE_ORBS
    return orb_on_draw(b,c);
#else
    return 0;
#endif
}
D void inv_generated(Battle&,int);
D void inv_shuffle(Battle& b) {
    Route r=inv_route(b);
    // Process in the original shuffled order. Each Perfect Fit goes to
    // the front, without consuming another shuffle draw.
    for(int j=1;j<b[ND];++j) {
        int c=b[DRAW+j];
        if(inv_enchantment(c)!=IE_FIT) continue;
        for(int k=j;k>0;--k) b[DRAW+k]=b[DRAW+k-1];
        b[DRAW]=c;
    }
    if(inv_has(r,IR_Abacus)) b[BLOCK]+=6;
    if(r[R_ACT2_CHOSEN]==153 && Extension{b}.capacity()) {
        int pos=r.roll_stream(R_COMBAT_CARD_SELECTION,b[ND]+1);
        for(int i=b[ND];i>pos;--i)b[DRAW+i]=b[DRAW+i-1];
        b[DRAW+pos]=2*N_Soot+1;++b[ND];inv_generated(b,b[DRAW+pos]);
    }
    if(inv_has(r,IR_Whittling)) b[H_AIM]+=5;
}
D void effect_generated(Battle&);
D void inv_generated(Battle& b,int c) {
    Route r=inv_route(b);
    effect_generated(b);
    if(inv_has(r,IR_Regalite) && !r[I_GENERATED]) { b[BLOCK]+=4; r[I_GENERATED]=1; }
    if(type(c)==N_Sadness && inv_has(r,IR_Fertilizer)) ++b[STR];
#ifdef NATIVE_ORBS
    if(played_kind(c)==5) orb_generated(b,c);
#endif
}
D int inv_block(Battle& b,int c,int base) {
    if(!base && (!c || type(c)!=N_Mirage))return 0;
    Route r=inv_route(b);
    int amount=positive(base+r[I_DEX]+r[I_STRETCH]+(inv_enchantment(c)==IE_NIMBLE?2:0));
    if(inv_enchantment(c)==IE_GOOPY)amount+=(unsigned(c)>>16)&255;
    r[I_STRETCH]=0;
    if(inv_has(r,IR_Vitruvian) && inv_minion(c)) amount*=2;
#ifdef NATIVE_RED
    if(b[770] && !b[771]) amount*=2;
#endif
    if(amount && inv_has(r,IR_Vambrace) && !r[I_VAMBRACE]) { r[I_VAMBRACE]=1; amount*=2; }
    if(amount && c && r[R_ACT2_CHOSEN]==148 && !r[R_LEGION]) {
        amount*=2;r[R_LEGION_TRIGGER]=1;
    }
    return amount;
}
D int inv_enchant_play(Battle& b,int c) {
    if(!b[HP] || (b.dead() && inv_enchantment(c)!=IE_CORRUPTED)) return c;
    Route r=inv_route(b);
    switch(inv_enchantment(c)) {
        case IE_GOOPY:
            for(int i=0;i<r[R_SIZE];++i) {
                int& deck=r[R_DECK+i];
                if(type(deck)==type(c) && (deck&0xfff800)==(c&0xfff800) && upgraded(deck)==upgraded(c)) {
                    if(((c>>16)&255)<255){deck+=1<<16;c+=1<<16;}
                    break;
                }
            }
            break;
        case IE_ADROIT: {
            int raw=inv_block(b,c,3);
            b[BLOCK]+=b[ENCOUNTER]>=9?ext_block(b,raw):raw;
            break;
        }
        case IE_MOMENTUM: r[I_MOMENTUM]+=5; break;
        case IE_CORRUPTED: if(!b[1280])inv_self_loss(b,2); break;
        case IE_GLAM: case IE_SWIFT: case IE_SWIFT_TWO: case IE_VIGOR: case IE_SOWN: {
            int effect=inv_enchantment(c);
            if(effect==IE_SWIFT || effect==IE_SWIFT_TWO) b.draw(effect==IE_SWIFT?1:2);
            if(effect==IE_SOWN) ++b[ENERGY];
            c=inv_spent_enchant(c);
            break;
        }
    }
    return c;
}
D void inv_before_card(Battle& b,int c,int e) {
    Route r=inv_route(b);
    r[I_CURRENT]=c;
    r[ATTACK_CLAIMED]=0;
    if(!r[I_REPLAY]) r[I_PAID]=b.price(c);
#ifdef NATIVE_ORBS
    orb_paid(b,c,r[I_PAID]);
#endif
    if(inv_has(r,IR_Helmet) && r[I_PAID]>=2) effect_unpowered_block(b,r,4);
    r[I_OLD_STARS]=b[STATE_SIZE+21];
    if(!r[I_REPLAY] && !b.free_play() && !(c&I_FREE) && card_index[type(c)].stars>0) {
        if(type(c)>=85) r[I_OLD_STARS]+=card_index[type(c)].stars;
        if(inv_has(r,IR_Mini) && !r[I_MINI]) { ++b[STR]; r[I_MINI]=1; inv_helmet(b,r); }
    }
    if(inv_has(r,IR_Unsettling) && !r[I_LAMP]) {
        for(int j=0;j<6;++j) {
            int e=enemy_slot(j);
            r[I_OLD_DEBUFF+j]=(b[e+EXPOSED]&255)|((b[e+WEAK]&255)<<8)|
                ((r[I_POISON+j]&255)<<16)|int(unsigned(r[I_DOOM+j]&255)<<24);
        }
    }
    r[I_OLD_EXHAUST]=b[NX];
    r[I_DOUBLE]=inv_attack(c) && inv_has(r,IR_Nib) && r[I_NIB]==9;
}
D int inv_damage(Battle& b,int e,int base) {
    Route r=inv_route(b);
    int enchant=inv_enchantment(r[I_CURRENT]);
    // Corrupted multiplies card base before Strength. Preserve the half
    // damage until the combined multipliers have been evaluated.
    r[I_USED]=(enchant==IE_CORRUPTED)?(base&1):0;
    if(enchant==IE_CORRUPTED) base+=base/2;
    if(enchant==IE_INSTINCT)base*=2; // before Strength and damage hooks
    if(enchant==IE_SHARP) base+=3;
    if(enchant==IE_SHARP_TWO) base+=2;
    if(enchant==IE_VIGOR) base+=8;
    if(enchant==IE_MOMENTUM) base+=r[I_MOMENTUM];
    if(enchant && inv_has(r,IR_Mystic) && !b[H_OSTY_ATTACK]) base+=9;
    if(inv_has(r,IR_Dummy) && inv_strike(r[I_CURRENT])) base+=3;
    if(inv_has(r,IR_FakeDummy) && inv_strike(r[I_CURRENT])) ++base;
    if(r[I_CURRENT] && !b[H_OSTY_ATTACK] && inv_has(r,IR_Cannon) && upgraded(r[I_CURRENT])) base+=3;
    if(!b[H_OSTY_ATTACK] && r[I_CURRENT] && inv_attack(r[I_CURRENT])) r[ATTACK_CLAIMED]=1;
    int raw=base+(b[H_OSTY_ATTACK]?0:r[I_VIGOR]);
    r[I_CURRENT_HP]=positive(raw+b[STR]);
    return raw;
}
D int nc_lethality(Battle&);
D int nc_osty_tag(int);
D bool skill_burst(Battle&,int);
D void clear_sentinel_cost(Battle&,int);
D bool skill_double_damage(Battle&);
D int inv_final_damage(Battle& b,int e,int amount) {
    Route r=inv_route(b);
    int factor=r[I_DOUBLE]?2:1; // Pen Nib also names Owner.Osty.
    if(!b[H_OSTY_ATTACK])factor*=(r[I_GIANT] && r[ATTACK_CLAIMED]?3:1)*(skill_double_damage(b)?2:1);
    if(inv_has(r,IR_Vitruvian) && inv_minion(r[I_CURRENT])) factor*=2;
    bool phrog=inv_has(r,IR_Phrog) && b[e+EXPOSED] && !b[H_OSTY_ATTACK];
    bool debilitated=b[1220+fx_slot(e)]>0 && b[e+EXPOSED];
    // Apply multipliers before the single integer truncation. Preserve
    // special target calculations if they changed the underlying amount.
    int lethality=nc_lethality(b);
    if(factor>1 || phrog || debilitated || r[I_USED] || lethality) {
        int raw=r[I_CURRENT_HP];
        int scale;
        if(b[ENCOUNTER]<9) {
            int slow=b[e+KIND]==M_BygoneEffigy?b[PLAYED]:0;
            scale=(b[SHRINK]?7:10)*(10+slow)*(b[X_PLAYER_WEAK]?3:4);
        } else {
            bool soar=b[e+MOVE]==VERDICT || (b[e+KIND]==M_ThievingHopper && b[FX_STATUS]);
            scale=(b[X_PLAYER_WEAK]?3:4)*(soar?50:100);
        }
        int standard=raw*scale*(b[e+EXPOSED]?6:4)/1600;
        if(standard==amount) {
            int multiplier=phrog?7:b[e+EXPOSED]?6:4;
            if(debilitated) multiplier=2*multiplier-4;
            amount=int(((2LL*raw+r[I_USED])*scale*factor*multiplier*(100+lethality))/320000);
            lethality=0;
            factor=1;
        }
    }
    amount*=factor;
    if(lethality) amount=int((long long)amount*(100+lethality)/100);
    int shield=b[e+SHIELD];
    r[I_FIRST_TRIGGER]=shield;
    r[I_SAVE]=amount;
    return amount;
}
D int inv_hp_floor(Battle& b,int loss) {
    // The Boot modifies HP loss after damage caps and Intangible.
    return loss>0 && loss<5 && inv_has(inv_route(b),IR_Boot)?5:loss;
}
D bool inv_artifact(Battle&,int);
D void inv_broke_block(Battle& b,int e) {
    Route r=inv_route(b);
    int j=fx_slot(e);
    if(inv_has(r,IR_Drill) && !inv_artifact(b,j)) {
        b[e+EXPOSED]+=2;
        // Hand Drill passes a null card source. Lamp can only amplify
        // debuffs from the actual triggering card.
        if(inv_has(r,IR_Unsettling) && !r[I_LAMP])r[I_OLD_DEBUFF+j]+=2;
    }
}
D void inv_got_hit(Battle& b,int e,int loss) {
    Route r=inv_route(b);
    if(inv_has(r,IR_Wings) && r[I_SAVE]>=30) b[STR]+=2;
}
D void red_drum(Battle&);
D int take_reserved_card(Battle&,int);
D bool inv_survivor_discard(Battle& b,int parent,bool selected) {
    if(!b[NS])return false;
    int card=b[DISCARD+b[NS]-1];
    if(!card_sly(b,card))return false;
    Route r=inv_route(b);
    if(b[912]>=63){b[X_CAPACITY]=20000+__LINE__;return false;}
    --b[NS];
    if(!r[I_IN_FLIGHT] && !r[I_DELAYED]) {
        int pos=b[912]++;
        r[I_RETURN_MASK+pos/32]|=int(1u<<(pos%32));
        b[AUTOPLAY_CARDS+pos]=parent;
        if(!selected)r[I_IN_FLIGHT]=1;
    }
    b[AUTOPLAY_CARDS+b[912]++]=card;
    return true;
}
D int inv_deferred_card(Battle& b,int c) {
    Route r=inv_route(b);
    if(!r[I_DELAYED] && inv_has(r,IR_Razor) && inv_upgradeable(c) && played_kind(c)<=2)
        level_up(c);
    return c;
}
D void inv_summon(Battle& b,int e) {
    if(inv_has(inv_route(b),IR_Philo))++b[e+POWER];
}
D void inv_on_death(Battle& b) {
    if(!b.dead() && inv_has(inv_route(b),IR_Horn)) { ++b[ENERGY]; b.draw(1); }
}
D void inv_random_damage(Battle&,Route&,int);
D void inv_discard(Battle& b) {
    Route r=inv_route(b);
    if(inv_has(r,IR_Bandages)) b[BLOCK]+=3;
    if(inv_has(r,IR_Tingsha) && !b.dead()) inv_random_damage(b,r,3);
}
D void inv_dislodged(Battle& b) { if(inv_has(inv_route(b),IR_Twine)) b[BLOCK]+=4; }
D void inv_hand(Battle&,Route&,int);
D void inv_exhausts(Battle& b,Route& r,int n) {
    // CardPileCmd.Exhaust suppresses the hook after combat ends. In
    // particular, a lethal Shiv cannot advance the persistent Joss counter.
    if(n<1 || b.dead() || !b[HP]) return;
    if(inv_has(r,IR_Sticks) && !r[I_STICK]) {
        for(int j=max(0,b[NX]-n);j<b[NX];++j) if(played_kind(b[EXHAUST+j])==2) {
            r[I_STICK]=1; inv_hand(b,r,b[EXHAUST+j]); break;
        }
    }
    if(inv_has(r,IR_Charon)) for(int i=0;i<n && !b.dead();++i) inv_aoe(b,3);
    if(inv_has(r,IR_Forgotten)) for(int i=0;i<n && !b.dead();++i) inv_random_damage(b,r,1);
    if(inv_has(r,IR_Joss)) {
        r[I_JOSS]+=n; b.draw(r[I_JOSS]/5); r[I_JOSS]%=5;
    }
}
D void inv_club_after_play(Battle& b,Route& r) {
    if(inv_has(r,IR_Club) && ++r[I_CLUB]==4) {
        r[I_CLUB]=0; if(!b.dead()) b.draw(1);
    }
}
D void inv_play_draws(Battle& b,int c,bool power) {
    Route r=inv_route(b);
    if(power && inv_has(r,IR_GamePiece) && !b.dead()) b.draw(1);
    if(type(c)!=N_TheFool && type(c)!=N_TheDevil && !b[1280])inv_club_after_play(b,r);
}
D void inv_finish_attack_selection(Battle& b,int c) {
    if(!inv_attack(c) || b.dead() || !b[HP])return;
    Route r=inv_route(b);
    if(inv_has(r,IR_Wind))effect_unpowered_block(b,r,1);
    if(inv_has(r,IR_Kusari) && r[I_ATTACKS] && !(r[I_ATTACKS]%3))inv_random_damage(b,r,6);
}
D void inv_rainbow(Battle& b,Route& r,int c) {
    if(!inv_has(r,IR_Rainbow) || r[I_RAINBOW]==14)return;
    int kind=played_kind(c);
    if(kind>=1 && kind<=3) r[I_RAINBOW]|=1<<kind;
    if(r[I_RAINBOW]==14){++b[STR];++r[I_DEX];}
}
D void inv_after_card(Battle& b,int c,int e,bool exhaust,bool power,int original) {
    Route r=inv_route(b);
    if(r[R_ACT3_CHOSEN]==187 && !r[R_MUSIC] && played_kind(c)==1) {
        r[R_MUSIC]=1;
        int copy=c|(1<<30);
        if((original&(I_TURN_FREE|I_FREE_ONCE))==I_TURN_FREE)copy|=I_TURN_FREE;
        if(type(c)==N_MomentumStrike)copy|=I_FREE;
        if(inv_has(r,IR_Razor) && inv_upgradeable(copy))level_up(copy);
        inv_hand(b,r,copy);
    }
    if(r[R_LEGION_TRIGGER]){r[R_LEGION]=2;r[R_LEGION_TRIGGER]=0;}
    inv_helmet(b,r);
    if(type(c)==N_Shiv && inv_has(r,IR_Helical)) { ++r[I_DEX]; ++r[I_TMP_DEX]; }
    if(inv_has(r,IR_Baton) && b[659]==7 && b[660]) r[I_BATON]=1;
    if(inv_has(r,IR_Unsettling) && !r[I_LAMP]) {
        for(int j=0;j<6;++j) {
            int slot=enemy_slot(j);
            if(!b[slot]) continue;
            unsigned old=unsigned(r[I_OLD_DEBUFF+j]);
            int dv=positive(b[slot+EXPOSED]-int(old&255));
            int dw=positive(b[slot+WEAK]-int((old>>8)&255));
            int dp=positive(r[I_POISON+j]-int((old>>16)&255));
            int dd=positive(r[I_DOOM+j]-int(old>>24));
            if(dv||dw||dp||dd) r[I_LAMP]=1;
            b[slot+EXPOSED]+=dv; b[slot+WEAK]+=dw; r[I_POISON+j]+=dp; r[I_DOOM+j]+=dd;
        }
    }
    if(r[I_LAMP]==2)r[I_LAMP]=1;
    if(inv_attack(c)) {
        if(type(c)==N_ByrdSwoop && inv_has(r,IR_Byrdpip)) r[938]=min(6,r[938]+1);
        if(inv_has(r,IR_History) && !r[I_COPY_ACTIVE]) {
            r[I_HISTORY]=c; r[I_HISTORY_TURN]=b[TURN];
        }
        if(inv_has(r,IR_Wind) && !b[1280] && !b[1180] && !b[STATE_SIZE+178])effect_unpowered_block(b,r,1);
        if(r[ATTACK_CLAIMED] || type(c)==N_PullFromBelow) {
            r[I_VIGOR]=0;
            if(r[I_GIANT]) --r[I_GIANT];
        }
        if(inv_has(r,IR_Nib)) r[I_NIB]=(r[I_NIB]+1)%10;
        if(inv_has(r,IR_Nunchaku) && ++r[I_NUNCHAKU]==10) { r[I_NUNCHAKU]=0; ++b[ENERGY]; }
        if(++r[I_ATTACKS]%3==0) {
            if(inv_has(r,IR_Fan)) b[BLOCK]+=4;
            if(inv_has(r,IR_Shuriken)) ++b[STR];
            if(inv_has(r,IR_Kunai)) ++r[I_DEX];
            if(inv_has(r,IR_Kusari) && !b.dead() && !b[1280] && !b[1180] && !b[STATE_SIZE+178]) inv_random_damage(b,r,6);
        }
    } else if(!power && played_kind(c)==2) {
        if(++r[I_SKILLS]%3==0 && inv_has(r,IR_Letter)) inv_aoe(b,5);
        if(inv_has(r,IR_Fork) && ++r[I_FORK]==10) { b[BLOCK]+=7; r[I_FORK]=0; }
    } else if(power && inv_has(r,IR_Perma) && !r[I_PERMA]) { effect_unpowered_block(b,r,7); r[I_PERMA]=1; }
    if(inv_has(r,IR_Ivory) && r[I_PAID]>=3) ++b[ENERGY];
    if(type(c)!=N_Catastrophe && type(c)!=N_TheFool)inv_rainbow(b,r,c);
    if(power && inv_has(r,IR_Wisp) && !b.dead()) inv_aoe(b,8);
    if(power && inv_has(r,IR_Mummified) && b[NH]) {
        int group[4]={};
        for(int i=0;i<b[NH];++i) {
            int h=b[HAND+i],t=type(h);
            bool base=card_index[t].cost>0 || card_index[t].stars>0;
            bool current=(card_index[t].cost>=0 && b.price(h)>0) ||
                         (card_index[t].stars>0 && !(h&I_FREE));
            group[base&&current?0:current?1:base?2:3]|=1<<i;
        }
        int m=group[0]?group[0]:group[1]?group[1]:group[2]?group[2]:group[3];
        int choice=r.roll_stream(R_COMBAT_CARD_SELECTION,__popc(m));
        while(choice-->0) m&=m-1;
        int& chosen=b[HAND+__ffs(m)-1];
        // Mummified Hand can fall back to a card that is already free
        // for the entire combat. Never shorten its lifetime to one turn.
        if(!(chosen&I_FREE) || (chosen&I_TEMP))
            chosen=(chosen&~I_TEMP)|I_TURN_FREE;
    }
    if(inv_has(r,IR_Razor) && !r[I_IN_FLIGHT] && inv_upgradeable(c) &&
       (played_kind(c)==1 || played_kind(c)==2)) {
        int pile=exhaust?EXHAUST:DISCARD,count=b[exhaust?NX:NS];
        // Fetch updates its per-instance play history before AfterCardPlayed.
        int played=type(c)==N_Fetch ? c|(1<<16) : c;
        if(count && b[pile+count-1]==played) level_up(b[pile+count-1]);
    }
    if(inv_has(r,IR_Galactic)) {
        r[I_DUST]+=positive(r[I_OLD_STARS]-b[STATE_SIZE+21]);
        b[BLOCK]+=(r[I_DUST]/10)*10; r[I_DUST]%=10;
    }
    inv_exhausts(b,r,b[NX]-r[I_OLD_EXHAUST]);
    if(nc_osty_tag(type(c)) && b[H_OSTY_HP] && inv_has(r,IR_Flute))effect_unpowered_block(b,r,2);
#ifdef NATIVE_ORBS
    orb_after_card(b,c,power);
#endif
    // A zero-cost card returned by Feral prevents an empty-hand draw.
    if(!b[NH] && !b[1280] && inv_has(r,IR_Top) && !b.dead()) b.draw(1);
    inv_helmet(b,r);
    r[I_DOUBLE]=r[I_CURRENT]=0;
}
D int inv_intent_damage(Battle& b,int e,int base,int back) {
    // Keep a single rational value until all multiplicative modifiers apply.
    int j=fx_slot(e);
    Route r=inv_route(b);
    int weak=20;
    if(b[e+WEAK]) {
        weak=inv_has(r,IR_Krane)?12:15;
        if(b[1220+j])weak=2*weak-20;
    }
    long long damage=(long long)positive(base+b[e+POWER])*weak*(b[VULN]?3:2)*back;
    int den=80;
    if(r[I_SHRINK+j]){damage*=7;den*=10;}
    if(r[I_BATON]){damage*=3;den*=4;}
    if(inv_has(r,IR_Undying) && b[e]<=r[I_DOOM+j])den*=2;
#ifdef NATIVE_RED
    if(b[769] && b[e+EXPOSED])den*=2;
#endif
    int total=int(damage/den);
    return r[I_INTANGIBLE]?min(total,1):total;
}
D int flame_barrier_amount(Battle&);
D void inv_enemy_action(Battle& b,int e) {
    Route r=inv_route(b);
    r[I_ENEMY_SIDE]=1;
    int hits=b[e+HITS],damage=b[e+DAMAGE];
    for(int i=0;i<hits && b[e] && b[HP];++i) {
        int d=damage;
        // BeforeDamageReceived precedes pre-block redirection.
        // Thorns and Flame Barrier are separate damage events. A
        // one-use cap like Slippery can absorb only the first hit.
        int barrier=flame_barrier_amount(b);
        if(r[I_THORNS]>barrier)b.hit(e,r[I_THORNS]-barrier,0,true);
        if(barrier && b[e])b.hit(e,barrier,0,true);
        // CreatureCmd applies the overkill portion to block and the player.
        if(r[R_WUPPY]>0) {
            int absorbed=min(r[R_WUPPY],d);
            r[R_WUPPY]-=absorbed; d-=absorbed;
            if(!d) continue;
        }
#ifdef NATIVE_SPECIAL_CHOICES
        if(b[1062]>0 && b[BLOCK]>0) b.hit(e,min(b[BLOCK],d),0,true);
#endif
        int loss=positive(d-b[BLOCK]); b[BLOCK]=positive(b[BLOCK]-d);
#ifdef NATIVE_HEROES
        loss=hero_absorb(b,loss);
#endif
        int previous=r[I_REMAINING];
        inv_self_loss(b,loss);
        if(r[I_REMAINING]>previous) {
            ++b[FX_UNBLOCKED];
            // Paper Cuts fires on each hit that reaches the player after
            // redirecting damage to Wuppy and Osty. Clamp before the next hit.
            if(b[e+KIND]==M_ScrollOfBiting) {
                r[R_MAXHP]=positive(r[R_MAXHP]-2);
                b[HP]=min(b[HP],r[R_MAXHP]);
            }
        }
    }
    r[I_ENEMY_SIDE]=0;
}
D void inv_random_damage(Battle& b,Route& r,int dmg) {
    int n=0;
    for(int i=0;i<6;++i) n+=ext_target(b,enemy_slot(i));
    if(!n) return;
    int choice=r.roll_stream(R_COMBAT_TARGETS,n);
    int actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
    for(int i=0;i<actors;++i) {
        int e=enemy_slot(fx_order(b,i,actors));
        if(ext_target(b,e) && !choice--) { b.hit(e,dmg,0,true); return; }
    }
}
D void inv_bypass(Battle& b,int e,int damage) {
    int saved=b[e+SHIELD];
    int move=b[e+MOVE],attack=b[e+DAMAGE],hits=b[e+HITS];
    b[e+SHIELD]=0;
    b.hit(e,damage,0,true);
    if(b[e]) {
        b[e+SHIELD]+=saved;
        // Bypassing intact Burrow block must not fire AfterBlockBroken.
        if(saved && move==FROM_BELOW_MOVE && b[e+MOVE]==STUNNED) {
            b[e+MOVE]=move;b[e+DAMAGE]=attack;b[e+HITS]=hits;
        }
    }
}
D bool inv_artifact(Battle& b,int j) {
    int &value=b[b[ENCOUNTER]>=20?(j==5?FX_ART6:FX_ART+j):X_ARTIFACT];
    if(!value) return false;
    --value; return true;
}
D int inv_melody(Route&,int);
__device__ __noinline__ int inv_generate(Route&,int,int,int,int);
D void inv_start(Battle& b,Route& r) {
    r[R_CURSE_TICK]=r[R_DEFER_CROSSBOW]=0;
    r[1084]=0;r[R_LEGION]=r[R_LEGION_TRIGGER]=r[R_MUSIC]=r[R_AUTO_SKILL]=0;
    r[R_WHISPER]=r[R_ACT3_CHOSEN]==181?13:0;
    r[R_PARADOX]=r[R_ACT3_CHOSEN]==186?-1:0;
    if(r[R_ACT2_CHOSEN]==130) {
        for(int j=0;j<b[ND];++j){
            int slot=DRAW+b[TOP]+j;
            if(inv_enchantment(b[slot])!=IE_IMBUED)continue;
            r[R_AUTO_SKILL]=b[slot];--b[ND];
            for(int k=j;k<b[ND];++k)b[DRAW+b[TOP]+k]=b[DRAW+b[TOP]+k+1];
            break;
        }
    }
    int key=7*(r[R_ROW]-1)+r[R_COL];
    r[R_FUR_ACTIVE]=r[R_FUR_ACT]==r[R_ACT] && key>=0 && key<112 &&
        ((unsigned(r[R_FUR_COORDS+key/32])>>(key%32))&1);
    if(r[R_FUR_ACTIVE])for(int j=0;j<6;++j){
        int e=enemy_slot(j);
        if(ext_target(b,e))b[e]=1;
    }
    if(r[R_ACT2_CHOSEN]==138) {
        if(r[R_HERO]==3) b[H_STARS]=7;
        if(r[R_HERO]==4) b[H_OSTY_HP]=7;
        if(r[R_HERO]==5) b[H_AIM]=12;
    }
    for(int k=I_TURN;k<I_FIGHT_END;++k) r[k]=0;
    for(int k=I_MOMENTUM;k<=I_COPY_ACTIVE;++k) r[k]=0;
    for(int k=I_GENERATED;k<I_BAG;++k) if(k!=I_BELT && k!=I_BELT+1) r[k]=0;
    if(inv_has(r,IR_Girya)) b[STR]+=r[336];
    if(inv_has(r,IR_Robes) && r[R_ROOM]==R_BOSS && !r[I_ROBES]) {
        b[HP]=r[R_MAXHP]; r[I_ROBES]=1;
    }
    if(inv_has(r,IR_Jade)) b[STR]+=3;
    if(inv_has(r,IR_FakeAnchor)) b[BLOCK]+=4;
    if(r[I_FAKE_TEA]) { ++b[ENERGY]; r[I_FAKE_TEA]=0; }
    if(inv_has(r,IR_Frond)) inv_entropic(r);
    if(inv_has(r,IR_Antler)) {
        Extension ext{b};
        for(int i=0;i<3 && ext.capacity();++i) ext.random_insert(DRAW,ND,2*Dazed+1);
    }
    if(inv_has(r,IR_Jeweled) && b[NH]<10) {
        int slots[CAP],n=0;
        for(int pass=0;pass<2 && !n;++pass)
            for(int j=0;j<b[ND];++j) {
                int c=b[DRAW+b[TOP]+j],t=type(c);
                if(card_kind(t)==3 && (pass || !(card_index[t].kw&8))) slots[n++]=j;
            }
        if(n) {
            int slot=slots[r.roll_stream(R_COMBAT_CARD_SELECTION,n)];
            b[HAND+b[NH]++]=b[DRAW+b[TOP]+slot]|I_FREE;
            --b[ND];
            for(int j=slot;j<b[ND];++j) b[DRAW+b[TOP]+j]=b[DRAW+b[TOP]+j+1];
        }
    }
    inv_helmet(b,r);
    // Event teas have finite remaining charges. Rows 904..909 are the
    // persistent counters/flags shared with the event and Ancient driver.
    if(r[905]>0) { --r[905]; b[STR]+=2; }
    if(r[906]>0) {
        --r[906];
        Extension ext{b};
        for(int n=0;n<2 && ext.capacity();++n) ext.random_insert(DRAW,ND,2*Dazed+1);
    }
    if(inv_has(r,117)) b.draw(2);
#ifndef NATIVE_ORBS
    if(inv_has(r,118)) ++b[STATE_SIZE+22];
#endif
    if(inv_has(r,119)) b[STATE_SIZE+21]+=3;
    if(inv_has(r,120)) ++b[STATE_SIZE+23];
    if(inv_has(r,121)) b[STATE_SIZE+26]+=6;
    r[I_FOCUS]=inv_has(r,IR_Disk);
    r[I_ORBS]=(r[R_HERO]==2?3:0)+(inv_has(r,IR_Capacitor)?3:0);
#ifdef NATIVE_ORBS
    orb_start(b,r);
#endif
    r[I_STRETCH]=inv_has(r,IR_Exercise)?6:0;
    r[I_PLATING]=inv_has(r,IR_Gorget)?4:0;
    if(inv_has(r,IR_Strength) && r[R_ROOM]==R_ELITE) b[STR]+=2;
    if(inv_has(r,106) && r[R_ROOM]==R_ELITE) { ++b[ENERGY]; b.draw(2); }
    if(inv_has(r,IR_Ninja))
        for(int i=0;i<3;++i) inv_hand(b,r,2*N_Shiv+1);
    if(inv_has(r,IR_Funerary)) {
        if(!card_enabled(N_Soul)) { r.unsupported(3,N_Soul);return; }
        Extension ext{b};
        for(int i=0;i<3 && ext.capacity();++i) {
            ext.random_insert(DRAW,ND,2*N_Soul+1); inv_generated(b,2*N_Soul+1);
        }
    }
    if(inv_has(r,IR_Ocarina)) inv_hand(b,r,inv_melody(r,3)&2047);
    if(r[I_TEA]) { b[ENERGY]+=2; r[I_TEA]=0; }
    r[I_DEX]=int(inv_has(r,IR_Smooth));
    r[I_THORNS]=inv_has(r,IR_Bronze)?3:0;
    r[I_VIGOR]=inv_has(r,IR_Akabe)?8:0;
    r[I_RETAIN]=inv_has(r,IR_Ringing);
    if(inv_has(r,IR_Ghost)) {
        for(int j=0;j<b[ND];++j) {
            int& c=b[DRAW+b[TOP]+j]; int t=type(c);
            if(t==StrikeIronclad || t==DefendIronclad) c|=1<<30;
        }
        for(int j=0;j<b[NH];++j) {
            int& c=b[HAND+j]; int t=type(c);
            if(t==StrikeIronclad || t==DefendIronclad) c|=1<<30;
        }
    }
    if(inv_has(r,IR_Lamp)) {
        inv_hand(b,r,2*N_Joy+1); inv_hand(b,r,2*N_Sadness+1);
    }
    if(inv_has(r,IR_Panto) && r[R_ROOM]==R_BOSS) b[HP]=min(b[HP]+25,r[R_MAXHP]);
    inv_sync_skull(b,r);
    if(inv_has(r,IR_Toad)) {
        int slot=r.free_slot();
        if(slot>=0) r[slot]=IP_Rock;
    }
    inv_buckle(r);
    if(inv_has(r,IR_Toolbox)) {
        int n=inv_generate(r,6,0,3,I_OPTIONS);
        if(n) {
            r[I_OPTION_COUNT]=n; r[I_PROMPT]=I_TOOLBOX;
            r[I_TOOLBOX_DRAW]=(inv_has(r,R_BAG)?7:5)+2*int(b[H_ROLE]==1 && !r[319])-(inv_has(r,R_BIG_MUSHROOM)?2:0);
            b[NO_DRAW]=1;
        }
    }
    for(int j=0;j<6;++j) {
        int e=enemy_slot(j);
        if(!ext_target(b,e)) continue;
        if(inv_has(r,IR_Marbles) && !inv_artifact(b,j)) ++b[e+EXPOSED];
        if(inv_has(r,IR_RedMask) && !inv_artifact(b,j)) ++b[e+WEAK];
        if(inv_has(r,IR_Funnel) && !inv_artifact(b,j)) r[I_POISON+j]=4+inv_has(r,IR_SkullPoison);
        if(inv_has(r,IR_Collar) && r[R_ROOM]==R_ELITE && !inv_artifact(b,j)) b[e+WEAK]+=2;
        if(inv_has(r,IR_Philo)) ++b[e+POWER];
    }
}
enum { PENDING_HAND_UPGRADES=1303 };
D bool acquired_before(Route& r,int first,int second) {
    for(int i=0;i<r[R_TRADE_COUNT];++i) {
        int id=(unsigned(r[R_TRADE_ORDER+i/4])>>(8*(i%4)))&255;
        if(id==first)return true;
        if(id==second)return false;
    }
    return false;
}
D void inv_upgrade_hand(Battle& b) {
    for(int i=0;i<b[NH];++i)if(inv_upgradeable(b[HAND+i]))level_up(b[HAND+i]);
}
B_SLOW void inv_opened(Battle& b,Route& r) {
    if(r[I_PROMPT]==I_TOOLBOX) return;
    b[ENERGY]+=int(r[R_ACT2_CHOSEN]==198 || r[R_ACT2_CHOSEN]==200 || r[R_ACT2_CHOSEN]==132)
        +int(r[R_ACT3_CHOSEN]==200 || r[R_ACT3_CHOSEN]==181);
    b[ENERGY]+=int(inv_has(r,IR_Philo))+int(inv_has(r,IR_Antler))+
        int(inv_has(r,IR_Rose))+int(inv_has(r,IR_Spiked));
    if(b[TURN]==1) {
        if(inv_has(r,IR_Towel)) b[HP]=min(r[R_MAXHP],b[HP]+8);
        if(inv_has(r,IR_FakeVial)) b[HP]=min(r[R_MAXHP],b[HP]+1);
        if(inv_has(r,IR_Diadem)) { b[BLOCK]+=20; ++b[965]; }
    }
    if(inv_has(r,IR_Pollen) && ++r[I_POLLEN]==4) { r[I_POLLEN]=0;b.draw(2); }
    if(inv_has(r,IR_FakeFlower) && ++r[I_FAKE_FLOWER]==5) { r[I_FAKE_FLOWER]=0;++b[ENERGY]; }
    b[ENERGY]+=int(r[923]>0) + int(r[924]>0);
    if(r[907]) b.draw(1);
    if(inv_has(r,IR_Snecko)) b.draw(2);
    if(r[908] && b[TURN]==1) b[ENERGY]+=4;
    if(r[909] && b[TURN]>=3) ++b[ENERGY];
    if(r[920] && b[TURN]==1) {
        inv_self_loss(b,4);
        if(!b[HP]) { r[R_OUTCOME]=-1; r[R_HP]=0; return; }
    }
    // Blood Vial runs in AfterPlayerTurnStartLate, after Royal Poison.
    if(b[TURN]==1 && b[HP] && (r[R_RELICS]&16)) {
        b[HP]=min(r[R_MAXHP],b[HP]+2);
        inv_sync_skull(b,r);
    }
    if(r[921]) effect_unpowered_block(b,r,7);
    if(r[922] && r[R_GOLD]>=3) { ++b[ENERGY]; r[R_GOLD]-=3; }
    if(b[TURN]==1 && inv_has(r,IR_Bread)) b[ENERGY]=positive(b[ENERGY]-2);
#ifdef NATIVE_SPECIAL
    bool forge_late=b[TURN]==1 && inv_has(r,IR_Fencing) && inv_has(r,IR_Bellows) &&
        acquired_before(r,IR_Bellows,IR_Fencing);
    if(!forge_late && b[TURN]==1 && inv_has(r,IR_Fencing))special_forge(b,10);
#endif
    if(b[TURN]==1 && inv_has(r,IR_Festive)) inv_aoe(b,9);
    if(b[TURN]==1 && !b.dead()) {
        if(inv_has(r,IR_Vexing) &&
           inv_generate(r,r[R_HERO],0,1,I_OPTIONS))
            inv_hand(b,r,generated_attack(b,r[I_OPTIONS]|I_TURN_FREE));
        if(inv_has(r,IR_Dough)) {
            int n=inv_generate(r,6,0,2,I_OPTIONS);
            for(int j=0;j<n;++j) inv_hand(b,r,r[I_OPTIONS+j]);
        }
        if(inv_has(r,IR_BigHat)) {
            int n=inv_generate(r,r[R_HERO],-1,2,I_OPTIONS);
            for(int j=0;j<n;++j) inv_hand(b,r,r[I_OPTIONS+j]);
        }
        if(inv_has(r,IR_Chip) && b[NH]) { r[I_PROMPT]=IP_Gambler; r[I_SELECTED]=0; }
    }
    if(b[TURN]==1 && (inv_has(r,IR_Bellows) || r[904]>0)) {
        // Resume later relics after Gambling Chip has made its selections.
        for(int id=IR_Bellows;;id=IR_BoneTea) {
            if(id==IR_BoneTea?r[904]>0:inv_has(r,IR_Bellows)) {
                if(id==IR_BoneTea)--r[904];
                if(r[I_PROMPT]==IP_Gambler && acquired_before(r,IR_Chip,id))
                    ++b[PENDING_HAND_UPGRADES];
                else inv_upgrade_hand(b);
            }
            if(id==IR_BoneTea)break;
        }
    }
#ifdef NATIVE_SPECIAL
    if(forge_late) special_forge(b,10);
#endif
    if(inv_has(r,IR_Brimstone)) {
        b[STR]+=2;
        for(int i=0;i<6;++i) if(b[enemy_slot(i)]) ++b[enemy_slot(i)+POWER];
    }
    if(inv_has(r,IR_Flower) && ++r[I_FLOWER]==3) { r[I_FLOWER]=0; ++b[ENERGY]; }
    if(inv_has(r,IR_Hourglass)) inv_aoe(b,3);
    if(inv_has(r,IR_Struggles) && !b.dead()) inv_aoe(b,b[TURN]);
    if(inv_has(r,IR_Crossbow) && !b.dead()) {
        // Entropy's player-start transform consumes CardGeneration
        // before Crossbow's side-start attack, even with a full hand.
        if(b[1287])r[R_DEFER_CROSSBOW]=2;
        else if(r[I_PROMPT]==IP_Gambler && acquired_before(r,IR_Chip,IR_Crossbow))
            r[R_DEFER_CROSSBOW]=1;
        else if(inv_generate(r,r[R_HERO],1,1,I_OPTIONS)) inv_hand(b,r,generated_attack(b,r[I_OPTIONS]|I_TURN_FREE));
    }
    if(inv_has(r,IR_Mittens) && !r[I_PROMPT] && !b.dead()) {
        if(b[NH]) r[I_PROMPT]=I_MITTENS;
        else ++b[STR];
    }
    inv_helmet(b,r);
    // Rampart is AfterSideTurnStart, after FestivePopper and Hourglass.
    if(!r[I_EXTRA_ACTIVE] && b[ENCOUNTER]==E_TurretOperatorWeak && b[E0] && b[E1])
        b[E1+SHIELD]+=25;
}
D void inv_end(Battle& b,Route& r) {
    if(r[R_ACT2_CHOSEN]==138 && r[R_HERO]==5) b[H_AIM]+=3;
    r[I_DUPLICATE]=0;
    // Temporary overlays survive pile moves only within the current turn.
    for(int pile=0;pile<4;++pile) {
        int start=pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
        for(int j=0;j<b[NH+pile];++j)
            if(!(b[start+j]&I_FREE_ONCE)) b[start+j]=inv_clear_turn_cost(b[start+j]);
    }
    if(!b[BLOCK]) b[BLOCK]+=6*int(inv_has(r,IR_Orichalcum))+3*int(inv_has(r,IR_FakeOri));
    if(inv_has(r,IR_Tears) && b[ENERGY]>0) b[915]=1;
    if(inv_has(r,IR_Eye) && !b[914] && !b[913]) {
        b[914]=1;
        ++r[I_EXTRA_TURN];
        int n=b[NH];
        for(int j=0;j<n;++j) b[EXHAUST+b[NX]++]=b[HAND+j];
        b[NH]=b[X_BOUND]=0; inv_exhausts(b,r,n);
    }
    if(inv_has(r,IR_Vice) && b[NH]) inv_random_damage(b,r,b[NH]);
    if(!r[I_ATTACKS] && inv_has(r,IR_Ripple))effect_unpowered_block(b,r,4);
    if(inv_has(r,IR_ClayClasp) && b[NH])effect_unpowered_block(b,r,b[NH]);
    if(inv_has(r,IR_Ice)) r[I_RETAINED_ENERGY]=b[ENERGY];
    r[I_POCKET]=b[PLAYED]<=3 && inv_has(r,IR_Pocket);
    r[I_OLD_EXHAUST]=b[NX];
    if(r[I_PLATING])effect_unpowered_block(b,r,r[I_PLATING]);
    if(r[I_REGEN]) b[HP]=min(r[R_MAXHP],b[HP]+r[I_REGEN]--);
    inv_sync_skull(b,r);
    b[STR]+=r[I_RITUAL]-r[I_TMP_STR]; r[I_TMP_STR]=0;
    r[I_DEX]-=r[I_TMP_DEX]; r[I_TMP_DEX]=0;
    if(b[TURN]==7 && inv_has(r,IR_Calendar)) inv_aoe(b,52);
    if(!b[NH] && inv_has(r,IR_Flagon)) inv_aoe(b,20);
    if(inv_has(r,IR_Lunar)) ++b[H_STARS];
#ifdef NATIVE_ORBS
    orb_end(b,r);
#endif
}
D void inv_sandpit(Battle& b) {
    Route r=inv_route(b);
    b[HP]=0;
    inv_rescue(b,r);
}
D void inv_begin_enemy_side(Battle& b) {
    Route r=inv_route(b);
    if(!b[HP] || b.dead())return;
    // HardenedShellPower resets at the start of *each* side. Enemy-side
    // poison and other damage must not use the previous player-side cap.
    b[FX_HARDENED]=0;
    // Crab Rage can grant block on a poison death. The other half has
    // already cleared its previous turn's block by that point.
    if(b[ENCOUNTER]==E_KaiserCrabBoss)b[E0+SHIELD]=b[E1+SHIELD]=0;
    // The enemy-side actor set is fixed before poison ticks. Enemies
    // summoned by these ticks do not act on the side that spawned them.
    b[FX_REPLACED]=0;
    for(int j=0;j<6;++j) {
        int e=enemy_slot(j);
        if(b[e] && r[I_POISON+j]) inv_bypass(b,e,r[I_POISON+j]--);
    }
}
D bool inv_extra_turn(Battle& b) {
    Route r=inv_route(b);
    if(inv_has(r,IR_Bookmark) && b[NH]) {
        int candidates=0;
        for(int k=0;k<b[NH];++k) {
            int c=b[HAND+k];
            if(card_index[type(c)].cost!=-2 && b.price(c)>0) candidates|=1<<k;
        }
        if(candidates) {
            int n=r.roll_stream(R_COMBAT_CARD_SELECTION,__popc(candidates));
            while(n-->0) candidates&=candidates-1;
            int &card=b[HAND+__ffs(candidates)-1];
            int value=min(7,b.price(card));
            card=(card&~I_TEMP)|(value<<24)|I_FREE_ONCE;
        }
    }
    if(!r[I_EXTRA_TURN]) return false;
    --r[I_EXTRA_TURN]; r[I_EXTRA_ACTIVE]=1;
    // Tainted expires before every player side, including an extra turn.
    if(b[ENCOUNTER]==E_InfestedPrismsElite)b[FX_EXTRA]=0;
    b[FX_HARDENED]=0;
    if(!b[BARRICADE]) b[BLOCK]=inv_preserve_block(b);
    skill_predraw(b);
    ++b[TURN]; b[PLAYED]=0; b[STR]+=b[DEMON]; b[ENERGY]=3-b[X_WASTE];
    int kept=b[NH];
#ifdef NATIVE_ORBS
    orb_before_draw(b);
#ifdef NATIVE_NECRO
    necro_predraw(b);
#endif
#endif
#ifdef NATIVE_SPECIAL_CHOICES
    special_predraw(b);
    kept=b[NH];
    if(b[1024]) b[1150]=positive(5-b[X_MIND_ROT]);
    else
#endif
    b.draw(5-b[X_MIND_ROT],true);
    Extension{b}.sync_bound_hand();
    return true;
}
// BeforeSideTurnEnd (Doom) and AfterSideTurnEnd (Demise) precede the
// next player draw. A lethal tick must not advance the shuffle stream.
D void inv_doom_kill(Battle& b,Route& r,int e) {
    b[e+LIFE]=0;b[FX_RECENT_HIT]=0;
    if(b[ENCOUNTER]>=9)ext_unpowered(b,e);
    if(!b[e+LIFE]) {inv_on_death(b);b.clear_dead(e);}
    if(!b[e] && inv_has(r,IR_Knife))b[HP]=min(r[R_MAXHP],b[HP]+3);
}
D void inv_finish_enemies(Battle& b) {
    Route r=inv_route(b);
    for(int j=0;j<6;++j) {
        int e=enemy_slot(j);
        if(!b[e]) continue;
        b[e+POWER]+=r[I_SHACKLE+j]; r[I_SHACKLE+j]=0;
        r[I_SHRINK+j]=positive(r[I_SHRINK+j]-1);
        if(r[I_DOOM+j]>=b[e]) {
            // Ravenous resumes the last performed move on an enemy-side
            // death. The next intent has not yet been rolled at this point.
            if(b[e+KIND]==M_CorpseSlug) {
                for(int k=0;k<b[FX_COUNT];++k) {
                    int ally=enemy_slot(k);
                    if(k!=j && b[ally] && b[FX_AGE+k] && b[FX_AGE+k]!=fx_first(M_CorpseSlug)+3)
                        b[ally+MOVE]=b[FX_AGE+k];
                }
            }
            // Doom uses CreatureCmd.Kill. Damage caps (Slippery, Hard to
            // Kill and Hardened Shell) do not prevent death. Keep phases,
            // resurrection, summons and death-triggered relics intact.
            inv_doom_kill(b,r,e);
        }
    }
    if(b.dead()) return;
    for(int j=0;j<6;++j) {
        int e=enemy_slot(j);
        if(b[e] && r[I_DEMISE+j]) {
            if(b[e+KIND]==M_CorpseSlug && r[I_DEMISE+j]>=b[e]) {
                for(int k=0;k<b[FX_COUNT];++k) {
                    int ally=enemy_slot(k);
                    if(k!=j && b[ally] && b[FX_AGE+k] && b[FX_AGE+k]!=fx_first(M_CorpseSlug)+3)
                        b[ally+MOVE]=b[FX_AGE+k];
                }
            }
            inv_bypass(b,e,r[I_DEMISE+j]);
        }
    }
}
B_SLOW void inv_turn(Battle& b,Route& r) {
    r[R_MUSIC]=0;
    if(r[R_LEGION])--r[R_LEGION];
    if(r[R_ACT2_CHOSEN]==138) {
        if(r[R_HERO]==1 && b[TURN]<=3)b.draw(2);
        if(r[R_HERO]==4)++b[H_OSTY_HP];
    }
    if(inv_has(r,IR_History) && r[I_HISTORY_TURN]==b[TURN]-1) r[I_COPY]=r[I_HISTORY];
    b[913]=0;
    if(b[915]) { b[ENERGY]+=2;b[915]=0; }
    r[I_MINI]=r[I_BATON]=0;
    r[I_GENERATED]=r[I_TONGUE]=r[I_RAINBOW]=r[I_REMAINING]=0;
    if(b.dead()) return;
    inv_exhausts(b,r,b[NX]-r[I_OLD_EXHAUST]);
    if(inv_has(r,120)) ++b[STATE_SIZE+23];
    if(inv_has(r,IR_Art) && !r[I_ATTACKS]) ++b[ENERGY];
    b[ENERGY]+=r[I_RETAINED_ENERGY];
    if(r[I_POCKET]) b.draw(3);
    if(b[TURN]==2 && inv_has(r,IR_Candelabra)) b[ENERGY]+=2;
    if(b[TURN]==3 && inv_has(r,IR_Chandelier)) b[ENERGY]+=3;
    if(inv_has(r,IR_Bread)) ++b[ENERGY];
    if(b[TURN]==3 && inv_has(r,IR_Rouge)) { ++b[STR]; ++r[I_DEX]; }
    r[I_ATTACKS]=r[I_SKILLS]=0;
    r[I_PLATING]=positive(r[I_PLATING]-1);
    if(!r[I_EXTRA_ACTIVE]) r[I_INTANGIBLE]=positive(r[I_INTANGIBLE]-1);
    r[I_EXTRA_ACTIVE]=0;
    r[I_RETAIN]=positive(r[I_RETAIN]-1);
    if(r[I_NEXT_BLOCK])effect_unpowered_block(b,r,r[I_NEXT_BLOCK]); r[I_NEXT_BLOCK]=0;
    if(b[TURN]==2 && inv_has(r,IR_Cleat))effect_unpowered_block(b,r,14);
    if(b[TURN]==3 && inv_has(r,IR_Wheel))effect_unpowered_block(b,r,18);
    if(r[I_CLARITY]) { b.draw(1); --r[I_CLARITY]; }
    if(r[I_RADIANCE]) { ++b[ENERGY]; --r[I_RADIANCE]; }
#ifdef NATIVE_ORBS
    orb_turn(b,r);
#endif
    inv_opened(b,r);
}
D bool inv_targeted(int p) {
    return p==IP_Fire || p==IP_Weak || p==IP_Vulnerable || p==IP_Poison || p==IP_Doom
        || p==IP_Demise || p==IP_Beetle || p==IP_Rock;
}
enum { I_BELT_MENU=70, I_HOLOGRAM=71, I_SCAVENGE=72 };
D bool inv_extended(const Route& r) {
    for(int i=3;i<inv_slots(r);++i)if(r[inv_slot(i)])return true;
    return false;
}
D u64 inv_potion_mask(Battle& b,Route& r) {
    u64 bits=0;
    if(inv_extended(r)) bits|=1ULL<<27;
    for(int j=0;j<min(3,inv_slots(r));++j) {
        int p=r[R_POTION+j];
        if(!p) continue;
        bits |= 1ULL<<(27+j);
        if(p==IP_Fairy) continue;
        if(!inv_targeted(p)) bits|=1ULL<<(21+2*j);
        else for(int k=0;k<6;++k)
            if(ext_target(b,enemy_slot(k))) bits |= 1ULL<<(k<2?21+2*j+k:60+j);
    }
    return bits;
}
D bool inv_touchable(Battle& b,int c) {
    int t=type(c);
    return !(c&I_FREE) && ((card_index[t].cost>=0 && b.price(c)>0) || card_index[t].stars>0);
}
D u64 inv_touch_mask(Battle& b) {
    u64 m=0;
    for(int i=0;i<b[NH];++i) if(inv_touchable(b,b[HAND+i])) m|=2ULL<<i;
    return m;
}
D void inv_hand(Battle& b,Route& r,int card) {
    if(!card_enabled(type(card))) { r.unsupported(3,type(card)); return; }
    if(!Extension{b}.capacity()) return;
    if(b[NH]<10) b[HAND+b[NH]++]=card;
    else b[DISCARD+b[NS]++]=card;
    inv_generated(b,card);
}
// CardFactory.GetDistinctForCombat consumes one parent draw, then
// Fisher-Yates on the local child. Do not rewrite a sampled unsupported ID.
__device__ __noinline__ int inv_generate(Route& r,int role,int kind,int count,int dest) {
    int k=16*role+max(kind,0);
    int size=pool_boundary[k+1]-pool_boundary[k];
    if(size>256) { r.unsupported(8,size); return 0; }
    int pool[256];
    int populated=0;
    for(int j=0;j<size;++j) {
        int c=pool_id[pool_boundary[k]+j];
        if(kind==-3 && c==N_JackOfAllTrades)continue;
        if(ng_block[c] || (kind==-2 && card_grade(c)!=0))continue;
        if(kind==-1 && !(card_index[c].kw&2)) continue;
        pool[populated++]=c;
    }
    size=populated;
    Rng g; g.init(r.next_stream(R_COMBAT_CARD_GENERATION));
    for(int i=size-1;i>0;--i) {
        int j=g.index(i+1),v=pool[i]; pool[i]=pool[j]; pool[j]=v;
    }
    count=min(size,count);
    for(int j=0;j<count;++j) {
        if(!card_enabled(pool[j])) { r.unsupported(3,pool[j]);return 0; }
        r[dest+j]=2*pool[j]+1;
    }
    return count;
}
// Public pile menus never expose actual future order. Positions are sorted
// by public card identity and upgrade, independent of hidden draw position.
D int inv_pile_pos(Battle& b,int prompt,int rank) {
    int n=prompt==IP_Droplet?b[ND]:b[NS];
    int start=prompt==IP_Droplet?DRAW+b[TOP]:DISCARD;
    if(prompt!=IP_Droplet) return rank<n?start+rank:-1;
    for(int j=0;j<n;++j) {
        int before=0, key=sort_key(b[start+j]);
        for(int k=0;k<n;++k) {
            int other=sort_key(b[start+k]);
            before+=other<key || (other==key && k<j);
        }
        if(before==rank) return start+j;
    }
    return -1;
}
D void inv_features(Battle& b,Route& r,float* f) {
    int p=r[I_PROMPT];
    if(inv_extended(r)) { f[17]=r[I_BELT]/67.f; f[18]=r[I_BELT+1]/67.f; }
    if(!p) return;
    f[24]=p/64.f; f[25]=r[I_PAGE]/16.f;
    for(int j=0;j<6;++j) {
        int c=0;
        if(p==IP_Droplet || p==IP_Memory || p==I_HOLOGRAM) {
            int pos=inv_pile_pos(b,p,r[I_PAGE]*6+j);
            if(pos>=0) c=b[pos];
        } else if((p==I_TOOLBOX || (p>=IP_Attack && p<=IP_Colorless)) && j<r[I_OPTION_COUNT]) c=r[I_OPTIONS+j];
        if(p==I_PARADOX && j<r[R_PARADOX])c=r[R_PARADOX_CHOICES+j];
        f[26+j]=float(c&2047)/2048.f;
    }
}
// Printed melody tags, in the corresponding filtered FoolCardPool order.
__device__ __constant__ int inv_melodies[4][20]={
    {N_WahBlast,N_WahCho,N_WahChoKi,N_WahHammer,N_WahKi,N_WahSymphony,N_WahSweep,N_WahTouch,-1},
    {N_ChoBarbs,N_ChoChorus,N_ChoFirm,N_ChoKi,N_ChoLimbs,N_ChoReady,N_WahCho,N_WahChoKi,-1},
    {N_ChoKi,N_KiChant,N_KiHop,N_KiRest,N_KiVerse,N_KiWhip,N_WahChoKi,N_WahKi,-1},
    {N_ChoBarbs,N_ChoChorus,N_ChoFirm,N_ChoKi,N_ChoLimbs,N_ChoReady,N_KiChant,N_KiHop,N_KiRest,
     N_KiVerse,N_KiWhip,N_WahBlast,N_WahCho,N_WahChoKi,N_WahHammer,N_WahKi,N_WahSymphony,N_WahSweep,N_WahTouch,-1}
};
D int inv_melody(Route& r,int tag) {
    int cards[19],count=0;
    for(int i=0;i<(tag==3?19:8);++i) {
        int t=inv_melodies[tag][i];
#ifndef NATIVE_STRICT
        if(!card_enabled(t)) continue;
#endif
        cards[count++]=t;
    }
    if(!count) { r.unsupported(8,IP_Song); return 0; }
    Rng g; g.init(r.next_stream(R_COMBAT_CARD_GENERATION));
    for(int i=count-1;i>0;--i) {
        int j=g.index(i+1),v=cards[i]; cards[i]=cards[j]; cards[j]=v;
    }
    return (2*cards[0]+1)|(1<<24);
}
D void special_star_potion(Battle&);
__device__ __noinline__ void inv_take(Battle& b,Route& r,int slot,int target) {
    int p=r[inv_slot(slot)], e=enemy_slot(target);
    if(b[ENCOUNTER]==E_KaiserCrabBoss && inv_targeted(p)) b[FX_FACING]=target;
    r[inv_slot(slot)]=0;
    switch(p) {
        case IP_Fire: b.hit(e,20,0,true); break;
        case IP_Block: effect_unpowered_block(b,r,12); break;
        case IP_Strength: b[STR]+=2; break;
        case IP_Explosive: inv_aoe(b,10); break;
        case IP_Energy: b[ENERGY]+=2; break;
        case IP_Weak: if(!inv_artifact(b,target)) b[e+WEAK]+=3; break;
        case IP_Vulnerable: if(!inv_artifact(b,target)) b[e+EXPOSED]+=3; break;
        case IP_Swift: b.draw(3); break;
        case IP_Flex: b[STR]+=5; r[I_TMP_STR]+=5; break;
        case IP_Dex: r[I_DEX]+=2; break;
        case IP_Speed: r[I_DEX]+=5; r[I_TMP_DEX]+=5; break;
        case IP_Blood: b[HP]=min(r[R_MAXHP],b[HP]+r[R_MAXHP]/5); break;
        case IP_Poison: if(!inv_artifact(b,target)) r[I_POISON+target]+=6+inv_has(r,IR_SkullPoison); break;
        case IP_Doom: if(!inv_artifact(b,target)) r[I_DOOM+target]+=33; break;
        case IP_Star: special_star_potion(b); break;
        case IP_Precision: b[STATE_SIZE+26]+=21; break;
        case IP_Forge:
            for(int j=0;j<b[NH];++j) {
                int &c=b[HAND+j];
                if(inv_upgradeable(c)) level_up(c);
            }
            break;
        case IP_Clarity: b.draw(1); r[I_CLARITY]+=3; break;
        case IP_CureAll: ++b[ENERGY]; b.draw(2); break;
        case IP_Fortifier: b[BLOCK]*=3; break;
        case IP_Fysh: ++b[STR]; ++r[I_DEX]; break;
        case IP_Heart: r[I_PLATING]+=7; break;
        case IP_LiquidBronze: r[I_THORNS]+=3; break;
        case IP_Binding:
            for(int j=0;j<6;++j) if(ext_target(b,enemy_slot(j))) {
                if(!inv_artifact(b,j)) ++b[enemy_slot(j)+WEAK];
                if(!inv_artifact(b,j)) ++b[enemy_slot(j)+EXPOSED];
            }
            break;
        case IP_Demise: if(!inv_artifact(b,target)) r[I_DEMISE+target]+=9; break;
        case IP_Radiant: ++b[ENERGY]; r[I_RADIANCE]+=3; break;
        case IP_Regen: r[I_REGEN]+=5; break;
        case IP_Serum: r[I_RETAIN]+=2; break;
        case IP_Bone: b[STATE_SIZE+23]+=15; break;
        case IP_Ashwater: case IP_Gambler:
            if(b[NH]) { r[I_PROMPT]=p; r[I_SELECTED]=0; }
            break;
        case IP_Beetle: if(!inv_artifact(b,target)) r[I_SHRINK+target]+=4; break;
        case IP_Juice: r[R_MAXHP]+=5; b[HP]+=5; break;
        case IP_Giant: ++r[I_GIANT]; break;
        case IP_Lucky: ++r[I_BUFFER]; break;
        case IP_Mazaleth: ++r[I_RITUAL]; break;
        case IP_Shackling:
            for(int j=0;j<6;++j) if(ext_target(b,enemy_slot(j)) && !inv_artifact(b,j)) {
                b[enemy_slot(j)+POWER]-=7; r[I_SHACKLE+j]+=7;
            }
            break;
        case IP_Ship: b[BLOCK]+=10; r[I_NEXT_BLOCK]+=10; break;
        case IP_Ghost: ++r[I_INTANGIBLE]; break;
        case IP_Rock: b.hit(e,15,0,true); break;
        case IP_Glow: {
            for(int j=0;j<b[NH];++j) b[EXHAUST+b[NX]++]=b[HAND+j];
            int n=b[NH]; b[NH]=b[X_BOUND]=0;
            inv_exhausts(b,r,n);
            red_drum(b);
            b.draw(10); break;
        }
        case IP_Foul:
            inv_aoe(b,12); inv_self_loss(b,positive(12-b[BLOCK])); b[BLOCK]=positive(b[BLOCK]-12); break;
        case IP_Potential:
            for(int j=0;j<b[NH];++j) b[DISCARD+b[NS]++]=b[HAND+j];
            for(int j=0;j<b[ND];++j) b[DISCARD+b[NS]++]=b[DRAW+b[TOP]+j];
            b[NH]=b[ND]=b[X_BOUND]=0; b.shuffle(false); b.draw(5); break;
        case IP_Entropic: inv_entropic(r); break;
        case IP_Focus: r[I_FOCUS]+=2; break;
        case IP_Capacity: r[I_ORBS]=min(10,r[I_ORBS]+2); break;
        case IP_Snecko:
            b.draw(7);
            for(int j=0;j<b[NH];++j) {
                int& c=b[HAND+j];
                if(card_index[type(c)].cost>=0)
                    c=(c&~I_TEMP)|((r.roll_stream(R_COMBAT_ENERGY_COSTS,4)+1)<<24);
            }
            break;
        case IP_Touch: {
            u64 m=inv_touch_mask(b);
            if(__popcll(m)==1) b[HAND+__ffsll(m)-2]|=I_FREE;
            else if(m) r[I_PROMPT]=p;
            break;
        }
        case IP_Memory: case IP_Droplet:
            r[I_PAGE]=0;
            if((p==IP_Memory?b[NS]:b[ND])==1) {
                int c;
                if(p==IP_Memory) c=b[DISCARD+--b[NS]]|I_TURN_FREE;
                else { c=b[DRAW+b[TOP]++];--b[ND]; }
                if(b[NH]<10)b[HAND+b[NH]++]=c;
                else b[DISCARD+b[NS]++]=c;
            } else if(p==IP_Memory?b[NS]:b[ND]) r[I_PROMPT]=p;
            break;
        case IP_Attack: case IP_Skill: case IP_Power: case IP_Colorless: {
            int role=p==IP_Colorless?6:r[R_HERO],kind=p==IP_Colorless?0:1+p-IP_Attack;
            int n=inv_generate(r,role,kind,3,I_OPTIONS);
            r[I_OPTION_COUNT]=n;
            if(!n) { r.unsupported(8,p); return; }
            r[I_PROMPT]=p; break;
        }
        case IP_Acid:
            for(int j=0;j<3;++j) {
                if(!inv_generate(r,r[R_HERO],j+1,1,I_OPTIONS+j)) { r.unsupported(8,p); return; }
            }
            for(int j=0;j<3;++j) inv_hand(b,r,r[I_OPTIONS+j]|I_TURN_FREE);
            break;
        case IP_Cosmic: {
            int n=inv_generate(r,6,0,3,I_OPTIONS);
            if(!n) { r.unsupported(8,p); return; }
            for(int j=0;j<n;++j) inv_hand(b,r,r[I_OPTIONS+j]+1);
            break;
        }
#ifdef NATIVE_ORBS
        case IP_Essence: orb_essence(b); break;
#endif
        case IP_Cunning:
            for(int k=0;k<3;++k) inv_hand(b,r,2*N_Shiv+2);
            break;
        case IP_Ghouls:
            for(int k=0;k<2;++k) inv_hand(b,r,2*N_Soul+1);
            break;
        case IP_Euphoria:
            for(int k=0;k<3;++k) inv_hand(b,r,2*N_Joy+1);
            for(int k=b[NH];k<10;++k) inv_hand(b,r,2*N_Sadness+1);
            break;
        case IP_Duplicate: ++r[I_DUPLICATE]; break;
        case IP_Stew: ++r[I_STEW]; break;
        case IP_Song:
            for(int k=0;k<3;++k) r[I_OPTIONS+k]=inv_melody(r,k);
            if(!r[R_OUTCOME]) for(int k=0;k<3;++k) inv_hand(b,r,r[I_OPTIONS+k]);
            break;
#ifdef NATIVE_SCHEDULER
        case IP_Ambergris:
            b[HP]=min(r[R_MAXHP],b[HP]+r[R_MAXHP]/2);
            ++r[I_EXTRA_TURN]; break;
        case IP_Chaos: {
            // Reserve all three cards in the play pile *before* resolving
            // any. A draw effect cannot draw one of the other queued cards.
            r[I_AUTO_INDEX]=r[I_AUTO_COUNT]=0;
            for(int j=0;j<3;++j) {
                if(!b[ND] && b[NS]) b.shuffle(false);
                if(!b[ND]) break;
                r[I_AUTO+r[I_AUTO_COUNT]++]=b[DRAW+b[TOP]++];
                --b[ND];
            }
            break;
        }
#endif
#ifdef NATIVE_SPECIAL
        case IP_KingsCourage: special_forge(b,15); break;
#endif
        default: r.unsupported(8,p); return;
    }
    if(inv_has(r,IR_Trinket) && !b.dead()) {
        if(p==IP_Chaos && r[I_AUTO_COUNT])b[1313]=1;
        else {b[STR]+=3;r[I_TMP_STR]+=3;}
    }
    inv_buckle(r);
    inv_sync_skull(b,r);
}
D u64 inv_choice_mask(Battle& b,Route& r) {
    int p=r[I_PROMPT];
    if(!p) return 0;
    if(p==I_BELT_MENU) {
        u64 mask=r[R_POTION]?3:1;
        for(int slot=3;slot<inv_slots(r);++slot) {
            int potion=r[inv_slot(slot)];
            if(!potion) continue;
            mask|=1ULL<<((inv_slots(r)>5?44:14)+slot-3);
            if(potion==IP_Fairy) continue;
            int first=2+(slot-3)*6;
            if(!inv_targeted(potion)) mask|=1ULL<<first;
            else for(int k=0;k<6;++k) if(ext_target(b,enemy_slot(k))) mask|=1ULL<<(first+k);
        }
        return mask;
    }
    if(p==IP_Touch) return inv_touch_mask(b);
    if(p==I_PARADOX)return (2ULL<<r[R_PARADOX])-2;
    if(p==I_TOOLBOX) return (2ULL<<r[I_OPTION_COUNT])-2;
    if(p>=IP_Attack && p<=IP_Colorless) return (2ULL<<r[I_OPTION_COUNT])-1;
    if(p==I_SCAVENGE || p==I_MITTENS) return (2ULL<<b[NH])-2;
    if(p==IP_Droplet || p==IP_Memory || p==I_HOLOGRAM) {
        int remain=(p==IP_Droplet?b[ND]:b[NS])-6*r[I_PAGE];
        return ((2ULL<<min(remain,6))-2) | (r[I_PAGE]?128:0) | (remain>6?256:0);
    }
    if(r[I_PROMPT]>=60) {
        u64 bits=0;
        for(int j=2;j<6;++j) if(ext_target(b,enemy_slot(j))) bits|=1ULL<<j;
        return bits;
    }
    return (2ULL<<b[NH])-1;
}
D void inv_use(Battle& b,Route& r,int a) {
    if(a==27 && inv_extended(r)) { r[I_PROMPT]=I_BELT_MENU; return; }
    if(a>=60) { r[I_PROMPT]=a; return; }
    if(a>=27) { r[R_POTION+a-27]=0; inv_buckle(r); return; }
    inv_take(b,r,(a-21)/2,(a-21)&1);
}
B_SLOW void inv_choice(Battle& b,Route& r,int a) {
    int p=r[I_PROMPT];
    if(p==I_PARADOX) {
        inv_hand(b,r,r[R_PARADOX_CHOICES+a-1]|int(1u<<31));
        r[I_PROMPT]=r[R_PARADOX]=0;return;
    }
    if(p==I_TOOLBOX) {
        inv_hand(b,r,r[I_OPTIONS+a-1]);
        r[I_PROMPT]=0; b[NO_DRAW]=0;
        b.draw(r[I_TOOLBOX_DRAW],true); inv_opened(b,r);
        return;
    }
    if(p==I_BELT_MENU) {
        r[I_PROMPT]=0;
        if(a==1) r[R_POTION]=0;
        else if(a>=(inv_slots(r)>5?44:14)) r[inv_slot(3+a-(inv_slots(r)>5?44:14))]=0;
        else if(a>=2) inv_take(b,r,3+(a-2)/6,(a-2)%6);
        inv_buckle(r);
        return;
    }
    if(p==IP_Touch) { b[HAND+a-1]|=I_FREE; r[I_PROMPT]=0; return; }
    if(p>=IP_Attack && p<=IP_Colorless) {
        if(a) inv_hand(b,r,r[I_OPTIONS+a-1]|I_TURN_FREE);
        r[I_PROMPT]=0; return;
    }
    if(p==IP_Memory || p==IP_Droplet || p==I_HOLOGRAM) {
        if(a==7 || a==8) { r[I_PAGE]+=a==7?-1:1; return; }
        int pos=inv_pile_pos(b,p,r[I_PAGE]*6+a-1);
        if(pos<0) { r.unsupported(8,p); return; }
        int c=b[pos],start=p==IP_Droplet?DRAW+b[TOP]:DISCARD;
        int &count=b[p==IP_Droplet?ND:NS];
        for(int j=pos;j<start+count-1;++j) b[j]=b[j+1];
        --count;
        if(p==IP_Memory) c=(c&~(I_TEMP|I_FREE_ONCE))|I_TURN_FREE;
        if(b[NH]<10) b[HAND+b[NH]++]=c; else b[DISCARD+b[NS]++]=c;
        r[I_PROMPT]=r[I_PAGE]=0;
#ifdef NATIVE_ORBS
        if(p==I_HOLOGRAM) orb_choice_finished(b,p);
#endif
        return;
    }
#ifdef NATIVE_ORBS
    if(p==I_SCAVENGE || p==I_MITTENS) {
        int slot=a-1,bits=b[X_BOUND];
        b[EXHAUST+b[NX]++]=b[HAND+slot];
        b[X_BOUND]=(bits&((1<<slot)-1)) | ((bits>>(slot+1))<<slot);
        --b[NH]; for(int j=slot;j<b[NH];++j) b[HAND+j]=b[HAND+j+1];
        r[I_PROMPT]=0;
        inv_exhausts(b,r,1);
        if(p==I_MITTENS) { ++b[STR]; inv_helmet(b,r); }
        else orb_choice_finished(b,p);
        return;
    }
#endif
    if(p>=60) { r[I_PROMPT]=0; inv_take(b,r,p-60,a); return; }
    if(a) {
        int slot=a-1,c=b[HAND+slot];
        if(p==IP_Ashwater) b[EXHAUST+b[NX]++]=c;
        else b[DISCARD+b[NS]++]=c;
        int bits=b[X_BOUND];
        b[X_BOUND]=(bits&((1<<slot)-1)) | ((bits>>(slot+1))<<slot);
        --b[NH]; ++r[I_SELECTED];
        for(int j=slot;j<b[NH];++j) b[HAND+j]=b[HAND+j+1];
        if(p==IP_Ashwater) inv_exhausts(b,r,1);
        else inv_discard(b);
    }
    if(!a || !b[NH]) {
        if(p==IP_Gambler) {
            int first=b[NS]-r[I_SELECTED];
            b.draw(r[I_SELECTED]);
            for(int i=b[NS]-1;i>=max(0,first);--i) {
                int card=b[DISCARD+i];
                if(card_sly(b,card)) {
                    if(b[912]>=96){b[X_CAPACITY]=40000+__LINE__;return;}
                    b[AUTOPLAY_CARDS+b[912]++]=card;
                    for(int j=i+1;j<b[NS];++j)b[DISCARD+j-1]=b[DISCARD+j];
                    --b[NS];
                }
            }
            while(b[PENDING_HAND_UPGRADES]>0){--b[PENDING_HAND_UPGRADES];inv_upgrade_hand(b);}
            if(r[R_DEFER_CROSSBOW]==1) {
                r[R_DEFER_CROSSBOW]=0;
                if(inv_generate(r,r[R_HERO],1,1,I_OPTIONS))inv_hand(b,r,generated_attack(b,r[I_OPTIONS]|I_TURN_FREE));
            }
        }
        r[I_PROMPT]=r[I_SELECTED]=0;
    }
}

// The physical card remains in play until its final execution. An extra play
// must not include it in a draw reshuffle, pay the cost twice or expose a new
// action to the policy. Each execution still fires before/after-card hooks.
// Manual repeats are still CardPlay.IsAutoPlay=false. The in-flight
// slot alone cannot distinguish a replay from an automatic play.
D void inv_queue_manual(Battle& b,int pos,bool manual) {
    int& flags=b[917+pos/32];
    unsigned bit=1u<<(pos%32);
    flags=int(manual?(unsigned(flags)|bit):(unsigned(flags)&~bit));
}
D bool inv_manual_at(Battle& b,int pos) {
    return (unsigned(b[917+pos/32])>>(pos%32))&1;
}
__device__ __noinline__ void inv_sequence(Battle& b,Route& r,int slot,int e,int c,int repeats,int first,bool manual,bool prior_exhaust=false) {
    // CardModel snapshots the result location before the replay loop.
    // Razor Tooth may remove Exhaust on an upgrade between executions.
    bool keep_exhaust=prior_exhaust || (repeats>0 && effect_exhaust(b,c,effect_kw(c)&1));
    for(int pass=first;pass<=repeats;++pass) {
        r[I_IN_FLIGHT]=pass<repeats || r[I_COPY_ACTIVE];
        r[I_REPLAY]=pass?(1+2*int(keep_exhaust)):0;
        if(pass) {
            if(b.dead() || !b[HP] || r[R_OUTCOME]) break;
            // AfterCardPlayed mutates the same card before a replay.
            if(inv_has(r,IR_Razor) && inv_upgradeable(c) && played_kind(c)<=2) level_up(c);
            if(type(c)==N_Fetch) c|=1<<16;
            if(b.pending_discard() || r[I_PROMPT] || b[X_PENDING]) {
                r[I_DELAYED]=repeats-pass+1; r[I_DELAYED_CARD]=c;
                r[I_DELAYED_TARGET]=e|(int(manual)<<16)|(int(keep_exhaust)<<17); r[I_DELAYED_X]=r[I_X_CAPTURE];
                break;
            }
            // Sentinel 10 reads the in-flight card without touching HAND[10],
            // which aliases the first draw-pile word in a full hand.
            slot=10;
            int enchant=inv_enchantment(c);
            if(enchant==IE_GLAM || enchant==IE_SWIFT || enchant==IE_SWIFT_TWO || enchant==IE_VIGOR || enchant==IE_SOWN)
                c=inv_spent_enchant(c);
            if(type(c)==N_GeneticAlgorithm) c+=(3+upgraded(c))<<16;
            r[I_SENTINEL]=c|I_FREE;
            b[ENERGY]+=r[I_X_CAPTURE];
        }
        int stack_start=b[912];
        if(b[ENCOUNTER]>=9) Extension{b}.play(slot,e);
        else b.play(slot,e);
        if(manual)++b[913];
        if(pass && !(c&I_FREE)) {
            // Particle Wall returns to Hand during special_after. Its free
            // replay cost is transient, just like Shining Strike's.
            if(type(c)==N_ParticleWall && !r[I_IN_FLIGHT] && b[NH] && type(b[HAND+b[NH]-1])==type(c))
                b[HAND+b[NH]-1]&=~I_FREE;
            if(type(c)==N_ShiningStrike && b[ND] && type(b[DRAW+b[TOP]])==type(c))
                b[DRAW+b[TOP]]&=~I_FREE;
            if(type(c)==N_Uproar && b[912]>stack_start && type(b[AUTOPLAY_CARDS+stack_start])==type(c))
                b[AUTOPLAY_CARDS+stack_start]&=~I_FREE;
        }
        if(type(c)==N_Uproar && pass<repeats && b[912]>stack_start) {
            // The chosen attack must finish before the next Echo Form pass.
            // Save both the parent and the stack boundary. Do not expose a
            // decision between the two plays or re-pay the original cost.
            // A single delayed slot is insufficient when the chosen attack
            // is itself a replayed Uproar. Put each continuation directly
            // below its own chosen attack in the lane's LIFO stack. Reserve
            // the high bit plus a zero model code for this token.
            if(b[912]>94 || repeats-pass>131071) {b[X_CAPACITY]=20000+__LINE__;break;}
            for(int j=b[912]-1;j>=stack_start;--j) {
                b[AUTOPLAY_CARDS+j+2]=b[AUTOPLAY_CARDS+j];
                inv_queue_manual(b,j+2,inv_manual_at(b,j));
            }
            inv_queue_manual(b,stack_start+1,manual);
            b[AUTOPLAY_CARDS+stack_start]=c;
            b[AUTOPLAY_CARDS+stack_start+1]=int(0x80000000u |
                (unsigned(repeats-pass)<<14) | (unsigned(fx_slot(e))<<11));
            b[912]+=2;
            break;
        }
        // The free replay sentinel must not be written into Survivor's
        // delayed discard. Keep an actual permanent free modifier.
        if(pass && !(c&I_FREE))clear_sentinel_cost(b,type(c));
        if(pass && !b.pending_discard() && !r[I_COPY_ACTIVE]) {
            if(b[NS] && b[DISCARD+b[NS]-1]==(c|I_FREE)) b[DISCARD+b[NS]-1]=inv_on_paid(b,c);
            if(b[NX] && b[EXHAUST+b[NX]-1]==(c|I_FREE)) b[EXHAUST+b[NX]-1]=inv_on_paid(b,c);
        }
    }
    r[I_IN_FLIGHT]=r[I_REPLAY]=0;
}
__device__ __noinline__ void inv_play(Battle& b,Route& r,int slot,int e) {
    int c=slot==10?r[I_SENTINEL]:b[HAND+slot],t=type(c);
    int repeats=(inv_strike(c)?r[I_STEW]:0)+int(r[I_DUPLICATE]>0);
    if(inv_enchantment(c)==IE_SPIRAL && inv_basic_strike_defend(c)) ++repeats;
    if(inv_enchantment(c)==IE_GLAM) ++repeats;
    if(skill_burst(b,t))++repeats;
#ifdef NATIVE_NECRO
    repeats+=necro_replays(b,c);
#endif
#ifdef NATIVE_FINAL
    repeats+=final_replays(b,c);
#endif
    if(inv_has(r,IR_Axe) && !b[916]) { ++repeats; b[916]=1; }
#ifdef NATIVE_ORBS
    repeats+=orb_replays(b,c);
#endif
#ifdef NATIVE_RED
    if(card_kind(t)==1 && b[768]) { ++repeats; --b[768]; }
#endif
#ifdef NATIVE_SPECIAL_CHOICES
    if(b[1061] && (special_melody(t)&3)) { ++repeats; --b[1061]; }
#endif
    if(r[I_DUPLICATE]) --r[I_DUPLICATE];
    r[I_X_CAPTURE]=card_index[t].cost==-2?(r[I_SKIPPED_COST]?r[I_SKIPPED_COST]:b[ENERGY]):0;
    inv_sequence(b,r,slot,e,c,repeats,0,slot!=10);
}

// Resume a queued autoplay only when the earlier card has finished any
// mandatory hand/target choices. Intentionally no recursive calls.
__device__ __noinline__ void inv_resume(Battle& b,Route& r) {
    if(r[I_DELAYED] && r[I_DELAYED_TARGET]>=0 && !b.pending_discard() && !b[X_PENDING] && !r[I_PROMPT] && !r[R_OUTCOME]) {
        int n=r[I_DELAYED],c=r[I_DELAYED_CARD];
        r[I_DELAYED]=0; r[I_X_CAPTURE]=r[I_DELAYED_X];
        // A deferred choice may have completed disposition of the physical
        // card. Put it back in flight before executing the remaining plays.
        if(b[NS] && type(b[DISCARD+b[NS]-1])==type(c)) --b[NS];
        else if(b[NX] && type(b[EXHAUST+b[NX]-1])==type(c)) --b[NX];
        inv_sequence(b,r,10,r[I_DELAYED_TARGET]&65535,c,n,1,(r[I_DELAYED_TARGET]&(1<<16))!=0,(r[I_DELAYED_TARGET]&(1<<17))!=0);
    }
    // The Defect's Uproar may queue another attack while a preceding
    // autoplay is resolving. These nested requests use a LIFO stack.
    while((r[I_AUTO_INDEX]<r[I_AUTO_COUNT] || b[912] || r[I_COPY]) &&
          !b.dead() && b[HP] && !r[R_OUTCOME]) {
        // C_PROMPT belongs to the card extension included after this file.
        if(b.pending_discard() || b[X_PENDING] || r[I_PROMPT] || b[STATE_SIZE+178]) return;
        int c;
        bool is_copy=false;
        if(b[912]) {
            int pos=--b[912], flag=I_RETURN_MASK+pos/32;
            unsigned bit=1u<<(pos%32);
            c=b[AUTOPLAY_CARDS+pos];
            // A Sly card discarded by Survivor resolves before Survivor's
            // AfterCardPlayed hook increments Slow.
            if(pos>0 && pos<=64 && (unsigned(r[I_RETURN_MASK+(pos-1)/32])&(1u<<((pos-1)%32))) &&
               type(b[AUTOPLAY_CARDS+pos-1])==H_Survivor)--b[PLAYED];
            if(!(c&2047) && c<0) {
                if(!pos || ((unsigned(c)>>11)&7)>5) {b[X_CAPACITY]=20000+__LINE__;return;}
                int parent=b[AUTOPLAY_CARDS+--b[912]];
                int target=enemy_slot((unsigned(c)>>11)&7);
                int count=(unsigned(c)>>14)&131071;
                r[I_X_CAPTURE]=0;
                inv_sequence(b,r,10,target,parent,count,1,inv_manual_at(b,pos));
                continue;
            }
            if(!(c&2047)) {
                c=take_reserved_card(b,unsigned(c)>>11);
                if(!c)continue;
            }
            if(pos<64 && (unsigned(r[flag])&bit)) {
                r[flag]&=~bit;
                if(b[NS]>=PILE_CAP) { b[X_CAPACITY]=20000+__LINE__; return; }
                // Uproar finishes only after its nested attack. Tender
                // must not reduce the attack's strength prematurely.
                if(type(c)==N_Uproar && b[ENCOUNTER]==E_HunterKillerNormal && b[FX_STATUS]) {
                    --b[STR];++b[X_TENDER];
                }
                if(inv_has(r,IR_Razor) && inv_upgradeable(c))level_up(c);
                if(type(c)==H_Survivor)++b[PLAYED];
                if(type(c)==N_TheDevil) {
                    inv_club_after_play(b,r);
                    ext_wither_after_play(b);
                    b[EXHAUST+b[NX]++]=c;
                    inv_exhausts(b,r,1);
                } else b[DISCARD+b[NS]++]=c;
                continue;
            }
        } else if(r[I_COPY]) {
            c=r[I_COPY]; r[I_COPY]=0; is_copy=true;
        } else c=r[I_AUTO+r[I_AUTO_INDEX]++];
        int t=type(c);
        auto spec=card_index[t];
        int kw=upgraded(c)?spec.up:spec.kw;
        bool veto=t==N_GrandFinale && b[ND];
        if(b[PLAYED]>=3) for(int j=0;j<b[NH];++j)veto|=type(b[HAND+j])==N_Normality;
        if(veto || (kw&16) || (b[RINGING] && b[PLAYED]) || (b[X_SLOTH] && b[PLAYED]>=3)) {
            if(kw&1) { b[EXHAUST+b[NX]++]=c; inv_exhausts(b,r,1); }
            else b[DISCARD+b[NS]++]=c;
            continue;
        }
        int e=E0;
        if(skill_targets_one(b,t)) {
            int n=0,actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
            for(int i=0;i<actors;++i) n+=ext_target(b,enemy_slot(i));
            if(!n) { b[DISCARD+b[NS]++]=c; continue; }
            int pick=r.roll_stream(R_COMBAT_TARGETS,n);
            for(int i=0;i<actors;++i) {
                e=enemy_slot(fx_order(b,i,actors));
                if(ext_target(b,e) && !pick--) break;
            }
        }
        r[I_SENTINEL]=c|I_FREE;
        // Free X-cost autoplay captures current energy, with no net spend.
        if(spec.cost==-2) {
            int original=b[ENERGY]; b[ENERGY]+=original;
            r[I_SKIPPED_COST]=original;
        }
        r[I_COPY_ACTIVE]=is_copy;
        inv_play(b,r,10,e);
        r[I_SKIPPED_COST]=r[I_COPY_ACTIVE]=0;
        if(!(c&I_FREE) && !is_copy) {
            if(t==N_ShiningStrike && b[ND] && type(b[DRAW+b[TOP]])==t)b[DRAW+b[TOP]]&=~I_FREE;
            if(t==N_ParticleWall && b[NH] && type(b[HAND+b[NH]-1])==t)b[HAND+b[NH]-1]&=~I_FREE;
            if(b[NS] && type(b[DISCARD+b[NS]-1])==t) b[DISCARD+b[NS]-1]&=~I_FREE;
            if(b[NX] && type(b[EXHAUST+b[NX]-1])==t) b[EXHAUST+b[NX]-1]&=~I_FREE;
            clear_sentinel_cost(b,t);
        }
    }
    if(b[1313] && !b.dead() && b[HP] && !b.pending_discard() && !r[I_PROMPT]) {
        b[1313]=0;b[STR]+=3;r[I_TMP_STR]+=3;
    }
}
