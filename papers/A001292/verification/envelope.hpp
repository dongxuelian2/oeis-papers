#pragma once
#include <algorithm>
#include <array>
#include <bit>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <limits>
#include <numeric>
#include <string>
#include <vector>
#include <gmpxx.h>

namespace cuts {
using I = std::int64_t;
using W = __int128_t;
using Z = mpz_class;
constexpr I Q = I(1)<<55;      // Denominator for domain coordinates.
constexpr I S = I(1)<<30;      // Denominator for residual coordinates.
constexpr I ratio = Q / S;
constexpr int max_degree = 99999999;
constexpr I Billion = 1000000000;
constexpr I cap_height = 500000000000000000;
constexpr int max_width = 72;
inline I up(I x,I d){return x/d+(x%d>0);}
inline I down(I x,I d){return x/d-(x%d<0);}
inline int digits(const Z& x){return int(x.get_str().size());}
inline Z pow10(int a){
    Z p=1;
    for(int i=0;i<a;++i)p*=10;
    return p;
}
inline Z seam(int w){
    Z p=pow10(w);
    return w*p-(p-1)/9;
}
inline Z common(int d){
    Z l=1;
    for(int i=1;i<=d;++i){
        Z b=pow10(i)-1;
        l=l/gcd(l,b)*b;
    }
    return l*l;
}
inline I scaled(I a,I b){return I(W(a)*b/Q);}
inline void require(bool x){if(!x){std::cerr<<"Verification failure\n";std::abort();}}

struct Parameters{
    int d;
    Z Zlast;
    I Zcap;
    I start;
    std::array<I,max_width> w{};
    explicit Parameters(int width):d(width),Zlast(seam(d-1)){
        require(d>=5&&d<=max_width);
        Zcap=Zlast>=cap_height?cap_height:Zlast.get_si();
        start=Z(Zlast*Q/seam(d)).get_si();
        for(int i=0;i<d;++i)w[i]=Z(seam(d-1-i)*Q/Zlast).get_si();
        require(w[0]==Q&&w[d-1]==0&&start>Q/16);
    }
    I height(I right)const{
        require(right>=start&&right<=Q);
        return std::min(cap_height,I(W(Zcap)*Q/right));
    }
};

struct Line{I intercept,cost,mindigits;};
struct Envelope{
    // A line gives A < intercept/S - cost*N/H - extra/H.
    std::vector<Line> lines;
    static constexpr int bins=256;
    std::array<I,60*bins> thresholds{};
    int d;
    I extra;
    Envelope(int width,int prime):d(width){
        // prime=0 is the one-set bound for every e. Otherwise
        // use the two-set bound for all primes e >= prime.
        require(prime==0||prime>=5);
        std::ifstream in("profiles.txt");
        require(in.good());
        I n,j,eta,a,c;
        int h=digits(common(d));
        extra=up(2*(15*d+10),5);
        while(in>>n>>j>>eta>>a>>c){
            require(n>=12&&n<=5000&&a>0&&a<Billion/4&&c>0&&c<100000000);
            I b=prime==0?a:std::min(2*Billion/5,2*a-up(Billion,prime));
            if(b<=0)continue;
            I intercept=I(W(S)*b/Billion);
            I u=n*5,rad=1,k=0;
            for(I p=2;p<=u;++p)if(u%p==0){
                rad*=p;++k;
                while(u%p==0)u/=p;
            }
            Z v=rad;
            for(int i=0;i<k;++i)v*=2*n*n;
            // log10(4(d+2)) < 3, log10(N) < 8, 1/log(10) < 0.435.
            I cost=2*(h+3)+8+up(h,2)+1+8*k+digits(v)+up(435*c,1000);
            lines.push_back({intercept,cost,std::max<I>(100*d,8*n+50)});
        }
        require(in.eof()&&lines.size()>=30);
        for(int p=8;p<59;++p)for(int i=0;i<bins;++i){
            I x=I(bins+i)<<(p-8);
            I best=0;
            for(auto L:lines)if(x>=L.mindigits)
                best=std::max(best,L.intercept-up(L.cost*S,x));
            thresholds[p*bins+i]=best;
        }
    }
    I threshold(I H,int N)const{
        I x=H/N;
        if(x<100*d)return 0;
        int p=std::bit_width(std::uint64_t(x))-1;
        int i=int(x>>(p-8))-bins;
        // A strict margin for the rounded locations and integer threshold.
        return thresholds[p*bins+i]-up(S*extra,H)-32;
    }
};
}
