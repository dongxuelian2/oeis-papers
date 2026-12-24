// Exhaustive all-exponent sieve for Kashihara's cyclic concatenations.
// Build: g++ -std=c++17 -O3 -fopenmp a001292_sieve.cpp -lgmpxx -lgmp -o a001292_sieve
// Run: OMP_NUM_THREADS=5 ./a001292_sieve 10000
// Exact arithmetic only. W_m = 123...m, T_m = 10^digits(W_m).
// The rotation at cut k is W_m*T_k + (1-T_m)*W_k.
// First determine its valuation at the first dividing prime below 1000.
// An exponent must divide any nonzero valuation. If no such prime divides,
// an e-th root exceeds 1000, hence 3e < digits(W_m).
// It suffices to test prime exponents. For each e, work modulo several
// primes q = c*e + 1. A nonzero e-th power has c-th power equal to 1.
// When a root has at most 38 digits, the last 128 digits of a
// sufficiently long suffix determine an odd root modulo 2^128.
// Every survivor, including any saturated valuation, goes to exact GMP.
#include <gmpxx.h>
#include <omp.h>
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>

using U = uint32_t;
using L = uint64_t;
using V = std::vector<uint16_t>;
using Rows = std::vector<V>;
constexpr U LIM = 2147483647;
U N;
std::vector<U> digits, scale;
std::string word;

bool prime(U n) {
    if (n<2) return false;
    for (U f=2; L(f)*f<=n; f++) if(n%f==0) return false;
    return true;
}
U pw(U a, U n, U q) {
    U r=1;
    for(; n; n>>=1, a=L(a)*a%q) if(n&1) r=L(r)*a%q;
    return r;
}
// All reduction arguments are below 2*LIM^2+LIM. A reciprocal
// rounded down to the nearest multiple of 2^-64 incurs <1 error.
struct Mod {
    U q;
    L inv;
    explicit Mod(U a): q(a), inv(UINT64_MAX/a) {assert(a>=2 && a<=LIM);}
    U reduce(L a) const {
        L x=a-L((__uint128_t(a)*inv)>>64)*q;
#ifdef DIRECT_MOD
        (void)x;
        return U(a%q);
#else
        return U(x>=q ? x-q : x);
#endif
    }
};
struct PairMod { U t, w; };
struct RowMod { U a,b; };
struct Table {
    Mod md;
    std::vector<PairMod> v;
    explicit Table(U q) : md(q), v(N+1) {
        v[0]={1,0};
        for(U j=1; j<=N; j++){
            auto prev=v[j-1];
            v[j]={U(L(prev.t)*scale[j]%q), U((L(prev.w)*scale[j]+j)%q)};
        }
    }
    RowMod row(U m) const {return {v[m].w, md.q+1-v[m].t};}
    U rot(RowMod z,U k) const {
        return md.reduce(L(z.a)*v[k].t + L(z.b)*v[k].w);
    }
};
// For a prime q=1+c*p find an element of order c and mark its
// complete orbit, plus zero. The c distinct roots of X^c-1 exhaust it.
struct Test : Table {
    std::vector<uint8_t> ok;
    Test(U p, U q):Table(q), ok(q,0){
        assert(q>p && (q-1)%p==0 && prime(q));
        U c=(q-1)/p;
        ok[0]=1;
        for(U g=2;; g++) {
            if (g>=q) std::abort();
            U h=pw(g,p,q), r=1, n=0;
            do {r=L(r)*h%q; ++n;} while(r!=1);
            if(n!=c) continue;
            do {ok[r]=1; r=L(r)*h%q;} while(r!=1);
            break;
        }
        if(q<=1500) for(U i=0; i<q; ++i) {
            assert(ok[pw(i,p,q)]);
            assert(bool(ok[i])==(!i || pw(i,c,q)==1));
        }
    }
};
mpz_class raw(U m, U k) {
    return mpz_class(word.substr(digits[k],digits[m]-digits[k])+word.substr(0,digits[k]),10);
}
void found(U m,U k,U p) {
    #pragma omp critical
    std::cerr<<"COUNTEREXAMPLE m="<<m<<" k="<<k<<" prime exponent="<<p<<"\n"<<std::flush;
    std::abort();
}
void gmp_check(U m,U k,U p) {
    mpz_class a=raw(m,k), r;
    if(!p ? mpz_perfect_power_p(a.get_mpz_t()) : mpz_root(r.get_mpz_t(),a.get_mpz_t(),p))
        found(m,k,p);
}
U next_q(U p,U q) {
    for (L a=q; (a+=p)<=LIM;) if(prime(U(a))) return U(a);
    std::abort();
}
U filter_count(U p) {
    return p==2?38 : p==3?24 : p<8?16 : p<32?11 : p<100?8 : p<1000?6 : 5;
}
// Small test sets are shared for the cases in which a valuation is known.
struct Small {
    U p;
    std::vector<Test> t;
    explicit Small(U e):p(e) {
        U q=1;
        for(U i=0; i<filter_count(p); ++i) t.emplace_back(p,q=next_q(p,q));
    }
    bool passes(U m,U k) const {
        for(const auto& z:t) if(!z.ok[z.rot(z.row(m),k)]) return false;
        return true;
    }
};
// The unsigned integer types implement reduction modulo 2^bits.
// For odd p, compute a modular inverse by doubling the number of
// correct low bits. Then (y^p)^inv=y on odd residues by Euler.
using Wide=__uint128_t;
template<class Word> Word inverse_power(Word a, U p) {
    Word e=1;
    for(U t=1; t<8*sizeof(Word); t*=2) e*=Word(2)-Word(p)*e;
    assert(e*p==1);
    Word y=1;
    while(e) {
        if(e&1) y*=a;
        e>>=1;
        a*=a;
    }
    return y;
}
L suffix_trials=0,suffix_exact=0;
void suffix_sieve(const std::vector<U>& exps, U first) {
    const U q5=1220703125; // 5^13
    Table check(q5);
    std::vector<Wide> suffix(N+1);
    std::vector<U> eligible;
    for(U k=1;k<N;k++){
        suffix[k]=suffix[k-1]*scale[k]+k;
        if(digits[k]>=128 && k%2 && k%5) eligible.push_back(k);
    }
    #pragma omp parallel for schedule(dynamic,1) reduction(+:suffix_trials,suffix_exact)
    for(U i=first; i<exps.size(); ++i) {
        U p=exps[i];
        U d=(digits[N]+p-1)/p;
        assert(d<=38 && p%2==1);
        Wide bound=1;
        for(U h=0;h<d;h++) bound*=10;
        suffix_trials+=eligible.size();
        for(U k:eligible) {
            Wide y=d<=19 ? Wide(inverse_power<L>(L(suffix[k]),p)) :
                           inverse_power<Wide>(suffix[k],p);
            if(y>=bound || y<1000 || ! (y%5)) continue;
            if(pw(U(y%q5),p,q5)!=check.v[k].w) continue;
            ++suffix_exact;
            mpz_class root=static_cast<unsigned long>(y>>64), value;
            root=(root<<64)+static_cast<unsigned long>(y);
            mpz_pow_ui(value.get_mpz_t(),root.get_mpz_t(),p);
            std::string str=value.get_str();
            U m=std::lower_bound(digits.begin(),digits.end(),str.size())-digits.begin();
            if(m<=N && m>k && digits[m]==str.size() && raw(m,k)==value) found(m,k,p);
        }
    }
}
int main(int argc,char**argv) {
    static_assert(sizeof(unsigned long)==8,"requires 64-bit unsigned long");
    double start=omp_get_wtime();
    if(argc!=2 || (N=std::stoul(argv[1]))<2 || N>65535) return 2;
    std::cout<<"m=2.."<<N<<" threads="<<omp_get_max_threads()<<" GMP="<<gmp_version<<"\n";
    digits.resize(N+1); scale.resize(N+1);
    for(U i=1;i<=N;++i) {
        std::string z=std::to_string(i);
        word+=z; digits[i]=word.size(); scale[i]=1;
        for(char c:z) { (void)c; scale[i]*=10; }
    }
    L total=L(N)*(N+1)/2-1;
    std::cout<<"pairs="<<total<<" digits="<<digits[N]<<"\n";
    // Independent literal strings, GMP checks and table identities for
    // the initial domain. Includes k=0 for each m.
    U limit=std::min<U>(N,240);
    std::vector<Table> audit;
    for(U q:{2,9,25,103,125,289,65537,1073741824,2147483647}) audit.emplace_back(q);
    for(U m=2;m<=limit;++m) for(U k=0; k<m;++k) {
        auto a=raw(m,k);
        if(mpz_perfect_power_p(a.get_mpz_t())) found(m,k,0);
        for(const Table& z:audit) {
            if(z.rot(z.row(m),k)!=mpz_fdiv_ui(a.get_mpz_t(),z.md.q)) std::abort();
        }
    }
    std::cout<<"literal GMP audit through m="<<limit<<" passed\n"<<std::flush;
    std::vector<Small> tests;
    for(U p=2; p<=30; ++p) if(prime(p)) tests.emplace_back(p);
    Rows a(N+1);
    for(U m=2; m<=N;++m) {
        // At the first sieve prime (2), only odd last blocks
        // and possibly the unrotated word need to be retained.
        a[m].resize(m/2+1);
    }
    L once=0, higher=0, saturated=0, final_known=0;
    for(U r=2;r<1000;r++) if(prime(r)){
        U mod=r, j=1;
        while(mod<=LIM/r) {mod*=r; ++j;}
        Table tab(mod);
        #pragma omp parallel for schedule(dynamic,64) reduction(+:once,higher,saturated,final_known)
        for(U m=2; m<=N;++m) {
            auto x=tab.row(m);
            V &v=a[m];
            U pos=0;
            U end=(r==2 ? m : U(v.size()));
            for(U i=0; i<end; ++i){
                U k=(r==2 ? i : v[i]);
                U y=tab.rot(x,k);
                if(y%r){assert(pos<v.size()); v[pos++]=k; continue;}
                if(!y){ ++saturated; gmp_check(m,k,0); continue; }
                U h=1; y/=r;
                while(y%r==0){y/=r; ++h;}
                assert(h<j && h<=30);
                if(h==1) {++once; continue;}
                ++higher;
                for(auto &s:tests) if(h%s.p==0 && s.p<=h && s.passes(m,k)){
                    ++final_known; gmp_check(m,k,s.p);
                }
            }
            v.resize(pos);
        }
    }
    L rough=0;
    for(auto &v:a) { rough+=v.size(); v.shrink_to_fit(); }
    if(once+higher+saturated+rough!=total) std::abort();
    std::cout<<"valuation_one="<<once<<" higher="<<higher<<" saturated_GMP="<<saturated
             <<" known_exponent_GMP="<<final_known<<" rough="<<rough
             <<" seconds="<<omp_get_wtime()-start<<"\n"<<std::flush;
    L trials=0, passed_first=0, final_unknown=0;
    std::vector<U> exps;
    for (U p=2; 3*p<digits[N]; ++p) if(prime(p)) exps.push_back(p);
    U first=0;
    while(first<exps.size() && (exps[first]==2 || 38*exps[first]<digits[N])) ++first;
    suffix_sieve(exps,first);
    std::cout<<"suffix_exponents="<<exps.size()-first<<" suffix_trials="<<suffix_trials
             <<" suffix_GMP="<<suffix_exact<<" seconds="<<omp_get_wtime()-start<<"\n"<<std::flush;
    // For large exponents, only the short cuts remain in the field sieve.
    Rows shortrows(N+1);
    for(U m=2;m<=N;++m) for(U k:a[m]){
        if(digits[k]>=128) break;
        shortrows[m].push_back(k);
    }
    #pragma omp parallel for schedule(dynamic,1) reduction(+:trials,passed_first,final_unknown)
    for(int h=0;h<int(exps.size()); ++h) {
        U p=exps[h], q=next_q(p,1);
        U lo=std::max<U>(2,std::upper_bound(digits.begin(),digits.end(),3*p)-digits.begin());
        Test z(p,q);
        // Encoded (m,k) pairs that passed the first test for this p.
        std::vector<U> b;
        for(U m=lo; m<=N; ++m) {
            auto x=z.row(m);
            const auto &v=(U(h)<first ? a[m] : shortrows[m]);
            trials+=v.size();
            for(U k:v) if(z.ok[z.rot(x,k)]) b.push_back((m<<16)|k);
        }
        passed_first+=b.size();
        for(U i=1; i<filter_count(p) && !b.empty(); ++i) {
            Test zz(p,q=next_q(p,q));
            U pos=0;
            for(U mk:b) if(zz.ok[zz.rot(zz.row(mk>>16),mk&65535)]) b[pos++]=mk;
            b.resize(pos);
        }
        for(U mk:b) { ++final_unknown; gmp_check(mk>>16,mk&65535,p); }
    }
    std::cout<<"prime_exponents="<<exps.size()<<" rough_exponent_trials="<<trials
             <<" passed_first="<<passed_first<<" rough_GMP="<<final_unknown<<"\n"
             <<"PASS m="<<N<<" pairs="<<total<<" perfect_powers=0 seconds="<<omp_get_wtime()-start<<"\n";
    return 0;
}
