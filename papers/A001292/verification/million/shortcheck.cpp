// Independent short-cut verification. Use exact remainders and the
// elementary digit recurrence from the start of the word in field 1.
// At later fields evaluate same-width runs by their closed form.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <omp.h>

using I=std::uint32_t;
using U=std::uint64_t;
using std::vector;
constexpr I M=1000000;
static void need(bool a){if(!a)std::abort();}
static vector<I> primes;
static I base[M+1],digits[M+1];
static char text[6000000];

static I field_after(I p,I old){
    for(U q=U(old)+p;q<(1u<<31);q+=p){
        bool prime=true;
        for(I j:primes){
            if(U(j)*j>q)break;
            if(q%j==0){prime=false;break;}
        }
        if(prime)return q;
    }
    std::abort();
}
static I power(U x,I e,I q){
    U result=1;
    while(e){
        if(e%2)result=result*x%q;
        x=x*x%q;e/=2;
    }
    return result;
}
struct Value{I w,t;};
struct Run{
    I first,last,before,factor,inv2;
    Value prefix;
};
struct Direct{
    I q;
    Run runs[7];
    Value read(I m,const Run& run)const{
        I count=m-run.first+1;
        I r=power(run.factor,count,q);
        U a=run.prefix.w;
        if(run.factor==1){
            a+=U(run.first+m)*count/2;
        }else{
            I c=(run.factor+q-1)%q;
            U left=(U(run.first)*c+1)%q;
            U right=(U(m+1)*c+1)%q;
            left=left*run.inv2%q; right=right*run.inv2%q;
            a=(a+left)*r+q-right;
        }
        return {I(a%q),I(U(run.prefix.t)*r%q)};
    }
    explicit Direct(I prime):q(prime){
        Value v{0,1};
        I first=1;
        for(auto& r:runs){
            I end=std::min(10*first-1,M),factor=(10*first)%q;
            I x=(factor+q-1)%q;
            I inv2=power(x,q-3,q);
            if(x)need((U(x)*x%q)*inv2%q==1);
            r={first,end,digits[first-1],factor,inv2,v};
            v=read(end,r);
            first*=10;
        }
    }
    Value get(I m)const{
        for(auto& r:runs)if(m<=r.last)return read(m,r);
        std::abort();
    }
    bool keep(I m,I k,I c)const{
        auto a=get(m),b=get(k);
        I t=(U(a.w)*b.t+U(1+q-a.t)*b.w)%q;
        return t==0||power(t,c,q)==1;
    }
};

struct Cut{I k,w,t;};
struct Count{U cuts=0,examined=0,first=0;};
static Count check(I p){
    Count z;
    I q=field_after(p,1),c=(q-1)/p;
    need(c*p==q-1);
    // A coarse filter. Populate it with a cyclic set of c distinct
    // roots of X^c=1, verifying the exact condition on each member.
    std::array<unsigned char,32768> keep{};
    for(I g=2;;++g){
        need(g<q);
        I b=power(g,p,q);
        vector<I> v;
        I h=1;
        do{
            v.push_back(h);
            need(v.size()<=c);
            h=U(h)*b%q;
        }while(h!=1);
        if(v.size()!=c)continue;
        std::sort(v.begin(),v.end());
        need(std::adjacent_find(v.begin(),v.end())==v.end());
        for(auto t:v){
            need(power(t,c,q)==1);
            keep[t%keep.size()]=1;
        }
        break;
    }
    keep[0]=1;
    // Resolve D(k) < 64 ceil((B+12)/64) with exact integer operations.
    I B=(10*digits[M]-1)/(3*p)+1;
    I stop=64*(1+(B+11)/64);
    vector<Cut> cuts;
    I w=0,t=1,j=0;
    for(I k=1;k<=M && digits[k]<stop;++k){
        while(j<digits[k]){
            w=(U(w)*10+text[j++]-'0')%q;
            t=U(t)*10%q;
        }
        if(k%2 && k%5)cuts.push_back({k,w,t});
    }
    z.cuts=cuts.size();
    I m0=std::lower_bound(digits+1,digits+M+1,3*p+1)-digits;
    const bool all=cuts.back().k<=m0;
    I a=0,b=1;
    vector<std::pair<I,I>> hits;
    for(I m=1;m<=M;++m){
        a=(U(a)*base[m]+m)%q;
        b=U(b)*base[m]%q;
        if(m<m0 || m%3!=1)continue;
        I r=q+1-b;
        auto test=[&](const Cut& x){
            I v=(U(a)*x.t+U(r)*x.w)%q;
            if(keep[v%keep.size()] && (v==0||power(v,c,q)==1)){
                hits.emplace_back(m,x.k);
            }
        };
        if(all){
            z.examined+=cuts.size();
            for(const Cut& x:cuts)test(x);
        }else{
            for(const Cut& x:cuts){
                if(x.k>m)break;
                ++z.examined;test(x);
            }
        }
    }
    Direct d(q);
    auto end=d.get(M);
    need(end.w==a&&end.t==b);
    z.first=hits.size();
    for(auto [m,k]:hits)need(d.keep(m,k,c));
    // Exclude every surviving pair in a further finite field.
    for(I j=0;j<10 && !hits.empty();++j){
        q=field_after(p,q);
        Direct table(q);
        hits.erase(std::remove_if(hits.begin(),hits.end(),[&](auto h){
            return !table.keep(h.first,h.second,(q-1)/p);
        }),hits.end());
    }
    need(hits.empty());
    return z;
}

int main(int argc,char**argv){
    I maxp=argc>1?std::atoi(argv[1]):2000000;
    need(maxp<=2000000);
    for(I m=1;m<=M;++m){
        I h=std::sprintf(text+digits[m-1],"%u",m);
        digits[m]=digits[m-1]+h;
        base[m]=1;
        while(h--)base[m]*=10;
    }
    need(digits[M]==5888896);
    vector<unsigned char> composite(2000001);
    for(I j=2;j<=2000000;++j)if(!composite[j]){
        primes.push_back(j);
        for(I i=2*j;i<=2000000;i+=j)composite[i]=1;
    }
    vector<I> todo;
    for(I p:primes)if(p>2000&&p<=maxp&&digits[M]>3*p)todo.push_back(p);
    double t=omp_get_wtime();
    U cuts=0,examined=0,first=0;
    for(I from=0;from<todo.size();){
        I to=std::min<I>(from+(from<512?128:4096),todo.size());
        #pragma omp parallel for schedule(dynamic,4) reduction(+:cuts,examined,first)
        for(I i=from;i<to;++i){
            auto z=check(todo[i]);
            cuts+=z.cuts;examined+=z.examined;first+=z.first;
        }
        std::printf("tested=%u last=%u delegated=%lu examined=%lu first=%lu t=%.2f\n",
                    to,todo[to-1],cuts,examined,first,omp_get_wtime()-t);
        std::fflush(stdout);
        from=to;
    }
    std::printf("PASS sequential short p<=%u count=%zu\n",maxp,todo.size());
}
