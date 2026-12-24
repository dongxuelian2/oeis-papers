#include "common.hpp"
#include <random>
// GMP 6.3.0 internal function. Inputs odd, p >= 3, output separate.
extern "C" void __gmpn_broot(mp_ptr,mp_srcptr,mp_size_t,mp_limb_t);
struct Powers {
    L t[8][256];
    void build(L a){
        for(auto &row:t){
            L x=1;
            for(L &y:row){y=x; x*=a;}
            a=x;
        }
    }
    L at(L x) const {
        L y=1;
        for(U j=0;j<8;j++,x>>=8)y*=t[j][x&255];
        return y;
    }
};
bool too_big(const L *r, U b, U n){
    U j=(b-1)/64;
    if(n>j+1 && r[n-1])return true;
    if((b%64) && (r[j]>>(b%64)))return true;
    return false;
}
void audit(){
    std::mt19937_64 gen(1292);
    L tested=0;
    for(auto es:{&single,&many}){
        Powers tab;
        for(auto [p,b,n,x]:*es){
            if(n>256 || n*64<b+12 || 64*(n-1)>=b+12)std::abort();
            for(U i=0;i<3;i++){
                L a[256]={},r[256]={};
                for(U j=0;j<n;j++)a[j]=gen();
                a[0]|=1;
                if(n==1){tab.build(*a); r[0]=tab.at(x);}
                else __gmpn_broot(r,a,n,p);
                mpz_class z,w,mod=mpz_class(1)<<(64*n);
                mpz_import(z.get_mpz_t(),n,-1,8,0,0,r);
                mpz_import(w.get_mpz_t(),n,-1,8,0,0,a);
                if(too_big(r,b,n)!=(z>=(mpz_class(1)<<b)))std::abort();
                mpz_powm_ui(z.get_mpz_t(),z.get_mpz_t(),p,mod.get_mpz_t());
                if(w!=z)std::abort();
                // Recover an injected solution lying strictly below the bound.
                U m=(b-1)/64;
                for(U j=m+1;j<n;j++)a[j]=0;
                a[m]&=(~L(0))>>((64-b%64)%64);
                mpz_import(w.get_mpz_t(),n,-1,8,0,0,a);
                mpz_powm_ui(z.get_mpz_t(),w.get_mpz_t(),p,mod.get_mpz_t());
                std::fill(a,a+n,0);
                mpz_export(a,nullptr,-1,8,0,0,z.get_mpz_t());
                if(n==1){tab.build(*a); r[0]=tab.at(x);}
                else __gmpn_broot(r,a,n,p);
                mpz_import(z.get_mpz_t(),n,-1,8,0,0,r);
                if(z!=w||too_big(r,b,n))std::abort();
                ++tested;
            }
        }
    }
    std::cout<<"audit_random="<<tested<<" audit_injected="<<tested<<std::endl;
}
int main(int argc,char**argv){
    if(argc!=4)return 2;
    init(std::stoul(argv[1]));
    U start=std::stoul(argv[2]),end=std::stoul(argv[3]);
    if(start==0 || end<start || end>N)return 2;
    double t=omp_get_wtime();
    audit();
    U nmax=many.empty()?1:many[0].limbs;
    if(nmax>256)std::abort();
    L total=0,bounded=0,finals=0,skipped=0,cuts=0;
    // Process k in blocks. Seed each block by reading precisely enough digits.
    constexpr U step=4096;
    for(U lo=start;lo<=end;lo+=step){
        U hi=std::min(end+1,lo+step);
        #pragma omp parallel for schedule(dynamic,8) reduction(+:total,bounded,finals,skipped,cuts)
        for(U k=lo;k<hi;k++){
            if(!unit(k))continue;
            ++cuts;
            L a[256]={},r[256]={};
            U b0=D[k]>64*nmax?D[k]-64*nmax:0;
            // Scan whole blocks intersecting this suffix.
            U j0=std::upper_bound(D.begin(),D.end(),b0)-D.begin();
            L mod5=0;
            for(U j=j0;j<=k;j++){
                mpn_mul_1(a,a,nmax,T[j]);
                mpn_add_1(a,a,nmax,j);
                if(D[k]-D[j]<27)mod5=(W(mod5)*T[j]+j)%q5;
            }
            if(!(a[0]&1) || (D[k]>=27 && mod5%5==0))std::abort();
            if(D[k]<64){skipped+=many.size()+single.size();continue;}
            for(auto [p,b,n,x]:many){
                (void)x;
                if(D[k]<n*64){++skipped;continue;}
                ++total;
                __gmpn_broot(r,a,n,p);
                if(too_big(r,b,n) || (n==2 && !r[1] && r[0]<baseLimit))continue;
                ++bounded;
                L t5=mpn_mod_1(r,n,q5);
                if(modpow(t5,p,q5)!=mod5)continue;
                ++finals;
                mpz_class y;
                mpz_import(y.get_mpz_t(),n,-1,8,0,0,r);
                if(y>=baseLimit && compare_power(y,p,k))hit(0,k,p);
            }
            if(!single.empty()){
                Powers tab;
                tab.build(a[0]);
                total+=single.size();
                for(auto [p,b,n,x]:single){
                    L y=tab.at(x);
                    if((y>>b)||y<baseLimit)continue;
                    ++bounded;
                    if(modpow(y%q5,p,q5)!=mod5)continue;
                    ++finals;
                    if(compare_power(mpz_class(y),p,k))hit(0,k,p);
                }
            }
        }
        if(total+skipped!=cuts*(single.size()+many.size()))std::abort();
        std::printf("cuts=%u..%u units=%lu trials=%lu delegated=%lu bounded=%lu exact=%lu t=%.2f\n",
                    start,hi-1,cuts,total,skipped,bounded,finals,omp_get_wtime()-t);
        std::fflush(stdout);
    }
    std::cout<<"PASS suffix "<<start<<".."<<end<<std::endl;
}
