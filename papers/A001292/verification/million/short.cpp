#include "sieve.hpp"
Counts sweep(const Exp& a){
    U p=a.p, K=maxk(a), lo=minm(p);
    Field f(nextq(p,1),p);
    vector<Pair> t=f.table(K);
    vector<U> cuts;
    for(U k=1;k<=K;k++)if(unit(k))cuts.push_back(k);
    Counts h;
    U m=lo+(4-lo%3)%3; // m = 1 mod 3
    if(m>N)return h;
    Pair v=f.prefix(m);
    vector<std::pair<U,U>> live;
    U len=0;
    for(;m<=N;m+=3){
        if(m>lo+2)v=f.extend(f.extend(f.extend(v,m-2),m-1),m);
        while(len<cuts.size()&&cuts[len]<=m)++len;
        Pair x=f.row(v);
        h.examined+=len;
        for(U j=0;j<len;j++){
            U k=cuts[j];
            if(f.match(x,t[k]))live.emplace_back(m,k);
        }
    }
    h.first=live.size();
    U q=f.q;
    for(int i=0;i<5&&!live.empty();++i){
        Field z(q=nextq(p,q),p);
        auto u=z.table(K);
        U r=0,last=0;
        Pair x;
        for(auto [m,k]:live){
            if(m!=last){last=m; x=z.row(z.prefix(m));}
            if(z.match(x,u[k]))live[r++]={m,k};
        }
        live.resize(r);
    }
    for(auto [m,k]:live){
        ++h.exact;check(m,k,p);
    }
    return h;
}
int main(int argc,char**argv){
    if(argc!=4)return 2;
    init(std::stoul(argv[1]));
    U l=std::stoul(argv[2]),u=std::stoul(argv[3]);
    vector<Exp> list;
    for(auto s:{&many,&single})for(auto a:*s)if(a.p>=l && a.p<=u)list.push_back(a);
    std::cout<<"selected="<<list.size()<<std::endl;
    double start=omp_get_wtime();
    Counts totals;
    L delegated=0;
    for(U offset=0;offset<list.size();){
        U end=std::min(U(list.size()),offset+(offset<512?128:4096));
        #pragma omp parallel for schedule(dynamic,2)
        for(U j=offset;j<end;j++){
            auto a=list[j];
            Counts h=sweep(a);
            U K=maxk(a);
            L exp=0,sc=0;
            for(U k=1;k<=K;k++)if(unit(k)){
                ++sc;
                U lo=std::max(k,minm(a.p));
                exp+=(N+2)/3-(lo+1)/3;
            }
            if(exp!=h.examined)std::abort();
            #pragma omp critical
            {totals.add(h);delegated+=sc;}
        }
        offset=end;
        std::printf("tested=%u last=%u delegated=%lu ",offset,list[offset-1].p,delegated);
        totals.print(start);
    }
    std::cout<<"PASS short "<<l<<".."<<u<<std::endl;
}
