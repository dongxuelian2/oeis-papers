// Checked lifting of odd roots. Every proposed root is verified by powering.
// This implementation uses only public GMP entry points.
#include "common.hpp"

template<class T> inline T binary_power(T a,U p){
    T z=a;
    for(U m=U(1)<<(30-__builtin_clz(p));m;m>>=1){
        z*=z;
        if(m&p)z*=a;
    }
    return z;
}
struct Powers{
    L data[8][256];
    explicit Powers(L a){
        for(auto &v:data){
            L z=1;
            for(auto &entry:v){entry=z; z*=a;}
            a=z;
        }
    }
    L root(L exponent)const{
        L z=1;
        for(const auto& v:data){z*=v[exponent&255];exponent>>=8;}
        return z;
    }
};
struct Lift{
    U p,b,n;
    L exponent;
    mpz_class ip;
    vector<U> steps;
    explicit Lift(Exp a):p(a.p),b(a.bits),n(a.limbs),exponent(a.inv){
        mpz_class mod=mpz_class(1)<<(32*n);
        ip=p;
        if(!mpz_invert(ip.get_mpz_t(),ip.get_mpz_t(),mod.get_mpz_t()))std::abort();
        for(U k=n;k>1;k=(k+1)/2)steps.push_back(k);
        std::reverse(steps.begin(),steps.end());
    }
};

int main(int argc,char**argv){
    if(argc!=4)return 2;
    init(std::stoul(argv[1]));
    U start=std::stoul(argv[2]),end=std::stoul(argv[3]);
    if(!start||start>end||end>N)return 2;
    int nmax=many.empty()?1:many.front().limbs;
    vector<Lift> lifts;
    for(auto u:many)lifts.emplace_back(u);
    vector<mpz_class> mod(nmax+1);
    mod[0]=1;
    for(int i=1;i<=nmax;++i)mod[i]=mod[i-1]<<64;
    const auto t=omp_get_wtime();
    L total=0,skipped=0,cuts=0,bounded=0,finals=0;
    for(U lo=start;lo<=end;lo+=4096){
        U hi=std::min(lo+4096,end+1);
        #pragma omp parallel for schedule(dynamic,8) reduction(+:total,bounded,finals,skipped,cuts)
        for(U k=lo;k<hi;++k){
            if(!unit(k))continue;
            ++cuts;
            if(D[k]<64){skipped+=lifts.size()+single.size();continue;}
            // Parsing a literal substring gives both congruences at once.
            U width=std::min(D[k],64u*nmax);
            mpz_class Wk(word.substr(D[k]-width,width),10);
            L a=Wk.get_ui(), m5=mpz_fdiv_ui(Wk.get_mpz_t(),q5);
            if(!(a&1)||m5%5==0)std::abort();
            Powers powers(a);
            vector<mpz_class> A(nmax+1),ia(nmax+1);
            if(!mpz_invert(ia[nmax].get_mpz_t(),Wk.get_mpz_t(),mod[nmax].get_mpz_t()))std::abort();
            for(int j=1;j<=nmax;++j){
                mpz_fdiv_r_2exp(A[j].get_mpz_t(),Wk.get_mpz_t(),j*64);
                mpz_fdiv_r_2exp(ia[j].get_mpz_t(),ia[nmax].get_mpz_t(),j*64);
            }
            mpz_class y,delta,z;
            for(const auto& step:lifts){
                const U n=step.n,p=step.p,b=step.b;
                if(D[k]<64*n){++skipped;continue;}
                ++total;
                L seed=powers.root(step.exponent);
                if(n==2){
                    W source=(W(mpz_getlimbn(A[2].get_mpz_t(),1))<<64)+a;
                    W diff=source-binary_power<W>(seed,p);
                    W x=seed+(W(L(diff>>64)*seed*ia[1].get_ui()*step.exponent)<<64);
                    if(binary_power(x,p)!=source)std::abort();
                    if((x>>b)||x<baseLimit)continue;
                    y=L(x>>64);y<<=64;y+=L(x);
                }else{
                    y=seed;
                    U m=1;
                    for(U j:step.steps){
                        // y^p = A mod 2^(64*m). Correct the next j-m limbs.
                        mpz_powm_ui(z.get_mpz_t(),y.get_mpz_t(),p,mod[j].get_mpz_t());
                        delta=A[j]-z;
                        delta>>=64*m;
                        delta*=y;
                        delta*=ia[j-m];
                        delta*=step.ip;
                        mpz_fdiv_r_2exp(delta.get_mpz_t(),delta.get_mpz_t(),64*(j-m));
                        delta<<=64*m;
                        y+=delta;
                        m=j;
                    }
                    mpz_powm_ui(z.get_mpz_t(),y.get_mpz_t(),p,mod[n].get_mpz_t());
                    if(z!=A[n]||y<0||y>=mod[n])std::abort();
                    if(mpz_sizeinbase(y.get_mpz_t(),2)>b||y<baseLimit)continue;
                }
                ++bounded;
                if(modpow(mpz_fdiv_ui(y.get_mpz_t(),q5),p,q5)!=m5)continue;
                ++finals;if(compare_power(y,p,k))hit(0,k,p);
            }
            for(auto [p,b,n,x]:single){
                ++total;
                L root=powers.root(x);
                if(binary_power(root,p)!=a)std::abort();
                if((root>>b)||root<baseLimit)continue;
                ++bounded;
                if(modpow(root%q5,p,q5)!=m5)continue;
                ++finals;if(compare_power(mpz_class(root),p,k))hit(0,k,p);
            }
        }
        if(total+skipped!=cuts*(lifts.size()+single.size()))std::abort();
        std::printf("cuts=%u..%u units=%lu trials=%lu delegated=%lu bounded=%lu exact=%lu t=%.2f\n",
                    start,hi-1,cuts,total,skipped,bounded,finals,omp_get_wtime()-t);
        std::fflush(stdout);
    }
    std::cout<<"PASS checked suffix "<<start<<".."<<end<<std::endl;
}
