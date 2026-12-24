"""Two elementary verifications for unbounded decimal widths."""

from fractions import Fraction as F

if not __debug__:
    raise RuntimeError('Enable Python assertions for the arithmetic checks.')

def doubled_area(points):
    ans = 0
    for sign in (1,-1):
        chain = []
        for x,y in sorted(points):
            while len(chain) >= 2:
                a,b = chain[-2]
                c,d = chain[-1]
                if sign*((d-b)*(x-a)-(c-a)*(y-b)) > 0:
                    break
                chain.pop()
            chain.append((x,y))
        ans += sign*sum((z-x)*(w+y) for (x,y),(z,w) in zip(chain,chain[1:]))
    return ans

def path_check(points,N):
    # Independent check by enumerating every upper/lower path.
    # Include ties in the abscissas and collinear steps.
    from itertools import combinations
    inside=sorted(points[2:])
    assert points[:2]==[(0,0),(N,0)] and all(0<=x<=N for x,y in inside)
    values=[]
    for k in range(len(inside)+1):
        for path in combinations(inside,k):
            p=[(0,0),*path,(N,0)]
            values.append(sum((z-x)*(w+y) for (x,y),(z,w) in zip(p,p[1:])))
    return max(values)-min(values)

# q, lambda and x/q are in units of 1/T.
T = 1 << 24
def check(q0,q1,l0,l1,y0,y1):
    # q*(1-i*lambda)*10^(-i) and x=q*y are in units of 1/M.
    M = 1000*T*T
    def verts(q,l,y):
        x = q*y*1000
        return (x,q*T*1000,q*(T-l)*100,q*(T-2*l)*10,q*T)
    centre = verts((q0+q1)//2,(l0+l1)//2,(y0+y1)//2)
    corners = [verts(q,l,y) for q in [q0,q1] for l in [l0,l1] for y in [y0,y1]]
    for N in range(1,401):
        if N*q1*T*1000 > 247*M: break
        m = [(2*N*z+M)//(2*M) for z in centre[1:4]]
        if any(abs(N*z-j*M)*1000 > 248*M for z,j in zip(centre[1:4],m)):
            continue
        certified=[]
        for x,a,b,c,t in corners:
            # Anchor segments contain the contributions of all smaller widths.
            points = [(0,0),(N,0),(0,N*x),(N,N*(x-t))]
            points += [(N-j,N*(x-z)+M*j) for z,j in zip((a,b,c),m)]
            value=doubled_area(points)
            if value*1000 > 247*N*M:
                break
            certified.append((points,value))
        else:
            assert len(certified)==8
            for points,value in certified:
                assert path_check(points,N)==value
            return 1,N
    return None

def proof(q0,q1,l0,l1,y0,y1):
    # In this branch 1000*y <= 1-3*lambda + 1/T.
    if y0*1000 > T-3*l0+1:
        return 0,0
    answer = check(q0,q1,l0,l1,y0,y1)
    if answer:
        return answer
    w = max(10*(q1-q0),l1-l0,10*(y1-y0))
    assert w>10, (q0,q1,l0,l1,y0,y1)
    if w==10*(q1-q0):
        h=(q0+q1)//2
        parts=[(q0,h,l0,l1,y0,y1),(h,q1,l0,l1,y0,y1)]
    elif w==l1-l0:
        h=(l0+l1)//2
        parts=[(q0,q1,l0,h,y0,y1),(q0,q1,h,l1,y0,y1)]
    else:
        h=(y0+y1)//2
        parts=[(q0,q1,l0,l1,y0,h),(q0,q1,l0,l1,h,y1)]
    (a,b),(c,d) = [proof(*p) for p in parts]
    return a+c,max(b,d)

def main():
    for z in range(1,100):
        val=int(''.join(map(str,range(1,z+1))))
        smooth=1
        for p in (2,5):
            assert (val % (p**len(str(val))) == 0) == (p == 2 and z in (2,6))
            u=val
            while u%p==0:
                smooth*=p
                u//=p
        assert smooth<=160
    a=F(248,1000)
    assert a*F(1001,1000)<F(2483,10000)
    assert 4*F(9,10)*F(87,1000)>(F(154,100)-F(9,10)-F(87,1000))**2
    def seam(i):
        return i*10**i-(10**i-1)//9
    # For d >= 29, theta <= 9/251. In q1-q2 the difference
    # of the two positive errors is bounded below by -10^-28.
    assert F(9,251) < F(36,1000)
    assert F(9,100)-F(8,100)*F(36,1000)-F(1,10**28)>F(87,1000)
    assert 1000*F(1,10**28)<F(1,T)
    assert F(247,1000)+F(4*300,10**28)<F(2483,10000)
    assert F(5,10000)*4*seam(8)*2>2700000+30*37**2
    for r in range(20,29):
        k,n=r-1,r+2
        volume=F(616,100)*k*a**n*10**r/(2**n*n*(n-1))
        if r < 28:
            assert seam(8)*10**r*1000 < 283*seam(8+r)
        assert volume > (F(283,1000) if r < 28 else 1)
    cells,maxN = proof(T*8//100,T,0,(T*36+999)//1000,0,(T+999)//1000)
    assert cells==520 and maxN==300
    print('PASS tail',cells,maxN)
if __name__=='__main__':
    main()
