#pragma once
#include "search.hpp"
#include <memory>
namespace cuts {
using U=std::uint64_t;
using U32=std::uint32_t;
using U16=std::uint16_t;
inline I ten(int w){I v=1;while(w-->0)v*=10;return v;}

// A run is encoded by (10^length, value) modulo an odd prime q.
struct Word{U16 t,v;};
struct Prime {
    U32 q;
    int exponent;
    std::vector<unsigned char> power;
    Prime(U32 a,int p):q(a),exponent(p),power(q){
        for(U32 i=0;i<q;++i){
            U32 z=1;
            for(int j=0;j<p;++j)z=z*i%q;
            power[z]=1;
        }
    }
    // Table for all k in the w-digit range, including its left predecessor.
    // Within a run the update is periodic with period q ord_q(10^w).
    std::vector<Word> run(int w)const{
        U32 tf=1,v=0;
        for(int a=1;a<=w;++a){
            I first=ten(a-1);
            U32 b=ten(a)%q;
            U32 h=1;
            for(U32 z=b;z!=1;z=z*b%q)++h;
            U32 P=q*h;
            I k=first-1;
            U32 t0=tf,v0=v;
            if(a==w){
                std::vector<Word> out(P);
                for(U32 j=0;j<P;++j){
                    out[k%P]={U16(tf),U16(v)};
                    ++k;
                    tf=tf*b%q;
                    v=(v*b+k%q)%q;
                }
                require(tf==t0&&v==v0);
                return out;
            }
            I r=(9*first)%P;
            for(I j=0;j<r;++j){
                ++k;
                tf=tf*b%q;
                v=(v*b+k%q)%q;
            }
        }
        std::abort();
    }
    bool valid(Word m,Word k)const{
        return power[(U32(m.v)*k.t+(q+1-m.t)*k.v)%q];
    }
};
inline bool is_prime(U32 n){
    if(n<2)return false;
    for(U32 a=2;a*a<=n;++a)if(n%a==0)return false;
    return true;
}

struct Filter : Prime{
    std::vector<Word> mtab,ktab;
    std::vector<U> blocks;
    U32 period,stride;
    U inv;
    Filter(U32 a,int p,int d,int w,bool pre):
        Prime(a,p),mtab(run(d)),ktab(run(w)),period(ktab.size()),
        stride((period+63)/64+1),inv(UINT64_MAX/period){
        if(pre){
            blocks.resize(mtab.size()*stride);
            for(U32 j=0;j<mtab.size();++j){
                U* dst=blocks.data()+std::size_t(j)*stride;
                for(U32 i=0;i<period+63;++i)
                    if(valid(mtab[j],ktab[i%period]))dst[i/64]|=U(1)<<(i%64);
            }
        }
    }
    inline bool valid_at(U m,U k)const{
        return valid(mtab[m%mtab.size()],ktab[k%period]);
    }
};
struct Mask {
    const U *bits;
    U inv;
    U32 length;
    inline U read(U k)const{
        U r=k-U((__uint128_t(k)*inv)>>64)*length;
        if(r>=length)r-=length;
        unsigned b=r%64;
        U z=bits[r/64]>>b;
        if(b)z|=bits[r/64+1]<<(64-b);
        return z;
    }
};
struct Tests{
    int exponent;
    int pre;
    std::vector<Filter> primes;
    std::vector<U> tail;
    U32 period;
    std::array<Mask,24> masks{};
    bool allowed[9]={};
    U pairs=0,blocks=0,passed=0;
    Tests(int d,int w,int p,bool predecessor=true):exponent(p),pre(p==2?12:p==3?7:5){
        require(p==2||p==3||p==5||p==7);
        require(d>=1&&d<=13&&w>=1&&w<=d);
        if(predecessor)require(w>=4);
        int cnt=p==2?74:p==3?46:32;
        primes.reserve(cnt);
        for(U32 q=7;int(primes.size())<cnt;++q)
            if((q-1)%p==0&&is_prime(q)){
                require(q<2000);
                primes.emplace_back(q,p,d,w,int(primes.size())<pre);
            }
        // In a closed band k=10^(w-1)-1 may be present.
        period=ten(std::min(5,w-(predecessor?1:0)));
        std::vector<bool> pow10(period);
        bool pow9[9]={};
        for(U i=0;i<period;++i){
            U r=1,s=1;
            for(int j=0;j<p;++j){r=r*i%period;s=s*i%9;}
            pow10[r]=true;pow9[s]=true;
        }
        for(int i=0;i<9;++i)allowed[i]=pow9[(i*(i+1)/2)%9];
        tail.resize((period+63)/64+1);
        for(U32 i=0;i<period+63;++i)
            if(pow10[i%period])tail[i/64]|=U(1)<<(i%64);
        masks[0]={tail.data(),UINT64_MAX/period,period};
    }
    bool row(U m){
        if(!allowed[m%9])return false;
        for(int i=0;i<pre;++i){
            const auto& f=primes[i];
            masks[i+1]={f.blocks.data()+(m%f.mtab.size())*f.stride,f.inv,f.period};
        }
        return true;
    }
    void verify(U m,U k){
        for(int i=pre;i<int(primes.size());++i)if(!primes[i].valid_at(m,k))return;
        std::cerr<<"Survivor m="<<m<<" k="<<k<<" e="<<exponent<<std::endl;
        std::abort();
    }
    inline void scan(U m,U a,U b){
        pairs+=b-a+1;
        for(U k=a;k<=b;k+=64){
            ++blocks;
            U mask=masks[0].read(k);
            if(b-k<63)mask&=(U(1)<<(b-k+1))-1;
            for(int i=1;i<=pre&&mask;++i)mask&=masks[i].read(k);
            while(mask){
                unsigned off=std::countr_zero(mask);
                ++passed;
                verify(m,k+off);
                mask&=mask-1;
            }
        }
    }
};

struct Remainder{
    int d,w;
    I base,last,m0,m1,k0,k1;
    std::vector<Tests> tests;
    I leaves=0,intervals=0,visits=0,rows=0;
    U count=0;
    Remainder(int width,int band,int last_power):
      d(width),w(width-band),base((ten(d)-1)/9),last(seam(d-1).get_si()),
      m0(ten(d-1)),m1(ten(d)-1),k0(ten(w-1)-1),k1(ten(w)-1){
        require(7<=d&&d<=13&&band>=0&&band<=3);
        tests.reserve(3);
        for(int p:{2,3,5})if(p<=last_power)tests.emplace_back(d,w,p);
    }
    void operator()(const Parameters& par,int band,I l,I r,const List& v){
        require(par.d==d&&d-band==w&&l>0);
        ++leaves;intervals+=v.size();
        I H0=I((W(last)*Q+r-1)/r),H1=I(W(last)*Q/l);
        I a=std::max(m0,up(H0+base,d)-1);
        I b=std::min(m1,down(H1+base,d)-1);
#ifdef RECHECK
        // Verify both endpoint roundings by testing their neighbours in
        // the original inequalities, using an independent length formula.
        auto lower_m=[&](I j){
            return j>=m0 && W(last)*Q<=W(last+(j-m0+1)*d)*r;
        };
        auto upper_m=[&](I j){
            return j<=m1 && W(last)*Q>=W(last+(j-m0+1)*d)*l;
        };
        require(lower_m(a)&&!lower_m(a-1)&&upper_m(b)&&!upper_m(b+1));
        const I seamk=seam(w-1).get_si();
#endif
        I delta=(ten(w)-1)/9;
        for(I m=a;m<=b;++m){
            ++rows;
            I H=d*(m+1)-base;
            Tests* active[3];
            int n=0;
            for(auto& test:tests)if(test.row(m))active[n++]=&test;
            if(n==0)continue;
            I upper=std::min(m-1,k1);
            for(auto [x,y]:v){
                I s0=I((W(H)*x+Q-1)/Q),s1=I(W(H)*y/Q);
                I f=std::max(k0,up(s0+delta,w)-1);
                I g=std::min(upper,down(s1+delta,w)-1);
#ifdef RECHECK
                auto lower_k=[&](I j){
                    return j>=k0 && W(H)*x<=W(seamk+(j-k0)*w)*Q;
                };
                auto upper_k=[&](I j){
                    return j<=k1 && j<m && W(H)*y>=W(seamk+(j-k0)*w)*Q;
                };
                require(lower_k(f)&&!lower_k(f-1)&&upper_k(g)&&!upper_k(g+1));
#endif
                if(f>g)continue;
                ++visits;count+=U(g-f+1);
                for(int i=0;i<n;++i)active[i]->scan(m,f,g);
            }
        }
    }
};
}
