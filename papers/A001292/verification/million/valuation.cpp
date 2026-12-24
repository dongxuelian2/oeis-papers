#include "common.hpp"
#include <numeric>
L power(L a,L e,L q){
    L b=1;
    for(;e;e>>=1,a=W(a)*a%q)if(e&1)b=W(a)*b%q;
    return b;
}
void terminal(U r,U d){
    L q=1;
    for(U i=0;i<d;i++)q*=r;
    vector<L> w(N+1),t(N+1,1);
    for(U j=1;j<=N;j++){
        w[j]=(W(w[j-1])*T[j]+j)%q;
        t[j]=W(t[j-1])*T[j]%q;
    }
    L cases=0,full=0;
    for(U k=1;k<=N;k++)if(k%r==0){
        cases+=N+1-k;
        if(D[k]>=d && w[k]!=0)continue;
        for(U m=std::max(k,2U);m<=N;m++){
            if((W(w[m])*t[k]+W(q+1-t[m])*w[k])%q)continue;
            ++full;check(m,k,0);
        }
    }
    std::printf("prime=%u q=%lu divisible=%lu exact=%lu\n",r,q,cases,full);
}
void three(){
    L q=1;
    for(int j=0;j<28;j++)q*=3;
    L phi=2*(q/3);
    vector<L> w(N+1),t(N+1,1),x(N+1);
    vector<vector<U>> by(29);
    L cases=0,sat=0;
    for(U m=1;m<=N;m++){
        w[m]=(W(w[m-1])*T[m]+m)%q;
        t[m]=W(t[m-1])*T[m]%q;
        x[m]=W(w[m])*power(t[m],phi-1,q)%q;
        if(W(x[m])*t[m]%q!=w[m])std::abort();
        if(m%3==1)continue;
        cases+=m;
        L a=t[m]-1,g=std::gcd(a,q);
        if(!a)std::abort();
        if(w[m]%g)continue;
        U i=0;
        while(g>1){++i;g/=3;}
        by[i].push_back(m);
    }
    L g=1;
    for(auto &ms:by){
        if(!ms.empty()){
            L mod=q/g;
            vector<std::pair<L,U>> index;
            index.reserve(N);
            for(U k=1;k<=N;k++)index.emplace_back(x[k]%mod,k);
            std::sort(index.begin(),index.end());
            for(U m:ms){
                L a=(t[m]-1)/g,b=w[m]/g;
                L target=W(b)*power(a,2*(mod/3)-1,mod)%mod;
                if(W(a)*target%mod!=b)std::abort();
                auto it=std::lower_bound(index.begin(),index.end(),std::pair<L,U>(target,0));
                for(;it!=index.end()&&it->first==target&&it->second<=m;++it){
                    ++sat;check(m,it->second,0);
                }
            }
        }
        g*=3;
    }
    std::printf("prime=3 q=%lu divisible=%lu exact=%lu\n",q,cases,sat);
}
int main(int argc,char**argv){
    if(argc!=2)return 2;
    init(std::stoul(argv[1]));
    terminal(2,28);
    terminal(5,27);
    three();
    std::cout<<"PASS valuation"<<std::endl;
}
