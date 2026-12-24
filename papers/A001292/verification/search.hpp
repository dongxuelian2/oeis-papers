#pragma once
#include "hull.hpp"
#include <omp.h>
namespace cuts {
// Floating-point arithmetic in this class selects trial degrees.
// Every accepted interval is computed separately by integer arithmetic.
struct Candidates{
    struct Entry{int j; double lo,hi;};
    std::vector<Entry> entries;
    int maximum;
    Candidates(const Parameters& P,int maxN,int e):maximum(maxN){
        require(0<maximum&&maximum<=max_degree);
        const double width=e?.4000001:.2500001;
        int n=std::min(P.d,13);
        double w[14],v[14];
        for(int i=0;i<n;++i)w[i]=double(P.w[i])/Q;
        w[n]=0;
        for(int j=0;j<=maximum;++j){
            double a=-width,b=width;
            for(int i=0;i<=n&&a<=b;++i){
                double y=w[i]*j;
                v[i]=y-std::nearbyint(y);
                for(int k=0;k<i;++k){
                    double d=w[k]-w[i],z=v[i]-v[k];
                    if(d*a>z+width||d*b<z-width){a=1;b=0;break;}
                    if(d>0){
                        a=std::max(a,(z-width)/d);
                        b=std::min(b,(z+width)/d);
                    }
                }
            }
            if(a<=b)entries.push_back({j,j+a-1e-8,j+b+1e-8});
        }
    }
};

struct Unresolved{
    I boxes=0,remain=0;
    double mass=0;
    void operator()(const Parameters&,int band,I a,I b,const List& v){
        boxes++;
        remain+=v.size();
        for(auto [l,h]:v)mass+=double(b-a)/Q*(double(h-l)/Q);
        if(boxes==1){
            std::cout<<"open band="<<band<<" q="<<a<<".."<<b<<" x="
                     <<v[0].lo<<".."<<v[0].hi<<" denominator="<<Q<<std::endl;
        }
    }
};

template<class Callback>
struct Search{
    const Parameters& par;
    const Envelope& env;
    const Candidates& choices;
    Callback& unresolved;
    int limit;
    Strip strip;
    I nodes=0,attempts=0,gaps=0;
    int maxN=0,maxDepth=0;
    Search(const Parameters& p,const Envelope& e,const Candidates& c,
           Callback& f,int dep):par(p),env(e),choices(c),unresolved(f),limit(dep){
        require(0<=limit&&limit<=50);
    }
    void visit(I l,I r,int band,const List& parent,int level){
        ++nodes;
        I xlo=std::max(I(0),scaled(l,par.w[band])-2);
        I xhi=band==0?Q:std::min(Q,scaled(r,par.w[band-1])+3);
        List v,u;
        v.reserve(parent.size()+2);
        for(auto [a,b]:parent)
            if(a<xhi&&b>xlo)v.push_back({std::max(a,xlo),std::min(b,xhi)});
#ifdef RECHECK
        // Check clipping even if this node has an empty intersection.
        strip.cert.node(par,env,band,l,r,xlo,xhi,par.height(r));
        std::size_t at=0;
        for(auto [a,b]:parent){
            require(0<=a&&a<b&&b<=Q);
            I ax=std::max(xlo,a),bx=std::min(xhi,b);
            if(ax<bx){
                require(at<v.size()&&v[at].lo==ax&&v[at].hi==bx);
                ++at;
            }
        }
        require(at==v.size());
#endif
        if(v.empty())return;
        maxDepth=std::max(level,maxDepth);
        I qa[max_width],qb[max_width];
        for(int i=0;i<par.d;++i){
            qa[i]=scaled(l,par.w[i]);qb[i]=scaled(r,par.w[i]);
        }
        int use=par.d;
        if(band<=10&&par.d>13){
            // All subsequent w_i, starting with i=11, are below 10^-11.
            // With N < 10^8 they have m_i=0, so their extreme
            // coordinates are attained at i=11 and at i=d-1.
            use=13;
            qa[12]=qb[12]=0;
        }
        I H=par.height(r);
        double a=double(l)/Q,b=double(r)/Q;
        int cap=int(std::min(double(choices.maximum),0.115*Q/double(r-l)));
        cap=int(std::min(I(cap),H/(100*par.d)));
        for(const auto& z:choices.entries){
            if(z.j>b*cap+0.41)break;
            int low=std::max(1,int(std::ceil(z.lo/a)));
            int high=std::min(cap,int(std::floor(z.hi/b)));
            for(int N=low;N<=high;++N){
                ++attempts;
                I tol=env.threshold(H,N);
                if(tol<=0)continue;
                if(v.size()==1){
                    W x=W(N)*v[0].lo,y=W(N)*v[0].hi;
                    if((x+Q/2)/Q==(y+Q/2)/Q){
                        W z=(x+Q/2)/Q*Q;
                        if(x>z+tol*ratio||y<z-tol*ratio)continue;
                    }
                }
                if(!strip.prepare(qa,qb,use,band,N,tol))continue;
                if(strip.subtract(v,u))maxN=std::max(maxN,N);
                if(v.empty())return;
            }
        }
        if(level>=limit){
            gaps+=v.size();
            unresolved(par,band,l,r,v);
            return;
        }
        I mid=l+(r-l)/2;
        require(l<mid&&mid<r);
        visit(l,mid,band,v,level+1);visit(mid,r,band,v,level+1);
    }
    void band_range(int start,int end,I l=-1,I r=Q){
        if(l==-1)l=par.start;
        require(0<=start&&start<=end&&end<par.d&&l<r&&par.start<=l&&r<=Q&&env.d==par.d);
        for(int band=start;band<=end;++band)visit(l,r,band,List{{0,Q}},0);
    }
};
}
