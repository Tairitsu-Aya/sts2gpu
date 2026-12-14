// Warp-aggregated histogram and exclusive offsets for full campaign transitions.
// The only permutation is execution order. Actions and state remain at lane i.
extern "C" __global__ void dispatch_index(int n, const int *battle, const int *route,
        const long long *action, int *counts, int *tags, int *within, int kind) {
    int i=blockIdx.x*blockDim.x+threadIdx.x;
    if(i>=n)return;
    int phase=route[5*n+i],a=int(action[i]),k;
    if(unsigned(a)>=64 || unsigned(phase)>11)k=31;
    else if(phase)k=phase==2?16+(a&7):phase;
    else if(!a)k=32+unsigned(route[6*n+i])%88;
    else if(a>=21 && (a<30 || a>=60)) k=120+(a&7);
    else {
        int hand=a>=30?(a-30)%10:(a-1)/2;
        int id=(unsigned(battle[(42+hand)*n+i])&2047u)>>1;
        k=128+(kind==1?route[250*n+i]:int(id%896));
    }
    unsigned live=__activemask();
    unsigned match=__match_any_sync(live,k);
    int leader=__ffs(match)-1,lane=threadIdx.x&31;
    int base=0;
    if(lane==leader)base=atomicAdd(counts+k,__popc(match));
    base=__shfl_sync(match,base,leader);
    within[i]=base+__popc(match&((1u<<lane)-1));
    tags[i]=k;
}

extern "C" __global__ void dispatch_scan(int *counts) {
    // One 128-thread CTA, eight bins per register tile.
    __shared__ int sums[4];
    int t=threadIdx.x,lane=t&31,warp=t>>5,values[8],total=0;
    #pragma unroll
    for(int j=0;j<8;++j){values[j]=total;total+=counts[8*t+j];}
    int prefix=total;
    #pragma unroll
    for(int offset=1;offset<32;offset*=2) {
        int a=__shfl_up_sync(0xffffffff,prefix,offset);
        if(lane>=offset)prefix+=a;
    }
    if(lane==31)sums[warp]=prefix;
    __syncthreads();
    prefix-=total;
    for(int j=0;j<warp;++j)prefix+=sums[j];
    #pragma unroll
    for(int j=0;j<8;++j)counts[8*t+j]=prefix+values[j];
}

extern "C" __global__ void dispatch_scatter(int n,const int *counts,const int *tags,
        const int *within,const long long *actions,long long *packed) {
    int i=blockIdx.x*blockDim.x+threadIdx.x;
    if(i>=n)return;
    int idx=counts[tags[i]]+within[i];
    packed[i]=actions[i];packed[n+idx]=i;
}

// Stable, block-local partition. One 128-thread block covers 4096 neighbouring
// lanes. Preserve spatial locality when grouping common plays and end turns.
// The per-bin ranks use warp order, so no inter-block counters are necessary.
extern "C" __global__ void dispatch_local(int n,const int* battle,const int* route,
        const long long* actions,long long* packed) {
    __shared__ unsigned short ranks[4096];
    __shared__ unsigned short counts[16*128];
    __shared__ int totals[4];
    int t=threadIdx.x, lane=t&31, warp=t>>5;
    int base=blockIdx.x*4096;
    for(int j=t;j<16*128;j+=128) counts[j]=0;
    __syncthreads();
    #pragma unroll 2
    for(int j=t;j<4096;j+=128) {
        int i=base+j;
        int key=15;
        if(i<n) {
            long long raw=actions[i];
            packed[i]=raw;
            int phase=route[5*n+i];
            if(raw>=0 && raw<64 && unsigned(phase)<12) {
                int a=int(raw);
                if(phase) key=4+phase;
                else if(!a)key=0;
                else if((a>=21 && a<30) || a>=60)key=4;
                else {
                    int slot=a>=30?(a-30)%10:(a-1)/2;
                    int card=((battle[(42+slot)*n+i]&2047)-1)/2;
                    key=card==7?1:card==17?2:3;
                }
            }
        }
        // Padding goes in the last bin and cannot precede any valid lane.
        unsigned match=__match_any_sync(0xffffffff,key);
        int pos=key*128+(j>>5);
        if(lane==__ffs(match)-1)counts[pos]=__popc(match);
        ranks[j]=(pos<<5)+__popc(match&((1u<<lane)-1));
    }
    __syncthreads();
    int local[16],sum=0;
    #pragma unroll
    for(int j=0;j<16;++j) {local[j]=sum;sum+=counts[16*t+j];}
    int prefix=sum;
    #pragma unroll
    for(int d=1;d<32;d*=2) {
        int x=__shfl_up_sync(0xffffffff,prefix,d);
        if(lane>=d)prefix+=x;
    }
    if(lane==31)totals[warp]=prefix;
    __syncthreads();
    prefix-=sum;
    for(int w=0;w<warp;++w)prefix+=totals[w];
    #pragma unroll
    for(int j=0;j<16;++j)counts[16*t+j]=prefix+local[j];
    __syncthreads();
    for(int j=t;j<4096 && base+j<n;j+=128) {
        int packed_rank=ranks[j];
        int dest=counts[packed_rank>>5]+(packed_rank&31);
        packed[n+base+dest]=base+j;
    }
}
