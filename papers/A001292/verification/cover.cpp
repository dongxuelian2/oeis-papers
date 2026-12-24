#include "search.hpp"
using namespace cuts;
// A row with e=0 treats every exponent. A positive e treats primes at least e.
struct Gap{I a,b,c,d;};
struct Verify {
    void operator()(const Parameters&,int,I a,I b,const List& v)const{
        throw Gap{a,b,v.front().lo,v.front().hi};
    }
};
int main(int argc,char**argv){
    require(argc==8);
    int first=std::atoi(argv[1]),last=std::atoi(argv[2]),e=std::atoi(argv[3]);
    int lower=std::atoi(argv[4]),upper=std::atoi(argv[5]),N=std::atoi(argv[6]),dep=std::atoi(argv[7]);
    require(6<=first&&first<=last&&last<=71&&lower>=0&&lower<=upper&&lower<first);
    int failures=0;
    double t=omp_get_wtime();
    #pragma omp parallel for schedule(dynamic,1) reduction(+:failures)
    for(int d=first;d<=last;++d){
        double t0=omp_get_wtime();
        Parameters p(d);
        Envelope env(d,e);
        Candidates c(p,N,e);
        Verify f;
        for(int i=lower;i<=std::min(upper,d-1);++i){
            Search<Verify> s(p,env,c,f,dep);
            try{
                s.band_range(i,i);
                require(s.gaps==0);
                #pragma omp critical
                std::cout<<"PASS d="<<d<<" e="<<e<<" band="<<i<<" nodes="<<s.nodes
                         <<" depth="<<s.maxDepth<<" maxN="<<s.maxN<<" tries="<<s.attempts
#ifdef RECHECK
                         <<" rectangles="<<s.strip.cert.boxes
#endif
                         <<" t="<<omp_get_wtime()-t0<<std::endl;
            }catch(Gap x){
                ++failures;
                #pragma omp critical
                std::cout<<"OPEN d="<<d<<" e="<<e<<" band="<<i<<" nodes="<<s.nodes
                         <<" q="<<x.a<<".."<<x.b<<" x="<<x.c<<".."<<x.d
                         <<" denominator="<<Q<<std::endl;
            }
        }
    }
    std::cout<<"summary "<<first<<".."<<last<<" e="<<e<<" bands="<<lower<<".."<<upper
             <<" N="<<N<<" depth="<<dep<<" open="<<failures<<" t="<<omp_get_wtime()-t<<std::endl;
    return failures?1:0;
}
