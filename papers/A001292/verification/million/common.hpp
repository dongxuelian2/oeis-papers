#pragma once
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>
#include <omp.h>
#include <gmpxx.h>
using U=uint32_t;
using L=uint64_t;
using W=__uint128_t;
using std::vector;
static_assert(sizeof(mp_limb_t)==8 && GMP_NUMB_BITS==64);
constexpr U maxN=1000000;
constexpr U primeCut=2000;
constexpr L q5=7450580596923828125UL; // 5^27
constexpr U baseLimit=1000;
U N,H;
std::string word;
vector<U> D,T,primes;
struct Exp{U p, bits, limbs; L inv;};
vector<Exp> many, single;
L inv64(L p){
    L x=p;
    for(int i=0;i<5;i++) x*=2-p*x;
    assert(x*p==1);
    return x;
}
bool unit(U k){return (k&1) && k%5;}
L modpow(L a,U p,L q){
    L x=1;
    while(p){
        if(p&1)x=W(x)*a%q;
        p>>=1;
        if(p)a=W(a)*a%q;
    }
    return x;
}
void init(U n){
    if(n<2 || n>maxN) std::abort();
    N=n; D.resize(n+1); T.resize(n+1);
    U s=1;
    for(U j=1;j<=n;j++){
        if(j==s)s*=10;
        T[j]=s;
        word+=std::to_string(j);
        D[j]=word.size();
    }
    H=D[n];
    // For y >= 1000, 3p < H. Also y < 2^(10H/(3p)).
    vector<bool> composite(std::max(primeCut+1,H/3+1));
    for(U p=2;p<composite.size();p++)if(!composite[p]){
        for(U i=p+p;i<composite.size();i+=p)composite[i]=true;
        if(p<=primeCut) {primes.push_back(p); continue;}
        if(3*p>=H)break;
        U bits=(10*H+3*p-1)/(3*p), limbs=(bits+12+63)/64;
        Exp a{p,bits,limbs,inv64(p)};
        (limbs==1 ? single : many).push_back(a);
    }
    std::cout<<"N="<<N<<" H="<<H<<" threads="<<omp_get_max_threads()<<" GMP="<<gmp_version
             <<" small="<<primes.size()<<" multi="<<many.size()<<" single="<<single.size()<<std::endl;
}
// The last block k=m denotes the ordinary, unrotated word.
mpz_class literal(U m,U k){
    return mpz_class(word.substr(D[k],D[m]-D[k])+word.substr(0,D[k]),10);
}
[[noreturn]] void hit(U m,U k,U p){
    std::fprintf(stderr,"HIT m=%u k=%u p=%u\n",m,k,p);
    std::abort();
}
void check(U m,U k,U p){
    mpz_class a=literal(m,k),x;
    if(p ? mpz_root(x.get_mpz_t(),a.get_mpz_t(),p) : mpz_perfect_power_p(a.get_mpz_t()))hit(m,k,p);
}
bool compare_power(const mpz_class& y, U p, U k){
    if(y<2)return false;
    mpz_class z;
    mpz_pow_ui(z.get_mpz_t(),y.get_mpz_t(),p);
    auto str=z.get_str();
    if(str.size()>H)return false;
    auto pos=std::lower_bound(D.begin(),D.end(),str.size());
    U m=pos-D.begin();
    if(m>=std::max(2U,k)&&D[m]==str.size()&&word.compare(D[k],D[m]-D[k],str,0,D[m]-D[k])==0&&
       word.compare(0,D[k],str,D[m]-D[k],D[k])==0)return true;
    return false;
}
