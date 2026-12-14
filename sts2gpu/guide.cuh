// Deterministic smoke-test policy. The only inputs are the same public
// feature vector and action mask as PPO. No seed, private piles or RNG.
namespace guide {
D int dec(float x, int m) { return __float2int_rn(x*m); }
D int quality(int t) {
    switch (t) {
        case DemonForm: case Inflame: case Offering: case H_Adrenaline:
        case H_Ftl: case H_Supercritical: case H_Comet: return 10;
        case Impervious: case TwinStrike: case H_Dash: case H_SuckerPunch:
        case H_BeamCell: case H_GoForTheEyes: case H_GatherLight: case H_SolarStrike:
        case H_Defile: case H_Wisp: case H_WahCho: case H_WahTouch: return 9;
        case Uppercut: case ShrugItOff: case H_Deflect: case H_Slice:
        case H_LegSweep: case H_Leap: case H_CloakOfStars: case H_GammaBlast:
        case H_Reap: case H_Sow: case H_WahChoKi: return 8;
        case PommelStrike: case FiendFire: case BattleTrance: case H_Backflip:
        case H_Defy: case H_Parse: case H_CelestialMight: case H_Skim: return 7;
        case Bludgeon: case IronWave: case H_WahSweep: case Whirlwind: return 6;
        case StrikeIronclad: return 1;
        case DefendIronclad: return 2;
        default: return 4;
    }
}
D int attack(int t, int u, int strength, const float *f) {
    int base=6+u*3;
    int k=1;
    switch(t) {
        case Bash: base=8+2*u; break;
        case TwinStrike: base=5+2*u; k=2; break;
        case Bludgeon: base=32+10*u; break;
        case Uppercut: base=13; break;
        case H_Unleash: base=dec(f[24],8)+6+3*u; break;
        case H_FoolishShot: base=15+5*u+dec(f[27],8); break;
        case H_FallingStar: base=8+4*u; break;
        case H_Neutralize: base=3+u; break;
        case H_Ftl: base=5+u; break;
        case H_Dash: base=10+3*u; break;
        case H_Comet: base=33+11*u; break;
        case H_Reap: base=27+6*u; break;
        case H_Sow: base=12+4*u; break;
        case H_Bury: base=52+11*u; break;
        case H_GammaBlast: base=13+5*u; break;
        case H_CelestialMight: base=6; k=3+u; break;
        case BodySlam: base=dec(f[33],30); break;
        case Whirlwind: base=5+3*u; k=dec(f[32],3); break;
        case FiendFire: base=7+3*u; k=dec(f[44],10)-1; break;
    }
    return max(0,(base+strength)*k);
}
D int battle(const float *f,int a) {
    int net=dec(f[95],30), turn=dec(f[36],10), enc=dec(f[20],19);
    bool big=enc==8||enc==13||enc>=18;
    if (!a) return 0;
    if (a>=27) return -100;
    if(a>=21) {
        int p=dec(f[12+(a-21)/2],5);
        if(p==2) return net>=10?115:-1;
        if(p==3) return big || net>=15?121:-1;
        if(p==5) return (f[32]<.34f && f[44]>.15f && (big || net>10))?98:-1;
        return net>=12 || big || (p==4 && f[56]>0)?115:-1;
    }
    int slot=(a-1)/2, card=dec(f[64+slot*3],1500), t=type(card), u=upgraded(card);
    int e=(a&1)?48:56;
    int hp=dec(f[e],100)+dec(f[e+1],20);
    int d=attack(t,u,dec(f[34],10),f);
    if(f[e+3]>0) d=d*3/2;
    bool single=targeted(t) && t!=Tremble && t!=H_LegSweep && t!=H_Defy;
    if (t==H_FoolishShot && f[25]>0) return -2;
    if (single && d>=hp) return 170+d;
    // A small deck can otherwise spend two energy on recurring defense
    // and retain its last two-cost attack indefinitely.
    if(t==H_Sow && turn>=12) return 105;
    if (t==Inflame || t==DemonForm) return (big||hp>=48||turn<=2)?125:48;
    if (t==H_Adrenaline || t==H_Wisp || t==H_DoubleEnergy || t==H_Supercritical) return 129;
    if (t==Offering) return f[0]>.20f && f[44]<.75f?103:-2;
    if (t==BattleTrance || t==H_Parse || t==H_Skim) return f[44]<.6f?86:1;
    if (t==H_Bodyguard || t==H_Zap) return 88;
    if (t==H_Dualcast) return f[23]>0?69:-2;
    if (t==H_Venerate) return f[22]<.38f?71:10;
    if (t==H_Neutralize || t==H_BeamCell || t==H_GoForTheEyes || t==H_FallingStar) return 115;
    if (t==H_SolarStrike || t==H_Ftl) return 89;
    if (t==H_GatherLight || t==H_WahCho || t==H_Dash || t==H_WahChoKi || t==IronWave) return net>=3?92:62;
    if (t==H_Survivor) return net>=5?80:5;
    if (t==Impervious) return net>=12?109:1;
    if (t==DefendIronclad || t==H_Deflect || t==H_Leap || t==H_CloakOfStars) return net>=5?72:1;
    if (t==ShrugItOff || t==H_Backflip || t==H_LegSweep || t==H_Defy) return net>=4?86:21;
    if (t==Bash || t==Tremble || t==Thunderclap || t==Uppercut || t==H_WahTouch || t==H_GammaBlast)
        return f[e+3]<.34f?79:51;
    if(t==Bloodletting) return f[32]<.34f && f[44]>.15f && f[0]>.1f?84:-1;
    if(t==FiendFire) return d>=25?90:5;
    if(t==Barricade) return turn==1?20:-1;
    if(t==Whirlwind && d==0) return -1;
    int score=47+min(20,d/2);
    if(single && f[48]>0 && f[56]>0 && ((enc==19 && e==56)||(enc!=19 && f[e]<f[104-e]))) score+=7;
    return score;
}
D int score(const float *f,int p,int a) {
    if(p==3 && a==63) return 25;
    if(p>0 && a>=54) return -80;
    if(p>=14) return a?1:0;
    if(p==0 && a>=30) return a>=60?-5:51;
    int role=dec(f[93],5), act=dec(f[3],3);
    switch (p) {
        case 0:return battle(f,a);
        case 1:{
            int id=dec(f[21+a],46);
            return id==16?15:id==21?12:id==18?10:id==20?9:id==23?6:
                   id==137||id==138||id==164||id==168||id==191||id==195?16:
                   id==101||id==116||id==97||id==115||id==112?8:1;
        }
        case 2:{
            int room=dec(f[21+a],6);
            return room==4?10:room==2 && f[2]>.28f?9:room==1?8:room==6?1:room==5?6:4;
        }
        case 3:
            if(a==11) return 17;
            if(a>=8) return -1;
            if(a<4) return a==0 ? (act==1?5:6) : 19;
            return a==7?3:quality(type(dec(f[17+a],46)));
        case 4:
            if(!a) return 5;
            if(a<=5) return quality(type(dec(f[20+a],46)));
            if(a<=8) {
                int item=dec(f[20+a],46);
                return item>=1 && item<=5?9:6;
            }
            if(a<=11) return f[2]>.15f?6:4;
            return a==12 && f[6]>.31f ? 7 : 0;
        case 5: return a ? (f[0]<f[1]*.68f?0:2):1;
        case 6:return a;
        case 7:{
            int event=dec(f[15],9);
            if(event==1 || event==2 || event==3 || event==4 || event==9) return a==1;
            return a==0;
        }
        case 8:{
            int id=type(dec(f[31+a],1500));
            return id==H_Dualcast||id==H_Zap||id==H_Neutralize||id==H_FoolishShot?13:
                id==Bash?8:quality(id);
        }
        case 9: case 11:
            if (!a) return -1;
            return 20-quality(type(dec(f[31+a],1500)));
        case 10:{
            if (!a || a>2) return a?2:0;
            int q=0;
            for(int j=0;j<3;j++) q+=quality(type(dec(f[21+3*(a-1)+j],46)));
            return q;
        }
        case 12:return a;
        case 13:return 20-quality(type(dec(f[64+(a-1)*3],1500)));
    }
    return role;
}
}
extern "C" __global__ void guide_step(int n, const float *features, const u64 *legal, long long *actions) {
    int i=blockIdx.x*blockDim.x+threadIdx.x;
    if (i>=n) return;
    const float *f=features+i*96;
    int phase=guide::dec(f[5],20), best=-10000, action=0;
    u64 m=legal[i];
    while (m) {
        int a=__ffsll(m)-1;
        m&=m-1;
        int score=guide::score(f,phase,a);
        if (score>best) { best=score; action=a; }
    }
    actions[i]=action;
}

// Optional bank discovery heuristic. It deliberately sees exactly the same
// public tensor and legal bits as the actor. The original Guide is unchanged.
namespace discovery {
using guide::dec;
D int value(int t) {
    switch(t) {
        case N_Apotheosis:case N_HandOfGreed:case N_MasterOfStrategy:
        case N_Shockwave:case N_Catastrophe:return 17;
        case N_DemonForm:case N_Inflame:case N_Impervious:case N_Feed:
        case N_Adrenaline:case N_Footwork:case N_Afterimage:case N_NoxiousFumes:
        case N_Glacier:case N_Defragment:case N_EchoForm:case N_Buffer:
        case N_BigBang:case N_ChildOfTheStars:case N_Comet:case N_Genesis:
        case N_NecroMastery:case N_Reanimate:case N_Haunt:case N_SentryMode:
        case N_MythicForm:case N_Ecstasy:case N_ExplosiveArrows:case N_LockedIn:
        case N_HarmonicShield:case N_Coda:return 14;
        case N_FlameBarrier:case N_Armaments:case N_Juggernaut:case N_Uppercut:
        case N_Backstab:case N_LegSweep:case N_PiercingWail:case N_Dash:
        case N_BouncingFlask:case N_Predator:case N_CloakAndDagger:
        case N_BallLightning:case N_ColdSnap:case N_Coolheaded:case N_Hotfix:
        case N_Loop:case N_BootSequence:case N_Sunder:case N_ChargeBattery:
        case N_SolarStrike:case N_GatherLight:case N_ShiningStrike:case N_Arsenal:
        case N_GraveWarden:case N_Graveblast:case N_CaptureSpirit:case N_Friendship:
        case N_Scourge:case N_Deathbringer:case N_SpiritOfAsh:case N_DrainPower:
        case N_Fetch:case N_Defy:case N_Bury:case N_Defile:case N_Sow:
        case N_ChoFirm:case N_ChoReady:case N_WahChoKi:case N_WahCho:case N_KiWhip:
        case N_QuickShot:case N_RainShot:case N_HeavyShot:case N_ShowOff:
        case N_Growth:case N_Optimism:case N_RhythmStrike:
        case N_FlashOfSteel:case N_DarkShackles:case N_Finesse:return 11;
        case N_DaggerSpray:case N_PoisonedStab:case N_DeadlyPoison:
        case N_BladeDance:case N_Backflip:case N_EscapePlan:case N_SuckerPunch:
        case N_Anger:case N_TwinStrike:case N_ShrugItOff:case N_IronWave:
        case N_Whirlwind:case N_PommelStrike:case N_Headbutt:case N_ShadowShield:
        case N_Leap:case N_SweepingBeam:case N_CompileDriver:case N_Chill:
        case N_Reflect:case N_GammaBlast:case N_CelestialMight:case N_CloakOfStars:
        case N_Severance:case N_Poke:case N_Reap:case N_SicEm:
        case N_WahTouch:case N_WahSweep:case N_TwinShot:case N_WahBlast:return 9;
        default:return guide::quality(t);
    }
}
D int score(const float* f,int p,int a) {
    int score=guide::score(f,p,a);
    if(p==0) {
        if(!a || (a>=21 && a<30) || a>=60)return score;
        int slot=a<21?(a-1)/2:(a-30)%10;
        int c=dec(f[64+slot*3],1500);
        if(c<=0)return score;
        int t=type(c),net=dec(f[95],30),turn=dec(f[36],10);
        if(score>=170 && card_kind(t)==1)return score;
        if(t==N_Apotheosis || t==N_BigBang || t==N_Adrenaline)return 165;
        if(t==N_ShrugItOff || t==N_Backflip || t==N_Finesse || t==N_Coolheaded ||
           t==N_GraveWarden || t==N_ChargeBattery || t==N_CloakAndDagger)return net>=3?97:58;
        if(t==N_Reanimate || t==N_NecroMastery || t==N_Glacier || t==N_EchoForm ||
           t==N_ChildOfTheStars || t==N_Hotfix || t==N_Defragment)return 127;
        if(t==N_FlameBarrier || t==N_Impervious || t==N_PiercingWail ||
           t==N_DarkShackles || t==N_BootSequence || t==N_ShadowShield ||
           t==N_ChoFirm || t==N_HarmonicShield || t==N_Footwork)
            return net>5?108:card_kind(t)==3?80:2;
        if(t==N_FlashOfSteel || t==N_MasterOfStrategy || t==N_BattleTrance ||
           t==N_Hotfix || t==N_Genesis)return f[44]<.8f?125:5;
        if(t==N_Dualcast) return (dec(f[22],256)&15)?86:-2;
        if(t==N_Unleash) return f[24]>.5f?113:56;
        if(t==N_Malaise || t==N_Shockwave)return 105;
        if(t==N_Sunder || t==N_Dash || t==N_FallingStar || t==N_Feed)return 109;
        if(card_kind(t)==3 && value(t)>=9)return turn<=3?106:60;
        if(card_kind(t)==1 && t!=N_FoolishShot && t!=N_Whirlwind) {
            int bias=turn>8?32:0;
            if(f[65+slot*3]==0)bias+=34;
            if(t==StrikeIronclad)return score+bias;
            return max(score,54+value(t))+bias;
        }
        return score;
    }
    if(a>=54)return score;
    if(p==3) {
        if(!a)return f[6]>.65f?9:f[6]>.49f?7:6;
        if(a<=3 || a==12 || a==14 || a==15 || a>=45)return 25;
        int j=a>=4 && a<=6?17+a:(a>=18 && a<=20?7+a:-1);
        if(j>=0) {
            int c=dec(f[j],46);
            if(c<=0)return -1;
            return value(type(c))+upgraded(c);
        }
    }
    if(p==4 && a>=1 && a<=5)return value(type(dec(f[20+a],46)));
    if(p==4 && a==12 && f[6]>=.36f)return 9;
    if(p==8 && a>=1 && a<=53)return max(score,value(type(dec(f[31+a],1500))));
    if((p==9 || p==11) && a>=1 && a<=53)return 20-value(type(dec(f[31+a],1500)));
    return score;
}
}

extern "C" __global__ void discovery_step(int n,const float* features,const u64* legal,long long* actions) {
    int i=blockIdx.x*blockDim.x+threadIdx.x;
    if(i>=n)return;
    const float* f=features+i*96;
    int phase=guide::dec(f[5],20),best=-10000,action=0;
    for(u64 m=legal[i];m;m&=m-1) {
        int a=__ffsll(m)-1;
        int s=discovery::score(f,phase,a);
        if(s>best){best=s;action=a;}
    }
    actions[i]=action;
}
