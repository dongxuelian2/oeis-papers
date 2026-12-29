// A060405. Recheck and extend the sieve of PR #38 (commit cdc2e15).
// Initial moduli and two-coefficient power representation adapted from
// Q. Wang and D. Dong, papers/A060405/verify_lifts.cpp at that commit.
// GCC, C++17. Use -march=native on machines with AVX512IFMA, or -DSCALAR.
// The scalar branch uses the Jacobi algorithm from PR #38.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>
#include <chrono>
#ifdef __AVX512IFMA__
#include <immintrin.h>
#endif
using namespace std;
using U=uint64_t;
using Wide=unsigned __int128;
constexpr unsigned K=65536;
constexpr unsigned M=720720;
constexpr unsigned cap=20000000;
constexpr unsigned block=2048;
static void check(bool condition){
    if(!condition)throw runtime_error("certificate failed");
}
// The pair (x,y) represents x I + y C, where C^2 = I + a C.
struct Pair { U x, y; };
static Pair times(Pair b, Pair c, U a, U q) {
    auto [x,y]=b; auto [z,w]=c;
    return {U((Wide(x)*z + Wide(y)*w)%q),
            U((Wide(x)*w + Wide(y)*(z+a*w))%q)};
}
static Pair power(U a, U e, U q) {
    Pair b{1,0}, c{0,1};
    for (;e;e>>=1) {
        if (e&1) b=times(b,c,a,q);
        c=times(c,c,a,q);
    }
    return b;
}
static bool period(U h, U q) {
    for (unsigned a : {1,2}) {
        auto [x,y]=power(a,h,q);
        if (x!=1 || y!=0) return false;
    }
    return true;
}

// Quadratic reciprocity with odd denominator. A negative Jacobi
// symbol certifies a nonsquare even for composite moduli.
static bool negative(U x,U q) {
    unsigned parity=0;
    while (x) {
        unsigned z=__builtin_ctzll(x);
        x>>=z;
        parity^= (z&1) & unsigned((q>>1)^(q>>2));
        if (x<q) {
            parity^=unsigned((x&q)>>1);
            swap(x,q);
        }
        x-=q;
    }
    return q==1 && (parity&1);
}

static unsigned inverse(unsigned k,unsigned m) {
    // Extended Euclidean algorithm. Here gcd(k,m)=1.
    int64_t x=k, y=m, b=1, c=0;
    while (y) {
        int64_t z=x/y;
        x-=z*y; b-=z*c;
        swap(x,y); swap(b,c);
    }
    check(x==1);
    return unsigned((b%m+m)%m);
}


static U powmod(U x,U n,U q){
    U y=1;
    for(;n;n>>=1){
        if(n&1)y=(Wide(y)*x)%q;
        x=(Wide(x)*x)%q;
    }
    return y;
}
struct Test {unsigned k; U q,d;};
// p is a sieved prime. Since p^2 > q = k p + 1, each prime
// factor of q having order divisible by p forces q to be prime.
static bool proved(unsigned p,U q,unsigned k){
    return U(p)*p>q && powmod(2,q-1,q)==1 && gcd(powmod(2,k,q)+q-1,q)==1;
}
struct Terms {
    array<vector<U>,4> bottom,top;
    U mod;
    Terms(unsigned m,U q,U d,int r):mod(q){
        static constexpr int linear[3][4]={{4,7,5,12},{-4,3,5,-2},{-1,2,1,0}};
        for(int i=0;i<4;++i) {
            bottom[i].resize(block);
            top[i].resize((m+block-1)/block);
        }
        for(unsigned a=1;a<=2;++a){
            int u=2*(a-1);
            Pair base=power(a,d,q);
            Pair x{1,0};
            for(unsigned j=0;j<block;++j){
                bottom[u][j]=x.x;bottom[u+1][j]=x.y;x=times(x,base,a,q);
            }
            Pair step=x;x={1,0};
            const int A=linear[r][u],B=linear[r][u+1];
            for(unsigned j=0;j<top[u].size();++j){
                top[u][j]=U((64*int64_t(q)+A*int64_t(x.x)+B*int64_t(x.y))%int64_t(q));
                top[u+1][j]=U((64*int64_t(q)+B*int64_t(x.x)+(A+int(a)*B)*int64_t(x.y))%int64_t(q));
                x=times(x,step,a,q);
            }
        }
    }
    bool excludes(unsigned t)const{
        Wide s=0;
        for(int k=0;k<4;++k)s+=Wide(bottom[k][t%block])*top[k][t/block];
        return negative(U(s%mod),mod);
    }
};
#if defined(__AVX512IFMA__) && !defined(SCALAR)
using Vec=__m512i;
struct Euler{
    Vec q,inv,minus;
    U exponent;
    explicit Euler(U m){
        check(m<(1ULL<<41));
        U t=1;
        for(int i=0;i<6;++i)t*=2-m*t;
        check((t*m)==1);
        q=_mm512_set1_epi64(m); inv=_mm512_set1_epi64(t);
        minus=_mm512_set1_epi64(m-((1ULL<<52)%m));
        exponent=(m-1)/2;
    }
    inline Vec reduce(Vec lo,Vec hi)const{
        // radix R=2^52: hi + q - floor((lo/q mod R)*q/R).
        Vec t=_mm512_madd52lo_epu64(_mm512_setzero_si512(),lo,inv);
        Vec h=_mm512_madd52hi_epu64(_mm512_setzero_si512(),t,q);
        return _mm512_sub_epi64(_mm512_add_epi64(hi,q),h);
    }
    inline Vec mul(Vec x,Vec y)const{
        Vec s=_mm512_setzero_si512();
        return reduce(_mm512_madd52lo_epu64(s,x,y),_mm512_madd52hi_epu64(s,x,y));
    }
    inline Vec start(__m256i t,const Terms& data)const{
        Vec lo=_mm512_setzero_si512(),hi=lo;
        __m256i r=_mm256_and_si256(t,_mm256_set1_epi32(block-1)),j=_mm256_srli_epi32(t,11);
        static_assert(block==2048);
        for(int i=0;i<4;++i) {
            Vec a=_mm512_i32gather_epi64(r,data.bottom[i].data(),8);
            Vec b=_mm512_i32gather_epi64(j,data.top[i].data(),8);
            lo=_mm512_madd52lo_epu64(lo,a,b);
            hi=_mm512_madd52hi_epu64(hi,a,b);
        }
        return reduce(lo,_mm512_add_epi64(hi,_mm512_srli_epi64(lo,52)));
    }
    template<int W> unsigned filter(unsigned* in,unsigned* out,const Terms& data)const{
        __m256i t[W];Vec a[W],u[W];
        #pragma GCC unroll 8
        for(int i=0;i<W;++i){
            t[i]=_mm256_loadu_si256((const __m256i*)(in+i*8));
            u[i]=a[i]=start(t[i],data);
        }
        // Starting representation is x/R; its Montgomery value x/R^2
        // has the same square class as x. All residues stay in (0,2q).
        for(int bit=62-__builtin_clzll(exponent);bit>=0;--bit){
            #pragma GCC unroll 8
            for(int i=0;i<W;++i)u[i]=mul(u[i],u[i]);
            if(exponent & (U(1)<<bit)){
                #pragma GCC unroll 8
                for(int i=0;i<W;++i)u[i]=mul(u[i],a[i]);
            }
        }
        unsigned used=0;
        #pragma GCC unroll 8
        for(int i=0;i<W;++i){
            unsigned del=_mm512_cmpeq_epi64_mask(u[i],minus) |
                         _mm512_cmpeq_epi64_mask(u[i],_mm512_add_epi64(q,minus));
#ifdef AUDIT
            alignas(32) unsigned ids[8];_mm256_store_si256((__m256i*)ids,t[i]);
            for(int lane=0;lane<8;++lane)check(((del>>lane)&1)==data.excludes(ids[lane]));
#endif
            _mm256_mask_compressstoreu_epi32(out+used,(unsigned char)(~del),t[i]);
            used+=8-__builtin_popcount(del);
        }
        return used;
    }
};
#endif

struct Result {unsigned tested=0,last=0; U total=0,checkpoints=0;};
static Result lift(unsigned p,unsigned H,const vector<bool>* known=nullptr){
    const unsigned m=(p==2?8:p);
    vector<Test> list;
    unsigned k=0;
    vector<unsigned> cand; cand.reserve(m);
    Result result;
    for(int r=0;r<3;++r) {
        cand.clear();
        for(unsigned i=1;i<m;++i)if(i%p)cand.push_back(i);
        unsigned j=0;
        while(!cand.empty()){
            while(j==list.size()){
                check(++k<=K);
                if(k%p==0||(known&&!(*known)[k]))continue;
                U h=U(H/p)*m*k, q=h+1;
                if((q%8!=1&&q%8!=7)||(q%5!=1&&q%5!=4))continue;
                if(p>K&&!proved(p,q,k))continue;
                if(!period(h,q))continue;
                list.push_back({k,q,U(H/p)*k*inverse(k,m)});
            }
            auto test=list[j++];
            Terms table(m,test.q,test.d,r);
            result.total+=cand.size();
            unsigned taken=0,t=0;
#if defined(__AVX512IFMA__) && !defined(SCALAR)
            if(p>K){
                Euler e(test.q);
                for(;t+32<=cand.size();t+=32)
                    taken+=e.filter<4>(cand.data()+t,cand.data()+taken,table);
            }
#endif
            for(;t<cand.size();++t)if(!table.excludes(cand[t]))cand[taken++]=cand[t];
            result.checkpoints+=U(r+1)*j*taken;
            cand.resize(taken);
        }
    }
    result.last=k;result.tested=list.size();
    return result;
}
// Direct recurrence and square lookup over the entire common interval.
static void firsts(){
    vector<bool> survived(2*M,true);
    for(unsigned q:{3,5,7,11,13,17,19,23,29,31,41,43,71,79,83,89,131,
                    181,197,199,281,307,467,521,631,881,911,991,1249,1321,16,2081}){
        vector<bool> squares(q);
        for(unsigned x=0;x<q;++x)squares[x*x%q]=true;
        unsigned a=2,b=1,c=0,d=1;
        for(unsigned j=0;j<2*M;++j){
            if(!squares[(a+c)%q])survived[j]=false;
            unsigned a2=(a+b)%q,c2=(c+2*d)%q;
            a=b;b=a2;c=d;d=c2;
        }
        check(a==2&&b==1&&c==0&&d==1);
    }
    vector<unsigned> output;
    for(unsigned i=0;i<2*M;++i)if(survived[i])output.push_back(i);
    check(output==vector<unsigned>({3,M-3,M-2,M-1,M+3,2*M-3,2*M-2,2*M-1}));
    cout<<"mod "<<2*M;
    for(auto x:output)cout<<" "<<x;
    cout<<endl;
}
static void bootstrap(){
    firsts();
    vector<bool> known(K+1),prime(K+1,true);
    for(unsigned i=1;i<=K;++i)known[i]=M%i==0;
    for(unsigned p=2;p<=K/p;++p)if(prime[p])
        for(unsigned j=p*p;j<=K;j+=p)prime[j]=false;
    vector<unsigned> bases{3,5,7,11,13,2};
    for(unsigned p=17;p<=K;++p)if(prime[p])bases.push_back(p);
    U powers=0,tests=0,counts=0,tag=0;
    unsigned maxK=0;
    for(auto p:bases)for(U H=p;H<=K;H*=p)if(!known[H]){
        check(known[H/p]);
        auto r=lift(p,unsigned(H),&known);
        ++powers; tests+=r.tested; counts+=r.total; tag+=r.checkpoints;
        maxK=max(maxK,r.last);
        for(unsigned j=1;j<=K/H;++j)if(j%p&&known[j])known[H*j]=true;
    }
    for(unsigned k=1;k<=K;++k)check(known[k]);
    cout<<"segment 0 to "<<K<<" primes="<<bases.size()<<" powers="<<powers
        <<" tests="<<tests<<" max_k="<<maxK<<" symbols="<<counts<<" checksum="<<tag<<endl;
}
// Run 0 65536 first. Later segments are conditional on earlier ones.
// An optional third argument skips higher prime powers in samples only.
int main(int argc,char**argv){
    auto start=chrono::steady_clock::now();
    check(argc==3||argc==4);
    const unsigned base=stoul(argv[1]),end=stoul(argv[2]);
    if(base==0){check(end==K && argc==3);bootstrap();return 0;}
    check(K<=base&&base<end&&end<=cap);
    const bool sample=(argc==4);
    vector<bool> prime(end+1,true);
    for(unsigned p=2;p<=end/p;++p)if(prime[p])
        for(unsigned j=p*p;j<=end;j+=p)prime[j]=false;
    vector<pair<unsigned,unsigned>> jobs;
    for(unsigned p=2;p<=end;++p)if(prime[p]){
        if(p>base)jobs.emplace_back(p,p);
        if(!sample)
            for(U H=U(p)*p;H<=end;H*=p)if(H>base)jobs.emplace_back(p,unsigned(H));
    }
    sort(jobs.begin(),jobs.end(),[](auto x,auto y){return x.second<y.second;});
    U tests=0,counts=0,tag=0,bases=0;
    unsigned maxK=0;
    vector<Result> result(jobs.size());
    const int bsize=512;
    for(int b=0;b<int(jobs.size());b+=bsize){
        int last=min((int)jobs.size(),b+bsize);
        #pragma omp parallel for schedule(dynamic,2)
        for(int i=b;i<last;++i){
            auto [p,h]=jobs[i]; result[i]=lift(p,h);
        }
        for(int i=b;i<last;++i){
            Result t=result[i];
            tests+=t.tested;counts+=t.total;tag+=t.checkpoints;
            maxK=max(maxK,t.last);
            bases+=jobs[i].first==jobs[i].second;
        }
        auto secs=chrono::duration<double>(chrono::steady_clock::now()-start).count();
        cout<<(sample?"sample ":"segment ")<<base<<" to "<<(last==int(jobs.size())?end:jobs[last-1].second)
            <<" primes="<<bases<<" powers="<<last<<" tests="<<tests<<" max_k="<<maxK
            <<" symbols="<<counts<<" checksum="<<tag<<" seconds="<<secs<<endl;
    }
}
