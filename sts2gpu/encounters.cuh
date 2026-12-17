// Solo Standard encounters from Overgrowth, Underdocks, Hive and Glory in sts2-sim
// v0.115.0.0. Included after Battle only in the extended native translation unit.
// Enemy slots are permanent: Torch Head Amalgam = E0, Queen = E1.
#ifdef NATIVE_SCHEDULER
D bool inv_extra_turn(Battle&);
#endif
#ifdef NATIVE_INVENTORY
D int inv_preserve_block(Battle&);
D bool inv_doomed(Battle&,int);
D void clear_summon_status(Battle&,int);
D void clear_illusion_debuffs(Battle&,int);
D int inv_round_number(Battle&);
#endif
D int fx_round_number(Battle& b) {
#ifdef NATIVE_INVENTORY
    return inv_round_number(b);
#else
    return b[TURN];
#endif
}
D void ext_after_card_played(Battle&,int);
#ifdef NATIVE_ORBS
D void orb_before_draw(Battle&);
#endif
enum ExtraEncounter {
    E_TunnelerWeak=9, E_HunterKillerNormal, E_SpinyToadNormal, E_EntomancerElite,
    E_KnowledgeDemonBoss, E_DevotedSculptorWeak, E_FrogKnightNormal,
    E_OwlMagistrateNormal, E_SoulNexusElite, E_AeonglassBoss, E_QueenBoss
};
enum ExtraMonster {
    M_Tunneler=8, M_HunterKiller, M_SpinyToad, M_Entomancer, M_KnowledgeDemon,
    M_DevotedSculptor, M_FrogKnight, M_OwlMagistrate, M_SoulNexus, M_Aeonglass,
    M_TorchHeadAmalgam, M_Queen
};
enum ExtraMove {
    BITE_MOVE=23, BURROW_MOVE, FROM_BELOW_MOVE, TENDERIZING_GOOP_MOVE, PUNCTURE_MOVE,
    PROTRUDING_SPIKES_MOVE, SPIKE_EXPLOSION_MOVE, TONGUE_LASH_MOVE,
    BEES_MOVE, SPEAR_MOVE, PHEROMONE_SPIT_MOVE,
    CURSE_OF_KNOWLEDGE_MOVE, SLAP_MOVE, KNOWLEDGE_OVERWHELMING_MOVE, PONDER_MOVE,
    FORBIDDEN_INCANTATION_MOVE, SAVAGE_MOVE, TONGUE_LASH, STRIKE_DOWN_EVIL,
    FOR_THE_QUEEN, BEETLE_CHARGE, MAGISTRATE_SCRUTINY, PECK_ASSAULT, JUDICIAL_FLIGHT,
    VERDICT, SOUL_BURN_MOVE, MAELSTROM_MOVE, DRAIN_LIFE_MOVE, EBB_MOVE, EYE_LASERS_MOVE,
    INCREASING_INTENSITY_MOVE, STRONG_TACKLE_MOVE, TACKLE_2_MOVE, BEAM_MOVE,
    TACKLE_3_MOVE, TACKLE_4_MOVE, PUPPET_STRINGS_MOVE, YOU_ARE_MINE_MOVE,
    BURN_BRIGHT_FOR_ME_MOVE, OFF_WITH_YOUR_HEAD_MOVE, EXECUTION_MOVE, ENRAGE_MOVE
};
enum ExtraField {
    X_PENDING=STATE_SIZE, X_MIND_ROT, X_SLOTH, X_WASTE, X_DISINTEGRATION, X_CURSES,
    X_PLAYER_WEAK, X_FRAIL, X_ARTIFACT, X_HIVE, X_PLATING, X_CHARGED, X_WITHER,
    X_PRESENCE, X_PUNCTURES, X_TENDER, X_CHAINS, X_BOUND, X_USED_BOUND,
    X_BOUND_COUNT, X_BOUND_RESERVED
};

// Additional state is per lane even when several enemies share one monster type.
// Each five-word row is indexed by the permanent combat slot, not a compacted rank.
enum FxState {
    FX_REPEATS=STATE_SIZE+42, FX_ART=STATE_SIZE+47, FX_EXTRA=STATE_SIZE+52,
    FX_SLEEP=STATE_SIZE+57, FX_VIGOR, FX_STEAM, X_SANDPIT, FX_PRESSURE,
    FX_DEX_LOST, FX_TANGLED, FX_CURL, FX_RECENT_HIT, FX_ERUPTION, FX_HARDENED,
    FX_CURRENT_CARD, FX_PLAYED_TYPE, FX_ATTACKED, FX_COUNT,
    FX_LAST=STATE_SIZE+72, FX_STATUS=STATE_SIZE+77, FX_AGE=STATE_SIZE+82,
    FX_STACK=STATE_SIZE+87, FX_FACING=STATE_SIZE+92, FX_UNBLOCKED, FX_RESPAWN,
    FX_STOLEN, FX_SPAWN_RNG=STATE_SIZE+140, FX_SPAWN_RNG_HI=STATE_SIZE+144,
    FX_SPEC=STATE_SIZE+148, FX_HEX, FX_SMOG, FX_SMOG_USED, FX_UNDAMPEN, FX_ART6, FX_STATUS6,
    FX_REPLACED, FX_INDEX, FX_CYCLE, FX_LAST_HIT, FX_ESCAPE_GOLD=1314,
    FX_DAMPEN_DAGGER=747
};
static_assert(FX_DAMPEN_DAGGER+DAGGER_MAX<=768,"Dampen dagger slots");

D int fx_slot(int e) { return e==E0?0:e==E1?1:2+(e-STATE_SIZE-96)/11; }
D int fx_first(int kind) { return fx_units[kind-20].first; }
D int fx_active_move(Battle& b, int e) {
    int saved=b[1304+fx_slot(e)];
    return saved && b[e+MOVE]==STUNNED ? saved-1 : b[e+MOVE];
}
D bool fx_can_stun(Battle& b, int e) {
    int m=b[e+MOVE];
    if (m==STUNNED) return false;
    if (b[ENCOUNTER]>=20 && m>=FX_MOVE_BASE) {
        int k=b[e+KIND];
        if ((k==M_WaterfallGiant && m==fx_first(k)+6) ||
            (k==M_TerrorEel && m==fx_first(k)+2) ||
            (k==M_ThievingHopper && m==fx_first(k)+5) ||
            (k==M_CorpseSlug && m==fx_first(k)+3) ||
            (k==M_LagavulinMatriarch && m==fx_first(k)+5) ||
            (k==M_SlumberingBeetle && m==fx_first(k)+2) ||
            (k==M_TestSubject && m==fx_first(k)+2) ||
            (k==M_DecimillipedeSegment && (m==fx_first(k)+3 || m==fx_first(k)+4)) ||
            ((k==M_Parafright || k==M_EyeWithTeeth) && m==fx_first(k)+1))
            return false;
    }
    return true;
}
// Combat IDs stay in their original CUDA slots. The reference visits newly
// summoned units in EncounterDefinition.Slots order during attacks and AI.
D int fx_order(Battle& b,int rank,int actors) {
    switch(b[ENCOUNTER]) {
        case E_Fogmog: case E_TheObscuraNormal: case E_LivingFogNormal: return (rank+1)%actors;
        // Surprise creates Fat first, then adds Sneaky before Fat.
        case E_GremlinMercNormal: case E_OvicopterNormal: return actors-1-rank;
        case E_FabricatorNormal: return rank<min(2,actors-1)?rank+1:rank==min(2,actors-1)?0:rank;
        case E_TwoTailedRatsNormal: return rank<actors-3?actors-1-rank:rank-(actors-3);
        default:return rank;
    }
}
D bool ext_playable(Battle& b, int card) {
    return !b[FX_SMOG_USED] || played_kind(card)!=2;
}
D void final_apply_stun(Battle&,int);
D bool ext_target(Battle& b, int e) { return b[e+LIFE]>0; }
D bool fatal_allowed(Battle& b,int e) {
    int k=b[e+KIND];
    if(k==M_DecimillipedeSegment) {
        for(int j=0;j<3;++j)if(enemy_slot(j)!=e && b[enemy_slot(j)])return false;
    }
    // MinionPower and ReattachPower veto Fatal. Revival alone does not.
    return k!=M_TorchHeadAmalgam && k!=M_KinFollower && k!=M_EyeWithTeeth &&
        k!=M_Parafright && k!=M_ToughEgg && k!=M_GasBomb && k!=M_Guardbot &&
        k!=M_Noisebot && k!=M_Stabbot && k!=M_Zapbot;
}
D bool ext_preserve_dead(Battle& b,int e) {
    int kind=b[e+KIND];
    return kind==M_EyeWithTeeth || kind==M_Parafright ||
        kind==M_DecimillipedeSegment || (kind==M_TestSubject && b[FX_RESPAWN]<2);
}
D bool ext_finished(Battle& b) {
    if (b[ENCOUNTER]==E_TestSubjectBoss && b[FX_RESPAWN]<2) return false;
    if (b[ENCOUNTER]==E_TheKin) return !b[enemy_slot(2)+LIFE];
    if (b[ENCOUNTER]==E_Fogmog || b[ENCOUNTER]==E_TheObscuraNormal ||
        b[ENCOUNTER]==E_FabricatorNormal || b[ENCOUNTER]==E_OvicopterNormal ||
        b[ENCOUNTER]==E_LivingFogNormal) return !b[E0];
    for (int j=0;j<b[FX_COUNT];++j) if (b[enemy_slot(j)+LIFE]) return false;
    return true;
}
D bool fx_blocked(Battle& b,int effect,int amount) {
#ifdef NATIVE_INVENTORY
    return inv_debuff(b,effect,amount);
#else
    return false;
#endif
}
D void fx_apply(Battle& b,int effect,int amount) {
    if (fx_blocked(b,effect,amount)) return;
    switch(effect) {
        case 0: b[X_PLAYER_WEAK]+=amount; break;
        case 1: b[VULN]+=amount; break;
        case 2: b[X_FRAIL]+=amount; break;
        case 3: b[STR]-=amount; break;
        case 4:
#ifdef NATIVE_INVENTORY
            inv_dex(b,-amount);
#else
            b[FX_DEX_LOST]+=amount;
#endif
            break;
    }
}
D int ext_cap_loss(Battle& b,int e,int loss,bool unpowered) {
    int kind=b[e+KIND];
    if(kind==M_Exoskeleton) loss=min(loss,9);
    if((kind==M_Inklet || kind==M_Vantom) && loss>0 && b[FX_STATUS+fx_slot(e)]) {
        --b[FX_STATUS+fx_slot(e)]; loss=1;
    }
    if(kind==M_SkulkingColony) {
        loss=min(positive(20-b[FX_HARDENED]),loss);
    }
    if(kind==M_SoulFysh && b[FX_STATUS]) loss=min(1,loss);
    if(kind==M_TestSubject && b[FX_STATUS]) loss=min(loss,1);
    b[FX_RECENT_HIT]=loss;
    return loss;
}
D void ext_track_loss(Battle& b,int e,int loss) {
    // AfterDamageReceived observes the final HP loss, including The Boot.
    if(b[e+KIND]==M_SkulkingColony)b[FX_HARDENED]+=min(loss,b[e+LIFE]);
}
D int ext_cost(Battle& b,int card,int raw) {
    int t=type(card);
    if (b[FX_TANGLED] && card_index[t].cost!=-2 && played_kind(card)==1) return raw+1;
    return raw;
}

D int inv_incoming_cap(Battle&,int);
D void ext_hurt(Battle& b, int damage, bool powered=false) {
#ifdef NATIVE_INVENTORY
    damage=inv_incoming_cap(b,damage);
#endif
    int loss=positive(damage-b[BLOCK]);
    // Loss callbacks may immediately grant new block (Puzzle -> Abacus).
    b[BLOCK]=positive(b[BLOCK]-damage);
#ifdef NATIVE_HEROES
    if (powered) loss=hero_absorb(b,loss);
#endif
#ifdef NATIVE_INVENTORY
    inv_self_loss(b,loss,true);
#else
    b[HP]=positive(b[HP]-loss);
#endif
}

D int ext_damage(Battle& b, int e, int base) {
#ifdef NATIVE_RED
    long long scale=(long long)(b[e+EXPOSED]?red_vulnerable(b):100)*(b[X_PLAYER_WEAK]?3:4);
    long long denom=800;
#else
    long long scale=(long long)(b[e+EXPOSED]?3:2)*(b[X_PLAYER_WEAK]?3:4);
    long long denom=16;
#endif
    if (fx_active_move(b,e)!=VERDICT && !(b[e+KIND]==M_ThievingHopper && b[FX_STATUS])) scale*=2; // Soar lasts until the verdict is executed.
    int amount=positive(base+b[STR]);
#ifdef NATIVE_SPECIAL
    return special_damage(b,e,amount,scale,denom);
#else
    return int(amount*scale/denom);
#endif
}
D int ext_block(Battle& b, int raw) {
    return positive(raw)*(b[X_FRAIL]?3:4)/4;
}
D void ext_before(Battle& b, int e) {
    int saved=b[1304+fx_slot(e)];
    int active=saved && b[e+MOVE]==STUNNED?saved-1:b[e+MOVE];
    int spikes=active==SPIKE_EXPLOSION_MOVE ? 5 :
        (b[e+KIND]==M_Toadpole && active==fx_first(M_Toadpole)+1 ? 2:0);
    if(!spikes) return;
#ifdef NATIVE_HEROES
    if (b[STATE_SIZE+31]) {
        // A thorns hit directly targeting Osty shares the player's block,
        // but cannot spill excess damage over to the player.
        int pet_loss=min(b[STATE_SIZE+23],positive(spikes-b[BLOCK]));
        b[STATE_SIZE+23]-=pet_loss;
#ifdef NATIVE_NECRO
        if(pet_loss)necro_pet_loss(b,pet_loss);
#endif
        b[BLOCK]=positive(b[BLOCK]-spikes);
        return;
    }
#endif
    ext_hurt(b,spikes);
}
D bool ext_stunned_after_attack(Battle& b,int e) {
    return b[e+MOVE]==STUNNED ||
        (b[e+KIND]==M_ThievingHopper && b[e+MOVE]==fx_first(M_ThievingHopper)+5);
}
D void ext_debuff(Battle& b, int e, int vuln, int weak) {
    // Uppercut applies Weak before Vulnerable. Artifact blocks each application
    // as a whole, irrespective of how many stacks the card would add.
    if (!b[e+LIFE]) return;
    int j=fx_slot(e);
    int& artifact=b[ENCOUNTER]>=20?b[j==5?FX_ART6:FX_ART+j]:b[X_ARTIFACT];
    if (weak) {
        if (artifact) --artifact;
        else {b[e+WEAK]+=inv_debuff_value(b,weak);nc_debuff_applied(b,e);}
    }
    if (vuln && b[e]) {
        if (artifact) --artifact;
        else {
            b[e+EXPOSED]+=inv_debuff_value(b,vuln);
            nc_debuff_applied(b,e);
            if(b[780] && !b.dead())b.draw(b[780]);
        }
    }
}

struct Extension {
    Battle b;

    D void table_monster(int j, int kind, Rng& niche) {
        auto u=fx_units[kind-20];
        int lo=b.tough()?u.high:u.hp, count=b.tough()?u.highCount:u.count;
        // The native HP roll excludes max HP values already on that side.
        unsigned used=0;
        for (int p=0;p<b[FX_COUNT];++p) {
            if (!b[enemy_slot(p)] || p==j) continue;
            // SurprisePower creates Fat without registering it, then adds
            // Sneaky. Neither HP roll can exclude the other's maximum.
            if (kind==M_SneakyGremlin && b[enemy_slot(p)+KIND]==M_FatGremlin)continue;
            int delta=b[enemy_slot(p)+MAX_HP]-lo;
            if (delta>=0 && delta<count) used|=1u<<delta;
        }
        int avail=count-__popc(used);
        int choices=avail>0?avail:count, v;
        if(b.inv && (b[ENCOUNTER]==E_PunchOffEvent || b[ENCOUNTER]==E_MysteriousKnightEvent) &&
           b.inv[PREPARED_ENC*b.n]==b[ENCOUNTER] && j<2) {
            int at=PREPARED_HP+2*j;
            u64 sample=unsigned(b.inv[at*b.n])|(u64(unsigned(b.inv[(at+1)*b.n]))<<32);
            v=int(double(sample>>11)*0x1p-53*choices);
            if(j+1==b[FX_COUNT])b.inv[PREPARED_ENC*b.n]=0;
        } else v=niche.index(choices);
        if(avail>0) for (int bit=0;bit<count && bit<=v;++bit) if ((used>>bit)&1u) ++v;
        int e=enemy_slot(j);
        for (int k=0;k<11;++k) b[e+k]=0;
        b[e+LIFE]=b[e+MAX_HP]=lo+v;
        b[e+KIND]=kind; b[e+MOVE]=u.first;
    }

    D void save_spawn_rng(Rng& v) {
        u64 words[4]={v.a,v.b,v.c,v.d};
        #pragma unroll
        for(int i=0;i<4;++i) {
            b[FX_SPAWN_RNG+i]=int(words[i]); b[FX_SPAWN_RNG_HI+i]=int(words[i]>>32);
            // R_RNG + 8 * R_NICHE in Route. Summons and hatches also consume
            // this run stream, not just the initial encounter.
            if (b.inv) {
                b.inv[(568+2*i)*b.n]=int(words[i]);
                b.inv[(569+2*i)*b.n]=int(words[i]>>32);
            }
        }
    }
    D void summon(int j,int kind) {
#ifdef NATIVE_INVENTORY
        if(b.inv)clear_summon_status(b,j);
#endif
        u64 words[4];
        #pragma unroll
        for(int i=0;i<4;++i)
            words[i]=unsigned(b[FX_SPAWN_RNG+i])|(u64(unsigned(b[FX_SPAWN_RNG_HI+i]))<<32);
        Rng v{words[0],words[1],words[2],words[3]};
        table_monster(j,kind,v);
        if(b.inv)inv_summon(b,enemy_slot(j));
        if(b.inv && b.inv[1031ULL*b.n])b[enemy_slot(j)]=1;
        b[FX_COUNT]=max(b[FX_COUNT],j+1);
        b[FX_REPLACED]|=1<<j;
        save_spawn_rng(v);
    }
    D int alive_count() {
        int n=0;
        for(int i=0;i<b[FX_COUNT];++i) n+=b[enemy_slot(i)]>0;
        return n;
    }
    D int empty(int first,int limit) {
        for(int j=first;j<limit;++j) if(!b[enemy_slot(j)]) return j;
        return -1;
    }
    D int niche_int(int count) {
        u64 words[4];
        for(int i=0;i<4;++i)
            words[i]=unsigned(b[FX_SPAWN_RNG+i])|(u64(unsigned(b[FX_SPAWN_RNG_HI+i]))<<32);
        Rng v{words[0],words[1],words[2],words[3]};
        int result=v.index(count);
        save_spawn_rng(v);
        return result;
    }
    D int ai_int(int count) {
        Rng ai; ai.load(b.rng+5*b.n,b.n);
        int i=ai.index(count);
        ai.save(b.rng+5*b.n,b.n);
        return i;
    }
    D void fabricate(int base) {
        int j=empty(1,5);
        if(j<0) return;
        int last=b[FX_LAST];
        bool avoid=last==base||last==base+1;
        int chosen=base+ai_int(avoid?1:2)+(last==base);
        b[FX_LAST]=chosen;
        summon(j,chosen);
        // High Voltage fires at the end of the summoning side even though
        // the new Zapbot did not execute an attack on that side.
        if (chosen==M_Zapbot) b[enemy_slot(j)+POWER]+=2;
    }
    D void dampen(bool restore) {
        b[DAMPEN_ACTIVE]=!restore;
        // Bit 29 records exactly which in-combat copies lost an upgrade.
        for (int p=0;p<4;++p) {
            int start=p==0?HAND:p==1?DRAW+b[TOP]:p==2?DISCARD:EXHAUST;
            for(int i=0;i<b[NH+p];++i) {
                int& c=b[start+i];
                if(!restore && type(c)==N_DingyDagger) {
                    int lvl=dagger_level(c);
                    if(!lvl)continue;
                    int rt=raw_type(c), h=rt>=DAGGER_HANDLES?rt-DAGGER_HANDLES+1:0;
                    if(!h) {
                        unsigned used=0;
                        for(int q=0;q<4;++q) {
                            int qstart=q==0?HAND:q==1?DRAW+b[TOP]:q==2?DISCARD:EXHAUST;
                            for(int k=0;k<b[NH+q];++k) {
                                int rtk=raw_type(b[qstart+k]);
                                if(rtk>=DAGGER_HANDLES) used|=1u<<(rtk-DAGGER_HANDLES);
                            }
                        }
                        for(int k=0;k<DAGGER_MAX;++k) if(!(used&(1u<<k))) { h=k+1; break; }
                        if(!h) { b[X_CAPACITY]=10000+__LINE__; continue; }
                        c=(c&~2047)|(2*(DAGGER_HANDLES+h-1)+1+upgraded(c));
                    }
                    b[FX_DAMPEN_DAGGER+h-1]=lvl;
                    c=((c&~(255<<16))-upgraded(c))|(1<<29);
                } else if(!restore && upgraded(c)) c=(c-1)|(1<<29);
                else if(restore && (c&(1<<29))) {
                    c&=~(1<<29);
                    if(type(c)==N_DingyDagger) {
                        int rt=raw_type(c), h=rt>=DAGGER_HANDLES?rt-DAGGER_HANDLES+1:0;
                        int lvl=h?b[FX_DAMPEN_DAGGER+h-1]:1;
                        if(h)b[FX_DAMPEN_DAGGER+h-1]=0;
                        for(int k=0;k<lvl;++k)level_up(c);
                    } else c+=1-upgraded(c);
                }
            }
        }
    }
    D int steal_priority(int card) {
        int t=type(card), grade=card_grade(t);
        // ThievingHopper.Priority uses the combat card, including Imbued.
        if(card_kind(t)==2 && ((card>>11)&15)==6) return 3;
        switch(t) {
            case N_Abundance:case N_Apotheosis:case N_Apparition:case N_BiasedCognition:
            case N_Break:case N_BrightestFlame:case N_Corruption:case N_DivineShot:
            case N_ForbiddenGrimoire:case N_LostLute:case N_Maul:case N_NeowsFury:
            case N_Protector:case N_Quadcast:case N_Relax:case N_Suppress:
            case N_Whistle:case N_Wish:case N_WraithForm:return 3;
            case StrikeIronclad:case DefendIronclad:case N_Bash:case N_Survivor:
            case N_Neutralize:case N_Zap:case N_Dualcast:case N_Venerate:
            case N_FallingStar:case N_Bodyguard:case H_Unleash:case H_FoolishShot:return 2;
            default:break;
        }
        return grade==1?0:card_kind(t)>=1 && card_kind(t)<=3?1:4;
    }
    D void steal_card() {
        if (!b.inv) return;
        // R_COMBAT_CARD_SELECTION: the player-independent run stream.
        const int offset=512+8*13;
        int& size=b.inv[7*b.n];
        auto persistent=[&](int j)->int& {return b.inv[u64(j<32?32+j:1088+j)*b.n];};
        auto pos=[&](int n) { return n<b[ND]?DRAW+b[TOP]+n:DISCARD+n-b[ND]; };
        auto origin=[&](int card) {
            int t=type(card);
            if(t==N_Dowsing || t==N_ByrdonisEgg || t==N_LanternKey || t==N_SpoilsMap) return -1;
            int ordinal=replay_handle(card);
            if(!ordinal) return -1; // generated without a persistent DeckVersion
            for(int i=0;i<size;++i)
                if(type(persistent(i))==t && !--ordinal)return i;
            return -1;
        };
        int count=0, best=5;
        for(int j=0;j<b[ND]+b[NS];++j) {
            int c=b[pos(j)];
            if(origin(c)<0)continue;
            int p=steal_priority(c);
            if(p<best) {best=p;count=0;}
            if(p==best) ++count;
        }
        if(!count) return;
        u64 words[4];
        for(int i=0;i<4;++i) {
            int k=offset+2*i;
            words[i]=unsigned(b.inv[k*b.n])|(u64(unsigned(b.inv[(k+1)*b.n]))<<32);
        }
        Rng g{words[0],words[1],words[2],words[3]};
        int choice=g.index(count);
        u64 next[4]={g.a,g.b,g.c,g.d};
        for(int i=0;i<4;++i) {
            int k=offset+2*i;
            b.inv[k*b.n]=int(next[i]); b.inv[(k+1)*b.n]=int(next[i]>>32);
        }
        for(int j=0;j<b[ND]+b[NS];++j) {
            int card=b[pos(j)];
            if(steal_priority(card)!=best) continue;
            int i=origin(card);
            if(i<0 || choice-->0) continue;
            b[FX_STOLEN]=persistent(i);
            for(++i;i<size;++i) persistent(i-1)=persistent(i);
            persistent(--size)=0;
            int limit=j<b[ND]?b[ND]:b[ND]+b[NS];
            for(int p=j+1;p<limit;++p) b[pos(p-1)]=b[pos(p)];
            --b[j<b[ND]?ND:NS];
            return;
        }
    }
    D void rat_rolls(unsigned stunned_mask=0) {
        int start=fx_first(M_TwoTailedRat);
        bool available=alive_count()<5 && b[FX_RESPAWN]<3;
        for(int rank=4;rank>=0;--rank) {
            int j=fx_order(b,4-rank,5), e=enemy_slot(j);
            if(!b[e] || (stunned_mask&(1u<<j))) continue;
            int previous=b[e+MOVE]-start;
            bool can=available && b[FX_AGE+j]>=2;
            for(int a=0;a<5;++a) {
                int mate=enemy_slot(a);
                if(a!=j && b[mate] && b[mate+MOVE]==start+3) can=false;
            }
            float base=can?1.f/12.f:1.f;
            float a=(previous!=0)*base, c=(previous!=1)*base;
            float d=(previous!=2 && !b[FX_REPEATS+j])*base;
            float call=(can&&!b[FX_STACK+j])?.75f:0.f;
            Rng ai; ai.load(b.rng+5*b.n,b.n);
            float v=float(ai.uniform()*float(double(a)+c+d+call));
            ai.save(b.rng+5*b.n,b.n);
            b[e+MOVE]=start+(v<=a?0:v-a<=c?1:v-a-c<=d?2:3);
        }
    }
    D void revive_action(int e) {
        int k=b[e+KIND];
        if (k==M_TestSubject && b[FX_RESPAWN]<2) {
            b[FX_RESPAWN]++;
            bool last=b[FX_RESPAWN]==2;
            b[e+LIFE]=b[e+MAX_HP]=last?(b.tough()?313:300):(b.tough()?212:200);
            b[e+MOVE]=fx_first(k)+(last?4:3);
            b[FX_STATUS]=last;
        } else if(k==M_DecimillipedeSegment && !b.dead()) {
            if(b[e+MOVE]==fx_first(k)+3) b[e+MOVE]++;
            else {
                // Reattach heals now. Roll the next intent only if the
                // segment survives the rest of this enemy side.
                b[e+LIFE]=25;
            }
        } else if(k==M_EyeWithTeeth || k==M_Parafright) {
            if(b[e+MOVE]==STUNNED) {
                int j=fx_slot(e), next=b[1304+j];
                b[1304+j]=0;
                b[e+MOVE]=next?next-1:fx_first(k);
            } else if(b[e+MOVE]==fx_first(k)+1) {
                b[e+LIFE]=b[e+MAX_HP]; b[e+MOVE]=fx_first(k);
            } else if(k==M_EyeWithTeeth) {
                status_cards(Dazed,3);
            }
        }
    }
    D void spawn_table(int enc, Rng& niche) {
        auto f=fx_fights[enc];
        int kinds[5]={};
        for(int i=0;i<f.count;++i) kinds[i]=f.roster[i];
        int n=f.count, first=0;
        Rng set;
        if (fx_hashes[enc]) {
            u64 root=unsigned(b[FX_INDEX])|(u64(unsigned(b[FX_CYCLE]))<<32);
            set.init(seed_hash(root)+(b.inv?b.inv[4*b.n]:0)+fx_hashes[enc]);
        }
        switch(enc) {
            case E_TwoTailedRatsNormal:
            case E_DecimillipedeElite: case E_ScrollsOfBitingNormal: case E_ScrollsOfBitingWeak:
            case E_CorpseSlugsWeak: case E_CorpseSlugsNormal: first=set.index(3); break;
            case E_SlimesWeak:
                kinds[0]=M_LeafSlimeS+set.index(2); set.next();
                kinds[1]=M_LeafSlimeM+set.index(2);
                kinds[2]=kinds[0]==M_LeafSlimeS?M_TwigSlimeS:M_LeafSlimeS; break;
            case E_SlimesNormal:
                if(set.index(2)) {kinds[2]=M_TwigSlimeS; kinds[3]=M_LeafSlimeS;}
                break;
            case E_FlyconidNormal: kinds[0]=M_LeafSlimeM+set.index(2); break;
            case E_SlitheringStrangler:
                first=set.index(3);
                if(first==1) kinds[0]=M_LeafSlimeM+set.index(2);
                if(first==2) {
                    kinds[0]=M_LeafSlimeS+set.index(2);
                    kinds[1]=M_LeafSlimeS+set.index(2);
                    kinds[2]=M_SlitheringStrangler; n=3;
                }
                break;
            case E_RubyRaiders: {
                unsigned candidates=31;
                for(int j=0;j<3;++j) {
                    int rank=set.index(5-j);
                    unsigned remaining=candidates;
                    for(int r=0;r<rank && r<5;++r) remaining&=remaining-1;
                    int pick=__ffs(remaining)-1;
                    candidates&=~(1u<<pick);
                    kinds[j]=M_AxeRubyRaider+pick;
                }
                break;
            }
            case E_BowlbugsWeak: kinds[1]=set.index(2)?M_BowlbugNectar:M_BowlbugEgg; break;
            case E_BowlbugsNormal:
                first=set.index(3);
                kinds[1]=M_BowlbugEgg+first;
                kinds[2]=M_BowlbugEgg+set.index(2);
                if(kinds[2]>=kinds[1]) ++kinds[2];
                break;
        }
        b[FX_COUNT]=n;
        for(int j=0;j<n;++j) {
            int k=kinds[j], e=enemy_slot(j);
            table_monster(j,k,niche);
            int& m=b[e+MOVE];
            switch(k) {
                case M_TwoTailedRat: m+=(first+j)%3; break;
                case M_Wriggler: m+=1+j%2; break; // event slots wriggler1..wriggler4
                case M_BattleFriendV1: case M_BattleFriendV2: case M_BattleFriendV3:
                    b[FX_STATUS+j]=3;
                    if(b.inv)b.inv[941*b.n]=0;
                    break;
                case M_MysteriousKnight:
                    b[e+SHIELD]=b[X_PLATING]=6;
                    b[e+POWER]=6; m+=2; break;
                case M_FlailKnight: m+=2; break;
                case M_Fabricator: m+=roll(2)>1.f; break;
                case M_KinFollower: if(!j) m+=2; break;
                case M_SlumberingBeetle: b[FX_SLEEP]=3; b[e+SHIELD]=b[FX_STATUS+j]=b.tough()?18:15; break;
                case M_Crusher: b[FX_FACING]=1; break;
                case M_ScrollOfBiting: if(j==3) { m+=2; break; }
                case M_DecimillipedeSegment:
                case M_CorpseSlug: m+=(first+j)%3; break;
                case M_PhantasmalGardener: m+=j==0?2:j==3?3:j-1; break;
                case M_LeafSlimeS: m+=roll(2)>1.f; break;
                case M_Flyconid: m+=1+(roll(2)>1.f); break;
                case M_Inklet: m+=(j==1?2:0); b[FX_STATUS+j]=1; break;
                case M_Vantom: b[FX_STATUS+j]=8+b.tough(); break;
                case M_Myte: if(j==1) m+=2; break;
                case M_Exoskeleton: m+=j==3?(roll(2)>1.f):j; break;
                case M_InfestedPrism: b[FX_STATUS+j]=2+b.hard(); break;
                case M_Toadpole: if(j==1) m+=2; break;
                case M_Chomper: if(j==1) ++m; b[FX_ART+j]=2; break;
                // GainBlock during AfterAddedToRoom returns zero before
                // IsInProgress. The Artifact hook is allowed in that window.
                case M_CubexConstruct: b[FX_ART+j]=1; break;
                case M_PunchConstruct:
                    b[FX_ART+j]=1;
                    if(enc==E_PunchOffEvent) {
                        m+=j==0; b[e+LIFE]-=2+set.index(8);
                    }
                    break;
                case M_MechaKnight: b[FX_ART+j]=3; break;
                case M_SewerClam: b[e+SHIELD]=b[X_PLATING]=8+b.tough(); break;
                case M_LagavulinMatriarch:
                    b[e+SHIELD]=b[X_PLATING]=12; b[FX_SLEEP]=3; break;
                case M_LouseProgenitor: b[FX_CURL]=b.tough()?18:14; break;
                case M_TerrorEel: b[FX_STATUS+j]=b.tough()?75:70; break;
            }
        }
        if(enc==E_DecimillipedeElite) {
            int lo=b.tough()?46:40;
            for(int i=0;i<3;++i) {
                int e=enemy_slot(i), v=b[e+MAX_HP];
                v+=v&1;
                for(int trial=0;trial<4;++trial) {
                    if(v!=b[enemy_slot((i+1)%3)+MAX_HP] && v!=b[enemy_slot((i+2)%3)+MAX_HP]) break;
                    v=(v<lo+6)?v+2:lo;
                }
                b[e+MAX_HP]=b[e+LIFE]=v;
            }
        }
        save_spawn_rng(niche);
    }

    D void status_cards(int t, int count, int pile=DISCARD, bool random=false) {
        for (int k=0;k<count && capacity();++k) {
            int code=2*t+1;
            if (random) random_insert(pile,pile==DRAW?ND:NS,code);
            else if (pile==HAND && b[NH]<10) b[HAND+b[NH]++]=code;
            else b[DISCARD+b[NS]++]=code;
        }
    }

    // RollMove belongs to the next player side, not to the hit. For
    // multi-actor encounters keep each performed move until ALL attacks
    // and side-end death hooks have finished. A lethal side has no rolls.
    D void roll_group_intents(unsigned pending) {
        if(!pending)return;
        for(int rank=0;rank<b[FX_COUNT];++rank) {
            int j=fx_order(b,rank,b[FX_COUNT]),e=enemy_slot(j);
            int index=int((pending>>(4*j))&15)-1;
            if(index<0 || !b[e] || (b[FX_REPLACED]&(1<<j)) || !fx_can_stun(b,e))continue;
            int kind=b[e+KIND],start=fx_first(kind);
            int& m=b[e+MOVE];
            switch(kind) {
                case M_Fabricator:
                    m=start+(alive_count()<4?int(roll(2)>1.f):2);break;
                case M_Ovicopter:if(index==2 && alive_count()>3)m=start+3;break;
                case M_FlailKnight: {
                    int a=index!=0,f=index!=1 || !b[FX_REPEATS+j],r=index!=2 || !b[FX_REPEATS+j];
                    float pick=roll(a+f+r);
                    int next=pick<=a?0:pick<=a+f?1:2;
                    b[FX_REPEATS+j]=next==index;m=start+next;break;
                }
                case M_SpectralKnight: {
                    int slash=index!=1 || !b[FX_REPEATS+j];
                    int next=1+(roll(slash+(index!=2))>slash);
                    b[FX_REPEATS+j]=index==next;m=start+next;break;
                }
                case M_TwigSlimeM: {
                    int attack=!(index==1&&b[FX_REPEATS+j]);
                    bool next=roll(attack+(index==1))<=attack;
                    m=start+int(next);b[FX_REPEATS+j]=next && index==1;break;
                }
                case M_Flyconid: {
                    unsigned recent=(unsigned(b[FX_LAST+j])<<2)|(index+1);
                    int a=(index!=0 && ((recent>>2)&3)!=1 && ((recent>>4)&3)!=1);
                    int f=(index!=1 && ((recent>>2)&3)!=2);
                    float pick=roll(a+f+(index!=2));
                    m=start+(pick<=a?0:pick<=a+f?1:2);
                    b[FX_LAST+j]=int(recent&15);
                    break;
                }
                case M_LeafSlimeS:m=start+(roll(1)>index);break;
                case M_Exoskeleton:m=start+(roll(1+(index!=0))>(index!=0));break;
                case M_SlitheringStrangler:case M_Inklet:m=start+1+(roll(2)>1.f);break;
                case M_ScrollOfBiting:{
                    int second=roll(2-int(b[FX_REPEATS+j]))>1.f;
                    b[FX_REPEATS+j]=second; m=start+second;break;
                }
            }
        }
    }
    D void table_action(int e, int hp_before, unsigned& pending, bool skip_ai_roll=false) {
        int j=fx_slot(e), kind=b[e+KIND], start=fx_first(kind), index=b[e+MOVE]-start;
        auto defer=[&](){pending|=unsigned(index+1)<<(4*j);};
        auto row=fx_moves[b[e+MOVE]-FX_MOVE_BASE];
        int& m=b[e+MOVE]; int& str=b[e+POWER];
        int& status=b[j==5?FX_STATUS6:FX_STATUS+j]; int h=b.hard();
        // The reference rolls intents at player turn start. A monster killed
        // by Doom at enemy side end still attacks but consumes no move RNG.
        auto next_roll=[&](int weights) {
            if(skip_ai_roll) return 0.f;
#ifdef NATIVE_INVENTORY
            if(b.inv && inv_dies_before_intent(b,j)) return 0.f;
#endif
            return roll(weights);
        };
        str+=h?row.highStrength:row.strength;
        b[e+SHIELD]+=b.tough()?row.highBlock:row.block;
        m=row.next;
        switch(kind) {
            case M_Axebot:
                if(index==0) { fx_apply(b,0,2); fx_apply(b,2,2); }
                if(index==2) { str+=(3+h)*j; b[e+SHIELD]+=10+5*h; }
                break;
            case M_FakeMerchantMonster: {
                if(index==2) fx_apply(b,2,1);
                status=index==3?3:positive(status-1);
                int a=index!=0, coins=index!=1, relic=index!=2;
                int rage=index!=2 && !status;
                float pick=next_roll(a+coins+relic+rage);
                m=start+(pick<=a?0:pick<=a+coins?1:pick<=a+coins+relic?2:3);
                break;
            }
            case M_FlailKnight:defer();break;
            case M_MysteriousKnight: {
                if(fx_round_number(b)>1 && b[X_PLATING])--b[X_PLATING];
                b[e+SHIELD]+=b[X_PLATING];
                int a=index!=0,f=(index!=1 || !b[FX_REPEATS+j]),r=(index!=2 || !b[FX_REPEATS+j]);
                float pick=next_roll(a+f+r);
                int next=pick<=a?0:pick<=a+f?1:2;
                b[FX_REPEATS+j]=next==index; m=start+next;
                break;
            }
            case M_SpectralKnight:
                if(index==0) b[FX_HEX]=!fx_blocked(b,5,2);
                else defer();
                break;
            case M_MagiKnight: if(index==1 && !fx_blocked(b,5,1)) dampen(false); break;
            case M_LivingFog:
                if(!index) b[FX_SMOG]=!fx_blocked(b,5,1);
                break;
            case M_GasBomb:
                b[e]=0;
#ifdef NATIVE_HEROES
                hero_after_hit(b,e,true);
#endif
#ifdef NATIVE_NECRO
                necro_death(b);
#endif
#ifdef NATIVE_INVENTORY
                inv_on_death(b);
#endif
                for(int i=0;i<11;++i) b[e+i]=0;
                break;
            case M_Ovicopter:
                if(!index) for(int k=0;k<3;++k) {
                    int slot=empty(1,6); if(slot<0) break;
                    summon(slot,M_ToughEgg);
                }
                if(index==2) {
                    fx_apply(b,1,2);
                    defer();
                }
                break;
            case M_ToughEgg:
                if(!index) {
                    // Hatch removes powers other than Minion and Impaled.
                    if(b.inv)clear_summon_status(b,j);
                    b[e+LIFE]=b[e+MAX_HP]=19+b.tough()+niche_int(4);
                    b[e+EXPOSED]=b[e+WEAK]=b[e+POWER]=0;
                }
                break;
            case M_Fabricator:
                if(!index) fabricate(M_Guardbot);
                if(index<2) fabricate(M_Zapbot);
                defer();
                break;
            case M_Guardbot: if(b[E0]) b[E0+SHIELD]+=15; break;
            case M_Noisebot: status_cards(Dazed,1); status_cards(Dazed,1,DRAW,true); break;
            case M_Stabbot: fx_apply(b,2,1); break;
            case M_GremlinMerc:
                if(b.inv) {
                    int& gold=b.inv[2*b.n], loss=min(20,gold);
                    gold-=loss; b[FX_STOLEN]+=loss;
                }
                if(index==1) fx_apply(b,0,2);
                break;
            case M_FatGremlin:
                if(index==1) {
                    b[FX_ESCAPE_GOLD]=b[FX_STOLEN]?1:2;
                    b[e+LIFE]=0;
#ifdef NATIVE_HEROES
                    hero_after_hit(b,e,true);
#endif
                    for(int k=0;k<11;++k)b[e+k]=0;
                }
                break;
            case M_ThievingHopper:
                if(index==1) status=5;
                if(index==4) {
                    b[e+LIFE]=0;b[FX_ESCAPE_GOLD]=1;
#ifdef NATIVE_HEROES
                    hero_after_hit(b,e,true);
#endif
                }
                if(index==5) m=b[FX_LAST];
                break;
            case M_TwoTailedRat:
                if(index==2) fx_apply(b,2,1);
                b[FX_REPEATS+j]=index==2?3:positive(b[FX_REPEATS+j]-1);
                if(index==3) {
                    b[FX_STACK+j]=1;
                    for(int rank=0;rank<5;++rank) {
                        int slot=fx_order(b,4-rank,5);
                        if(!b[enemy_slot(slot)]) {
                            summon(slot,M_TwoTailedRat);
                            b[FX_STACK+slot]=b[FX_AGE+slot]=b[FX_REPEATS+slot]=0;
                            b[enemy_slot(slot)+MOVE]=0;
                            ++b[FX_RESPAWN]; break;
                        }
                    }
                } else ++b[FX_AGE+j];
                m=start+index; // All five choices roll together at the next player turn.
                break;
            case M_KinPriest: if(index<2) fx_apply(b,index?0:2,1); break;
            case M_SlumberingBeetle:
                if(!index) {
                    if(fx_round_number(b)>1) status=positive(status-1);
                    b[e+SHIELD]+=status;
                    if(b[FX_SLEEP] && --b[FX_SLEEP]) m=start;
                    else status=0;
                } else if(index==2) status=0;
                break;
            case M_TheLost:
                if(!index && !fx_blocked(b,3,2)) { b[STR]-=2; status+=2; }
                break;
            case M_TheForgotten:
                if(!index) {
                    b[e+SHIELD]+=b[FX_EXTRA+j]; b[FX_EXTRA+j]+=2;
                    if(!fx_blocked(b,4,2)) {
                        status+=2;
#ifdef NATIVE_INVENTORY
                        inv_dex(b,-2);
#else
                        b[FX_DEX_LOST]+=2;
#endif
                    }
                }
                break;
            case M_LivingShield: if(!index && b[E1+LIFE]) m=start; break;
            case M_Crusher: if(index==2) { fx_apply(b,0,2); fx_apply(b,2,2); } break;
            case M_ScrollOfBiting:
                if(index==1)defer();
                break;
            case M_DecimillipedeSegment: if(index==2) fx_apply(b,0,1); break;
            case M_TestSubject:
                if(index==1) fx_apply(b,1,1);
                if(index==3) { status_cards(H_Wound,b[FX_UNBLOCKED]); ++b[FX_EXTRA]; }
                if(index==6) status_cards(H_Burn,3+2*h);
                if(b[FX_RESPAWN]==2) b[FX_STATUS]=!b[FX_STATUS];
                break;
            case M_Fogmog:
                if(!index) summon(1,M_EyeWithTeeth);
                if(index==1) m=start+2+(next_roll(1)>.4f);
                break;
            case M_EyeWithTeeth: status_cards(Dazed,3); break;
            case M_TheObscura: {
                if(!index) summon(1,M_Parafright);
                if(index==2) { str+=3; if(b[E1]) b[E1+POWER]+=3; }
                if(index==3) b[e+SHIELD]+=6+h;
                float r=next_roll(index?2:3);
                m=start+1+(r>(index!=1))+(r>((index!=1)+(index!=2)));
                break;
            }
            case M_PhrogParasite: if(!index) status_cards(H_Infection,3); break;
            case M_Wriggler:
                if(!index) m=start+1+(j%2==0);
                if(index==2) status_cards(H_Infection,1);
                break;
            case M_CorpseSlug:
                b[FX_AGE+j]=start+index;
                if(index==2) fx_apply(b,2,2);
                else if(index==3) m=b[FX_LAST+j];
                break;
            case M_LeafSlimeM: if(!index) status_cards(H_Slimed,2); break;
            case M_TwigSlimeM: {
                if(!index) status_cards(H_Slimed,1);
                defer();
                break;
            }
            case M_LeafSlimeS:
                if(index) status_cards(H_Slimed,1);
                defer(); break;
            case M_Flyconid: {
                if(!index) fx_apply(b,1,2);
                if(index==1) fx_apply(b,2,2);
                defer();
                break;
            }
            case M_SlitheringStrangler:
                if(!index) {
                    if(!fx_blocked(b,5,3)) status+=3;
                    defer();
                }
                break;
            case M_Inklet:
                if(!index)defer();
                break;
            case M_Vantom: if(index==2) status_cards(H_Wound,3); break;
            case M_AxeRubyRaider: if(index<2) b[e+SHIELD]+=5+h; break;
            case M_TrackerRubyRaider: if(!index) fx_apply(b,2,2); break;
            case M_Myte: if(!index) status_cards(H_Toxic,2,HAND); break;
            case M_Exoskeleton: if(index!=1)defer(); break;
            case M_InfestedPrism: if(index==3) { fx_apply(b,1,1); status+=2+h; } break;
            case M_BowlbugRock:
                if(!index && !b[FX_EXTRA+j]) m=start;
                break;
            case M_BowlbugEgg: b[e+SHIELD]+=7+h; break;
            case M_BowlbugSilk: if(!index) fx_apply(b,0,1); break;
            case M_SewerClam:
                if(fx_round_number(b)>1 && b[X_PLATING]) --b[X_PLATING];
                b[e+SHIELD]+=b[X_PLATING]; break;
            case M_PunchConstruct:
                if(index==1) fx_apply(b,2,1);
                break;
            case M_SludgeSpinner: case M_FossilStalker: {
                if(kind==M_SludgeSpinner && !index) fx_apply(b,0,1);
                if(kind==M_FossilStalker) {
                    if(index==1) fx_apply(b,2,1);
                    str+=3*b[FX_UNBLOCKED];
                }
                bool ban=kind==M_SludgeSpinner || b[FX_REPEATS+j];
                float r=next_roll(ban?2:3);
                int first=!(ban && index==0), second=!(ban && index==1);
                int next=r<=first ? 0 : r<=first+second ? 1:2;
                b[FX_REPEATS+j]=next==index;
                m=start+next;
                break;
            }
            case M_HauntedShip:
                if(!index) { fx_apply(b,0,3); status_cards(Dazed,5); }
                break;
            case M_TerrorEel:
                if(index==1) b[FX_VIGOR]+=6;
                else if(index==0) b[FX_VIGOR]=0;
                else if(index==3) fx_apply(b,1,99);
                break;
            case M_LagavulinMatriarch:
                if (!index && b[FX_SLEEP]) {
                    if (--b[FX_SLEEP]) {
                        m=start;
                        if (fx_round_number(b)>1) --b[X_PLATING];
                        b[e+SHIELD]+=b[X_PLATING];
                    } else b[X_PLATING]=0;
                } else if(index==4) { fx_apply(b,3,2); fx_apply(b,4,2); }
                break;
            case M_WaterfallGiant:
                if(!index) b[FX_STEAM]=15+5*h;
                else if(index==6) { b[FX_ERUPTION]=b[FX_STEAM]; b[FX_STEAM]=0; }
                else if(index==7) b[e+LIFE]=0;
                else {
                    b[FX_STEAM]+=3;
                    if(index==1) fx_apply(b,0,1);
                    if(index==3) b[e+LIFE]=min(b[e+MAX_HP],b[e+LIFE]+10+5*b.tough());
                    if(index==4) b[FX_PRESSURE]+=5;
                }
                break;
            case M_SoulFysh:
                // Intangible covers Demise through the end of the enemy side.
                if(index==3)b[FX_STATUS]=2;
                if(!index) { status_cards(H_Beckon,1,DRAW,true); status_cards(H_Beckon,1); }
                if(index==2) status_cards(H_Beckon,1);
                if(index==4) fx_apply(b,1,3);
                break;
            case M_VineShambler:
                if(index==1 && !fx_blocked(b,5,1)) b[FX_TANGLED]=1;
                break;
            case M_LouseProgenitor: if(!index) fx_apply(b,2,2); break;
            case M_Chomper: if(index) status_cards(Dazed,3); break;
            case M_MechaKnight: if(index==1) status_cards(H_Burn,4,HAND); break;
            case M_GlobeHead: if(!index) fx_apply(b,2,2); break;
            case M_SlimedBerserker:
                if(!index) status_cards(H_Slimed,10);
                if(index==2) fx_apply(b,0,3);
                break;
            case M_TheInsatiable:
                if(!index) {
                    b[X_SANDPIT]=4;
                    status_cards(H_FranticEscape,3,DRAW,true);
                    status_cards(H_FranticEscape,3,DISCARD,true);
                }
                break;
        }
    }

    D void spawn(int enc, Rng& niche) {
        b[FX_COUNT]=2;
        if (enc>=20) { spawn_table(enc,niche); return; }
        bool high=b.tough();
        switch(enc) {
            case E_TunnelerWeak: b.spawn(E0,M_Tunneler,BITE_MOVE,high?92:87,1,niche); break;
            case E_HunterKillerNormal:
                b.spawn(E0,M_HunterKiller,TENDERIZING_GOOP_MOVE,high?126:121,1,niche); break;
            case E_SpinyToadNormal:
                b.spawn(E0,M_SpinyToad,PROTRUDING_SPIKES_MOVE,high?121:116,4,niche); break;
            case E_EntomancerElite:
                b.spawn(E0,M_Entomancer,BEES_MOVE,high?165:145,1,niche); b[X_HIVE]=1; break;
            case E_KnowledgeDemonBoss:
                b.spawn(E0,M_KnowledgeDemon,CURSE_OF_KNOWLEDGE_MOVE,high?399:379,1,niche); break;
            case E_DevotedSculptorWeak:
                b.spawn(E0,M_DevotedSculptor,FORBIDDEN_INCANTATION_MOVE,high?172:162,1,niche); break;
            case E_FrogKnightNormal:
                b.spawn(E0,M_FrogKnight,TONGUE_LASH,high?199:191,1,niche);
                b[E0+SHIELD]=b[X_PLATING]=high?19:15; break;
            case E_OwlMagistrateNormal:
                b.spawn(E0,M_OwlMagistrate,MAGISTRATE_SCRUTINY,high?247:231,1,niche); break;
            case E_SoulNexusElite:
                b.spawn(E0,M_SoulNexus,SOUL_BURN_MOVE,high?254:234,1,niche); break;
            case E_AeonglassBoss:
                b.spawn(E0,M_Aeonglass,EBB_MOVE,high?535:512,1,niche); b[X_ARTIFACT]=3; break;
            case E_QueenBoss:
                b.spawn(E0,M_TorchHeadAmalgam,STRONG_TACKLE_MOVE,high?211:199,1,niche);
                b.spawn(E1,M_Queen,PUPPET_STRINGS_MOVE,high?419:400,1,niche); break;
            default: b[X_CAPACITY]=10000+__LINE__;
        }
    }

    D void intent(int e) {
        // GremlinMerc scales its attack values at ToughEnemies (A8).
        int d=0, hits=1, h=b[e+KIND]==M_GremlinMerc?int(b.tough()):b.hard();
        switch (b[e+MOVE]) {
            case BITE_MOVE: d=(b[e+KIND]==M_Tunneler?13:17)+2*h; break;
            case FROM_BELOW_MOVE: d=24+4*h; break;
            case PUNCTURE_MOVE: d=7+h; hits=3; break;
            case SPIKE_EXPLOSION_MOVE: d=23+2*h; break;
            case TONGUE_LASH_MOVE: d=17+2*h; break;
            case BEES_MOVE: d=3; hits=7+h; break;
            case SPEAR_MOVE: d=18+2*h; break;
            case SLAP_MOVE: d=17+h; break;
            case KNOWLEDGE_OVERWHELMING_MOVE: d=8+h; hits=3; break;
            case PONDER_MOVE: d=11+2*h; break;
            case SAVAGE_MOVE: d=12+3*h; break;
            case TONGUE_LASH: d=13+h; break;
            case STRIKE_DOWN_EVIL: d=21+2*h; break;
            case BEETLE_CHARGE: d=35+5*h; break;
            case MAGISTRATE_SCRUTINY: d=16+h; break;
            case PECK_ASSAULT: d=4; hits=6; break;
            case VERDICT: d=33+3*h; break;
            case SOUL_BURN_MOVE: d=29+2*h; break;
            case MAELSTROM_MOVE: d=6+h; hits=4; break;
            case DRAIN_LIFE_MOVE: d=18+h; break;
            case EBB_MOVE: d=22+4*h; break;
            case EYE_LASERS_MOVE: d=11+h; hits=2; break;
            case STRONG_TACKLE_MOVE: d=26+6*h; break;
            case TACKLE_2_MOVE: d=18+4*h; break;
            case BEAM_MOVE: d=8; hits=3; break;
            case TACKLE_3_MOVE: case TACKLE_4_MOVE: d=14+2*h; break;
            case OFF_WITH_YOUR_HEAD_MOVE: d=3+h; hits=5; break;
            case EXECUTION_MOVE: d=15+3*h; break;
            default:
                hits=0;
                if (b[e+MOVE]>=FX_MOVE_BASE) {
                    auto row=fx_moves[b[e+MOVE]-FX_MOVE_BASE];
                    hits=h?row.highHits:row.hits;
                    d=h?row.hi:row.lo;
                    if (b[e+KIND]==M_WaterfallGiant) {
                        int idx=b[e+MOVE]-fx_first(M_WaterfallGiant);
                        if (idx==4) d+=b[FX_PRESSURE];
                        if (idx==7) d=b[FX_ERUPTION];
                    }
                    if (b[e+KIND]==M_TheForgotten) d+=b[FX_EXTRA+fx_slot(e)];
                    if (b[e+KIND]==M_TestSubject && b[e+MOVE]==fx_first(M_TestSubject)+3)
                        hits+=b[FX_EXTRA];
                    d+=b[FX_VIGOR];
                    if (b[e+KIND]==M_InfestedPrism) d+=b[FX_EXTRA];
                }
        }
        int back=(b[ENCOUNTER]==E_KaiserCrabBoss && fx_slot(e)!=b[FX_FACING])?3:2;
        b[e+DAMAGE]=hits?inv_intent_damage(b,e,d,back):0;
        b[e+HITS]=hits;
    }

    // Generated statuses share the reference's Shuffle stream. Never silently
    // drop a generated card: crossing PILE_CAP signals truncation to the outer loop.
    D bool capacity(int in_flight=0) {
        if (b[NH]+b[ND]+b[NS]+b[NX]+in_flight<PILE_CAP) return true;
        b[X_CAPACITY]=10000+__LINE__;
        return false;
    }
    D void random_insert(int pile, int count, int card) {
        Rng shuffle;
        shuffle.load(b.rng+b.n,b.n);
        int j=shuffle.index(b[count]+1);
        shuffle.save(b.rng+b.n,b.n);
        if (pile==DRAW) {
            if (b[TOP]+b[ND]>=PILE_CAP) {
                for (int k=0;k<b[ND];++k) b[DRAW+k]=b[DRAW+b[TOP]+k];
                b[TOP]=0;
            }
            pile+=b[TOP];
        }
        for (int i=b[count];i>j;--i) b[pile+i]=b[pile+i-1];
        b[pile+j]=card;
        ++b[count];
    }
    D void after_external_damage(int e) {
        if (b[ENCOUNTER]>=20) {
            int kind=b[e+KIND],j=fx_slot(e);
            if (kind==M_SlumberingBeetle && b[FX_SLEEP] && b[FX_RECENT_HIT] && !--b[FX_SLEEP]) {
                b[1304+j]=0; b[e+MOVE]=fx_first(kind)+2; b[e+DAMAGE]=b[e+HITS]=0;
            }
            if (!b[e+LIFE]) {
                bool illusion_stunned=(kind==M_Parafright || kind==M_EyeWithTeeth) && b[e+MOVE]==STUNNED;
                if(!illusion_stunned) b[1304+j]=0;
                if (kind==M_SpectralKnight) b[FX_HEX]=0;
                if (kind==M_MagiKnight) { dampen(true); b[FX_UNDAMPEN]=1; }
                if (kind==M_Axebot && j<2) {
                    summon(j+1,M_Axebot);
                    int fresh=enemy_slot(j+1);
                    b[fresh+MAX_HP]+=10*(j+1);
                    b[fresh+LIFE]=b.inv && b.inv[1031ULL*b.n]?1:b[fresh+MAX_HP];
                    b[fresh+MOVE]=fx_first(kind)+2;
                }
                if (kind==M_GremlinMerc) {
                    summon(1,M_FatGremlin); summon(2,M_SneakyGremlin);
                }
                if (kind==M_FatGremlin && b.inv) {
                    // HeistPower adds a distinct, optional postcombat reward.
                    b.inv[1258*b.n]=b[FX_STOLEN]; b[FX_STOLEN]=0;
                }
                if (kind==M_ThievingHopper && b.inv) b.inv[901*b.n]=b[FX_STOLEN];
                if (kind==M_TheLost) b[STR]+=b[FX_STATUS+j];
                if (kind==M_TheForgotten) {
#ifdef NATIVE_INVENTORY
                    inv_dex(b,b[FX_STATUS+j]);
#else
                    b[FX_DEX_LOST]-=b[FX_STATUS+j];
#endif
                }
                if(kind==M_Crusher || kind==M_Rocket) {
                    int other=j?E0:E1;
                    if(b[other]) {
                        b[other+POWER]+=6; b[other+SHIELD]+=99;
                        b[FX_FACING]=1-j;
                    }
                }
                if(kind==M_PhrogParasite)
                    for(int i=1;i<=4;++i) summon(i,M_Wriggler);
                if(ext_preserve_dead(b,e)) {
                    // Illusions keep their buffs while reviving.
                    if(kind!=M_Parafright && kind!=M_EyeWithTeeth) {
                        b[e+POWER]=0;
                        if(b.inv && (kind==M_DecimillipedeSegment || kind==M_TestSubject)) {
                            clear_illusion_debuffs(b,j);
                            // The strength restoration is itself a temporary power.
                            b.inv[u64(404+j)*b.n]=0;
                            b[TEMP_LOSS+j]=b[TEMP_LOSS_HIGH+j]=0;
                        }
                    }
                    else if(b.inv)clear_illusion_debuffs(b,j);
                    b[e+EXPOSED]=b[e+WEAK]=b[e+SHIELD]=0;
                    if(!illusion_stunned)
                        b[e+MOVE]=fx_first(kind)+(kind==M_TestSubject?2:kind==M_DecimillipedeSegment?3:1);
                }
            }
            if (kind==M_CorpseSlug && !b[e+LIFE]) {
                for(int i=0;i<b[FX_COUNT];++i) {
                    int ally=enemy_slot(i);
                    if (!b[ally+LIFE]) continue;
                    int stun=fx_first(kind)+3;
                    if (b[ally+MOVE]!=stun) {
                        // During retaliation an ally that already acted
                        // still has its executed move in the C# state machine.
                        int previous=b[FX_AGE+i];
                        int active=fx_active_move(b,ally);
                        b[FX_LAST+i]=(b.inv && b.inv[437*b.n] && previous && previous!=stun)
                            ?previous:active;
                    }
                    b[1304+i]=0;
                    b[ally+MOVE]=stun;
                    b[ally+DAMAGE]=b[ally+HITS]=0;
                    b[ally+POWER]+=4+b.hard();
                }
            }
            if (kind==M_TerrorEel && b[FX_RECENT_HIT] && b[e+LIFE] && b[e+LIFE]<=b[FX_STATUS+j]) {
                b[FX_STATUS+j]=0;
                if(fx_can_stun(b,e)) {
                    b[e+MOVE]=fx_first(kind)+2;
                    b[e+DAMAGE]=b[e+HITS]=0;
                }
            }
            if (kind==M_LagavulinMatriarch && b[FX_SLEEP] && b[FX_RECENT_HIT]) {
                b[1304+j]=0;
                b[FX_SLEEP]=b[X_PLATING]=0; b[e+MOVE]=fx_first(kind)+5;
                b[e+DAMAGE]=b[e+HITS]=0;
            }
            if (kind==M_WaterfallGiant && b[FX_STEAM] && !b[e+LIFE]) {
                b[1304+j]=0;
                clear_illusion_debuffs(b,j);
                if(b.inv)b.inv[u64(404+j)*b.n]=0;
                b[TEMP_LOSS+j]=b[TEMP_LOSS_HIGH+j]=0;
                b[e+POWER]=0;
                b[e+LIFE]=b[e+MAX_HP]=999999999; b[e+MOVE]=fx_first(kind)+6;
                b[e+DAMAGE]=b[e+HITS]=0;
                b[e+EXPOSED]=b[e+WEAK]=0;
            }
        }
        if (b[e+KIND]==M_Tunneler && b[FX_STATUS+fx_slot(e)] && !b[e+SHIELD] && b[e+LIFE]) {
            b[FX_STATUS+fx_slot(e)]=0;
            if(fx_can_stun(b,e)) {
                b[e+MOVE]=STUNNED;b[e+DAMAGE]=b[e+HITS]=0;
            }
        }
        if (b[ENCOUNTER]==E_QueenBoss) {
            if (!b[E1+LIFE]) {
                // The amalgam is a minion, not a second victory requirement.
                for(int k=0;k<11;++k) b[E0+k]=0;
            } else if (!b[E0+LIFE] && b[E1+MOVE]==BURN_BRIGHT_FOR_ME_MOVE) {
                b[E1+MOVE]=ENRAGE_MOVE;
            }
        }
    }
    // In the Queen encounter bit 29 travels with the card across all
    // combat piles. Magi Knight's temporary downgrade uses the same bit
    // in a different encounter. Neither flag is stored in the run deck.
    D void sync_bound_hand() {
        if(!b[X_CHAINS])return;
        int mask=0;
        for(int i=0;i<b[NH];++i) if(b[HAND+i]&(1<<29)) mask|=1<<i;
        b[X_BOUND]=mask;
    }
    D void clear_bound() {
        if(!b[X_CHAINS])return;
        for(int pile=0;pile<4;++pile) {
            int base=pile==0?HAND:pile==1?DRAW+b[TOP]:pile==2?DISCARD:EXHAUST;
            for(int i=0;i<b[NH+pile];++i)b[base+i]&=~(1<<29);
        }
        b[X_BOUND]=b[X_USED_BOUND]=b[X_BOUND_COUNT]=0;
    }
    D void finish_attack() {
        if (b[ENCOUNTER]!=E_PhantasmalGardenersElite)return;
        for(int j=0;j<4;++j) if(b[FX_STATUS+j]==1) {
            if(b[enemy_slot(j)+LIFE]) b[enemy_slot(j)+SHIELD]+=6+b.tough();
            b[FX_STATUS+j]=2;
        }
    }
    D void after_card_played(int card) {
        if (b.dead() || !b[HP]) return;
        int pk=played_kind(card);
        if (b[FX_UNDAMPEN]) { dampen(true); b[FX_UNDAMPEN]=0; }
        if (b[FX_SMOG] && pk==2) b[FX_SMOG_USED]=1;
        if (b[ENCOUNTER]==E_TestSubjectBoss && !b[FX_RESPAWN] &&
            pk==2 && b[E0+LIFE]) b[E0+POWER]+=2+b.hard();
        if (b[ENCOUNTER]==E_InfestedPrismsElite && pk==2 &&
            !fx_blocked(b,5,b[FX_STATUS])) b[FX_EXTRA]+=b[FX_STATUS];
        finish_attack();
        int depth=b[FX_CURRENT_CARD]&65535;
        if (b[FX_CURL] && b[FX_ATTACKED] && depth==b[FX_ATTACKED]-1) {
            b[E0+SHIELD]+=b[FX_CURL]; b[FX_CURL]=0; b[FX_ATTACKED]=0;
        }
        if (b[ENCOUNTER]==E_GlobeHeadNormal && pk==3) ext_hurt(b,6+2*b.hard());
        if (b[ENCOUNTER]==E_HunterKillerNormal && b[FX_STATUS]) {
            --b[STR]; ++b[X_TENDER];
        }
    }
    D void play(int slot, int target) {
        int old=b[X_BOUND];
        int card=slot==10?b.inv[447*b.n]:b[HAND+slot];
        bool was_bound=b[X_CHAINS] && (card&(1<<29));
        if (was_bound) b[X_USED_BOUND]=1;
        if (old && slot!=10) {
            int bit=1<<slot;
            b[X_BOUND]=(old&(bit-1)) | ((old>>(slot+1))<<slot);
        }
        b[FX_PLAYED_TYPE]=played_kind(card);
        if(b[ENCOUNTER]==E_KaiserCrabBoss && skill_targets_one(b,type(card))) b[FX_FACING]=fx_slot(target);
        int rqueued=b[795], old_cata=b[1302], old_depth=b[890];
        u64 old_ret=b.inv?(u64(unsigned(b.inv[470*b.n]))|(u64(unsigned(b.inv[471*b.n]))<<32)):0;
        b[FX_CURRENT_CARD]+=1<<16;
        b.play(slot,target);
        b[FX_CURRENT_CARD]-=1<<16;
#ifdef NATIVE_HEROES
        if (b[STATE_SIZE+33]) b[STATE_SIZE+34]=was_bound;
#endif
        u64 cur_ret=b.inv?(u64(unsigned(b.inv[470*b.n]))|(u64(unsigned(b.inv[471*b.n]))<<32)):0;
        bool suspended=b.pending_discard() || b[1302]!=old_cata || b[890]!=old_depth ||
            b[1286] || b[522] || b[1231] || b[986] || b[1030] || b[910] ||
            cur_ret!=old_ret || b[795]>rqueued;
        if (b[FX_UNDAMPEN]) { dampen(true); b[FX_UNDAMPEN]=0; }
        finish_attack();
        if (suspended) ++b[FX_CURRENT_CARD];
        else after_card_played(card);
        sync_bound_hand();
    }

    D float roll(int weights) {
        Rng ai; ai.load(b.rng+5*b.n,b.n);
        float r=float(ai.uniform()*weights);
        ai.save(b.rng+5*b.n,b.n);
        return r;
    }
    D void hunter_next(int& move) {
#ifdef NATIVE_INVENTORY
        if(inv_dies_before_intent(b,0))return;
#endif
        int bite=move!=BITE_MOVE;
        int puncture=b[X_PUNCTURES]<2;
        move=roll(bite+puncture)<=bite ? BITE_MOVE:PUNCTURE_MOVE;
        b[X_PUNCTURES]=move==PUNCTURE_MOVE ? b[X_PUNCTURES]+1:0;
    }
    D void nexus_next(int& move) {
#ifdef NATIVE_INVENTORY
        if(inv_dies_before_intent(b,0))return;
#endif
        int burn=move!=SOUL_BURN_MOVE, storm=move!=MAELSTROM_MOVE;
        float r=roll(2);
        move=r<=burn?SOUL_BURN_MOVE:r<=burn+storm?MAELSTROM_MOVE:DRAIN_LIFE_MOVE;
    }
    B_SLOW void enemy_turn(int e,unsigned& pending,unsigned& flags) {
        if (!b[HP]) return;
        if (!b[e+LIFE]) { if(b[e+KIND]) revive_action(e); return; }
        int& m=b[e+MOVE];
        int& str=b[e+POWER];
        int h=b.hard();
        if(!(b[e+KIND]==M_Tunneler && b[FX_STATUS+fx_slot(e)]) && b[e+KIND]!=M_Fabricator && b[ENCOUNTER]!=E_KaiserCrabBoss)b[e+SHIELD]=0;
#ifdef NATIVE_FINAL
        if (final_stun(b,e)) {
            // The action is skipped, but the combat side still ends.
            int kind=b[e+KIND], j=fx_slot(e);
            if(kind==M_FrogKnight || kind==M_SewerClam || kind==M_MysteriousKnight) {
                if(fx_round_number(b)>1 && b[X_PLATING])--b[X_PLATING];
                b[e+SHIELD]+=b[X_PLATING];
            }
            if(kind==M_Zapbot) str+=2;
            if(kind==M_SlumberingBeetle && m==fx_first(kind) && b[FX_SLEEP]) {
                int& status=b[FX_STATUS+j];
                if(fx_round_number(b)>1 && status)--status;
                b[e+SHIELD]+=status;
                if(!--b[FX_SLEEP]) { status=0; m=fx_first(kind)+1; }
            }
            if(kind==M_LagavulinMatriarch && m==fx_first(kind) && b[FX_SLEEP]) {
                if(--b[FX_SLEEP]) {
                    if(fx_round_number(b)>1 && b[X_PLATING])--b[X_PLATING];
                    b[e+SHIELD]+=b[X_PLATING];
                } else {
                    b[X_PLATING]=0; m=fx_first(kind)+1;
                }
            }
            if(kind==M_TwoTailedRat) flags|=1u<<j;
            if(kind==M_DevotedSculptor && m==SAVAGE_MOVE)str+=9;
            if(kind==M_CalcifiedCultist && m==fx_first(kind)+1)str+=2;
            if(kind==M_DampCultist && m==fx_first(kind)+1)str+=5+h;
            if(kind==M_TestSubject && b[FX_RESPAWN]==2)b[FX_STATUS]=!b[FX_STATUS];
            if(kind==M_LagavulinMatriarch && m==fx_first(kind)+5)m=fx_first(kind)+1;
            if(kind==M_SlumberingBeetle && m==fx_first(kind)+2) {
                b[FX_STATUS+j]=0;m=fx_first(kind)+1;
            }
            return;
        }
#endif
        b[FX_UNBLOCKED]=0;
        if (b[e+KIND]==M_ThievingHopper && m==fx_first(M_ThievingHopper)) steal_card();
        // Bloat adds a bomb before attacking. Death to Thorns still
        // consumes the summon HP roll in the Niche stream.
        if(b[e+KIND]==M_LivingFog && m==fx_first(M_LivingFog)+1) {
            int slot=empty(1,6);
            if(slot>0)summon(slot,M_GasBomb);
        }
        int hp_before=b[HP];
        int pet_before=b[STATE_SIZE+23];
        bool rockBlock=b[e+KIND]==M_BowlbugRock && b[BLOCK]>0;
#ifdef NATIVE_INVENTORY
        int planned=m,kind_at_start=b[e+KIND];
        int block_before=b[BLOCK], dmg_per_hit=b[e+DAMAGE], hits_planned=b[e+HITS];
        int buf_before=b.inv?b.inv[352*b.n]:0, wup_before=b.inv?b.inv[948*b.n]:0;
        inv_enemy_action(b,e);
        bool rod=b.inv && ((unsigned(b.inv[8*b.n])>>28)&1);
        bool copied_stun=(b[COPIED_IMBALANCED]&(1<<fx_slot(e))) &&
            kind_at_start!=M_BowlbugRock && hits_planned && block_before>0 &&
            (block_before>=dmg_per_hit || (hp_before==b[HP] && pet_before==b[STATE_SIZE+23]) ||
             (b.inv && (b.inv[352*b.n]<buf_before || (wup_before-b.inv[948*b.n]>=dmg_per_hit && dmg_per_hit>0) ||
              (rod && block_before+1+((unsigned(b.inv[1088*b.n])>>28)&1)>=dmg_per_hit))));
        // Fabricating Strike always completes its summon after the attack.
        if(!b[HP] && b[e] && kind_at_start==M_Fabricator && planned==fx_first(M_Fabricator)+1)
            fabricate(M_Zapbot);
        // The attack can kill its own source via Thorns. The current move
        // still finishes its explicit post-attack debuffs.
        if(!b[e] && b[HP] && planned>=FX_MOVE_BASE) {
            int move=planned-fx_first(kind_at_start);
            if(kind_at_start==M_TestSubject) {
                if(move==1)fx_apply(b,1,1);
                if(move==3)status_cards(H_Wound,b[FX_UNBLOCKED]);
            }
            if(kind_at_start==M_PunchConstruct && move==1)fx_apply(b,2,1);
            if(kind_at_start==M_Stabbot) fx_apply(b,2,1);
            if(kind_at_start==M_Axebot && move==0){fx_apply(b,0,2);fx_apply(b,2,2);}
            if(kind_at_start==M_GremlinMerc && move==1)fx_apply(b,0,2);
            if(kind_at_start==M_DecimillipedeSegment && move==2)fx_apply(b,0,1);
            if(kind_at_start==M_WaterfallGiant && move==1)fx_apply(b,0,1);
            if(kind_at_start==M_Flyconid && move==1)fx_apply(b,2,2);
            if(kind_at_start==M_Crusher && move==2){fx_apply(b,0,2);fx_apply(b,2,2);}
        }
        // A stun or second form caused by thorns acts on the next side.
        if(m!=planned) {
            // Shriek replaces the next move during Thrash, but its
            // explicit Vigor application still follows the last hit.
            if(kind_at_start==M_TerrorEel && b[e] && planned==fx_first(M_TerrorEel)+1)b[FX_VIGOR]+=6;
            if(kind_at_start==M_TerrorEel && planned==fx_first(M_TerrorEel))b[FX_VIGOR]=0;
            // After hitting thorns the giant may already be in its final
            // phase, but Stomp/Ram/Pressure Gun finish their current action.
            if(kind_at_start==M_WaterfallGiant && b[e+MAX_HP]==999999999) {
                int move=planned-fx_first(M_WaterfallGiant);
                if(move>0 && move<6)b[FX_STEAM]+=3;
                if(move==1)fx_apply(b,0,1);
            }
            return;
        }
#else
        ext_hurt(b,b[e+DAMAGE]*b[e+HITS],true);
#endif
        if (!b[HP] || !b[e+LIFE]) return;
        if (b[e+KIND]==M_BowlbugRock)
            b[FX_EXTRA+fx_slot(e)]=rockBlock && hp_before==b[HP] && pet_before==b[STATE_SIZE+23];
        if (m>=FX_MOVE_BASE) {
            if(b[e+KIND]==M_LivingShield && m==fx_first(M_LivingShield)) flags|=1u<<6;
#ifdef NATIVE_INVENTORY
            table_action(e,hp_before,pending,copied_stun);
#else
            table_action(e,hp_before,pending);
#endif
        } else {
            switch (m) {
                case STUNNED: m=BITE_MOVE; break;
                case BITE_MOVE:
                    if (b[e+KIND]==M_Tunneler) m=BURROW_MOVE;
                    else hunter_next(m);
                    break;
                case BURROW_MOVE: b[e+SHIELD]=b.tough()?37:32; b[FX_STATUS+fx_slot(e)]=1; m=FROM_BELOW_MOVE; break;
                case FROM_BELOW_MOVE: break;
                case TENDERIZING_GOOP_MOVE: b[FX_STATUS]=!fx_blocked(b,5,1); hunter_next(m); break;
                case PUNCTURE_MOVE: hunter_next(m); break;
                case PROTRUDING_SPIKES_MOVE: m=SPIKE_EXPLOSION_MOVE; break;
                case SPIKE_EXPLOSION_MOVE: m=TONGUE_LASH_MOVE; break;
                case TONGUE_LASH_MOVE: m=PROTRUDING_SPIKES_MOVE; break;
                case BEES_MOVE: m=SPEAR_MOVE; break;
                case SPEAR_MOVE: m=PHEROMONE_SPIT_MOVE; break;
                case PHEROMONE_SPIT_MOVE:
                    if(b[X_HIVE]<3) { ++b[X_HIVE]; ++str; }
                    else str+=2;
                    m=BEES_MOVE; break;
                case CURSE_OF_KNOWLEDGE_MOVE: b[X_PENDING]=b[X_CURSES]+1; break;
                case SLAP_MOVE: m=KNOWLEDGE_OVERWHELMING_MOVE; break;
                case KNOWLEDGE_OVERWHELMING_MOVE: m=PONDER_MOVE; break;
                case PONDER_MOVE:
                    b[e+LIFE]=min(b[e+MAX_HP],b[e+LIFE]+30);
                    str+=2+h;
                    m=b[X_CURSES]<3?CURSE_OF_KNOWLEDGE_MOVE:SLAP_MOVE; break;
                case FORBIDDEN_INCANTATION_MOVE: m=SAVAGE_MOVE; break;
                case SAVAGE_MOVE: str+=9; break;
                case TONGUE_LASH: fx_apply(b,2,2); m=STRIKE_DOWN_EVIL; break;
                case STRIKE_DOWN_EVIL: m=FOR_THE_QUEEN; break;
                case FOR_THE_QUEEN:
                    str+=5;
                    m=TONGUE_LASH;pending|=1u<<(4*fx_slot(e));
                    break;
                case BEETLE_CHARGE: b[X_CHARGED]=1; m=TONGUE_LASH; break;
                case MAGISTRATE_SCRUTINY: m=PECK_ASSAULT; break;
                case PECK_ASSAULT: m=JUDICIAL_FLIGHT; break;
                case JUDICIAL_FLIGHT: m=VERDICT; break;
                case VERDICT: fx_apply(b,1,4); m=MAGISTRATE_SCRUTINY; break;
                case DRAIN_LIFE_MOVE: fx_apply(b,1,2); fx_apply(b,0,2); nexus_next(m); break;
                case SOUL_BURN_MOVE: case MAELSTROM_MOVE: nexus_next(m); break;
                case EBB_MOVE: b[e+SHIELD]=33; m=EYE_LASERS_MOVE; break;
                case EYE_LASERS_MOVE: m=INCREASING_INTENSITY_MOVE; break;
                case INCREASING_INTENSITY_MOVE:
                    str+=3+h+b[X_WITHER]++;
                    for(int k=0;k<1+h && capacity();++k) random_insert(DISCARD,NS,2*Wither+1);
                    m=EBB_MOVE; break;
                case STRONG_TACKLE_MOVE: m=TACKLE_2_MOVE; break;
                case TACKLE_2_MOVE: case TACKLE_4_MOVE: m=BEAM_MOVE; break;
                case BEAM_MOVE: m=TACKLE_3_MOVE; break;
                case TACKLE_3_MOVE: m=TACKLE_4_MOVE; break;
                case PUPPET_STRINGS_MOVE: if(!fx_blocked(b,5,3)) b[X_CHAINS]=3; m=YOU_ARE_MINE_MOVE; break;
                case YOU_ARE_MINE_MOVE:
                    fx_apply(b,2,99); fx_apply(b,0,99); fx_apply(b,1,99);
                    m=b[E0+LIFE]?BURN_BRIGHT_FOR_ME_MOVE:OFF_WITH_YOUR_HEAD_MOVE; break;
                case BURN_BRIGHT_FOR_ME_MOVE:
                    if(b[E0+LIFE]) ++b[E0+POWER];
                    b[e+SHIELD]=20; flags|=1u<<5; break;
                case OFF_WITH_YOUR_HEAD_MOVE: m=EXECUTION_MOVE; break;
                case EXECUTION_MOVE: m=ENRAGE_MOVE; break;
                case ENRAGE_MOVE: str+=2; m=OFF_WITH_YOUR_HEAD_MOVE; break;
            }
            if (b[e+KIND]==M_FrogKnight) {
                if (fx_round_number(b)>1 && b[X_PLATING]) --b[X_PLATING];
                b[e+SHIELD]+=b[X_PLATING];
            }
        }
#ifdef NATIVE_INVENTORY
        if(copied_stun && b[e] && b[HP] && fx_can_stun(b,e)) {
            b[e+MOVE]=planned;
            final_apply_stun(b,e);
        }
#endif
    }
    B_SLOW void start_turn(unsigned pending=0, unsigned flags=0) {
#ifdef NATIVE_INVENTORY
        inv_finish_enemies(b);
        // The branch is resolved after all allies have acted. The
        // operator can die to Thorns after the shield's own action.
        if((flags&(1u<<6)) && b[E0] && b[E0+KIND]==M_LivingShield && !b[E1] && b[E0+MOVE]==fx_first(M_LivingShield))
            ++b[E0+MOVE];
        // A side-end death (e.g. Doom) occurs after Burn Bright executed
        // but before its follow-up branch is rolled.
        if((flags&(1u<<5)) && b[ENCOUNTER]==E_QueenBoss && !b[E0] && b[E1] &&
           (b[E1+MOVE]==BURN_BRIGHT_FOR_ME_MOVE || b[E1+MOVE]==ENRAGE_MOVE))
            b[E1+MOVE]=OFF_WITH_YOUR_HEAD_MOVE;
        if(b[E0+KIND]==M_SoulFysh && b[FX_STATUS]) --b[FX_STATUS];
        // Killed while acting (including Thorns) also rolls from DeadState
        // to Reattach at side end. Reattach itself must perform once.
        if(b[ENCOUNTER]==E_DecimillipedeElite)for(int j=0;j<b[FX_COUNT];++j) {
            int e=enemy_slot(j);
            int start=fx_first(M_DecimillipedeSegment);
            if(!b[e] && b[e+MOVE]==start+3)++b[e+MOVE];
            else if(b[e] && b[e+MOVE]==start+4) {
                float v=roll(3);
                b[e+MOVE]=start+(v>1.f)+(v>2.f);
            }
        }
        if(b.dead() || !b[HP])return;
#endif
        if(b[ENCOUNTER]==E_FrogKnightNormal && pending) {
            if(fx_can_stun(b,E0) && !b[X_CHARGED] && b[E0]<b[E0+MAX_HP]/2)b[E0+MOVE]=BEETLE_CHARGE;
        } else roll_group_intents(pending);
        b[FX_HARDENED]=0;
        for (int j=0;j<b[FX_COUNT];++j) {
            int e=enemy_slot(j);
            b[e+WEAK]=positive(b[e+WEAK]-1);
            b[e+EXPOSED]=positive(b[e+EXPOSED]-1);
        }
        if (b[ENCOUNTER]==E_TwoTailedRatsNormal) rat_rolls(flags&31u);
        if (b[ENCOUNTER]==E_InfestedPrismsElite) b[FX_EXTRA]=0;
#ifdef NATIVE_INVENTORY
        if(!b[BARRICADE]) b[BLOCK]=inv_preserve_block(b);
        skill_predraw(b);
#else
        if(!b[BARRICADE]) b[BLOCK]=0;
#endif
        int amnesia=b.inv?b.inv[1084ULL*b.n]:0;
        int reset_energy=positive(3-b[X_WASTE]-amnesia);
#ifdef NATIVE_INVENTORY
        b[ENERGY]=inv_preserve_energy(b,reset_energy);
#else
        b[ENERGY]=reset_energy;
#endif
        ++b[TURN]; b[PLAYED]=0;
#ifndef NATIVE_INVENTORY
        b[STR]+=b[DEMON];
#endif
#ifdef NATIVE_RED
        red_predraw(b);
#endif
#ifdef NATIVE_ORBS
        orb_before_draw(b);
#ifdef NATIVE_NECRO
        necro_predraw(b);
#endif
#endif
        int kept=b[NH];
#ifdef NATIVE_SPECIAL_CHOICES
        special_predraw(b);
        kept=b[NH]; // Only actual draws are afflicted by Chains of Binding.
        if(b[1024]) b[1150]=positive(5-b[X_MIND_ROT]-2*amnesia);
        else
#endif
        b.draw(positive(5-b[X_MIND_ROT]-2*amnesia),true);
#ifdef NATIVE_INVENTORY
        sync_bound_hand();
#else
        if(b[X_CHAINS]) {
            for(int j=kept;j<min(b[NH],kept+b[X_CHAINS]);++j)b[HAND+j]|=1<<29;
            sync_bound_hand();
        }
#endif
    }
    D void choose(int option) {
        // Choices are offered in order: Disintegration, then the current alternative.
        if (fx_blocked(b,5,1)) { /* choice consumed by Artifact */ }
        else if (option==0) b[X_DISINTEGRATION]+=6+b[X_CURSES];
        else if (b[X_PENDING]==1) b[X_MIND_ROT]=1;
        else if (b[X_PENDING]==2) b[X_SLOTH]=3;
        // Optional Amnesia prompt from a restored encounter. The standard
        // Knowledge Demon rotation never adds it to the third alternative.
        else if (b[X_PENDING]==4 && b.inv)b.inv[1084ULL*b.n]=1;
        else b[X_WASTE]=1;
        ++b[X_CURSES]; b[X_PENDING]=0;
        b[E0+MOVE]=SLAP_MOVE;
        start_turn();
    }
    B_SLOW void finish_turn(int original=-1) {
        if(b.inv)b.inv[1084ULL*b.n]=0;
        int kept=0,exhaustedBefore=b[NX];
        // The reference snapshots the hand before end effects. Puzzle
        // draws still discard normally, but never trigger another end effect.
        int initial=original<0?b[NH]:min(original,b[NH]);
        for (int i=0;i<initial;++i) {
            int c=b[HAND+i], t=type(c);
#ifdef NATIVE_HEROES
            if(b[FX_HEX] && ends_in_hand(t))continue;
#endif
            // ResolveTurnEndInHandEffect precedes the Ethereal pile decision.
            // Beckon already resolved before passive orbs.
            bool harmful=t==Wither || t==H_Burn || t==H_Toxic || t==H_Infection;
            if(harmful) {
                int before=b[HP];
                ext_hurt(b,t==H_Burn?2:t==H_Toxic?5:t==H_Infection?3:3*(1+b[X_WITHER]));
                red_status_loss(b,before);
            }
#ifdef NATIVE_HEROES
            if(b[FX_HEX] || pool_ethereal(c) || (effect_kw(c)&2)) {
                b[EXHAUST+b[NX]++]=c;
                continue;
            }
#endif
            if(t==Dazed || t==AscendersBane) b[EXHAUST+b[NX]++]=c;
            if(ends_in_hand(t) || harmful || t==H_Beckon) b[DISCARD+b[NS]++]=c;
        }
        for (int i=0;i<b[NH];++i) {
            int c=b[HAND+i], t=type(c);
#ifdef NATIVE_HEROES
            if(i>=initial) {b[HAND+kept++]=c;continue;}
            if(b[FX_HEX]) {
                if(ends_in_hand(t))b[EXHAUST+b[NX]++]=c;
                continue;
            }
            if(pool_ethereal(c) || (effect_kw(c)&2)) continue;
#endif
            if(ends_in_hand(t) || t==Dazed || t==AscendersBane || t==Wither ||
                t==H_Burn || t==H_Toxic || t==H_Infection || t==H_Beckon) continue;
            b[HAND+kept++]=c;
        }
        b[NH]=kept;
        b[RINGING]=b[FX_CURRENT_CARD]=0;
        b[STR]+=b[X_TENDER]; b[X_TENDER]=0;
#ifdef NATIVE_SCHEDULER
        inv_end_exhausts(b,b[NX]-exhaustedBefore);
#endif
        clear_bound();
        if(b[X_DISINTEGRATION]) ext_hurt(b,b[X_DISINTEGRATION]);
#ifdef NATIVE_SCHEDULER
        b[NO_DRAW]=0;
        if(b[HP] && !b.dead() && inv_extra_turn(b)) return;
        inv_begin_enemy_side(b);
        if(!b[HP] || b.dead())return;
#endif
        // The cached attack values already include vulnerable. Newly applied
        // debuffs during the enemy side skip their first duration decrement.
        b[VULN]=positive(b[VULN]-1);
        effect_tick_debuffs(b);
        if (b[ENCOUNTER]==E_PhantasmalGardenersElite)
            for(int j=0;j<4;++j) b[FX_STATUS+j]=0;
        b[FX_TANGLED]=0;
        if(b[X_SANDPIT] && !--b[X_SANDPIT]) {
#ifdef NATIVE_INVENTORY
            inv_sandpit(b);
#else
            b[HP]=0;
#endif
        }
        b[FX_SMOG_USED]=0;
        // Block clears for all participants before any monster acts. Guardbot
        // must be able to protect the fabricator before it takes its own turn.
        int actors=b[FX_COUNT];
        unsigned pending=0, flags=0;
        if(b[ENCOUNTER]==E_CorpseSlugsWeak || b[ENCOUNTER]==E_CorpseSlugsNormal)
            for(int j=0;j<actors;++j)b[FX_AGE+j]=0;
        if(b[ENCOUNTER]==E_FabricatorNormal) b[E0+SHIELD]=0;
        for(int rank=0;rank<actors && !b.dead();++rank) {
            int j=fx_order(b,rank,actors);
            if (!(b[FX_REPLACED]&(1<<j))) enemy_turn(enemy_slot(j),pending,flags);
        }
        // The dummy escapes after its third enemy side, independently of
        // player extra turns. Escape suppresses only the event tier reward.
        if(b[ENCOUNTER]>=E_BattlewornDummy1 && b[ENCOUNTER]<=E_BattlewornDummy3 &&
           b[E0+LIFE] && b[HP] && !--b[FX_STATUS] && !inv_dies_before_intent(b,0)) {
            if(b.inv)b.inv[941*b.n]=1;
            b[E0+LIFE]=0;
            return;
        }
        if (!b[HP] || b[X_PENDING]) return;
        start_turn(pending,flags);
    }
};

// Constrict belongs to the player's PowerList::AfterSideTurnEnd,
// before RelicList::AfterSideTurnEnd (ParryingShield) and enemy Poison.
D void ext_constrict_end(Battle& b) {
    if(b[ENCOUNTER]==E_SlitheringStrangler && b[HP] && !b.dead()) {
        int j=b[FX_COUNT]-1;
        if(b[enemy_slot(j)]) ext_hurt(b,b[FX_STATUS+j]);
    }
}
D void ext_wither_after_play(Battle& b) {
    // WitheringPresence.AfterCardPlayed runs before the card is moved
    // from play. With a full hand its Wither enters discard first.
    if(b[ENCOUNTER]!=E_AeonglassBoss || b.dead() || !b[HP] || ++b[X_PRESENCE]<6)return;
    b[X_PRESENCE]=0;
    if(!Extension{b}.capacity())return;
    if(b[NH]<10)b[HAND+b[NH]++]=2*Wither+1;
    else b[DISCARD+b[NS]++]=2*Wither+1;
}
D void ext_unpowered(Battle& b,int e) {
    Extension{b}.after_external_damage(e);
}

D void ext_after_card_played(Battle& b, int c) {
    if (b[ENCOUNTER]<9 || (b[FX_CURRENT_CARD]>>16)) return;
    if (b[FX_CURRENT_CARD]&65535) --b[FX_CURRENT_CARD];
    Extension{b}.after_card_played(c);
}
D void ext_after(Battle& b, int e) {
    if (b[e+KIND]==M_ThievingHopper && b[FX_STATUS] && b[FX_RECENT_HIT] && !--b[FX_STATUS]) {
        if (fx_can_stun(b,e)) {
            int move=b[e+MOVE];
            if(move<FX_MOVE_BASE)move=fx_first(M_ThievingHopper);
            b[FX_LAST]=fx_moves[move-FX_MOVE_BASE].next;
            b[e+MOVE]=fx_first(M_ThievingHopper)+5;
            b[e+DAMAGE]=b[e+HITS]=0;
        }
    }
    if (b[FX_CURL] && !b[FX_ATTACKED]) b[FX_ATTACKED]=1+(b[FX_CURRENT_CARD]&65535);
    if (b[e+KIND]==M_PhantasmalGardener && !b[FX_STATUS+fx_slot(e)] && b[FX_RECENT_HIT])
        b[FX_STATUS+fx_slot(e)]=1;
    Extension x{b};
    x.after_external_damage(e);
    if (b[X_HIVE] && b[e+LIFE] && b[HP]) {
        // The currently played attack will move into a pile after its effects.
        for(int i=0;i<b[X_HIVE] && x.capacity(1);++i) x.random_insert(DRAW,ND,2*Dazed+1);
    }
}
