// Exact prefix/suffix join for OEIS A006716. C++17, Windows or Linux.
// Compile -O3 -fopenmp -march=native. Non-AVX512 targets use the scalar test.
// Compile -DHI=8 -DLO=16 -DOVERLAP=4 to reproduce the original weight-24 ledger.
#include <algorithm>
#include <array>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
#include <limits>
#ifdef SHARD
#include <omp.h>
#endif
#ifdef __AVX512VBMI__
#include <immintrin.h>
#endif
#ifndef HI
#define HI 9
#endif
#ifndef LO
#define LO 17
#endif
#ifndef OVERLAP
#define OVERLAP 5
#endif
using namespace std;
using U=unsigned __int128;
using L=uint64_t;
using I=uint32_t;
static_assert(LO>=10 && (OVERLAP==5 || OVERLAP==4));
constexpr I K=OVERLAP==5?100000:10000, B=1000000000;
constexpr U X=(U)10000000000000000ULL*10000000000000000ULL; // 10^32
const auto start=chrono::steady_clock::now();
double now(){return chrono::duration<double>(chrono::steady_clock::now()-start).count();}
void insist(bool ok, const char*what){ if(!ok)throw runtime_error(what); }
string dec(U x){string s;do{s.push_back('0'+x%10);x/=10;}while(x);reverse(s.begin(),s.end());return s;}
string fixeddec(U x,int length){string s=dec(x);insist((int)s.size()<=length,"pad");return string(length-s.size(),'0')+s;}
bool ok(int d){return d==1||d==4||d==9;}
bool allowed(const string&x){for(char c:x)if(!ok(c-'0'))return false;return true;}
string square(const string& x){
    string s(2*x.size(),'0');
    for(int i=int(x.size())-1;i>=0;--i){
        int c=0;
        for(int j=int(x.size())-1;j>=0;--j){
            c+=(x[i]-'0')*(x[j]-'0')+(s[i+j+1]-'0');
            s[i+j+1]='0'+c%10;c/=10;
        }
        s[i]='0'+c;
    }
    if(s[0]=='0')s.erase(s.begin());
    return s;
}
string ceiling149(string s){
    for(size_t i=0;i<s.size();++i)if(!ok(s[i]-'0')){
        s[i]=s[i]<'1'?'1':s[i]<'4'?'4':'9';
        fill(s.begin()+i+1,s.end(),'1');break;
    }
    return s;
}
I change4[2][10000];
int endings[100][100][101];
bool ok5[100000];
alignas(64) uint8_t bad2[128];
void prepare(){
    for(int j=0;j<10000;++j){
        string t=to_string(j);
        change4[1][j]=stoi(ceiling149(t))-j;
        t=string(4-t.size(),'0')+t;
        change4[0][j]=stoi(ceiling149(t))-j;
    }
    for(int j=0;j<100000;++j)ok5[j]=ok(j/10000)&&change4[0][j%10000]==0;
    for(int j=0;j<128;++j)bad2[j]=!(ok(j/10)&&ok(j%10));
    for(int i=0;i<100;++i)for(int j=0;j<100;++j){
        int *list=endings[i][j],n=0;
        for(int p=0;p<100;++p)if(!bad2[(2*i*p+j)%100])list[n++]=p;
        list[n]=-1;
    }
}
// Compare the ceiling at base 10000 without converting the large square to text.
bool bigtest(U p){
    constexpr L limb=10000000000000000ULL;
    L low=p%limb,high=p/limb;
    U q=U(low)*low;
    L a=q%limb;
    U t=2*U(high)*low+q/limb;
    L b=t%limb;
    U H=U(high)*high+t/limb;
    U rem=U(b)*limb+a;
    U end=rem+2*p;
    U H2=H+end/X;
    end%=X;
    // Highest changed block controls all lower digits.
    U delta=0,scale=1,tail=0,h=H;
    while(h){
        int j=h%10000;h/=10000;
        int diff=change4[h==0][j];
        if(diff)delta=diff*scale+(scale-1)/9-tail;
        if(!h)break;
        tail+=j*scale;scale*=10000;
    }
    if(H+delta!=H2)return H+delta<H2;
    if(delta)return end>=(X-1)/9;
    U s=1,lo=0;
    for(L top:{a,b})for(int k=0;k<4;++k){
        int j=top%10000;top/=10000;
        int diff=change4[0][j];
        if(diff)delta=diff*s+(s-1)/9-lo;
        lo+=s*j;s*=10000;
    }
    return rem+delta<=end;
}
bool feasible(U p){
    if(p>=100*X){
        string z=ceiling149(square(dec(p))), t=square(dec(p+1));
        return z.size()<t.size() || (z.size()==t.size()&&z<t);
    }
    if(p>=10000000000000000000ULL)return bigtest(p);
    U y=p*p,delta=0,scale=1,tail=0;
    for(;;){
        int j=y%10000;y/=10000;
        int diff=change4[y==0][j];
        if(diff)delta=diff*scale+(scale-1)/9-tail;
        if(!y)return delta<=2*p;
        tail+=j*scale;scale*=10000;
    }
}
struct Prefixes{
    vector<U> full;
    vector<I> residue;
    vector<vector<I>> items;
    I add(U p){
        I id=full.size();
        insist(id<(1U<<18),"bucket exceeds packed index");
        full.push_back(p);residue.push_back(p%B);
        return (id<<14)|I(p/100%10000);
    }
};
Prefixes pre[100];
I prefixN=0;
L pairsN=0;
I maxgap[HI+1]={};
int maxlen=0;
vector<I> buf,beg;
void overlap(U z,I key,int left,I r,I e){
    if(!left){pre[r].items[key].push_back(e);++pairsN;return;}
    for(int d=(key==0);d<10;++d){
        U y=10*z+d;
        if(feasible(y))overlap(y,key*10+d,left-1,r,e);
    }
}
void high(U p,int w,int z,int len,bool stats){
    insist(len+1+OVERLAP<=38,"a prefix would exceed 128-bit size");
    for(int d=(p==0);d<10;++d){
        int j=w+(d!=0);if(j>HI)continue;
        U y=10*p+d;
        if(!feasible(y))continue;
        if(d)maxgap[j]=max(maxgap[j],I(z+1));
        maxlen=max(maxlen,len+1);
        I r=y%100;I e=pre[r].add(y);
        ++prefixN;
        if(!stats)overlap(y,0,OVERLAP,r,e);
        high(y,j,d?0:z+1,len+1,stats);
    }
}
void make(bool stats){
    if(!stats)for(auto& r:pre)r.items.resize(K);
    high(0,0,0,0,stats);
    I biggest=0;
    for(auto& r:pre)biggest=max(biggest,I(r.full.size()));
    cerr<<"seconds="<<now()<<" prefixes="<<prefixN<<" pairs="<<pairsN<<" maxlen="<<maxlen
        <<" max_bucket="<<biggest<<" maxgaps=";
    for(int i=1;i<=HI;++i)cerr<<maxgap[i]<<' ';
    cerr<<'\n';
    if(stats)return;
    insist(pairsN<(1ULL<<32)-16,"table requires larger offsets");
    beg.resize(K*100+1);
    buf.reserve(pairsN+16);
    for(I i=0;i<K*100;++i){
        auto& a=pre[i%100].items[i/100];
        beg[i]=buf.size();buf.insert(buf.end(),a.begin(),a.end());
        vector<I>().swap(a);
    }
    beg.back()=buf.size();
    for(auto& r:pre)vector<vector<I>>().swap(r.items);
    buf.resize(buf.size()+16);
    cerr<<"table ready at "<<now()<<" seconds\n";
}
// For long suffix branches, two base-10^32 limbs.
// A single carry calculation is at most 100*10^k. Fail loudly before overflow.
struct Duo{
    U a,b;
    Duo(U v=0):a(v%X),b(v/X){}
    Duo(U x,U y):a(x),b(y){}
    bool good()const{
        return allowed(b?dec(b)+fixeddec(a,32):dec(a));
    }
    string str()const{return b?dec(b)+fixeddec(a,32):dec(a);}
    friend Duo operator+(Duo x,Duo y){
        U a=x.a+y.a;return {a>=X?a-X:a,x.b+y.b+(a>=X)};
    }
    friend Duo operator*(Duo x,int m){
        U a=x.a*m;return {a%X,x.b*m+a/X};
    }
    friend Duo operator/(Duo x,int m){
        return {(x.a+(x.b%m)*X)/m,x.b/m};
    }
    I operator%(I m)const{return a%m;}
};
bool good(U x){
    while(x>=10000){if(change4[0][x%10000])return false;x/=10000;}
    return x==0||change4[1][x]==0;
}
bool good(Duo x){return x.good();}
string dec(Duo x){return x.str();}
U bottom(U x){return x;}
U bottom(Duo x){return x.a;}
constexpr I PACK=16;
struct Cut{U x,h;int k;};
struct Batch{Cut c[PACK];};
struct Search{
    L cuts=0,matches=0,checked=0,stage6=0;
    L serial=0;
    int shard=0,shards=1;
    L hist[70]={};
    int unit=0;
    I digits[10]={};
    vector<string> roots;
    vector<uint8_t> counts;
    Batch*pool=nullptr;
    explicit Search(bool empty=false):counts(empty?0:K,0),pool(empty?nullptr:new Batch[K]){}
    ~Search(){delete[]pool;}
    void add(string x){
        insist(allowed(square(x)),"invalid output");
        roots.push_back(x);
    }
    template<class T>
    void tail(const T& x,const T& h,int k,I r,I e,L a,L c){
        int j=e>>14;
        L z=(c+2*a*pre[r].residue[j]);
        I m=z%B;
        if(!ok5[m%100000]||change4[0][m/100000])return;
        ++checked;
        U p=pre[r].full[j];
        L b=(bottom(x)/B)%B, high=(bottom(h)/B)%B;
        L w=(high+z/B+2*a*((p/B)%B)+2*b*(p%B))%B;
        // Digits 10..min(k,18) of h+2px. The p^2 10^k term begins later.
        int count=min(k,18)-9;
        if(count>=5){
            if(!ok5[w%100000])return;
            w/=100000;count-=5;
        }
        while(count-- >0){if(!ok(w%10))return;w/=10;}
        string root=dec(p)+dec(x);
        if(allowed(square(root)))add(root);
    }

    template<class T>void scan(const T& x,const T& h,int k,I key){
        L a=bottom(x)%B,c=bottom(h)%B;
        const int*list=endings[a%100][c%100];
        const I*off=beg.data()+100*key;
        I mult=I((L((2*a)%10000)<<32)/10000);
#ifdef __AVX512VBMI__
        __m512i b0=_mm512_load_si512(bad2),b1=_mm512_load_si512(bad2+64);
        auto splat=[](I t){return _mm512_set1_epi32(int(t));};
#endif
        while(*list>=0){
            int r=*list++;
            I begin=off[r],finish=off[r+1];
            matches+=finish-begin;
            I offset=((c+2*a*r)/100)%10000;
            // v*10000 / 2^32 has fractional part in (0.476,0.5].
            // Truncating to the top 16 bits loses less than 0.153.
            I plus=I(((L(offset)<<32)+(1ULL<<31))/10000);
#ifdef __AVX512VBMI__
            for(I i=begin;i<finish;i+=16){
                __m512i data=_mm512_loadu_si512(buf.data()+i);
                __m512i v=_mm512_add_epi32(_mm512_mullo_epi32(data&splat(16383),splat(mult)),splat(plus));
                __m512i y=_mm512_srli_epi32(_mm512_mullo_epi32(_mm512_srli_epi32(v,16),splat(10000)),16);
                __m512i hundred=_mm512_srli_epi32(_mm512_mullo_epi32(y,splat(5243)),19);
                __m512i pair=_mm512_add_epi32(y,_mm512_mullo_epi32(hundred,splat(156)));
                __m512i bad=_mm512_permutex2var_epi8(b0,pair,b1);
                I mask=_mm512_cmpeq_epi32_mask(bad&splat(65535),splat(0));
                if(mask){
                    if(finish-i<16)mask&=(1U<<(finish-i))-1;
                    for(;mask;mask&=mask-1){
                        I e=buf[i+__builtin_ctz(mask)];
                        ++stage6;
                        tail(x,h,k,r,e,a,c);
                    }
                }
            }
#else
            (void)mult;(void)plus;
            for(I i=begin;i<finish;++i){
                I e=buf[i];
                if(change4[0][(offset+2*a*(e&16383))%10000])continue;
                ++stage6;
                tail(x,h,k,r,e,a,c);
            }
#endif
        }
    }
    void flush(I key){
        for(int i=0;i<counts[key];++i){
            auto& c=pool[key].c[i];scan(c.x,c.h,c.k,key);
        }
        counts[key]=0;
    }
    void schedule(U x,U h,int k,I key){
        pool[key].c[counts[key]++]={x,h,k};
        if(counts[key]==PACK)flush(key);
    }
    void schedule(Duo x,Duo h,int k,I key){scan(x,h,k,key);}
    template<class T>void low(const T& x,const T& h,const T& b,int k,int weight,I key){
        if constexpr(is_same_v<T,U>){
            if(k==37){
                low<Duo>(Duo(x),Duo(h),Duo(b),k,weight,key);
                return;
            }
        }else insist(k<65,"extend the suffix limbs");
        I mask=digits[h%10];
        for(;mask;mask&=mask-1){
            int d=__builtin_ctz(mask);
            T z=x+b*d;
            T carry=(h+x*(2*d)+b*(d*d))/10;
            int w=weight+(d!=0); I next=d*(K/10)+key/10;
            // Assign the subtree at the fifth nonzero digit exactly once.
            if(d&&w==5&&(serial++%shards)!=L(shard))continue;
            if(d&&(w>=5||shard==0)&&good(carry))add(dec(z));
            if(w==LO){
                ++hist[k+1];++cuts;
                if(cuts%100000000ULL==0){
                    #pragma omp critical
                    cerr<<"t="<<now()<<" unit="<<unit<<" cuts="<<cuts<<" matches="<<matches<<'\n';
                }
                schedule(z,carry,k+1,next);
            }else low<T>(z,carry,b*10,k+1,w,next);
        }
    }
    void run(int d,Search* total=nullptr){
        unit=d;
        for(int h=0;h<10;++h)
            for(int i=0;i<10;++i)
                if(ok((h+2*d*i)%10))digits[h]|=1u<<i;
        if(!shard&&good(U(d*d/10)))add(to_string(d));
        low<U>(d,d*d/10,10,1,1,d*(K/10));
        for(I j=0;j<K;++j)if(counts[j])flush(j);
        if(total){
            #pragma omp critical
            {
                total->cuts+=cuts;total->matches+=matches;total->checked+=checked;total->stage6+=stage6;
                total->roots.insert(total->roots.end(),roots.begin(),roots.end());
                for(int i=0;i<70;++i)total->hist[i]+=hist[i];
            }
        }else print(d);
    }
    void print(int d){
        sort(roots.begin(),roots.end(),[](auto&l,auto&r){return l.size()!=r.size()?l.size()<r.size():l<r;});
        #pragma omp critical
        {
            cout<<"units="<<d<<" cuts="<<cuts<<" matches="<<matches<<" checked="<<checked<<" roots=";
            for(auto&s:roots)cout<<" "<<s;
            cout<<endl;
            cerr<<"t="<<now()<<" unit="<<d<<" pass6="<<stage6<<" histogram";
            for(int j=0;j<70;++j)if(hist[j])cerr<<" "<<j<<"="<<hist[j];
            cerr<<'\n';
        }
    }
};
int main(int argc,char**argv){
    string units=argc>1?argv[1]:"781293";
    insist(units=="0"||units.find_first_not_of("123789")==string::npos,"use 0 or unit digits");
    prepare();
    make(units=="0");
    if(units=="0")return 0;
    cout<<"prefixes="<<prefixN<<" pairs="<<pairsN<<endl;
#ifdef SHARD
    for(char c:units){
        Search total(true);
        #pragma omp parallel
        {
            Search worker;
            worker.shard=omp_get_thread_num();worker.shards=omp_get_num_threads();
            worker.run(c-'0',&total);
        }
        total.print(c-'0');
    }
#else
    #pragma omp parallel for schedule(dynamic,1)
    for(int i=0;i<(int)units.size();++i)Search().run(units[i]-'0');
#endif
    cerr<<"complete seconds="<<now()<<"\n";
}
