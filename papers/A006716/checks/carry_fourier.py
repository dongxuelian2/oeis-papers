"""Exact checks for the decimal carry and Fourier inequalities. Python 3.9+."""
from fractions import Fraction as F
from math import isqrt

C = [
    [9,6,10,6,6,8,12,11,6],
    [6,6,8,11,9,15,9,10,10],
    [10,8,6,15,10,10,9,7,11],
    [6,11,15,10,6,7,11,16,9],
    [6,9,10,6,6,10,9,6,8],
    [8,15,10,7,10,9,11,12,9],
    [12,9,9,11,9,11,8,9,12],
    [11,10,7,16,6,12,9,7,18],
    [6,10,11,9,8,9,12,18,8],
]
diag = [6,6,8,11,9,10,13,16,11]
g = [0,F(21,4),7,-7,0,F(-79,10),0,11,-10]
z = [0,1,0,0,0,-1,0,0,0]
eta=F(221,40)
rho=F(49,250)
assert 268*(1-rho)**2 >= 121*(1+rho)**2
prices={}
def put(h,c):
    assert prices.setdefault(h,c)==c and c>=6
for i in range(9):
    put((i+1)**2,diag[i])
    assert 0<=2*diag[i]-C[i][i]<=25
    for j in range(9):
        put(2*(i+1)*(j+1),C[i][j])
        assert C[i][j]==C[j][i]
        assert 21*C[i][j] <= 268-g[i]*g[j]-eta*z[i]*z[j]
def potential():
    w=[0]*500+[28]*162
    for step in range(1,101):
        old=w[:]
        for i in range(500):
            if i%10 in [1,4,9]: w[i]=max(w[i],6+old[i//10])
            for d,c in prices.items():w[i]=max(w[i],old[i+d]-c)
        if old==w:break
    assert old==w and w[0]==0 and min(w)>=0 and max(w[:500])==22
    for i in range(500):
        for d,c in prices.items():assert w[i+d]<=w[i]+c
        if i%10 in [1,4,9]:assert w[i]>=6+w[i//10]
    print("carry fixed point",step, sum(w[:500]),max(w[:500]))
    return w[:500]
C0=F(268,21)
m=F(9,25)
def qbound(m):
    return 9*m*m+24*m*(1-m)+C0*(1-m)**2+(16*m-4)**2/60
assert max(qbound(m),qbound(1)) < 12*F(999,1000)
# On the branch 2--6 with 2 making up more than 5/6 of the mass.
assert max(F(57,5)*u*u+22*u*(1-u)+C0*(1-u)**2 for u in [m,F(1)]) < 12*F(999,1000)
assert (C0/12-F(999,1000))*60+F(25,12)<6
# r >= 60, N >= .999 r^2 + 6 r. Test the four ranges of r.
S=10**9
J=200
base=1-F(12*999,1000)/C0+eta*m*m/268
assert base<F(64,1000)
def ceilfrac(x):return -(-x.numerator//x.denominator)
def budget(i,l,u):
    def phi(r):
        if not r:return 0
        return (-22*r+F(88*34,7)*i)/(C0*r*r)
    return ceilfrac(S*(base+max(phi(l),phi(u))))
def check(l,u):
    E=[budget(i,l,u) for i in [1]+[2*j for j in range(1,J+1)]]
    assert E[0] < (S*26//100)**2//S
    # All numbers stored as integers scaled by S except products and specified coefficients.
    counts=[0]*13
    denoms=[4*j*j-1 for j in range(1,J+1)]
    for k in range(-260,260):
        lo=k*(S//1000);hi=lo+S//1000
        t0=max(0,lo,-hi)
        # mA >= A; B <= mB <= D
        A=S+lo;B=S-hi;D=S-lo
        e=E[0]*S-t0*t0
        if e<0:
            counts[0]+=1
            continue
        a=isqrt(e)+1
        b=0
        for step in range(1,13):
            tail=(D+2*J)//(2*J+1)
            for j,den in enumerate(denoms,1):
                # E_j - t^2 bounds |Ahat(2j) Bhat(2j)|. Round denominators down.
                v=max(A-2*j*a,A-2*j*a+(49*(2*j*b-D))//250)
                if v<=0:
                    part=D
                else:
                    part=min(D,(max(0,E[j]*S-t0*t0)+v-1)//v)
                tail+=(2*part+den-1)//den
            b=max(b,7*(B-tail)//11)
            if b>0:a=min(a,(e+b-1)//b)
            if 250*a<49*b:
                counts[step]+=1
                break
        else:raise ArithmeticError((l,u,k,a,b))
    print("r range",l,u or "infty","excluded by round",counts)
    assert sum(counts)==520
if __name__=="__main__":
    potential()
    for pair in [(60,180),(180,540),(540,1800),(1800,0)]:
        check(*pair)
