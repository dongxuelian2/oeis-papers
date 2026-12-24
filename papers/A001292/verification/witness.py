"""Find and verify a single application of the area criterion.

Use exact arithmetic on the width changes. A successful certificate uses
the spectral input specified in the manuscript. '--example' checks the worked example.
"""
from argparse import ArgumentParser
from fractions import Fraction as F
from math import lcm
from pathlib import Path
import rational as r

def D(k):
    w=len(str(k)) if k else 0
    return w*(k+1)-(10**w-1)//9

def positions(m,k):
    H,s=D(m),D(k)
    return sorted({0,H,s} | {(s-D(10**i-1))%H for i in range(1,len(str(m)))})

def polygon(pts):
    # Each column of the hull has fixed abscissa. Upper and lower
    # integrals can be optimized separately over all increasing paths.
    col={}
    for x,y in pts:
        lo,hi=col.get(x,(y,y))
        col[x]=(min(lo,y),max(hi,y))
    xs=sorted(col)
    def path(maximize):
        t=[0]
        pred=[-1]
        for i,x in enumerate(xs[1:],1):
            y=col[x][maximize]
            z,j=(max if maximize else min)(
                (t[j]+(x-u)*(y+col[u][maximize]),j) for j,u in enumerate(xs[:i]))
            t.append(z)
            pred.append(j)
        out=[]
        i=len(xs)-1
        while i>=0:
            out.append((xs[i],col[xs[i]][maximize]))
            i=pred[i]
        return t[-1],out[::-1]
    u,a=path(True)
    v,b=path(False)
    return u-v,a,b

def parameters(row,d,H,L,emin):
    n,J,z,s,v=row
    b=F(s,10**9)
    if emin>2:
        b=min(F(2,5),2*b-F(1,emin))
    if b<=0:
        return
    primes=[p for p in r.primes if p<=5*n and (5*n)%p==0]
    c=2*r.upper(4*(d+2)*L)+r.upper(L)/2+r.upper(2)+v
    c+=sum(r.upper(2*p*n*n) for p in primes)
    lc=(15*d+8)*r.upper(10)+r.upper(11)
    return b,c,len(primes)+1,lc,16*n+100

def decimal(x,places=8,up=False):
    # Directed decimal printing for the nonnegative quantities reported here.
    m=10**places
    z=r.ceiling(x*m) if up else int(x*m)
    return f"{z//m}.{z%m:0{places}d}"

def run(args):
    m,k=args.m,args.k
    if args.example:
        m,k=345678901,123456789
        args.row,args.degree,args.min_prime=2,42,2
    if m is None or k is None or m<10000 or not 0<=k<m or args.min_prime<2:
        raise SystemExit("Use m>=10000, 0<=k<m, --min-prime >=2.")
    table=[tuple(map(int,line.split())) for line in
           Path(__file__).with_name("profiles.txt").read_text(encoding="ascii").splitlines()]
    if args.row is not None and not 1<=args.row<=len(table):
        raise SystemExit("Row numbers start at 1.")
    pts=positions(m,k)
    d,H=len(str(m)),D(m)
    L=lcm(*(10**i-1 for i in range(1,d+1)))**2
    if args.example:
        L=10**90  # the upper bound in the example
    rows=[]
    for i,row in enumerate(table,1):
        if args.row is not None and i!=args.row:
            continue
        par=parameters(row,d,H,L,args.min_prime)
        if par:
            rows.append((i,par))
    if not rows:
        raise SystemExit("The selected slopes are all nonpositive.")
    maxb=max(par[0] for _,par in rows)
    limit=min(args.cap,H//(100*d))
    if args.degree is not None:
        if args.degree<1:raise SystemExit("The degree must be positive.")
        degrees=[args.degree]
    else:
        degrees=range(1,limit+1)
    print(f"m={m} k={k} d={d} H={H} s={D(k)}")
    for N in degrees:
        if H<100*d*N:
            break
        points=[]
        for t in pts:
            u=N*t
            n=(2*u+H)//(2*H)
            y=u-n*H
            if abs(y)*maxb.denominator>=maxb.numerator*H:
                break
            points.append((n,y))
        else:
            area,top,bottom=polygon(points)
            A=F(area,H*N)
            if A>=maxb:continue
            Y=H*r.lower(10)/N
            for i,(b,c,count,lc,Y0) in rows:
                if args.example:
                    r.check(b>=F(145,1000))
                    b=F(145,1000)
                if b<=A or Y<Y0:continue
                cost=c+count*r.upper(N)+b*lc/N
                gain=(b-A)*Y
                if gain<=cost:continue
                r.check(A<=F(2,5) and b<=F(2,5))
                r.check(all(abs(y)*2<H for n,y in points))
                r.verify(*table[i-1])
                print(f"row={i} n,J,eta*10^6,slope*10^9,cost={table[i-1]}")
                print(f"N={N} b={b} residuals scaled by H")
                print("labels",*(n for n,y in points))
                print("upper",top)
                print("lower",bottom)
                print(f"A={area}/({N}*{H}) <= {decimal(A,up=True)}")
                print(f"(b-A)Y >= {decimal(gain,5)}")
                print(f"remaining cost <= {decimal(cost,5,True)}")
                if args.example:
                    r.check((H,D(k),area)==(2999999007,999999999,15992625474))
                    r.check(gain>2972695 and cost<606)
                print(f"PASS area criterion for all prime exponents >= {args.min_prime}")
                return
    raise SystemExit("Inconclusive within the given search range.")

if __name__=="__main__":
    p=ArgumentParser(description=__doc__)
    p.add_argument("m",type=int,nargs="?")
    p.add_argument("k",type=int,nargs="?")
    p.add_argument("--degree",type=int)
    p.add_argument("--cap",type=int,default=100000)
    p.add_argument("--row",type=int)
    p.add_argument("--min-prime",type=int,default=2)
    p.add_argument("--example",action="store_true")
    run(p.parse_args())
