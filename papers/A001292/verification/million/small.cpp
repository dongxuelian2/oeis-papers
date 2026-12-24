#include "sieve.hpp"
#ifndef SIMPLE
#include <immintrin.h>
#endif
// For short cuts the full residue may depend on m. The terminal
// filter is used only when the prescribed digits contain the modulus.
bool possible(L r,U base,U v,U p){
    if(!r)return true;
    U h=0;
    while(!(r%base)){r/=base;++h;}
    if(h%p)return false;
    if(p==2){
        if(base==5)return r%5==1 || r%5==4;
        if(v-h>=3)return r%8==1;
    }
    if(p==5 && base==5 && v-h>=2)return modpow(r,4,25)==1;
    return true;
}
vector<U> goodcuts(U p){
    vector<U> ks;
    L r=0,s=0;
    for(U k=1;k<=N;k++){
        if(p>23){
            if(unit(k))ks.push_back(k);
            continue;
        }
        r=r*T[k]+k;
        s=(W(s)*T[k]+k)%q5;
        if(D[k]>=64 && !possible(r,2,64,p))continue;
        if(D[k]>=27 && !possible(s,5,27,p))continue;
        ks.push_back(k);
    }
    return ks;
}
bool goodm(U m,U p){
    if(p>23)return m%3==1;
    U a=m%9;
    if(a==2 || a==3 || a==5 || a==6)return false;

    return true;
}
U count_tests(U p){
    return p==2 ? 54 : p==3 ? 34 : p<=7 ? 23 : p<30 ? 15 : p<100 ? 11 : p<300 ? 9 : 7;
}
// Use a superset of the first field's allowed residues. Rounding each
// scaled row coefficient upward perturbs the sum by less than 2q.
// Each allowed value can enter its own bucket or the next one.
struct Pre {
    alignas(64) U mask[32]={};
    U q;
    explicit Pre(const Field& f):q(f.q){
        if(2*q>=(1u<<22))std::abort();
        for(U z:f.roots){
            U j=L(z)*1024/q;
            for(U a:{j,(j+1)&1023})mask[a>>5]|=1u<<(a&31);
        }
    }
    U coeff(U x)const{return ((L(x)<<32)+q-1)/q;}
    #ifndef SIMPLE
    unsigned allowed(const U* t,const U* w,U a,U b)const{
        auto u=_mm512_add_epi32(_mm512_mullo_epi32(_mm512_loadu_si512(t),_mm512_set1_epi32(a)),
                                 _mm512_mullo_epi32(_mm512_loadu_si512(w),_mm512_set1_epi32(b)));
        auto hit=_mm512_permutex2var_epi32(_mm512_load_si512(mask),_mm512_srli_epi32(u,27),
                                            _mm512_load_si512(mask+16));
        auto bits=_mm512_rolv_epi32(_mm512_set1_epi32(1),_mm512_srli_epi32(u,22));
        return _mm512_test_epi32_mask(hit,bits);
    }
    #endif
};
Counts sweep(U p){
    Counts h;
    vector<Field> f;
    vector<vector<Pair>> tabs;
    U q=1;
    for(U j=0;j<count_tests(p);j++){
        q=nextq(p,q);
        f.emplace_back(q,p);
        tabs.push_back(f.back().table(N));
    }
    auto cuts=goodcuts(p);
    auto &z=f[0];
    auto &v=tabs[0];
    vector<U> t,w;
    for(auto k:cuts){t.push_back(v[k].a);w.push_back(v[k].b);}
    Pre buckets(z);
    constexpr U block=1536;
    vector<Pair> rows(f.size());
    for(U off=0;off<cuts.size();off+=block){
        U end=std::min(U(cuts.size()),off+block);
        U n=off;
        for(U m=std::max(cuts[off],2u);m<=N;m++){
            if(!goodm(m,p))continue;
            while(n<end && cuts[n]<=m)++n;
            h.examined+=n-off;
            Pair x=z.row(v[m]);
            U seen=1;
            auto test=[&](U i){
                U k=cuts[i];
                if(!z.match(x,v[k]))return;
                ++h.first;
                for(U j=1;j<f.size();j++){
                    if(j==seen){rows[j]=f[j].row(tabs[j][m]);++seen;}
                    if(!f[j].match(rows[j],tabs[j][k]))return;
                }
                ++h.exact;
                check(m,k,p);
            };
            U i=off;
            #ifndef SIMPLE
            U a=buckets.coeff(x.a),b=buckets.coeff(x.b);
            for(;i+16<=n;i+=16){
                unsigned yes=buckets.allowed(&t[i],&w[i],a,b);
                while(yes){
                    U j=__builtin_ctz(yes);
                    test(i+j);
                    yes&=yes-1;
                }
            }
            #endif
            for(;i<n;i++)test(i);
        }
    }
    L expected=0;
    for(U m=2;m<=N;m++)if(goodm(m,p))expected+=std::upper_bound(cuts.begin(),cuts.end(),m)-cuts.begin();
    if(expected!=h.examined)std::abort();
    return h;
}
int main(int argc,char**argv){
    if(argc!=4)return 2;
    init(std::stoul(argv[1]));
    U l=std::stoul(argv[2]),u=std::stoul(argv[3]);
    double start=omp_get_wtime();
    Counts totals;
    U count=0;
    #pragma omp parallel for schedule(dynamic,1)
    for(U i=0;i<primes.size();i++){
        U p=primes[i];
        if(p<l||p>u)continue;
        double t=omp_get_wtime();
        auto h=sweep(p);
        #pragma omp critical
        {
            totals.add(h);++count;
            std::printf("p=%u ",p);h.print(t);
        }
    }
    std::printf("PASS small %u..%u count=%u ",l,u,count);
    totals.print(start);
}
