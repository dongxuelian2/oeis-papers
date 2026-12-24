"""Check coverage, counts and parameters in the logs of the verification runs."""
from bisect import bisect_right
from collections import Counter
from itertools import product
from math import isqrt, gcd
from pathlib import Path
import re
import sys

def check(ok, item):
    if not ok:
        raise RuntimeError(f"failed coverage check: {item}")

def fields(line):
    return {k:int(z) for k,z in re.findall(r'([A-Za-z0-9_]+[<>]?)=(\d+)',line)}

def rows(path,name):
    lines=(path/(name+'.log')).read_text(encoding="ascii").splitlines()
    check(lines and all(line and not re.search(
        r'^OPEN |failure|\bSurvivor\b|\bHIT\b|runtime error|abort',line,re.I) for line in lines),name)
    return lines

def primes(n):
    sieve=bytearray(b'\x01')*(n+1)
    for i in range(2,isqrt(n)+1):
        if sieve[i]:
            sieve[i*i::i]=b'\x00'*((n-i*i)//i+1)
    return [i for i in range(2,n+1) if sieve[i]]

def proof(path,second):
    from tables import verify as verify_tables
    verify_tables(path / 'tables.log')
    r=rows(path,'rational')
    table=Path('profiles.txt').read_text(encoding='ascii').splitlines()
    check(len(table)==43 and r[:-1]==[' '.join(s.split()[:3])+' verified' for s in table]
          and r[-1].startswith('PASS rational 43 '), 'rational')
    check(rows(path,'tail')==['PASS tail 520 300'],'tail')
    counts=Counter()
    def record(name,s,cap,depth):
        f=fields(s)
        check(s.startswith('PASS ') and 0<f['nodes'] and 0<f['maxN']<=cap
              and f['depth']<=depth, (name,s))
        if second:
            check(f['rectangles']>0,(name,s))
            counts[name]+=f['rectangles']
        return f
    b=rows(path,'bridge')
    check(len(b)==3,'bridge')
    for s,(m,d,p) in zip(b,[(16384,5,67),(30000,5,11),(100000,6,11)]):
        f=record('bridge',s,4000,21)
        check((f['m>'],f['d'],f['e>'])==(m,d,p),s)
    total=0
    for name,l,r,e,h0,h1,cap,depth in [
        ('short-cuts',7,38,0,4,37,6000,20),('odd',7,8,7,0,3,100000,24),
        ('fifth',9,11,5,0,3,150000,24),('uniform',12,38,0,0,3,30000000,34)]:
        lines=rows(path,name)
        footer=f'summary {l}..{r} e={e} bands={h0}..{h1} N={cap} depth={depth} open=0 t='
        check(lines[-1].startswith(footer),name)
        todo={(d,h) for d in range(l,r+1) for h in range(h0,min(d,h1+1))}
        for s in lines[:-1]:
            f=record(name,s,cap,depth)
            check(f['e']==e and f['tries']>0,s)
            todo.remove((f['d'],f['band']))
            total+=1
        check(not todo,todo)
    print('PASS pure interval cover:',total,'bands and all three bridge domains')
    for d,p,cap,depth,expected in [
        (7,5,10000,15,48629071522),(8,5,43000,18,91619750285),
        (9,3,180000,20,15441616471),(10,3,1250000,23,591134926),
        (11,3,2500000,24,7367657)]:
        name='f'+str(d)
        lines=iter(rows(path,name))
        bands=set(range(4))
        pairs=0
        for s in lines:
            f=record(name,s,cap,depth)
            check((f['d'],f['e<'],f['cap'],f['depth'])==(d,p,cap,depth),s)
            bands.remove(f['band'])
            pairs+=f['count']
            for exponent in primes(p):
                test=fields(next(lines))
                check(test['p']==exponent and test['pairs']==f['count'] and
                      test['scalar']<=f['count']<=64*test['blocks'],s)
        check(not bands and pairs==expected,(name,pairs))
        print(f'PASS mixed cover d={d}, per exponent {pairs:,} visits')
    if second:
        check(sum(counts.values())==1183219728,counts)
        print('PASS direct rectangle checks:',f'{sum(counts.values()):,}')
    low_check(path,'low')
    lines=rows(path,'high')
    check(lines[:3]==[f'PASS prime={p} valuation<{v} m<=16383'
                     for p,v in [(2,28),(3,28),(5,27)]],'valuations')
    ex=primes(84970)[4:]
    check(len(ex)==8270,'high primes')
    check(lines[-1]=='PASS high m<=29999 11<=p<=61, m<=16383 67<=p<=84970','high')
    for j,s in enumerate(lines[3:-1],1):
        f=fields(s)
        i=min(512*j,len(ex))
        check(f['primes']==i and f['p']==ex[i-1],s)
    check(f['primes']==len(ex) and f['fields']==17600 and f['pairs']==103185745652,
          'high range')
    print('PASS low and high sieves')
    if (path/'modcheck.log').exists():
        check(rows(path,'modcheck')==['PASS independent recurrence tables=1768 entries=75562514 '
              'groups=132 mask_bits=2591139999'],'modcheck')
        print('PASS periodic mask audit')
    print('PASS proof coverage')

def low_check(path,name):
    lines=rows(path,name)
    check(lines[-1]=='PASS low m<=999999 p<=7 pairs=499999499999','low')
    todo=set(product(range(1,7),(2,3,5,7)))
    tri=lambda t:t*(t+1)//2
    for s in lines[:-1]:
        f=fields(s)
        d,p=f['d'],f['p']
        todo.remove((d,p))
        check(s.startswith('PASS ') and
              f['pairs']==tri(10**d-1)-tri(max(1,10**(d-1)-1))
              and f['scalar']<=f['after9']<=f['pairs'],s)
    check(not todo,todo)

def line_check(path,primary=None):
    if primary is None:primary=path
    # The grouped program audits the first-field classification of small.cpp.
    N=10**6
    ref={fields(z)['p']:fields(z) for z in rows(primary,'small')[1:-1]}
    check(set(ref)=={p for p in primes(2000) if p>=29},'primary fields')
    table=rows(path,'lines')
    top=fields(table[-1])
    check(table[-1].startswith('PASS lines ') and
          (top['m'],top['lo'],top['hi'],top['count'])==(N,11,2000,299),'lines header')
    todo={p for p in primes(2000) if p>=11}
    eligible=sum(m-m//2-m//5+m//10 for m in range(4,N+1,3))
    qs=set(primes(100000))
    full=hit=0
    for line in table[:-1]:
        data=fields(line)
        p=data['p']
        todo.remove(p)
        q=next(q for q in range(1+p,100000,p) if q in qs)
        want=N*(N+1)//2-1 if p<29 else eligible
        check(q==data['q'] and 0<data['groups']<=q+2 and
              data['first']<=data['examined']==want,line)
        if p>=29:
            check((data['examined'],data['first'])==(ref[p]['examined'],ref[p]['first']),p)
        full+=data['examined']
        hit+=data['first']
    check(not todo and (full,hit)==(top['examined'],top['first']),table[-1])
    print('PASS grouped lines for 299 primes, matching first-field counts for 294')

def audit(path,primary):
    line_check(path,primary)
    low_check(path,'periodic')
    pairs=rows(path,'last')
    check(pairs==[f'PASS endpoint=1000000 p={p} fields={c} last={q} survivors=0'
          for p,c,q in [(2,15,53),(3,9,73),(5,6,101),(7,9,281)]],'last endpoint')
    check(rows(path,'valuationcheck')==['PASS p=2 a=28 extra=2 m=1000000',
        'PASS p=5 a=27 extra=0 m=1000000',
        'PASS p=3 a=28 moduli=4 inserted=49235 tests=2199706 m=1000000'],'valuation check')
    print('PASS second valuation and small-prime tests')
    a=rows(primary,'short')[2:-1]
    b=rows(path,'shortcheck')
    check(len(b)==len(a)+1 and b[-1]=='PASS sequential short p<=2000000 count=146093','short audit')
    for left,right in zip(a,b):
        x,y=fields(left),fields(right)
        check(all(x[key]==y[key] for key in ['tested','last','delegated','examined','first']),
              left)
    check(y['tested']==146093 and y['examined']==817162402408 and y['first']==57955463,
          'short audit counts')
    print('PASS sequential short suffixes agree at all',len(a),'checkpoints')
    H=5888896
    # Regenerate decimal log enclosures. Use prefix counts of primes
    # to count all pairs in each interval.
    from loginterval import lower,upper
    exps=primes(9*H//4)
    allbase=rows(path,'baselog')
    i=0
    count=0
    for y in range(3,1000):
        if gcd(y,10)>1: continue
        z,t=map(int,allbase[i].split())
        i+=1
        check(z==y and t<(2**38)*lower(y)/upper(10) and (2**38)*upper(y)/lower(10)<t+1,y)
        count+=bisect_right(exps,(H*2**38-1)//t)-bisect_right(exps,2000)
    check(i==len(allbase)==399 and count==69933107,'second base count')
    check(rows(path,'tinycheck')==['PASS digits bases=399 primes=864144 trials=69933107 '
                                    'ambiguous=340 lengths=11923013'],'second bases')
    print('PASS total lengths and literal suffixes for small bases')

def million(path):
    N,H=10**6,5888896
    ex=primes(9*H//4)
    small=ex[:bisect_right(ex,2000)]
    large=ex[len(small):bisect_right(ex,(H-1)//3)]
    check((len(small),len(large))==(303,146093),'primes')
    def read(name):
        lines=rows(path,name)
        f=fields(lines[0])
        check((f['N'],f['H'],f['small'],f['multi'],f['single'])==
             (N,H,303,31800,114293),name)
        return lines[1:]
    lines=read('valuation')
    check(len(lines)==4 and lines[-1]=='PASS valuation','valuation')
    for s,(p,v,t) in zip(lines,[(2,28,250000000000),(5,27,99999700000),(3,28,333333333333)]):
        f=fields(s)
        check((f['prime'],f['q'],f['divisible'],f['exact'])==(p,p**v,t,0),s)
    for name,l,r,triples in [('low',2,23,837949574143),('small',29,2000,19600078399902)]:
        lines=read(name)
        check(lines[-1].startswith(f'PASS small {l}..{r} '),name)
        todo={p for p in small if l<=p<=r}
        count=len(todo)
        n=t=0
        for line in lines[:-1]:
            f=fields(line)
            todo.remove(f['p'])
            check(f['exact']==0 and f['first']<=f['examined'],line)
            t+=f['first']
            n+=f['examined']
        f=fields(lines[-1])
        check(not todo and (count,n,t,0)==(f['count'],f['examined'],f['first'],f['exact'])
              and n==triples,name)
    # Independently count the (base,prime) pairs via prime counts.
    tiny=sum(bisect_right(ex,(10*H-1)//(len(str(y**10))-1))-len(small)
             for y in range(3,1000) if gcd(y,10)==1)
    lines=read('tiny')
    f=fields(lines[-1])
    check(len(lines)==1 and lines[-1].startswith('PASS tiny ') and
          f['p_count']==len(ex)-len(small) and f['base_exponent']==tiny==71423420
          and f['exact']==0,'tiny')
    print('PASS valuations, 303 small exponents and',f'{tiny:,}','small-base pairs')
    # Count short (p,k) pairs and (p,k,m) triples by a formula independent
    # of the binary searches in the two implementations.
    def last_with_length_at_most(L):
        for w in range(1,8):
            m=(L+(10**w-1)//9)//w-1
            if m<10**w-1:
                return m
        return N
    def units(m):return m-m//2-m//5+m//10
    short=triples=0
    lines=read('short')
    check(lines[0]==f'selected={len(large)}' and lines[-1]=='PASS short 2001..2000000','short')
    t=iter(lines[1:-1])
    f=fields(next(t))
    for i,p in enumerate(large,1):
        bits=(10*H-1)//(3*p)+1
        prec=64*((bits+75)//64)
        last=last_with_length_at_most(prec-1)
        lower=last_with_length_at_most(3*p)+1
        short+=units(last)
        if last<=lower:
            triples+=units(last)*((N+2)//3-(lower+1)//3)
        else:
            triples+=sum((N+2)//3-(max(lower,k)+1)//3 for k in range(1,last+1)
                         if gcd(k,10)==1)
        if i==f['tested']:
            check((f['last'],f['delegated'],f['examined'],f['exact'])==(p,short,triples,0),f)
            f=fields(next(t,'')) if i<len(large) else {}
    check(not f and not list(t) and short==3517469 and triples==817162402408,'short totals')
    print('PASS short suffixes:',f'{short:,}','pairs and',f'{triples:,}','triples')
    def suffix(name):
        lines=read(name)
        if name=='suffix':
            check(lines.pop(0)=='audit_random=438279 audit_injected=438279','injection')
            tag='suffix'
        else:
            tag='checked suffix'
        check(lines.pop()==f'PASS {tag} 1..1000000',name)
        blocks=[]
        for j,line in enumerate(lines,1):
            k=min(4096*j,N)
            f=fields(line)
            check(line.startswith(f'cuts=1..{k} ') and f['exact']==0 and f['units']==units(k)
                  and f['delegated']==short and f['trials']+short==units(k)*len(large),line)
            blocks.append((f['trials'],f['bounded']))
        check(len(blocks)==(N+4095)//4096 and blocks[-1]==(58433682531,177327),name)
        return blocks
    a=suffix('portable')
    if (path/'suffix.log').exists():
        check(a==suffix('suffix'),'independent suffix comparison')
        print('PASS both suffix programs agree at all',len(a),'checkpoints')
    print('PASS checked binary roots:',f'{a[-1][0]:,}')
    print('PASS million coverage:',f'{N*(N+1)//2-1:,}','rotations')

if __name__=='__main__':
    mode,folder,*other=sys.argv[1:]
    if mode=='audit':
        audit(Path(folder),Path(other[0]) if other else Path(folder))
    elif mode=='lines':
        line_check(Path(folder))
    elif mode=='million':
        million(Path(folder))
    else:
        check(mode in ('proof','basic','checked'),mode)
        proof(Path(folder),mode!='basic')
