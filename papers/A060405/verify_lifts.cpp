// Congruence certificate for the square indices of L_n + P_n.
// Compile with a C++17 compiler supporting unsigned __int128.
#include <algorithm>
#include <cstdint>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>
using namespace std;
using U = uint64_t;
using Wide = unsigned __int128;

constexpr unsigned M = 720720;
constexpr unsigned K = 65536;
constexpr unsigned limit = 2310000;
constexpr unsigned maximum = 4000000;


static void require(bool condition) {
    if (!condition) throw runtime_error("certificate failed");
}

static void initial() {
    vector<unsigned> keep(2*M);
    iota(keep.begin(), keep.end(), 0u);
    for (unsigned q : {3,5,7,11,13,17,19,23,29,31,41,43,71,79,83,89,131,
                       181,197,199,281,307,467,521,631,881,911,991,1249,1321,16,2081}) {
        vector<bool> squares(q);
        for (unsigned x=0; x<q; ++x) squares[x*x%q]=true;
        unsigned a=2,b=1,c=0,d=1;
        vector<bool> valid;
        do {
            valid.push_back(squares[(a+c)%q]);
            unsigned e=(a+b)%q, f=(c+2*d)%q;
            a=b; b=e; c=d; d=f;
            require(valid.size()<=2*M);
        } while (a!=2 || b!=1 || c!=0 || d!=1);
        require(2*M%valid.size()==0);
        keep.erase(remove_if(keep.begin(),keep.end(),
                 [&](unsigned j){return !valid[j%valid.size()];}),keep.end());
    }
    for (unsigned j : keep)
        require(j%M==3 || j%M==M-3 || j%M==M-2 || j%M==M-1);
    cout<<"initial residues mod "<<2*M<<":";
    for (unsigned j : keep) cout<<" "<<j;
    cout<<endl;
}

// The pair (x,y) represents x I + y C, where C^2 = I + a C.
struct Pair { U x, y; };
static Pair times(Pair b, Pair c, U a, U q) {
    auto [x,y]=b; auto [z,w]=c;
    return {U((Wide(x)*z + Wide(y)*w)%q),
            U((Wide(x)*w + Wide(y)*(z+a*w))%q)};
}
static Pair power(U a, U e, U q) {
    Pair b{1,0}, c{0,1};
    for (;e;e>>=1) {
        if (e&1) b=times(b,c,a,q);
        c=times(c,c,a,q);
    }
    return b;
}
static bool period(U h, U q) {
    for (unsigned a : {1,2}) {
        auto [x,y]=power(a,h,q);
        if (x!=1 || y!=0) return false;
    }
    return true;
}

// Quadratic reciprocity with odd denominator. A negative Jacobi
// symbol certifies a nonsquare even for composite moduli.
static bool negative(U x,U q) {
    unsigned parity=0;
    while (x) {
        unsigned z=__builtin_ctzll(x);
        x>>=z;
        parity^= (z&1) & unsigned((q>>1)^(q>>2));
        parity^= (x<q) & unsigned((x&q)>>1);
        U smaller=min(x,q);
        x=max(x,q)-smaller;
        q=smaller;
    }
    return q==1 && (parity&1);
}

struct Table {
    static constexpr unsigned block=512;
    U a, q;
    vector<Pair> lo,hi;
    Table(U a,U q,U d,unsigned m):a(a),q(q) {
        Pair s=power(a,d,q);
        lo.push_back({1,0});
        for (unsigned i=1;i<block && i<m;++i)
            lo.push_back(times(lo.back(),s,a,q));
        hi.push_back({1,0});
        if (m>block) {
            s=times(lo.back(),s,a,q);
            for (unsigned i=block;i<m;i+=block) hi.push_back(times(hi.back(),s,a,q));
        }
    }
    Pair at(unsigned t) const {
        return times(lo[t%block],hi[t/block],a,q);
    }
};

struct Lift { unsigned t, mask; };
struct Result { unsigned last=0, tests=0; };
static unsigned inverse(unsigned k,unsigned m) {
    // Extended Euclidean algorithm. Here gcd(k,m)=1.
    int64_t x=k, y=m, b=1, c=0;
    while (y) {
        int64_t z=x/y;
        x-=z*y; b-=z*c;
        swap(x,y); swap(b,c);
    }
    require(x==1);
    return unsigned((b%m+m)%m);
}

// H=p^e. Before this step H/p and every k used divide n-r.
static Result lift(unsigned p,unsigned H,const vector<bool>& known) {
    const unsigned m=p==2?8:p;
    vector<Lift> v;
    v.reserve(m);
    for (unsigned t=1;t<m;++t) if (t%p) v.push_back({t,7});
    Result result;
    for (unsigned k=1;k<=K;++k) {
        if (k%p==0 || !known[k]) continue;
        U h=U(H/p)*m*k, q=h+1;
        if ((q%8!=1 && q%8!=7) || (q%5!=1 && q%5!=4)) continue;
        if (!period(h,q)) continue;
        ++result.tests;
        U d=U(H/p)*k*inverse(k,m);
        Table luc(1,q,d,m), pell(2,q,d,m);
        size_t count=0;
        // Bits 1,2,4 correspond to r = 3,-3,-1. Each is evaluated
        // by multiplying C^(dt) = xI + yC by the state at r.
        for (auto [t,mask] : v) {
            auto [x,y]=luc.at(t);
            auto [z,w]=pell.at(t);
            if ((mask&1) && negative((4*x+7*y+5*z+12*w)%q,q)) mask^=1;
            if ((mask&2) && negative((6*q-4*x+3*y+5*z-2*w)%q,q)) mask^=2;
            if ((mask&4) && negative((q-x+2*y+z)%q,q)) mask^=4;
            if (mask) v[count++]={t,mask};
        }
        v.resize(count);
        if (v.empty()) { result.last=k; return result; }
    }
    return result;
}

int main(int argc,char** argv) {
    U requested=argc==2?stoull(argv[1]):limit;
    require(argc<=2 && requested>=K && requested<=maximum);
    unsigned B=unsigned(requested);
    initial();
    vector<bool> prime(B+1,true),known(K+1);
    for (unsigned p=2;p<=B/p;++p) if (prime[p])
        for (unsigned j=p*p;j<=B;j+=p) prime[j]=false;
    for (unsigned k=1;k<=K;++k) known[k]=(M%k==0);
    vector<unsigned> bases{3,5,7,11,13,2};
    for (unsigned p=17;p<=B;++p) if (prime[p]) bases.push_back(p);
    vector<pair<unsigned,unsigned>> jobs;
    unsigned largest=0,early=0;
    U tests=0;
    for (unsigned p : bases) {
        for (U H=p;H<=B;H*=p) {
            if (H>K) { jobs.emplace_back(p,H); continue; }
            if (known[H]) continue;
            require(known[H/p]);
            auto r=lift(p,H,known);
            if (!r.last) { cerr<<"failed at "<<H<<endl; return 1; }
            largest=max(largest,r.last); tests+=r.tests; ++early;
            for (unsigned j=H;j<=K;j+=H)
                if (j/H%p && known[j/H]) known[j]=true;
        }
    }
    for (unsigned k=1;k<=K;++k) require(known[k]);
    cout<<"through "<<K<<" steps="<<early<<" tests="<<tests<<" max_k="<<largest<<endl;
    sort(jobs.begin(),jobs.end());
    // Each prime advances independently. Its powers occur in increasing order.
    vector<Result> results(jobs.size());
    for (size_t a=0;a<jobs.size();a+=10000) {
        size_t end=min(a+10000,jobs.size());
#ifdef _OPENMP
        #pragma omp parallel for schedule(dynamic,8)
#endif
        for (size_t i=a;i<end;++i) results[i]=lift(jobs[i].first,jobs[i].second,known);
        for (size_t i=a;i<end;++i) {
            auto r=results[i];
            if (!r.last) { cerr<<"failed at "<<jobs[i].second<<endl; return 1; }
            largest=max(largest,r.last); tests+=r.tests;
        }
        cout<<"through base "<<jobs[end-1].first<<" tests="<<tests<<" max_k="<<largest<<endl;
    }
    cout<<"through "<<B<<" primes="<<bases.size()<<" steps="<<early+jobs.size()
        <<" tests="<<tests<<" max_k="<<largest<<endl;
}
