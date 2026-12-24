#pragma once
// Optional second calculation. This file is included inside namespace cuts.
// It ignores every trial label and every hull calculation used in the search.
// It checks actual removed rectangles directly, with directed rounding upwards
// on a different grid and dynamic programming over all increasing paths.
struct CrossCheck {
    static constexpr I D=I(1)<<61;
    static constexpr I factors=D/Q;
    int d=0,band=0;
    I q[2][max_width],w[max_width],H=0;
    const Envelope *env=nullptr;
    Z last;
    std::uint64_t boxes=0;
    List removed;

    void node(const Parameters& p,const Envelope& e,int h,I l,I r,I a,I b,I height){
        if(!d){
            d=p.d;
            std::array<Z,max_width> z{};
            Z power=1;
            for(int i=1;i<d;++i){z[i]=z[i-1]+(9*i)*power;power*=10;}
            last=z[d-1];
            require(last==p.Zlast);
            for(int i=0;i<d;++i)
                w[i]=Z((z[d-i-1]*D+last-1)/last).get_si();
            require(p.start==Z(last*Q/(last+(9*d)*power)).get_si());
            env=&e;
        }
        require(d==p.d&&env==&e&&0<=l&&l<r&&r<=Q);
        band=h;
        H=height;
        require(H>0&&H<=cap_height);
        if(last<cap_height)require(W(H)*r<=W(last.get_si())*Q);
        for(int i=0;i<d;++i){
            q[0][i]=I((W(l)*w[i]+Q-1)/Q);
            q[1][i]=I((W(r)*w[i]+Q-1)/Q);
        }
        require(!a || a*factors<q[0][band]-2);
        require(b==Q || (band>0&&b*factors>q[1][band-1]));
    }

    struct Column{int x;I bottom,top;W low,high;};
    void check(int n,I tol,I lo,I hi){
        require(0<=lo&&lo<hi&&hi<=Q&&0<n&&n<100000000);
        require(tol>0&&5*(tol+31)<2*S);
        if(removed.empty()){
            bool ok=false;
            for(auto line:env->lines)
                if(H>=n*line.mindigits &&
                   W(line.intercept-tol-31)*H>W(S)*(n*line.cost+env->extra)){
                    ok=true;break;
                }
            require(ok);
        }
        int labels[max_width];
        Column c[max_width+2];
        for(int s=0;s<4;++s){
            // Floor divisions at negative residuals use arithmetic shifts.
            W x=W(n)*(s%2?hi:lo)*factors;
            c[0]={0,0,0,0,0};
            int k=0;
            for(int j=0;j<d;++j){
                int i=(j+band)%d;
                W u=x-W(n)*q[s/2][i]+(i<band?W(n)*D:0);
                int label=int((u+D/2)>>61);
                I y=I(u-W(label)*D);
                if(s==0)labels[i]=label;
                require(label==labels[i]&&c[k].x<=label&&label<=n);
                if(c[k].x==label){
                    c[k].top=std::max(c[k].top,y);
                    c[k].bottom=std::min(c[k].bottom,y);
                }else c[++k]={label,y,y,0,0};
            }
            if(c[k].x==n){
                c[k].bottom=std::min(I(0),c[k].bottom);
                c[k].top=std::max(I(0),c[k].top);
            }else c[++k]={n,0,0,0,0};
            // Extremal integrals over all paths ending at each column.
            for(int i=1;i<=k;++i){
                W a=W(c[i].x)*(c[0].bottom+c[i].bottom);
                W b=W(c[i].x)*(c[0].top+c[i].top);
                for(int j=1;j<i;++j){
                    W dx=c[i].x-c[j].x;
                    a=std::min(a,c[j].low+dx*(c[j].bottom+c[i].bottom));
                    b=std::max(b,c[j].high+dx*(c[j].top+c[i].top));
                }
                c[i].low=a;c[i].high=b;
            }
            W area=c[k].high-c[k].low;
            require(area>=0&&area<=W(n)*(D/S)*(tol+30));
        }
        ++boxes;
        removed.push_back({lo,hi});
    }
    // Check that the old list is covered by the new one and the certified cuts.
    void partition(const List& old,const List& now){
        if(removed.empty()){
            require(old.size()==now.size());
            for(std::size_t i=0;i<old.size();++i)
                require(old[i].lo==now[i].lo&&old[i].hi==now[i].hi);
            return;
        }
        auto a=now.begin();auto b=removed.begin();
        for(auto [l,r]:old){
            while(l<r){
                while(a!=now.end()&&a->hi<=l)++a;
                while(b!=removed.end()&&b->hi<=l)++b;
                if(a!=now.end()&&a->lo<=l)l=a->hi;
                else if(b!=removed.end()&&b->lo<=l)l=b->hi;
                else require(false);
            }
        }
        removed.clear();
    }
};
