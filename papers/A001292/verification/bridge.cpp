#include "search.hpp"
using namespace cuts;
int main(){
    for(auto [width,first,e]: {std::array<int,3>{5,16384,67},{5,30000,11},{6,100000,11}}){
        Parameters p(width);
        Envelope env(width,e);
        Candidates c(p,4000,e);
        I H=width*I(first+1)-(pow10(width).get_si()-1)/9;
        I end=std::min(Q,Z((p.Zlast*Q+H-1)/H).get_si());
        require(H==p.Zlast+width*(first-pow10(width-1).get_si()+1));
        require(Z(end)*H>=p.Zlast*Q);
        Unresolved f;
        Search<Unresolved> s(p,env,c,f,21);
        s.band_range(0,width-1,p.start,end);
        require(s.gaps==0&&f.boxes==0);
        std::cout<<"PASS m>="<<first<<" d="<<width<<" e>="<<e<<" maxN="<<s.maxN
                 <<" nodes="<<s.nodes<<" depth="<<s.maxDepth
#ifdef RECHECK
                 <<" rectangles="<<s.strip.cert.boxes
#endif
                 <<std::endl;
    }
}
