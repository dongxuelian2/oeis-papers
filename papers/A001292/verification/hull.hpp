#pragma once
#include "envelope.hpp"
namespace cuts {

struct Interval{I lo,hi;};
using List=std::vector<Interval>;
#ifdef RECHECK
#include "proofcheck.hpp"
#endif

struct Strip{
#ifdef RECHECK
    CrossCheck cert;
#endif
    // At the two q endpoints an internal point has coordinates
    // (j+shift,t+y/S), with the residual variable measured in units of 1/S.
    struct Position{int shift; I y[2];};
    struct Vertex{int x;I y;};
    struct Cut{I dt,dj,h;};
    struct Segment{int a,b; I lo,hi,dl,dh;};
    std::array<Position,max_width+2> pts{};
    std::array<Cut,48> cuts{};
    int count=0,ncuts=0,N=0;
    I tol=0,left=0,right=0;
    std::uint64_t requests=0,accepted=0;

    bool prepare(const I* left_q,const I* right_q,int d,int band,int degree,I threshold){
        N=degree;
        tol=threshold;
        count=ncuts=0;
        left=-tol;right=tol;
        int prior=-N;
        for(int i=0;i<d;++i){
            int h=band+i;
            if(h>=d)h-=d;
            I a=I((W(N)*left_q[h])/ratio);
            I b=I((W(N)*right_q[h])/ratio);
            int m=int((a+b+S)/(2*S));
            int shift=(h<band?N:0)-m;
            if(shift<prior)return false;
            prior=shift;
            a-=S*m;b-=S*m;
            left=std::max(left,b-tol);
            right=std::min(right,a+tol);
            if(left>=right)return false;
            // At a repeated horizontal position only the two extreme
            // vertical coordinates affect the hull, in their sorted order.
            if(count && pts[count-1].shift==shift){
                require(pts[count-1].y[0]<=-a && pts[count-1].y[1]<=-b);
            }
            if(count<2||pts[count-2].shift!=shift)++count;
            pts[count-1]={shift,{-a,-b}};
        }
        return true;
    }

    static bool shrink(I slope,I bound,I& l,I& h){
        if(slope>0)h=std::min(h,down(bound,slope));
        else if(slope<0)l=std::max(l,up(-bound,-slope));
        else if(bound<0)return false;
        return l<h;
    }

    // Return +1 for certified, 0 for a smaller interval, -1 for failure.
    int check_corner(I t,int j,int edge,I& lo,I& hi){
        I area=0,dt=0,dj=0;
        Vertex stack[max_width+2];
        for(int sign:{-1,1}){
            int size=1;
            stack[0]={0,0};
            for(int i=0;i<=count;++i){
                Vertex p=(i==count)?Vertex{N,0}:Vertex{j+pts[i].shift,pts[i].y[edge]+t};
                // Give each chain its own extreme at a repeated label.
                // This also works if the label equals 0 or N and the
                // approximating endpoint straddles the horizontal axis.
                if(i+1<count && pts[i].shift==pts[i+1].shift){
                    ++i;
                    if(sign>0)p.y=pts[i].y[edge]+t;
                }
                while(size>=2){
                    Vertex a=stack[size-2],b=stack[size-1];
                    if(sign*((b.y-a.y)*(p.x-a.x)-(b.x-a.x)*(p.y-a.y))>0)break;
                    --size;
                }
                stack[size++]=p;
            }
            if(size>2){
                dt+=sign*(N+stack[size-2].x-stack[1].x);
                dj+=sign*(stack[1].y-stack[size-2].y);
                for(int i=0;i+1<size;++i)
                    area+=sign*(stack[i+1].x-stack[i].x)*(stack[i].y+stack[i+1].y);
            }
        }
        require(area>=0);
        if(area<=tol*N)return 1;
        I bound=tol*N-area+dt*t;
        if(ncuts<int(cuts.size()))cuts[ncuts++]={dt,dj,bound+dj*j};
        if(!shrink(dt,bound,lo,hi))return -1;
        return 0;
    }

    bool solve(int j,I& lo,I& hi){
        ++requests;
        lo=left;hi=right;
        for(int i=0;i<ncuts;++i){
            auto [dt,dj,h]=cuts[i];
            if(!shrink(dt,h-dj*j,lo,hi))return false;
        }
        for(int e=0;e<2;++e){
            int it=0;
            for(;;){
                if(++it>16)return false;
                int a=check_corner(lo,j,e,lo,hi);
                if(a<0)return false;
                if(a==0)continue;
                int b=check_corner(hi,j,e,lo,hi);
                if(b<0)return false;
                if(b>0)break;
            }
        }
        ++accepted;
        return true;
    }
    // Every interval removed here is certified either at both ends,
    // or by convex interpolation between two certified segments.
    bool subtract(List&v,List&aux){
        int minj=-pts[0].shift,maxj=N-pts[count-1].shift;
        if(minj<0||maxj>N||minj>maxj)return false;
        Segment tbl[24];
        int nt=0,idx=0;
        if(v.size()>20&&maxj-minj>10){
            int samples=std::min(10,maxj-minj);
            if(N>200&&(maxj-minj)*I(50)<N)samples=2;
            int ja=minj;I la,ha;
            bool ok=solve(ja,la,ha);
            bool found=ok;
            for(int i=1;i<=samples;++i){
                int jb=minj+int(I(i)*(maxj-minj)/samples);
                I lb,hb;
                bool yes=solve(jb,lb,hb);
                found=found||yes;
                if(ok&&yes)tbl[nt++]={ja,jb,la,ha,lb-la,hb-ha};
                ja=jb;la=lb;ha=hb;ok=yes;
            }
            if(!found&&v.size()>80)return false;
        }
        int last=-1;
        I l=1,h=0;
        bool changed=false;
        aux.clear();
        for(auto [a,b]:v){
            // The endpoints of the actual feasible interval are recomputed
            // in integers. These two indices select j values to try.
            int j0=std::max(minj,int((W(N)*a+Q/2)/Q));
            int j1=std::min(maxj,int((W(N)*b+Q/2)/Q));
            for(int j=j0;j<=j1;++j){
                if(j!=last){
                    last=j;
                    while(idx<nt&&tbl[idx].b<j)++idx;
                    I l0,h0;
                    bool good;
                    if(idx<nt&&tbl[idx].a<=j){
                        auto s=tbl[idx];
                        l0=s.lo+up(s.dl*(j-s.a),s.b-s.a);
                        h0=s.hi+down(s.dh*(j-s.a),s.b-s.a);
                        good=l0<h0;
                    }else good=solve(j,l0,h0);
                    if(good){
                        W z=W(Q)*j;
                        // x=(j+t/S)/N. Round inward.
                        l=I((z+l0*ratio+N-1)/N);
                        h=I((z+h0*ratio)/N);
                    }else{l=1;h=0;}
                }
                if(l>=h||l>=b||h<=a)continue;
#ifdef RECHECK
                cert.check(N,tol,std::max(a,l),std::min(b,h));
#endif
                if(a<l)aux.push_back({a,l});
                a=std::max(a,h);
                changed=true;
            }
            if(a<b)aux.push_back({a,b});
        }
#ifdef RECHECK
        cert.partition(v,aux);
#endif
        aux.swap(v);
        return changed;
    }
};
}
