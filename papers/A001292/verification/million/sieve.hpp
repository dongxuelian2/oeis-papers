#pragma once
#include "common.hpp"
#include <numeric>
#include <cmath>
struct Mod{
    U q;
    L rec;
    explicit Mod(U q_):q(q_),rec(UINT64_MAX/q_){if(q>=1U<<31)std::abort();}
    U rem(L a) const {
        #ifdef DIRECT
        return a%q;
        #else
        L r=a-L(W(a)*rec>>64)*q;
        return r>=q ? r-q : r;
        #endif
    }
    U pow(U x,U n) const {
        U a=1;
        while(n){
            if(n&1)a=rem(L(a)*x);
            n>>=1;
            if(n)x=rem(L(x)*x);
        }
        return a;
    }
};
struct Pair{U a=1,b=0;};
struct Field: Mod {
    U c;
    vector<U> roots;
    vector<uint8_t> ok;
    Field(U q_,U p):Mod(q_),c((q-1)/p),ok(std::min(q,65536u)){
        assert(c*p==q-1 && c>0);
        for(U g=2;;g++){
            if(g>=q)std::abort();
            U h=pow(g,p),z=1;
            roots.clear();
            do{
                roots.push_back(z);
                z=rem(L(z)*h);
                if(roots.size()>c)std::abort();
            }while(z!=1);
            if(roots.size()==c)break;
        }
        roots.push_back(0);
        for(auto a:roots){
            if(a && pow(a,c)!=1)std::abort();
            ok[a&65535]=1;
        }
    }
    bool accepts(U r)const{
        if(!ok[r&65535])return false;
        return q<=65536 || r==0 || pow(r,c)==1;
    }
    bool match(Pair row,Pair k)const{
        return accepts(rem(L(row.a)*k.a+L(row.b)*k.b));
    }
    Pair extend(Pair v,U j) const{
        return {rem(L(v.a)*T[j]),rem(L(v.b)*T[j]+j)};
    }
    Pair row(Pair v)const{return {v.b,q+1-v.a};}
    vector<Pair> table(U n)const{
        vector<Pair> v(n+1);
        for(U j=1;j<=n;j++)v[j]=extend(v[j-1],j);
        return v;
    }
    // Divide a run into two equal halves. Every block in the second
    // half exceeds its counterpart in the first by the half length.
    Pair prefix(U m)const{
        Pair v;
        for(U u=1;u<=m;u*=10){
            U base=u*10,w=std::min(base-1,m),n=w+1-u;
            U t=1,ones=0,b=0,j=0;
            for(U z=1u<<(31-__builtin_clz(n));z;z>>=1){
                b=rem(L(t+1)*b+L(j)*ones);
                ones=rem(L(t+1)*ones);
                t=rem(L(t)*t);
                j*=2;
                if(n&z){
                    b=rem(L(base)*b+u+j);
                    ones=rem(L(base)*ones+1);
                    t=rem(L(base)*t);
                    ++j;
                }
            }
            v={rem(L(v.a)*t),rem(L(v.b)*t+b)};
        }
        return v;
    }
};
bool prime(U q){
    if(q<2)return false;
    if(q%2==0)return q==2;
    for(U f=3;L(f)*f<=q;f+=2)if(q%f==0)return false;
    return true;
}
U nextq(U p,U q){
    for(L n=L(q)+p;n<(1U<<31);n+=p)if(prime(n))return n;
    std::abort();
}
U minm(U p){
    // Large exponents tested here have base at least 1000.
    return p>primeCut ? std::upper_bound(D.begin(),D.end(),3*p)-D.begin() : 2;
}
U maxk(const Exp& a){
    return std::lower_bound(D.begin(),D.end(),64*a.limbs)-D.begin()-1;
}
struct Counts{
    L examined=0, first=0, exact=0;
    void add(Counts b){examined+=b.examined; first+=b.first; exact+=b.exact;}
    void print(double t)const{
        std::printf("examined=%lu first=%lu exact=%lu t=%.2f\n",examined,first,exact,omp_get_wtime()-t);
        std::fflush(stdout);
    }
};
