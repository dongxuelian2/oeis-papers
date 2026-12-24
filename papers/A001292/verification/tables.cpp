// Export every parameter and every line actually used by the proof checker.
// The independent verification is in tables.py, using Python integers.
#include "envelope.hpp"
using namespace cuts;

int main(){
    std::cout<<Q<<' '<<S<<' '<<cap_height<<' '<<max_degree<<'\n';
    for(int d=5;d<=38;++d){
        Parameters p(d);
        std::cout<<d<<' '<<p.Zlast<<' '<<p.Zcap<<' '<<p.start;
        for(int i=0;i<d;++i)std::cout<<' '<<p.w[i];
        std::cout<<'\n';
        for(int e:{0,5,7,11,67}){
            bool used=(d==5&&(e==67||e==11))||(d==6&&e==11)
                    ||(d>=7&&e==0)||(7<=d&&d<=8&&e==7)
                    ||(9<=d&&d<=11&&e==5);
            if(!used)continue;
            Envelope env(d,e);
            std::cout<<d<<' '<<e<<' '<<env.extra<<' '<<env.lines.size()<<'\n';
            for(const auto& line:env.lines)
                std::cout<<line.intercept<<' '<<line.cost<<' '<<line.mindigits<<'\n';
        }
    }
    require(std::cout.good());
}
