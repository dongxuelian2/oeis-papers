// Ordinary modular sieve at the two small endpoints using machine integers.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <numeric>
#include <utility>
#include <vector>
#include <omp.h>
using U=std::uint64_t;
using W=__uint128_t;
using std::vector;
constexpr int last=29999, small=16383;
constexpr int H=5*(small+1)-11111;
constexpr int limit=(6*H-1)/5;
int t[last+1],digits[last+1];

void ensure(bool b){if(!b)std::abort();}
bool prime(int q){
    if(q<2)return false;
    for(int i=2;i<=q/i;++i)if(q%i==0)return false;
    return true;
}
U power(U x,int p,U q){
    U y=1;
    for(;p;p/=2,x=x*x%q)if(p%2)y=y*x%q;
    return y;
}
struct Word{U a,v;};
template<class Big> vector<Word> words(int n,U q){
    vector<Word> w(n+1);
    w[0]={1,0};
    for(int j=1;j<=n;++j){
        w[j].a=Big(w[j-1].a)*t[j]%q;
        w[j].v=(Big(w[j-1].v)*t[j]+j)%q;
    }
    return w;
}
template<class Big> U rotation(Word m,Word k,U q){
    return (Big(m.v)*k.a+Big(q+1-m.a)*k.v)%q;
}
void valuations(){
    for(auto [p,b]: {std::pair{2,28},{3,28},{5,27}}){
        U q=1;
        for(int j=0;j<b;++j)q*=p;
        auto w=words<W>(small,q);
        for(int m=2;m<=small;++m)for(int k=1;k<=m;++k)
            ensure(rotation<W>(w[m],w[k],q)!=0);
        std::cout<<"PASS prime="<<p<<" valuation<"<<b<<" m<="<<small<<std::endl;
    }
}
// All the p-th powers mod q, for the prime q=cp+1. First find a generator
// of the subgroup of order c. Include zero separately.
vector<unsigned char> permitted(int p,int q){
    int c=(q-1)/p;
    vector<unsigned char> ok(q);
    for(int g=2;g<q;++g){
        U x=power(g,p,q),v=x;
        int i=1;
        while(v!=1){v=v*x%q;ensure(++i<=c);}
        if(i!=c)continue;
        for(int j=0;j<c;++j){ok[v]=1;v=v*x%q;}
        ok[0]=1;
        return ok;
    }
    std::abort();
}
struct Count{U pairs=0,first=0,fields=0;};
Count test(int p){
    bool large=p>=67;
    int n=large?small:last;
    vector<std::pair<int,int>> live;
    Count ret;
    int q=1;
    for(int stage=0;stage<24;++stage){
        do {ensure(q<(1<<30)-p);q+=p;} while(!prime(q));
        ++ret.fields;
        auto ok=permitted(p,q);
        auto w=words<U>(n,q);
        if(stage==0){
            vector<int> cuts;
            for(int k=1;k<=n;++k){
                if(!large||std::gcd(k,10)==1)cuts.push_back(k);
            }
            int len=0;
            for(int m=2;m<=n;++m){
                if(large&&(m%3!=1||5*p>=6*digits[m]))continue;
                while(len<int(cuts.size())&&cuts[len]<=m)++len;
                ret.pairs+=len;
                for(int i=0;i<len;++i){
                    int k=cuts[i];
                    if(ok[rotation<U>(w[m],w[k],q)])live.emplace_back(m,k);
                }
            }
            ret.first=live.size();
        }else{
            std::size_t j=0;
            for(auto [m,k]:live)
                if(ok[rotation<U>(w[m],w[k],q)])live[j++]={m,k};
            live.resize(j);
        }
        if(live.empty())return ret;
    }
    std::cerr<<"survived p="<<p<<" m="<<live[0].first<<" k="<<live[0].second<<std::endl;
    std::abort();
}
int main(){
    int u=1,d=0;
    for(int j=1;j<=last;++j){
        if(u==j){u*=10;++d;}
        t[j]=u;digits[j]=digits[j-1]+d;
    }
    ensure(digits[small]==H);
    valuations();
    vector<int> ex;
    for(int p=11;p<=limit;++p)if(prime(p))ex.push_back(p);
    U pairs=0,first=0,fields=0;
    const auto start=omp_get_wtime();
    for(int i=0;i<int(ex.size());i+=512){
        int end=std::min(i+512,int(ex.size()));
        #pragma omp parallel for schedule(dynamic,1) reduction(+:pairs,first,fields)
        for(int j=i;j<end;++j){
            auto z=test(ex[j]);
            pairs+=z.pairs;first+=z.first;fields+=z.fields;
        }
        std::cout<<"primes="<<end<<" p="<<ex[end-1]<<" fields="<<fields
                 <<" pairs="<<pairs<<" first="<<first<<" t="<<omp_get_wtime()-start<<std::endl;
    }
    std::cout<<"PASS high m<="<<last<<" 11<=p<=61, m<="<<small<<" 67<=p<="<<limit<<std::endl;
}
