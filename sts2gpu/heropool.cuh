// Implemented reward subset, names in type-ID order (40..75).
// Silent: Adrenaline Backflip DaggerSpray Dash Deflect LegSweep Slice SuckerPunch
// Defect: BeamCell DoubleEnergy Ftl GoForTheEyes Leap Skim Supercritical SweepingBeam
// Regent: Alignment AstralPulse CelestialMight CloakOfStars Comet GammaBlast GatherLight SolarStrike
// Necrobinder: Bury Defile Defy Parse Reap Sow Wisp
// Fool: Anguish WahCho WahChoKi WahSweep WahTouch
// The supported Fool cards never generate Sadness. Anguish therefore uses zero
// Sadness; add the counter before implementing generators. Melody tags have no
// additional triggers in this subset. Character-specific starting effects live
// in the caller. Generated card numbers follow GeneratedCardSpec, v0.115.0.0.
enum H_Reward {
    H_Adrenaline=40, H_Backflip, H_DaggerSpray, H_Dash, H_Deflect, H_LegSweep, H_Slice, H_SuckerPunch,
    H_BeamCell, H_DoubleEnergy, H_Ftl, H_GoForTheEyes, H_Leap, H_Skim, H_Supercritical, H_SweepingBeam,
    H_Alignment, H_AstralPulse, H_CelestialMight, H_CloakOfStars, H_Comet, H_GammaBlast, H_GatherLight, H_SolarStrike,
    H_Bury, H_Defile, H_Defy, H_Parse, H_Reap, H_Sow, H_Wisp,
    H_Anguish, H_WahCho, H_WahChoKi, H_WahSweep, H_WahTouch
};

D bool pool_retain(int c) {
    int t=type(c);
    return t==H_Reap || t==H_Sow || (t==H_Wisp && upgraded(c));
}
D bool pool_ethereal(int c) {
    int t=type(c);
    return t==H_Defile || t==H_Defy || t==H_Parse;
}
D bool pool_target(int t) {
    switch(t) {
        case H_Dash: case H_LegSweep: case H_Slice: case H_SuckerPunch:
        case H_BeamCell: case H_Ftl: case H_GoForTheEyes:
        case H_CelestialMight: case H_Comet: case H_GammaBlast: case H_SolarStrike:
        case H_Bury: case H_Defile: case H_Defy: case H_Reap:
        case H_Anguish: case H_WahCho: case H_WahChoKi: case H_WahTouch: return true;
        default: return false;
    }
}
D int pool_cost(int t,int u,int energy) {
    switch(t) {
        case H_Adrenaline: case H_Deflect: case H_Slice:
        case H_BeamCell: case H_Ftl: case H_GoForTheEyes: case H_Supercritical:
        case H_Alignment: case H_AstralPulse: case H_CloakOfStars: case H_Comet:
        case H_GammaBlast: case H_Wisp: case H_WahCho: return 0;
        case H_DoubleEnergy: return 1-u;
        case H_Dash: case H_LegSweep: case H_CelestialMight: case H_Sow: case H_WahChoKi: return 2;
        case H_Reap: return 3;
        case H_Bury: return 4;
        default: return 1;
    }
}
D int pool_star_cost(int t) {
    switch(t) {
        case H_Alignment: return 2;
        case H_CloakOfStars: return 1;
        case H_AstralPulse: case H_GammaBlast: return 3;
        case H_Comet: return 5;
        default: return 0;
    }
}
D bool pool_can(Battle& b,int c) {
    int t=type(c);
    // Battle::price resolves temporary energy costs including Snecko Oil.
#ifdef NATIVE_SPECIAL_CHOICES
    if(b.free_play()) return t>=40 && t<=H_WahTouch;
#endif
    return t>=40 && t<=H_WahTouch && (
#ifdef NATIVE_INVENTORY
        inv_star_free(c)
#else
        (c&(1<<28))
#endif
        || b[STATE_SIZE+21]>=pool_star_cost(t));
}
D void pool_play(Battle& b,int c,int target,int &dmg,int &block,int &repeats,int &extra,
                 int &vuln,int &weak,int &self,bool &power,bool &exhaust,bool &aoe) {
    int t=type(c),u=upgraded(c);
    bool paid=!(
#ifdef NATIVE_INVENTORY
        inv_star_free(c)
#else
        (c&(1<<28))
#endif
    );
#ifdef NATIVE_SPECIAL_CHOICES
    if(b.free_play()) paid=false;
#endif
    if(paid) b[STATE_SIZE+21]-=pool_star_cost(t);
    switch(t) {
        case H_Adrenaline: b[ENERGY]+=1+u; extra=2; exhaust=true; break;
        case H_Backflip: block=5+3*u; extra=2; break;
        case H_DaggerSpray: dmg=4+2*u; repeats=2; aoe=true; break;
        case H_Dash: dmg=block=10+3*u; break;
        case H_Deflect: block=4+3*u; break;
        case H_LegSweep: block=11+3*u; weak=2+u; break;
        case H_Slice: dmg=6+3*u; break;
        case H_SuckerPunch: dmg=8+2*u; weak=1+u; break;
        case H_BeamCell: dmg=3+u; vuln=1+u; break;
        case H_DoubleEnergy: b[ENERGY]=min(999,b[ENERGY]*2); exhaust=true; break;
        case H_Ftl: dmg=5+u; extra=b[PLAYED]<(3+u); break;
        case H_GoForTheEyes: dmg=3+u; break; // Check the intent after the hit.
        case H_Leap: block=9+3*u; break;
        case H_Skim: extra=3+u; break;
        case H_Supercritical: b[ENERGY]+=4+2*u; exhaust=true; break;
        case H_SweepingBeam: dmg=6+3*u; aoe=true; extra=1; break;
        case H_Alignment: b[ENERGY]+=2+u; break;
        case H_AstralPulse: dmg=6+2*u; repeats=2; aoe=true; break;
        case H_CelestialMight: dmg=6; repeats=3+u; break;
        case H_CloakOfStars: block=7+3*u; break;
        case H_Comet: dmg=33+11*u; weak=vuln=3; break;
        case H_GammaBlast: dmg=13+5*u; weak=vuln=2; break;
        case H_GatherLight: block=8+3*u; ++b[STATE_SIZE+21]; break;
        case H_SolarStrike: dmg=9+u; b[STATE_SIZE+21]+=1+u; break;
        case H_Bury: dmg=52+11*u; break;
        case H_Defile: dmg=13+4*u; break;
        case H_Defy: block=6+3*u; weak=1; break;
        case H_Parse: extra=3+u; break;
        case H_Reap: dmg=27+6*u; break;
        case H_Sow: dmg=12+4*u; aoe=true; break;
        case H_Wisp: ++b[ENERGY]; exhaust=true; break;
        case H_Anguish: dmg=6+2*u; break;
        case H_WahCho: block=dmg=3+2*u; break;
        // WahChoKi hits before the block is granted, unlike WahCho. In
        // particular, the new block cannot absorb this hit's spike retaliation.
        case H_WahChoKi:
            b.hit(target,8+2*u,b[SHRINK]);
            block=8+2*u; extra=1+u; break;
        case H_WahSweep: dmg=8+3*u; aoe=true; break;
        case H_WahTouch: dmg=6+2*u; vuln=1+u; break;
    }
}

// Bitsets are relative to the first type of a role. Fallbacks stay inside
// the same role if the small pool has no matching power or rarity left.
D int pool_first(int role) { return role==5?71:32+role*8; }
D int pool_all(int role) { return role==4?127:role==5?31:255; }
D int pool_common(int role) {
    switch(role) {
        case 1:return 0xd6; // Backflip, DaggerSpray, Deflect, Slice, SuckerPunch
        case 2:return 0x99; // BeamCell, GoForTheEyes, Leap, SweepingBeam
        case 3:return 0xce; // AstralPulse, CelestialMight, CloakOfStars, GatherLight, SolarStrike
        case 4:return 0x76; // Defile, Defy, Reap, Sow, Wisp
        default:return 0x18;
    }
}
D int pool_rare(int role) { return role==1?1:role==2?64:role==3?16:role==4?0:4; }
D int pool_attack(int role) {
    return role==1?0xcc:role==2?0x8d:role==3?0xb6:role==4?0x33:31;
}
