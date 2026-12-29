"""Generate candidate puzzles from local movement alphabets and reject ambiguous targets.
The level data contains no solution. Seeded composition is separate from the audit."""
from random import Random
from pathlib import Path
import json
OUT=Path(__file__).resolve().parents[1]
R=Random(43690)

def p(n,*cross,flip=()):
    a=list(range(1,n+1))
    for i in cross:
        a[i-1],a[i]=a[i],a[i-1]
    for i in flip: a[i-1]*=-1
    return a

def weave(a,card):
    return tuple(a[abs(k)-1]*(1 if k>0 else -1) for k in card)

def paths(start, cards, cap, gates):
    layer={start:(1,'')}
    hist=[]
    for d in range(cap+1):
        hist.append(layer)
        fresh={}
        if d == cap:break
        for src,(count,path) in layer.items():
            for i,c in enumerate(cards,1):
                dst=weave(src,c)
                if d+1 in gates and any(dst[s-1]!=t for s,t in gates[d+1]):continue
                old=fresh.get(dst)
                fresh[dst]=(count,path+str(i)) if not old else (old[0]+count,old[1])
        layer=fresh
    return hist

def suite(num,name,cards,par,gate_steps=(),pick=None):
    n=len(cards[0]); start=tuple(range(1,n+1))
    for attempt in range(120):
        gates={}
        if gate_steps:
            a=start
            for d in range(1,par+1):
                a=weave(a,R.choice(cards))
                if d in gate_steps:
                    idx=R.sample(range(n), 2 if d>=6 and num==12 else 1)
                    gates[d]=[(i+1,a[i]) for i in idx]
        hh=paths(start,cards,par+1,gates)
        earlier={t for layer in hh[:par] for t in layer}
        options=[]
        for dst,(count,path) in hh[par].items():
            if dst in earlier or count!=1:continue
            if len(set(path))<min(len(cards)-1,par):continue
            if pick and path!=pick: continue
            dif=sum(x!=y for x,y in zip(dst,start))
            neg=sum(x<0 for x in dst)
            if num>=5 and not neg:continue
            score=(dif*4+min(neg,3)*1.5+1.7*len(set(path))+sum(abs(abs(v)-i)*.3 for i,v in enumerate(dst,1))-sum(1.9 for x,y in zip(path,path[1:]) if x==y)-.8*hh[par+1].get(dst,(0,None))[0]+R.random()*.25)
            options.append((score,path,dst))
        if options:
            score,path,dst=max(options)
            if num>=9 and (len(set(path))<len(cards) or sum(x!=y for x,y in zip(dst,start))<n-1): continue
            if num>=9:
                # Require a real trap, a route reaching the same end permutation that skipped a pin.
                raw=paths(start,cards,par,{})
                blind=next((lay[dst][1] for lay in raw if dst in lay),None)
                if not blind or blind==path: continue
                if num==12 and len(blind)>9: continue
            else:blind=None
            print(num,name,path,'goal',dst,'pins',gates,'blind',blind,'layers',[len(l) for l in hh],'slack wins',hh[-1].get(dst,(0,''))[0],flush=True)
            return dict(name=name,cap=par+1,par=par,start=start,target=dst,cards=cards,pins=[[d,i,t] for d,m in gates.items() for i,t in m])
    raise ValueError(name)

def family(n,*specs):
    return [p(n,*a,flip=b) for a,b in specs]
levels=[
    suite(1,'First crossing',[p(4,i) for i in [1,2,3]],2,pick='12'),
    suite(2,'Twin shuttles',[p(4,1,3),p(4,2),p(4,1)],3),
    suite(3,'Five petals',[p(5,1,3),p(5,2),p(5,4),p(5,3)],4),
    suite(4,'The cascade',[p(5,1),p(5,2,4),p(5,1,3),p(5,4)],5),
    suite(5,'Other side',family(4,([1],[1]),([2],[]),([3],[4])),3),
    suite(6,'Folded iris',family(5,([1,4],[4]),([2],[2,3]),([3],[1]),([4],[])),5),
    suite(7,'Reversal',family(5,([1,4],[1,2]),([2,4],[5]),([1,3],[4]),([2],[1])),6),
    suite(8,'Sixth spindle',family(6,([1,4],[1]),([2,5],[3,6]),([3],[5]),([1,3,5],[4])),7),
    suite(9,'Golden pin',family(5,([1,4],[2]),([2],[5]),([3],[1,3]),([4],[4])),6,[3]),
    suite(10,'Tension',family(6,([1,4],[2,5]),([2,5],[2]),([3],[1]),([1,3,5],[6])),8,[3,5]),
    suite(11,'Lock stitch',family(6,([1,5],[5]),([2,4],[2,4]),([1,3],[2,6]),([4],[5])),10,[3,6]),
    suite(12,'Royal brocade',family(6,([1,4],[2]),([2,5],[2,5]),([1,3,5],[1,6]),([3],[3,4]),([2,4],[1])),12,[3,6,9])
]
# The reconstruction only compares data, never changes a game or the starter.
source = (OUT / "starter" / "patterns.gd").read_text(encoding="utf-8")
published = [json.loads(line.strip().rstrip(",")) for line in source.splitlines() if line.lstrip().startswith("{")]
if json.loads(json.dumps(levels)) != published:
    raise ValueError("Seeded reconstruction differs from data")
print("COMPOSITION 12/12 MATCH")
