// Check all period tables against the matrix recurrence and all
// stored power sets against the subgroup criterion.
#include "finite.hpp"
#include <set>
using namespace cuts;

struct Matrix {
    U32 a[3][3] = {};
    Matrix times(const Matrix& b,U32 q)const{
        Matrix c;
        for(int i=0;i<3;++i)for(int j=0;j<3;++j){
            for(int k=0;k<3;++k)c.a[i][j]+=a[i][k]*b.a[k][j];
            c.a[i][j]%=q;
        }
        return c;
    }
    Matrix power(U j,U32 q)const{
        Matrix z={{{1,0,0},{0,1,0},{0,0,1}}},b=*this;
        while(j){
            if(j&1)z=z.times(b,q);
            b=b.times(b,q);
            j/=2;
        }
        return z;
    }
};
// The matrix acts on (W_j,j,1). Its upper left coefficient in the product
// from 0 through j is the total shift obtained directly by powering.
Word independent(U m,U32 q){
    Matrix z={{{1,0,0},{0,1,0},{0,0,1}}};
    for(U lo=1;lo<=m;lo*=10){
        Matrix step={{{U32(lo*10%q),1,1},{0,1,1},{0,0,1}}};
        U n=std::min(m,lo*10-1)-lo+1;
        z=step.power(n,q).times(z,q);
    }
    require(z.a[1][2]==m%q);
    return {U16(z.a[0][0]),U16(z.a[0][2])};
}
U32 power(U32 r,U32 p,U32 q){
    U a=1,b=r;
    while(p){
        if(p&1)a=a*b%q;
        b=b*b%q;p>>=1;
    }
    return a;
}
U32 residue(Word m,Word k,U32 q){
    I r=I(k.t)*m.v-I(m.t)*k.v+k.v;
    return U32((r%q+q)%q);
}
bool exists(U32 r,int p,U32 q){
    return r==0||power(r,(q-1)/p,q)==1;
}
void tables(int p,U& entries,U& tables){
    const int end=p==7?6:p==5?8:11;
    const int count=p==2?74:p==3?46:32;
    for(U32 q=7,n=0;n<U32(count);++q){
        if((q-1)%p||mpz_probab_prime_p(Z(q).get_mpz_t(),25)==0)continue;
        require(q<2000&&is_prime(q));
        ++n;
        Prime test(q,p);
        for(U32 r=0;r<q;++r)require(exists(r,p,q)==bool(test.power[r]));
        for(int w=1;w<=end;++w){
            auto seq=test.run(w);
            U period=seq.size(),first=ten(w-1)-1,last=ten(w)-1;
            require(period%q==0);
            Word a=independent(first,q);
            const U32 b=U32(ten(w)%q);
            // Check the recurrence at every entry and compare the first
            // and last actual indices against matrix powers.
            for(U j=first;j<first+period;++j){
                Word x=seq[j%period];
                require(a.t==x.t&&a.v==x.v);
                a={U16(U32(a.t)*b%q),U16((U32(a.v)*b+j+1)%q)};
            }
            Word x=seq[last%period],y=independent(last,q);
            require(x.t==y.t&&x.v==y.v);
            entries+=period;
            ++tables;
        }
    }
}
U masks(int d,int w,int p,bool predecessor){
    Tests t(d,w,p,predecessor);
    U total=0;
    for(int j=0;j<t.pre;++j){
        const auto& f=t.primes[j];
        const U q=f.q;
        for(U a=0;a<f.mtab.size();++a){
            Mask m={f.blocks.data()+a*f.stride,f.inv,f.period};
            // Reconstruct every stored mask row, with exact residues.
            for(U i=0;i<f.period+63;++i){
                bool ok=f.power[residue(f.mtab[a],f.ktab[i%f.period],q)];
                require(bool((m.bits[i/64]>>(i%64))&1)==ok);
            }
            total+=f.period+63;
            // All offsets in a selected row and the two wrap positions
            // in every row, also using large lookup indices.
            for(U i=0;i<(a==0?f.period:2);++i){
                U k=(i==0?0:i==1?f.period-1:i-1);
                U origin=std::numeric_limits<U>::max()/2;
                U big=origin-origin%f.period+k;
                U b=m.read(big);
                for(int z=0;z<64;++z){
                    bool ok=f.power[residue(f.mtab[a],f.ktab[(big+z)%f.period],q)];
                    require(ok==bool((b>>z)&1));
                }
            }
        }
    }
    std::vector<bool> possible(t.period);
    for(U i=0;i<t.period;++i)possible[power(i,p,t.period)]=true;
    for(U i=0;i<t.period;++i){
        U start=100000000000ULL/t.period*t.period+i;
        U b=t.masks[0].read(start);
        for(int j=0;j<64;++j)require(bool((b>>j)&1)==possible[(i+j)%t.period]);
    }
    for(U r=0;r<9;++r)require(t.allowed[r]==(r==0||r==1||r==4||r==7||r==8));
    return total;
}

int main(){
    U entries=0,states=0,bits=0,groups=0;
    int powers[]={2,3,5,7};
    #pragma omp parallel for schedule(dynamic,1) reduction(+:entries,states,bits,groups)
    for(int p:powers){
        tables(p,entries,states);
        for(int d=1;d<=11;++d){
            if(d>6&&(p>5||(d>8&&p>3)))continue;
            for(int w=(d<=6?1:d-3);w<=d;++w){
                bits+=masks(d,w,p,d>=7);
                ++groups;
            }
        }
    }
    std::cout<<"PASS independent recurrence tables="<<states<<" entries="<<entries
             <<" groups="<<groups<<" mask_bits="<<bits<<std::endl;
}
