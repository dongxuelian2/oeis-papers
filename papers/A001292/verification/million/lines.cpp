// Independent check of the range 11 <= p <= 2000.
// Group the rows of the first field by projective direction.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <numeric>
#include <vector>
#include <omp.h>
using std::vector;
using U = std::uint32_t;
using L = std::uint64_t;
static void need(bool b){ if(!b) std::abort(); }
static bool prime(U n){
    if(n<2)return false;
    for(U j=2;j*j<=n;++j)if(n%j==0)return false;
    return true;
}
static U field(U p,U last){
    for(U j=last+p;j<=10000000;j+=p)if(prime(j))return j;
    std::abort();
}
static U power(U a,U p,U q){
    L x=1;
    while(p){
        if(p&1)x=x*a%q;
        p/=2;
        a=L(a)*a%q;
    }
    return x;
}
struct Point{ U t,w; };
struct Table{
    U q;
    vector<Point> v;
    vector<unsigned char> ok;
    Table(U M,U p,U l):q(l),v(M+1),ok(q){
        need((q-1)%p==0 && q>10);
        for(U y=0;y<q;++y)ok[power(y,p,q)]=1;
        need(std::count(ok.begin(),ok.end(),1)==(q-1)/p+1);
        v[0]={1,0};
        U b=10;
        for(U i=1;i<=M;++i){
            if(i==b)b*=10;
            Point a=v[i-1];
            v[i]={U(L(b)*a.t%q),U((L(b)*a.w+i)%q)};
        }
    }
    bool passes(U m,U k)const{
        auto [t,w]=v[m];
        auto [s,z]=v[k];
        return ok[(L(w)*s+L(q+1-t)*z)%q];
    }
};
struct Row{U m,target;};
struct Counts{L full=0,passed=0;U modulus=0,groups=0;};
static Counts run(U p,U M){
    Counts ans;
    U q=field(p,1),c=(q-1)/p;
    Table f(M,p,q);
    ans.modulus=q;
    vector<Table> other;
    U l=q,amount=p<29?18:p<100?12:p<300?10:8;
    for(U i=1;i<amount;++i){
        l=field(p,l);other.emplace_back(M,p,l);
    }
    // m = 1 (mod 3) and k a unit mod 10 for p >= 29, from valuation.cpp.
    // For the five smaller primes here the whole triangle is used.
    vector<U> ks;
    vector<Point> cuts;
    vector<vector<Row>> rows(q+2);
    vector<U> key(q);
    for(U i=0;i<q;++i){
        key[i]=power(i,c,q);
        need(f.ok[i]==(i==0||key[i]==1));
    }
    for(U j=1;j<=M;++j){
        if(p<29 || std::gcd(j,10u)==1){
            ks.push_back(j);
            cuts.push_back(f.v[j]);
        }
        if(j==1 || (p>=29 && j%3!=1))continue;
        ans.full+=ks.size();
        U a=f.v[j].w,b=(q+1-f.v[j].t)%q;
        if(a==0 && b==0){
            rows[q+1].push_back({j,0});continue;
        }
        U z=a?a:b;
        U inv=power(z,q-2,q);
        need(L(inv)*z%q==1);
        U dir=a?L(b)*inv%q:q;
        need((dir==q && a==0)||(dir<q && (L(a)*dir)%q==b));
        rows[dir].push_back({j,key[inv]});
    }
    // For a nonzero row (a,b) use z(T + dir W) or z W.
    // Class 0 works for every row. For a nonzero class the target
    // of that row is (1/z)^c. All lists contain the cuts with k <= m.
    vector<vector<U>> lists(q);
    vector<unsigned char> wanted(q);
    wanted[0]=1;
    auto verify=[&](U m,U k){
        ++ans.passed;
        for(const auto& table:other)if(!table.passes(m,k))return;
        std::fprintf(stderr,"Survivor p=%u m=%u k=%u\n",p,m,k);
        std::abort();
    };
    for(U dir=0;dir<rows.size();++dir){
        if(rows[dir].empty())continue;
        ++ans.groups;
        // A zero row passes all cuts directly.
        if(dir==q+1){
            for(auto row:rows[dir])for(U k:ks){
                if(k>row.m)break;
                verify(row.m,k);
            }
            continue;
        }
        lists[0].clear();
        for(auto row:rows[dir]){
            need(row.target!=0);
            lists[row.target].clear();
            wanted[row.target]=1;
        }
        U used=0;
        for(auto [m,target]:rows[dir]){
            while(used<ks.size()&&ks[used]<=m){
                auto [t,w]=cuts[used];
                U value=dir==q?w:(L(dir)*w+t)%q;
                U label=key[value];
                if(wanted[label])lists[label].push_back(ks[used]);
                ++used;
            }
            for(U k:lists[0])verify(m,k);
            for(U k:lists[target])verify(m,k);
        }
        for(auto row:rows[dir])wanted[row.target]=0;
    }
    return ans;
}

int main(int argc,char**argv){
    if(argc!=4)return 2;
    U M=std::atoi(argv[1]),lo=std::atoi(argv[2]),hi=std::atoi(argv[3]);
    need(2<=M && M<=1000000 && 11<=lo && lo<=hi && hi<=2000);
    double start=omp_get_wtime();
    L checked=0,kept=0,count=0;
    #pragma omp parallel for schedule(dynamic,1) reduction(+:checked,kept,count)
    for(U p=lo;p<=hi;++p){
        if(!prime(p))continue;
        double t=omp_get_wtime();
        Counts r=run(p,M);
        checked+=r.full;kept+=r.passed;++count;
        #pragma omp critical
        {
            std::printf("p=%u q=%u groups=%u examined=%lu first=%lu t=%.2f\n",
                p,r.modulus,r.groups,r.full,r.passed,omp_get_wtime()-t);
            std::fflush(stdout);
        }
    }
    std::printf("PASS lines m=%u lo=%u hi=%u count=%lu examined=%lu first=%lu t=%.2f\n",
                M,lo,hi,count,checked,kept,omp_get_wtime()-start);
}
