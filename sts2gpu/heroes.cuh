#ifdef NATIVE_INVENTORY
D void inv_discard(Battle&);
D void inv_dislodged(Battle&);
D int inv_focus(Battle&);
D int inv_orb_capacity(Battle&);
D bool inv_cables(Battle&);
#endif
#ifdef NATIVE_SPECIAL
D void special_after_hit(Battle&,int,bool);
D bool special_shoot(Battle&,int,int,int,int);
#endif
#ifdef NATIVE_ORBS
D void orb_zap(Battle&);
D void orb_dualcast(Battle&);
#endif
// Additional starter decks and relics. Role 0 keeps the specialized
// Ironclad path. Strike/Defend have identical effects across the six roles.
enum HeroFields {
    H_STARS=STATE_SIZE+21, H_LIGHTNING, H_OSTY_HP, H_ARROW_TARGET, H_HITS_LEFT, H_AIM,
    H_TARGET_LO, H_OSTY_ATTACK=STATE_SIZE+31, H_ROLE, H_DISCARD, H_PLAYED_BOUND,
    H_TARGET_HI
};

D bool hero_target(int t) {
    return t==H_Neutralize || t==H_FallingStar || t==H_Unleash || t==H_FoolishShot;
}

D int hero_cost(int t,int u,int energy) {
    if(t==H_Neutralize || t==H_FallingStar) return 0;
    if(t==H_Zap || t==H_Dualcast) return 1-u;
    return 1;
}

D bool hero_can(Battle& b,int c) {
    // Unleash, Dualcast and Foolish Shot are still playable with no pet,
    // orb or arrow respectively, but the corresponding effect does nothing.
    return type(c)!=H_FallingStar ||
#ifdef NATIVE_INVENTORY
        inv_star_free(c)
#else
        (c&(1<<28))
#endif
        || b[H_STARS]>=2
#ifdef NATIVE_SPECIAL_CHOICES
        || b.free_play()
#endif
        ;
}

// The combat-target stream must be independent of shuffles, monster AI and
// the policy sampler. Store the four Xoshiro words in private low/high rows.
D void hero_store(Battle& b,int j,u64 v) {
    b[H_TARGET_LO+j]=int(v);
    b[H_TARGET_HI+j]=int(v>>32);
}
D u64 hero_load(Battle& b,int j) {
    return u64(unsigned(b[H_TARGET_LO+j])) | (u64(unsigned(b[H_TARGET_HI+j]))<<32);
}
D void hero_save_targets(Battle& b,Rng& gen) {
    hero_store(b,0,gen.a); hero_store(b,1,gen.b);
    hero_store(b,2,gen.c); hero_store(b,3,gen.d);
}
D void hero_lightning(Battle& b,int amount,int count) {
    if (!count || b.dead()) return;
#ifdef NATIVE_INVENTORY
    amount=positive(amount+inv_focus(b));
#endif
    Rng targets{hero_load(b,0),hero_load(b,1),hero_load(b,2),hero_load(b,3)};
    for(int j=0;j<count && !b.dead();++j) {
        unsigned live=0;
        int actors=b[ENCOUNTER]>=20?b[FX_COUNT]:2;
        for(int k=0;k<actors;++k)
            if(ext_target(b,enemy_slot(fx_order(b,k,actors)))) live|=1u<<k;
        if(!live) break;
        int i=targets.index(__popc(live));
        for(int rank=0;rank<i && rank<6;++rank) live&=live-1;
        int target=enemy_slot(fx_order(b,__ffs(live)-1,actors));
        b.hit(target,amount,0,true);
        if (b[ENCOUNTER]>=9) {
            // A passive orb can break Burrow between end-turn and the attack.
            // No external decision refreshes the cached hit count in between.
            Extension{b}.intent(target);
        }
    }
    hero_save_targets(b,targets);
}

D void hero_enter(Battle& b) {
#ifdef NATIVE_INVENTORY
    if (b.inv && b.inv[319*b.n]) {
        if (b[H_ROLE]==2) {
            Rng targets;
            targets.init(seed_hash(b.rng[0])+0x5ff62452ac6b3ac2ULL);
            hero_save_targets(b,targets);
        }
        return;
    }
#endif
    switch(b[H_ROLE]) {
        case 1: break; // Ring of the Snake modifies the initial hand draw.
        case 2: {
#ifndef NATIVE_ORBS
            b[H_LIGHTNING]=1; // Cracked Core
#endif
            Rng targets;
            targets.init(seed_hash(b.rng[0])+0x5ff62452ac6b3ac2ULL); // XXH64("combat_targets")
            hero_save_targets(b,targets);
            break;
        }
        case 3: b[H_STARS]=3; break; // Divine Right
        case 4: b[H_OSTY_HP]=1; break; // Bound Phylactery
        case 5: b[H_AIM]=6; break; // Song Bow
    }
}

D void hero_end(Battle& b) {
#ifndef NATIVE_ORBS
    int orbs=b[H_LIGHTNING];
#ifdef NATIVE_INVENTORY
    if(orbs && inv_cables(b)) ++orbs;
#endif
    if (orbs) hero_lightning(b,3,orbs);
#endif
}
D void hero_start(Battle& b) {
#ifdef NATIVE_INVENTORY
    if (b.inv && b.inv[319*b.n]) return;
#endif
    if (b[H_ROLE]==4) ++b[H_OSTY_HP];
}
#ifdef NATIVE_NECRO
D void necro_pet_loss(Battle&,int);
#endif
D int hero_absorb(Battle& b,int loss) {
    int absorbed=min(loss,b[H_OSTY_HP]);
    b[H_OSTY_HP]-=absorbed;
#ifdef NATIVE_NECRO
    if(absorbed) necro_pet_loss(b,absorbed);
#endif
    return loss-absorbed;
}

// The first arrow is only attached after its damage. Subsequent powered
// card hits on the same target dislodge it on the third hit, blocked or not.
D void hero_after_hit(Battle& b,int e,bool unpowered) {
#ifdef NATIVE_SPECIAL
    special_after_hit(b,e,unpowered);
#else
    if (b[H_ARROW_TARGET]!=fx_slot(e)+1) return;
    if (!b[e+LIFE] || (!unpowered && --b[H_HITS_LEFT]==0)) {
#ifdef NATIVE_INVENTORY
        inv_dislodged(b);
#endif
        b[H_ARROW_TARGET]=b[H_HITS_LEFT]=0;
    }
#endif
}

D void hero_discard_slot(Battle& b,int slot) {
    int bit=1<<slot;
    b[DISCARD+b[NS]++]=b[HAND+slot];
    b[X_BOUND]=(b[X_BOUND]&(bit-1)) | ((b[X_BOUND]>>(slot+1))<<slot);
    --b[NH];
    for (int i=slot;i<b[NH];++i) b[HAND+i]=b[HAND+i+1];
#ifdef NATIVE_INVENTORY
    inv_discard(b);
#endif
}
D void hero_select(Battle& b,int action) {
    // Survivor remains in flight until the selected card reaches discard.
    hero_discard_slot(b,action-1);
    // Survivor's discard must finish before AfterCardPlayed generates Wither.
    ext_wither_after_play(b);
    if(!inv_survivor_discard(b,b[H_DISCARD],true)) {
#ifdef NATIVE_INVENTORY
        if(!inv_is_delayed(b)) final_discard(b,inv_deferred_card(b,b[H_DISCARD]));
        if(inv_finish_deferred_play(b)) {
#ifdef NATIVE_EFFECTS
            effect_finish_deferred(b,b[H_DISCARD]);
#endif
        }
#else
        final_discard(b,inv_deferred_card(b,b[H_DISCARD]));
#endif
        if (b[ENCOUNTER]>=9) ext_after_card_played(b,b[H_DISCARD]);
#ifdef NATIVE_INVENTORY
        inv_try_top(b);
#endif
    }
    b[H_DISCARD]=b[H_PLAYED_BOUND]=0;
}

D void hero_play(Battle& b,int c,int target,int& dmg,int& block,int& repeats,
                 int& extra,int& vuln,int& weak) {
    int u=upgraded(c);
    switch(type(c)) {
        case H_Neutralize: dmg=3+u; weak=1+u; break;
        case H_Survivor:
            block=8+3*u;
            if(b[NH]>1) b[H_DISCARD]=c;
            else if(b[NH]) {hero_discard_slot(b,0);inv_survivor_discard(b,c,false);}
            break;
        case H_Zap:
#ifdef NATIVE_ORBS
            orb_zap(b);
#else
#ifdef NATIVE_INVENTORY
            if (b[H_LIGHTNING]>=inv_orb_capacity(b)) hero_lightning(b,8,1);
#else
            if (b[H_LIGHTNING]==3) hero_lightning(b,8,1);
#endif
            else ++b[H_LIGHTNING];
#endif
            break;
        case H_Dualcast:
#ifdef NATIVE_ORBS
            orb_dualcast(b);
#else
            if (b[H_LIGHTNING]) {
                hero_lightning(b,8,2);
                --b[H_LIGHTNING];
            }
#endif
            break;
        case H_FallingStar:
            if (!(
#ifdef NATIVE_INVENTORY
                inv_star_free(c)
#else
                (c&(1<<28))
#endif
            )
#ifdef NATIVE_SPECIAL_CHOICES
                && !b.free_play()
#endif
            ) b[H_STARS]-=2;
            dmg=8+4*u; weak=vuln=1;
            break;
        case H_Venerate: b[H_STARS]+=2+u; break;
        case H_Bodyguard: b[H_OSTY_HP]+=5+2*u; break;
        case H_Unleash:
            if (b[H_OSTY_HP]) {
                // The pet is the dealer. Its attack benefits from enemy
                // Vulnerable, not the player's Strength, Weak or Shrink.
                int str=b[STR], player_weak=b[X_PLAYER_WEAK];
                b[STR]=b[X_PLAYER_WEAK]=0;
                b[H_OSTY_ATTACK]=1;
#ifdef NATIVE_EFFECTS
                b[952]|=4;
#endif
                b.hit(target,b[H_OSTY_HP]+6+3*u,0);
                b[H_OSTY_ATTACK]=0;
                b[STR]=str; b[X_PLAYER_WEAK]=player_weak;
            }
            break;
        case H_FoolishShot:
#ifdef NATIVE_SPECIAL
            special_shoot(b,target,15+5*u,1,1);
#else
            if (!b[H_ARROW_TARGET]) {
                b.hit(target,15+5*u+b[H_AIM],b[SHRINK]);
                b[H_AIM]=0;
                if (b[target+LIFE]) {
                    b[H_ARROW_TARGET]=fx_slot(target)+1;
                    b[H_HITS_LEFT]=3;
                }
            }
#endif
            break;
    }
}
