// Small bases, by the total number of decimal digits and a literal
// eighteen-digit suffix. Input from baselog.py (strict logarithm enclosures).
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <numeric>
#include <vector>
#include <string>
#include <omp.h>
using I=std::uint32_t;
using U=std::uint64_t;
constexpr I M=1000000,H=5888896;
constexpr U mod=1000000000000000000UL,scale=U(1)<<38;
static void need(bool b){if(!b)std::abort();}
static I endAt[H+2],len[M+1];
static U tail[M+1];
static U ten[19]={1};
static U prod(U a,U b){return __uint128_t(a)*b%mod;}

int main(){
    for(int j=1;j<=18;++j)ten[j]=ten[j-1]*10;
    std::string word;
    for(I m=1;m<=M;++m){
        word+=std::to_string(m);
        len[m]=word.size();
        need(len[m]<=H);
        endAt[len[m]]=m;
        I width=std::min(len[m],18u);
        for(I a=len[m]-width;a<len[m];++a)tail[m]=10*tail[m]+word[a]-'0';
    }
    need(word.size()==H);
    std::vector<std::pair<I,U>> ys;
    for(I y=3;y<1000;++y){
        if(std::gcd(y,10u)>1)continue;
        I j;U t;
        need(std::scanf("%u%lu",&j,&t)==2 && j==y && t>0 && t+1<3*scale);
        ys.emplace_back(y,t);
    }
    constexpr I cap=9*H/4;
    static_assert(__uint128_t(cap)*3*scale<( __uint128_t(1)<<64));
    std::vector<bool> composite(cap+1);
    std::vector<I> primes;
    I gap=0,previous=0;
    for(I p=2;p<=cap;++p){
        if(composite[p])continue;
        if(U(p)*p<=cap)for(I h=p*p;h<=cap;h+=p)composite[h]=true;
        if(p<=2000)continue;
        primes.push_back(p);
        gap=std::max(gap,p-previous);previous=p;
    }
    U candidates=0,byLength=0,ambiguous=0;
    #pragma omp parallel for schedule(dynamic,1) reduction(+:candidates,byLength,ambiguous)
    for(I i=0;i<ys.size();++i){
        auto [y,t]=ys[i];
        std::vector<U> jump(gap+1,1);
        for(I j=1;j<=gap;++j)jump[j]=prod(jump[j-1],y);
        U suffix=1;
        I last=0;
        for(I p:primes){
            if(p*t>=H*scale)break;
            ++candidates;
            suffix=prod(suffix,jump[p-last]);
            last=p;
            I lo=p*t/scale+1,hi=(p*(t+1)-1)/scale+1;
            need(lo<=hi && hi<=lo+1 && lo<=H);
            ambiguous+=hi-lo;
            for(I d=lo;d<=hi;++d){
                I m=endAt[d];
                if(!m)continue;
                ++byLength;
                need(len[m]==d && d>=18);
                for(int width=1;width<=7;++width){
                    U k=suffix%ten[width];
                    if(k<ten[width-1] || k>m)continue;
                    U target=tail[k];
                    if(len[k]<18){
                        need(m>k && d-len[k]>=18-len[k]);
                        target+=tail[m]%ten[18-len[k]]*ten[len[k]];
                    }
                    if(suffix==target){
                        std::fprintf(stderr,"Survivor y=%u p=%u m=%u k=%lu\n",y,p,m,k);
                        std::abort();
                    }
                }
            }
        }
    }
    std::printf("PASS digits bases=%zu primes=%zu trials=%lu ambiguous=%lu lengths=%lu\n",
                ys.size(),primes.size(),candidates,ambiguous,byLength);
}
