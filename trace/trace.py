"""Read-only checks of the 1.0 evidence. For live Godot actions use ../checks/verify.py."""
from pathlib import Path
import json, re, sys, hashlib, copy
p = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0,str(p/"checks"))
import oracle

def require(v,why):
    if not v: raise ValueError(why)

def text(name): return (p/name).read_text(encoding="utf8")
def load(name): return json.loads(text(name))
checks = {
"R1":("navigation","starter.png"),"R2":("inputs signed_rows","preview.png"),
"R3":("first_pin terminal_trap face_guard two_stars","miss.png"),
"R4":("limits_hint_and_rewind","brocade.png"),"R5":("campaign","complete.png"),
"R6":("terminal_trap limits_hint_and_rewind","rewind_hint.png"),
"R7":("progress two_stars","all_patterns.png"),"R8":("campaign","weave.png"),
"R9":("","docs/RIGHTS.md")}
brief,table,log = [text(f) for f in ("docs/BRIEF.md","docs/ACCEPTANCE.md","evidence/validation.log")]
manifest={}
for ln in text("SHA256SUMS").splitlines():
    h,name=ln.split("  ",1)
    require(name not in manifest and (p/name).resolve().is_relative_to(p), "unlisted or repeated path")
    require(hashlib.sha256((p/name).read_bytes()).hexdigest()==h,"R9 "+name)
    manifest[name]=h
require(len(manifest)==60,"R9 release")
cases = {k:int(i) for k,i in re.findall(r"^CASE (\w+) checks_so_far=(\d+) cumulative_failures=0$",log,re.M)}
require(len(cases)==10 and "REPLAY cases=10 keys=127 pointer=43 plates=23 checks=366 failures=0" in log,"R8 replay summary")
for k,(refs,f) in checks.items():
    require("| "+k+" |" in brief and "| "+k in table, k+" missing")
    require(all(c in cases for c in refs.split()),k+" case")
    require((f if "/" in f else "evidence/frames/"+f) in manifest,k+" evidence")
    print(k,"→",refs or "SHA256SUMS", "→",f)
for f in ("starter","reference"):
    require("RUN "+f+"/main.tscn[120] exit=0" in log, "R1 "+f)
require("STARTER patterns=12 cards=46 checks=76 failures=0" in log,"R1 counts")
require("PASS selvedge | unclassified_engine_diagnostics=0" in log, "R8 diagnostics")
specs=oracle.patterns()
evidence=load("evidence/search.json")
require(json.loads(json.dumps(oracle.verify()))==evidence,"R5 R6 regenerated graph mismatch")
def audit(rows):
    pos=0
    for level,(spec,report) in enumerate(zip(specs,evidence["patterns"]),1):
        now=list(spec["start"])
        seq=report["common"]["path"]
        require(len(seq)==spec["par"] and report["wins"][0]["ways"]==1,"R5 multiple minima")
        for i,key in enumerate(seq,1):
            require(pos < len(rows),"R8 missing row "+str(pos+1))
            r=rows[pos]
            mark="level %02d step %02d"%(level,i)
            require((r["level"],r["step"],r["card"])==(level,i,int(key)),"R2 order "+mark)
            nxt=[now[abs(b)-1]*(1 if b>0 else -1) for b in spec["cards"][int(key)-1]]
            require(r["now"]==nxt,"R2 face/order "+mark)
            require(all(nxt[row-1]==v for t,row,v in spec["pins"] if t==i),"R3 missed pin "+mark)
            expected="won" if nxt==spec["target"] and not any(t>i for t,_,_ in spec["pins"]) else "live"
            require(r["status"]==expected,"R3 settlement "+mark)
            now=nxt
            pos+=1
        require(now==spec["target"],"R5 target")
    require(len(rows)==pos==71,"R8 row count")
turns=load("evidence/frames/turns.json")
audit(turns)
def example(level,keys):
    spec=specs[level-1];x=spec["start"];fail=[]
    for i,key in enumerate(keys,1):
        x=[x[abs(b)-1]*(1 if b>0 else -1) for b in spec["cards"][int(key)-1]]
        fail += [[i,r,x[r-1],a] for t,r,a in spec["pins"] if i==t and x[r-1]!=a]
    return x,fail
x,missed=example(12,"14125423")
require(x==specs[11]["target"] and missed[0]==[3,5,-3,6],"R3 terminal trap")
y,_=example(6,"132123")
require(list(map(abs,y))==list(map(abs,specs[5]["target"])) and sum(a==b for a,b in zip(y,specs[5]["target"]))==2,"R3 face trap")
# Each single change is introduced in memory after reading valid evidence.
def negative(mutate,expected):
    altered=copy.deepcopy(turns);mutate(altered)
    try: audit(altered)
    except ValueError as e:
        require(str(e).startswith(expected),"wrong rejection "+str(e))
        print("REJECT",e)
    else: raise ValueError("wrongly accepted "+expected)
negative(lambda a:a[0].update(card=2),"R2 order")
negative(lambda a:a[-1]["now"].__setitem__(2,-a[-1]["now"][2]),"R2 face")
negative(lambda a:a[0].update(status="won"),"R3 settlement")
negative(lambda a:a.pop(),"R8 missing")
print("PASS 9 mappings, 10 recorded cases, 71 verified moves and 4 rejected changes")
print("Scope: recorded evidence plus graph and movement recomputation. New live GUI, manual review and signed rights not asserted.")
