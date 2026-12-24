#include "finite.hpp"
using namespace cuts;
int main(int argc,char**argv){
    require(argc==7);
    int d=std::atoi(argv[1]),first=std::atoi(argv[2]),last=std::atoi(argv[3]),maxP=std::atoi(argv[4]);
    int N=std::atoi(argv[5]),depth=std::atoi(argv[6]);
    require(7<=d&&d<=13&&0<=first&&first<=last&&last<=3);
    require(maxP==3||maxP==5);
    Parameters p(d);
    Envelope env(d,0);
    Candidates choices(p,N,0);
    #pragma omp parallel for schedule(dynamic,1)
    for(int i=first;i<=last;++i){
        double start=omp_get_wtime();
        Remainder f(d,i,maxP);
        Search<Remainder> s(p,env,choices,f,depth);
        s.band_range(i,i);
        require(s.gaps==f.intervals);
        #pragma omp critical
        {
            std::cout<<"PASS d="<<d<<" band="<<i<<" e<="<<maxP
            <<" cap="<<N<<" depth="<<depth<<" maxN="<<s.maxN<<" nodes="<<s.nodes
            <<" leaves="<<f.leaves<<" intervals="<<f.intervals<<" rows="<<f.rows
            <<" visits="<<f.visits<<" count="<<f.count
#ifdef RECHECK
            <<" rectangles="<<s.strip.cert.boxes
#endif
            <<" t="<<omp_get_wtime()-start<<std::endl;
            for(auto& z:f.tests)std::cout<<"  p="<<z.exponent<<" pairs="<<z.pairs
                <<" blocks="<<z.blocks<<" scalar="<<z.passed<<std::endl;
        }
    }
}
