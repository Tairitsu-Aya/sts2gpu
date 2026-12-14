// StandardActMap pruning and layout. A lane owns the same directed graph from
// initial assignment through repair. No host graph lookup or replay is involved.
// Children are ordered by first insertion during the seven walks. The entrance
// and first boss are outside the grid (rows 0 and height + 1 respectively).
#define MAP_FN __device__ __noinline__
#undef D
#define D __device__ __forceinline__
struct RouteMapPass {
    Route& r;
    int h;
    D int tile(int y,int x) const { return r.tile(y,x); }
    D int children(int y,int x) const { return r.exits(y,x); }
    D int occupied(int y) const {
        int m=0;
        for(int x=0;x<7;++x) if(tile(y,x)) m|=1<<x;
        return m;
    }
    D int parents(int y,int x) const {
        if(!y) return 0;
        if(y==1) return 8;
        if(y>h) return occupied(h);
        int m=0;
        for(int j=max(x-1,0); j<=min(6,x+1);++j)
            if(children(y-1,j)&(1<<x)) m|=1<<j;
        return m;
    }
    D int first(int y,int x,int mask) const {
        if(!y || y==h || !(mask&(mask-1))) return __ffs(mask)-1;
        int best=4, chosen=-1;
        while(mask) {
            int j=__ffs(mask)-1;
            int index=(r.word(R_CHILD_ORDER+(y-1)*2)>>(2*(2*x+j+1)))&3;
            if(index<best) { chosen=j; best=index; }
            mask&=mask-1;
        }
        return chosen;
    }
    D void unlink(int y,int x,int child) {
        if(y && y<h) r[R_EDGES+y-1]&=~(1<<(2*x+1+child));
    }
    D void link(int y,int x,int child) {
        if(y && y<h) r[R_EDGES+y-1]|=1<<(2*x+1+child);
    }
    D void erase(int y,int x) {
        int m=parents(y,x);
        while(m) { unlink(y-1,__ffs(m)-1,x); m&=m-1; }
        r[R_EDGES+y-1]&=~(7<<(3*x));
        r.put(y,x,0);
    }
    D int col(u64 path,int y) const { return int(path>>(3*y))&7; }
    MAP_FN bool prune(u64 path,int a,int b) {
        bool changed=false;
        for(int y=a;y<b;++y) {
            int x=col(path,y);
            if(!y) continue;
            if(!tile(y,x)) return true;
            int in=parents(y,x), out=children(y,x);
            if(__popc(in)>1 || __popc(out)>1) continue;
            if(y>1 && in && __popc(children(y-1,__ffs(in)-1))==1) continue;
            bool blocked=false;
            for(int k=y;k<b;++k) {
                int j=col(path,k);
                if(__popc(children(k,j))>1 && __popc(parents(k,j))==1) { blocked=true; break; }
            }
            if(blocked) continue;
            if(__popc(parents(b,col(path,b)))==1) return false;
            if(out) {
                int j=__ffs(out)-1;
                if(j!=col(path,y+1) && __popc(parents(y+1,j))==1) continue;
            }
            erase(y,x);
            changed=true;
        }
        return changed;
    }
    MAP_FN bool break_edges(u64 path,int a,int b) {
        bool changed=false;
        for(int y=a;y<b;++y) {
            int x=col(path,y), j=col(path,y+1);
            if(__popc(children(y,x))>=2 && __popc(parents(y+1,j))!=1) {
                unlink(y,x,j); changed=true;
            }
        }
        return changed;
    }
    // An ordered pair of columns occupies one of 49 bits. Two paths that
    // coincide at an interior vertex can never form a duplicate. Work from
    // the common endpoint backwards to avoid enumerating unrelated paths.
    D u64 advance_pairs(u64 pairs,int y,bool reverse) const {
        u64 result=0;
        while(pairs) {
            int index=__ffsll(pairs)-1;
            pairs&=pairs-1;
            int x=index/7, v=index%7;
            int left=reverse?parents(y,x):children(y,x);
            int right=reverse?parents(y,v):children(y,v);
            while(left) {
                int k=__ffs(left)-1; left&=left-1;
                result|=u64(right)<<(7*k);
            }
        }
        return result;
    }
    static constexpr int PAIRS=R_SCRATCH+54;
    MAP_FN bool pair_suffix(int a,int x,int b,int j) {
        u64 pairs=1ULL<<(8*j);
        for(int y=b-1;y>a;--y) {
            u64 possible=advance_pairs(pairs,y+1,true);
            pairs=0;
            while(possible) {
                int k=__ffsll(possible)-1; possible&=possible-1;
                if(k/7<k%7 && tile(y,k/7)==tile(y,k%7)) pairs|=1ULL<<k;
            }
            if(!pairs) return false;
            r.set_word(PAIRS+2*y,pairs);
        }
        return (advance_pairs(pairs,a+1,true)&(1ULL<<(8*x)))!=0;
    }
    // Lowest matching sequence above the previous one. A tight prefix may
    // need to backtrack to its last available larger digit, but never twice.
    MAP_FN u64 next_signature(int a,int x,int b,u64 lower) const {
        int y=a+1, backup=-1;
        u64 frontier=1ULL<<(8*x), key=0, savedKey=0, savedFrontier=0;
        bool tight=true;
        for(int limit=0;limit<36;++limit) {
            if(y==b && !tight) return key;
            u64 equal=0, higher=0;
            if(y<b) {
                int shift=3*(b-1-y), floor=tight?int((lower>>shift)&7):0;
                int digit=8;
                u64 candidates=advance_pairs(frontier,y-1,false)&r.word(PAIRS+2*y);
                while(candidates) {
                    int k=__ffsll(candidates)-1, t=tile(y,k/7);
                    candidates&=candidates-1;
                    if(t==floor) equal|=1ULL<<k;
                    else if(t>floor && t<=digit) {
                        if(t<digit) {higher=0;digit=t;}
                        higher|=1ULL<<k;
                    }
                }
                if(higher) {
                    backup=y; savedFrontier=higher; savedKey=key|(u64(digit)<<shift);
                }
                if(tight && equal) {
                    key|=u64(floor)<<shift; frontier=equal; ++y; continue;
                }
            }
            if(backup<0) return 0;
            y=backup+1; key=savedKey; frontier=savedFrontier; tight=false; backup=-1;
        }
        return 0;
    }
    // Fixed endpoints make each ordinal type key a sequence of 3-bit
    // digits. Iterate distinct keys in ascending order, storing at most
    // seven paths (any two must be disjoint in every interior row). The
    // traversal work space is independent of the total number of paths.
    MAP_FN bool duplicate(int a,int x,int b,int j,Rng& g) {
        constexpr int REACH=R_SCRATCH, PATHS=R_SCRATCH+36;
        int reach=1<<j;
        r[REACH+b]=reach;
        for(int y=b-1;y>=a;--y) {
            int m=0;
            while(reach) { m|=parents(y+1,__ffs(reach)-1); reach&=reach-1; }
            r[REACH+y]=reach=m;
        }
        int initial=children(a,x)&r[REACH+a+1];
        if(__popc(initial)<2 || !(reach&(1<<x))) return false;
        if(!pair_suffix(a,x,b,j)) return false;
        u64 interior=0;
        for(int y=a+1;y<b;++y) interior|=1ULL<<(3*y);
        u64 lower=0;
        int passes=0, visits=0;
        while(true) {
            if(++passes>512) {r.unsupported(5,503);return false;}
            int y=a,count=0;
            u64 best=next_signature(a,x,b,lower), path=u64(x)<<(3*a);
            if(!best) return false;
            visits=0;
            // Keep DFS progress in a register, independently of map-repair
            // scratch rows. Four bits per depth record how many children have
            // been visited: depths 0..15, including up to seven at the root.
            u64 cursor=0;
            while(y>=a) {
                if(++visits>32768) {
                    r[910]=a;r[911]=x;r[912]=b;r[913]=j;r[914]=y;r[915]=passes;
                    r.set_word(916,cursor);r.set_word(918,best);
                    r.unsupported(5,504);return false;
                }
                int cell=col(path,y);
                int more=children(y,cell)&r[REACH+y+1];
                int depth=4*y, ordinal=int((cursor>>depth)&15);
                if(ordinal>=__popc(more)) { --y; continue; }
                cursor=(cursor&((1ULL<<depth)-1))|(u64(ordinal+1)<<depth);
                for(int rank=0;rank<ordinal;++rank) more&=~(1<<first(y,cell,more));
                int k=first(y,cell,more);
                if(y+1<b) {
                    if(tile(y+1,k)!=int((best>>(3*(b-y-2)))&7)) continue;
                    ++y;
                    path=(path&((1ULL<<(3*y))-1)) | (u64(k)<<(3*y));
                    continue;
                }
                bool shared=false;
                for(int p=0;p<count;++p) {
                    u64 diff=path^r.word(PATHS+2*p);
                    if(((diff|(diff>>1)|(diff>>2))&interior)!=interior) { shared=true; break; }
                }
                if(!shared) {
                    if(count>=7) {r.unsupported(5,508);return false;}
                    r.set_word(PATHS+2*count,path|(u64(j)<<(3*b)));
                    ++count;
                }
            }
            if(!count) return false;
            lower=best;
            if(count==1) continue;
            Rng child; child.init(g.next());
            for(int k=count-1;k>0;--k) {
                int p=child.index(k+1);
                u64 tmp=r.word(PATHS+2*p);
                r.set_word(PATHS+2*p,r.word(PATHS+2*k)); r.set_word(PATHS+2*k,tmp);
            }
            int pruned=0;
            for(int k=0;k<count && pruned<count-1;++k)
                if(prune(r.word(PATHS+2*k),a,b)) ++pruned;
            if(pruned) return true;
            for(int k=0;k<count;++k)
                if(break_edges(r.word(PATHS+2*k),a,b)) return true;
        }
    }
    // The reference compares "col,row-endCol,endRow-..." strings ordinally.
    // "0-" (Ancient) sorts after "0,..." and before "1,...".
    D int ordinal_row(int k) const {
        return k==0?1:k<=7?k+9:k-6;
    }
    D int row_ordinal(int y) const { return y==1?0:y>=10?y-9:y+6; }
    // Two bitsets in reference order. A pair can merge at a destination
    // only after visiting distinct nodes of equal type on every inner row.
    // Propagate all such pairs once per fork. No RNG is consumed by the filter.
    MAP_FN void endpoints(int a,int x,u64& lo,u64& hi) const {
        u64 pairs=1ULL<<(8*x);
        lo=hi=0;
        for(int y=a+1;y<=h+1 && pairs;++y) {
            u64 next=advance_pairs(pairs,y-1,false);
            pairs=0;
            while(next) {
                int k=__ffsll(next)-1; next&=next-1;
                int left=k/7,right=k%7;
                if(left==right && y>=a+2) {
                    int bit=16*left+row_ordinal(y);
                    if(bit<64)lo|=1ULL<<bit;else hi|=1ULL<<(bit-64);
                }
                if(left<right && y<=h && tile(y,left)==tile(y,right)) pairs|=1ULL<<k;
            }
        }
    }
    MAP_FN bool prune_first(Rng& g) {
        for(int x=0;x<7;++x) for(int k=0;k<16+(x==0);++k) {
            int a=k==16?0:ordinal_row(k);
            if(a>=h || (a && !tile(a,x))) continue;
            int sx=a?x:3, m=children(a,sx);
            if(__popc(m)<2) continue;
            // Identical sibling types are necessary for a duplicate.
            int siblingTypes=r.neighbor_types(a+1,m);
            if(__popc(siblingTypes)==__popc(m)) continue;
            u64 lo,hi;
            endpoints(a,sx,lo,hi);
            while(lo || hi) {
                int bit=lo?__ffsll(lo)-1:63+__ffsll(hi);
                if(lo) lo&=lo-1; else hi&=hi-1;
                int b=ordinal_row(bit&15),j=bit>>4;
                if(duplicate(a,sx,b,j,g)) return true;
                if(r[R_OUTCOME]) return false;
            }
        }
        return false;
    }
    MAP_FN bool repair(int kind,int want,Rng& g) {
        for(int y=2;y<h;++y) for(int x=0;x<7;++x) want-=tile(y,x)==kind;
        if(want<=0) return false;
        int n=0;
        for(int kind2=0;kind2<(kind==R_UNKNOWN?1:2);++kind2) {
            int offset=n;
            for(int x=0;x<7;++x) for(int y=2;y<h;++y)
                if(tile(y,x)==(kind2?R_UNKNOWN:R_MONSTER)) r[R_SCRATCH+n++]=8*y+x;
            Rng child; child.init(g.next());
            for(int i=n-1;i>offset;--i) {
                int j=offset+child.index(i-offset+1), tmp=r[R_SCRATCH+j];
                r[R_SCRATCH+j]=r[R_SCRATCH+i]; r[R_SCRATCH+i]=tmp;
            }
        }
        bool changed=false;
        for(int i=0;i<n && want;++i) {
            int id=r[R_SCRATCH+i], y=id>>3, x=id&7;
            if(kind==R_CAMP && (y<5 || y>=h-2)) continue;
            if(kind==R_ELITE && y<6) continue;
            if(r.forbidden(y,x)&(1<<kind)) continue;
            r.put(y,x,kind); --want; changed=true;
        }
        return changed;
    }
    D void move(int y,int x,int to) {
        int out=children(y,x), in=parents(y,x), t=tile(y,x);
        erase(y,x);
        r.put(y,to,t);
        while(in) { link(y-1,__ffs(in)-1,to); in&=in-1; }
        while(out) { link(y,to,__ffs(out)-1); out&=out-1; }
    }
    D int gap(int x,int others) const {
        int lo=others&((1<<x)-1), hi=others&~((1<<x)-1);
        return min(lo?x-31+__clz(lo):8,hi?__ffs(hi)-1-x:8);
    }
    MAP_FN void layout() {
        int filled=0;
        for(int y=1;y<=h;++y) filled|=occupied(y);
        int shift=int(!(filled&96))-int(!(filled&3));
        if(shift) for(int y=1;y<=h;++y) {
            int& cells=r[R_TYPES+y-1]; int& edges=r[R_EDGES+y-1];
            cells=shift>0?cells<<3:cells>>3;
            edges=shift>0?edges<<3:edges>>3;
        }
        for(int y=1;y<=h;++y) {
            bool changed;
            int ordered=0, m=occupied(y), n=0, scans=0;
            for(int x=0;x<7;++x) if(m&(1<<x)) ordered|=x<<(3*n++);
            do {
                if(++scans>64) {r.unsupported(5,505);return;}
                changed=false;
                for(int i=0;i<n;++i) {
                    int x=(ordered>>(3*i))&7;
                    int links=children(y,x)|parents(y,x);
                    if(!links) continue;
                    int left=max(0,30-__clz(links)), right=min(6,__ffs(links));
                    int others=m&~(1<<x), bestGap=gap(x,others), to=x;
                    for(int j=left;j<=right;++j) {
                        if(others&(1<<j)) continue;
                        int score=gap(j,others);
                        if(score>bestGap) { to=j; bestGap=score; }
                    }
                    if(to==x) continue;
                    move(y,x,to);
                    ordered=(ordered&~(7<<(3*i)))|(to<<(3*i));
                    changed=true; m=others|(1<<to);
                }
            } while(changed);
        }
        for(int y=1;y<=h;++y) for(int x=0;x<7;++x) if(tile(y,x)) {
            int in=parents(y,x), out=children(y,x);
            if(__popc(in)!=1 || __popc(out)!=1) continue;
            int a=__ffs(in)-1,b=__ffs(out)-1;
            int to=x+(x<a && x<b)-(x>a && x>b);
            if(to!=x && !tile(y,to)) move(y,x,to);
        }
    }
};

MAP_FN void Route::finish_map(Rng& g,int rests,int shops,int elites,int unknowns) {
    RouteMapPass p{*this,length()};
    for(int i=0;i<3;++i) {
        int iterations=0;
        while(p.prune_first(g)) {
            if(++iterations>50) { unsupported(5,iterations); return; }
        }
        if((*this)[R_OUTCOME]) return;
        bool changed=p.repair(R_MERCHANT,shops,g);
        changed|=p.repair(R_ELITE,elites,g);
        changed|=p.repair(R_CAMP,rests,g);
        changed|=p.repair(R_UNKNOWN,unknowns,g);
        if(!changed) break;
    }
    // SpoilsActMap stops after PruneAndRepair. Only StandardActMap
    // centers, spreads, and straightens the remaining coordinates.
    if(!(*this)[R_SPOILS]) p.layout();
}
#undef MAP_FN
#undef D
#define D __device__ inline
