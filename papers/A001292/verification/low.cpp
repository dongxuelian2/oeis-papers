#include "finite.hpp"
using namespace cuts;
// Here 1 <= k <= m and k=m is the unrotated word.
int main(){
    constexpr int exponents[]={2,3,5,7};
    const auto start=omp_get_wtime();
    U totals[4]={};
    #pragma omp parallel for collapse(2) schedule(dynamic,1)
    for(int d=6;d>=1;--d)for(int i=0;i<4;++i){
        U checked=0,considered=0,filtered=0;
        for(int w=d;w>=1;--w){
            Tests f(d,w,exponents[i],false);
            for(I m=std::max<I>(2,ten(d-1));m<ten(d);++m){
                I a=ten(w-1),b=std::min(ten(w)-1,m);
                checked+=b-a+1;
                if(f.row(m))f.scan(m,a,b);
            }
            considered+=f.pairs;
            filtered+=f.passed;
        }
        #pragma omp critical
        {
            totals[i]+=checked;
            std::cout<<"PASS d="<<d<<" p="<<exponents[i]<<" pairs="<<checked
                     <<" after9="<<considered<<" scalar="<<filtered
                     <<" t="<<omp_get_wtime()-start<<std::endl;
        }
    }
    for(U n:totals)require(n==999999ULL*1000000/2-1);
    std::cout<<"PASS low m<=999999 p<=7 pairs="<<totals[0]<<std::endl;
}
