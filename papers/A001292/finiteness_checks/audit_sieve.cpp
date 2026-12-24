// Independent checks of reduction, rotation, residue tests and inverse powers.
// Build g++ -std=c++17 -O2 -fopenmp audit_sieve.cpp -lgmpxx -lgmp -o audit_sieve
#define main search_main
#include "a001292_sieve.cpp"
#undef main
#include <random>
#include <utility>
static std::mt19937_64 gen(421501292);
static auto as_gmp(Wide w){
    mpz_class a=static_cast<unsigned long>(w>>64);
    a <<= 64; a += static_cast<unsigned long>(w);
    return a;
}
static auto low128(const mpz_class &a){
    mpz_class v=a>>64;
    return Wide(a.get_ui())+(Wide(v.get_ui())<<64);
}
int main(){
    for(U i=0;i<1000000;++i){
        U q=2+gen()%(LIM-1);
        Mod md(q);
        L n=gen();
        if(md.reduce(n)!=n%q) return 1;
    }
    std::cout<<"passed 1000000 independent direct remainders\n";
    N=65535; digits.resize(N+1); scale.resize(N+1);
    for(U j=1; j<=N;++j){
        word+=std::to_string(j);
        digits[j]=word.size();
        scale[j]=j<10?10:j<100?100:j<1000?1000:j<10000?10000:100000;
    }
    std::vector<Table> residues;
    for(U q:{2,3,5,7,9,25,31,125,169,289,1009,7919,65537,1073741824,1220703125,2147483647})
        residues.emplace_back(q);
    std::vector<std::pair<U,U>> probes;
    for(U m:{10,11,69,99,100,999,1000,10000,65535}){
        for(U k:{0u,1u,m-1,m/2}) probes.push_back({m,k});
    }
    for(U i=0; i<192; ++i) {
        U m=2+gen()%(N-1);
        probes.push_back({m,gen()%m});
    }
    for(auto [m,k]:probes){
        std::string s;
        for(U i=0;i<m;++i) s+=std::to_string((k+i)%m+1);
        mpz_class z(s,10);
        if(z!=raw(m,k)) return 2;
        for(auto &t:residues)
            if(t.rot(t.row(m),k)!=mpz_fdiv_ui(z.get_mpz_t(),t.md.q)) return 3;
        if(digits[k]>=128) {
            Wide w=0;
            for(U i=digits[k]-128; i<digits[k]; ++i) w=w*10+(word[i]-'0');
            if(w!=low128(z)) return 4;
        }
    }
    std::cout<<"passed "<<probes.size()<<" literal cyclic words, 16 moduli each\n";
    U old=N;
    N=10;
    U cnt=0, pos=0;
    for(U p=2; 3*p<digits[old]; ++p) if(prime(p)){
        U q=next_q(p,1);
        Test z(p,q);
        for(U i=0;i<16;++i){
            U b=gen()%q;
            mpz_class x=b, m=q, r;
            mpz_powm_ui(r.get_mpz_t(), x.get_mpz_t(), p, m.get_mpz_t());
            if(!z.ok[r.get_ui()]) return 5;
            mpz_powm_ui(r.get_mpz_t(), x.get_mpz_t(), (q-1)/p, m.get_mpz_t());
            if(bool(z.ok[b])!=(!b || r==1)) return 6;
            ++cnt;
        }
        if(p==2) continue;
        for(U i=0;i<8;++i) {
            // Start from a known positive power, compare with GMP.
            Wide u=(Wide(gen())<<64) | gen() | 1;
            mpz_class a=as_gmp(u), r;
            mpz_class mod=mpz_class(1)<<128;
            mpz_powm_ui(r.get_mpz_t(),a.get_mpz_t(),p,mod.get_mpz_t());
            auto l=low128(r);
            if(inverse_power<Wide>(l,p)!=u || inverse_power<L>(L(l),p)!=L(u)) return 7;
            ++pos;
        }
    }
    std::cout<<"passed "<<cnt<<" field tests and "<<pos<<" positive odd-power roots at both precisions, against GMP\n";
    return 0;
}
