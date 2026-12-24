#include "common.hpp"
L low64(L y,U p){
    L z=1;
    for(;p;p>>=1,y*=y)if(p&1)z*=y;
    return z;
}
int main(int argc,char**argv){
    if(argc!=2)return 2;
    init(std::stoul(argv[1]));
    double t=omp_get_wtime();
    // 3^9 > 10^4 and the base is a unit at 2 and 5.
    U upper=9*H/4;
    vector<bool> comp(upper+1);
    vector<U> ex;
    for(U p=2;p<=upper;p++)if(!comp[p]){
        for(U i=p+p;i<=upper;i+=p)comp[i]=true;
        if(p>primeCut)ex.push_back(p);
    }
    const L mod=1000000000000000000UL;
    L dec[19]={1};
    for(U j=1;j<=18;j++)dec[j]=10*dec[j-1];
    vector<L> w(N+1),l(N+1),a(N+1,1);
    for(U k=1;k<=N;k++){
        w[k]=(W(w[k-1])*T[k]+k)%mod;
        l[k]=l[k-1]*T[k]+k;
        a[k]=a[k-1]*T[k];
    }
    L tested=0,few=0,exact=0;
    #pragma omp parallel for schedule(dynamic,1) reduction(+:tested,few,exact)
    for(U y=3;y<baseLimit;y++){
        if(!unit(y))continue;
        // floor(log10(y^10)) computed exactly.
        W v=1;
        for(int j=0;j<10;j++)v*=y;
        unsigned b=0;
        while(v>=10){++b;v/=10;}
        for(auto p:ex){
            if(p*b>=10*H)break;
            ++tested;
            L r=modpow(y,p,mod);
            for(U base=10;base<=T[N];base*=10){
                U k=r%base;
                if(k<base/10 || k>N || r%dec[std::min(D[k],18u)]!=w[k])continue;
                if(D[k]<=10){
                    // Here D(m) > 800, hence m>k and the preceding block is m.
                    ++few;
                    L s=r/dec[D[k]],candidate=low64(y,p);
                    bool pass=false;
                    for(U q=10;q<=T[N];q*=10){
                        U m=s%q;
                        if(m<=k || m<q/10 || m>N || D[m]*10<=p*b)continue;
                        if(a[k]*l[m]+(1-a[m])*l[k]==candidate){pass=true;break;}
                    }
                    if(!pass)continue;
                }
                ++exact;
                if(compare_power(mpz_class(y),p,k))hit(0,k,p);
            }
        }
    }
    std::printf("PASS tiny p_count=%zu base_exponent=%lu short=%lu exact=%lu t=%.2f\n",
                ex.size(),tested,few,exact,omp_get_wtime()-t);
}
