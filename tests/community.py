"""Replay opt-in and run evidence through the shipped Lua and strict offline reader."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from earnings import parse_batch, compile_rows, snapshot, trees

src=(Path(__file__).resolve().parents[1]/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
def section(a,b):
    return src[src.index(a):src.index(b,src.index(a))]

vm=LuaRuntime()
payload=vm.execute("""local ZFV={methods={["Zul'Farrak/Boss loop"]={version=1}}}
local group,tree=false,2
function UnitClass() return "Druid","DRUID" end
function IsInGroup() return group end
function GetPrimaryTalentTree() return tree end
""" + section('local function earned(r)','local function zfMoney')+
section('function ZFV.finished(r)','local function averages')+
section('-- Optional numeric reporting','-- Only the positioning preview')+
"""
local d={history={}}
local r={stage=9,seconds=750,resetAt=100,sold=10000,expenses=300,raw=500,
 finds={one={id=9467,n=1},two={id=9467,n=2},three={id=9640,n=4}},
 killed={[8127]=true,[7272]=true,[7271]=true,[7797]=true,[7267]=true,[7795]=true,[7273]=true}}
d.history[1]=r
ZFV.trackShare(d,r,true)
assert(not r.share and r.routeVersion==1)
d.shareRuns=true
ZFV.trackShare(d,r,false)
assert(not r.share)
ZFV.trackShare(d,r,true)
local text,n=ZFV.shareText(d)
assert(n==1 and text==ZFV.shareText(d))
r.routeVersion=2 assert(ZFV.shareText(d)=="")
r.routeVersion=1 r.share.class=nil assert(ZFV.shareText(d)=="")
r.share.class=11 r.share.spec=4 assert(ZFV.shareText(d)=="")
r.share.spec=2 local key=r.share.key r.share.key=nil assert(ZFV.shareText(d)=="")
r.share.key=key assert(ZFV.shareText(d)==text)
r.killed[7797]=nil assert(ZFV.shareText(d)=="")
r.killed[7797]=true r.skipped=true assert(ZFV.shareText(d)=="")
r.skipped=nil r.partial=true assert(ZFV.shareText(d)=="")
r.partial=nil tree=3 ZFV.trackShare(d,r,false) assert(not r.share)
ZFV.trackShare(d,r,true) group=true ZFV.trackShare(d,r,false) assert(not r.share)
group=false tree=nil ZFV.trackShare(d,r,true) assert(not r.share)
tree=2 ZFV.trackShare(d,r,true)
ZFV.clearShare(d)
assert(not r.share and r.sold==10000 and r.finds.one.n==1)
return text
""")
rows=parse_batch(payload,1,1800000000)
assert rows[0][5:]==[750,10200,[[9467,3],[9640,4]],11,2]
assert not compile_rows(rows*50,{("Zul'Farrak/Boss loop",1)},1800000000)
for bad in (payload+';',payload+',0',payload+';=cmd',payload.replace(',11,2,',',11,0,'),'9'*50001):
    try: parse_batch(bad,1,1800000000)
    except ValueError: continue
    raise AssertionError('invalid batch accepted')

# Review -> compiled aggregate -> actual Lua badge decision. No artificial
# aggregate is written into the addon, including on a failed assertion.
route = "Zul'Farrak/Boss loop"
now = 1800000000


def badge_source(text):
    begin = text.index("   local approved={")
    stop = text.index("   local detail=caption(reports", begin)
    return LuaRuntime().execute("""
local ZFV={}
local check,cross="green","red"
""" + text[begin:stop] + """
return function(key,version,name,prior)
 local blocker=prior and {blocker="barrier",source="evidence"} or nil
 local count=ZFV.methodClears(approved,key,version)[name]
 return ZFV.specMark(blocker,count),count
end
""")


one=snapshot(src,rows*10,now)
assert str(rows[0][3]) not in one
assert one==snapshot(one,rows,now)
badge=badge_source(one)
for prior in (True,False):
    assert badge(route,1,"Druid/Feral",prior)==("green",1)
    for key,v,spec in ((route,2,"Druid/Feral"),(route,1,"Druid/Balance"),
                       (route,1,"Mage/Fire"),("Other/Route",1,"Druid/Feral")):
        assert badge(key,v,spec,prior)==("red" if prior else "?",None)
    removed=badge_source(snapshot(one,[],now))
    assert removed(route,1,"Druid/Feral",prior)==("red" if prior else "?",None)

corrected=rows[0][:8]+[8,2]
changed=badge_source(snapshot(one,[corrected],now))
assert changed(route,1,"Mage/Fire",True)==("green",1)
assert changed(route,1,"Druid/Feral",False)==("?",None)

# Exercise every class and tree without guessing a spec from its display order.
for cls,tree in trees.items():
    for spec in range(1,4):
        identity=rows[0][:8]+[cls,spec]
        test=badge_source(snapshot(src,[identity],now))
        assert test(route,1,tree[0]+"/"+tree[spec],False)==("green",1)

allowed={(route,1),(route,2),("Other/Route",1)}
counts={}
original=rows[0]
other=original.copy()
other[0]="Other/Route"
other[3]+=1
next_version=original.copy()
next_version[1]=2
next_version[3]+=2
compile_rows([original,other,next_version],allowed,now,counts)
assert set(counts)==allowed
assert all(v=={"Druid/Feral":1} for v in counts.values())
for _ in range(2):
    compile_rows([corrected],allowed,now,counts)
    assert counts=={(route,1):{"Mage/Fire":1}}
for bad in (corrected,original[:8]+[11,False],original[:8]+[10,1],
            original[:8]+[11,4],original[:7]+[[[123,1],[123,1]],11,2]):
    try:
        compile_rows([original,bad],allowed,now,counts)
    except ValueError:
        assert counts=={(route,1):{"Mage/Fire":1}}
    else:
        raise AssertionError("Unreviewable or conflicting report accepted")

# Re-pasting stale evidence must never turn it into new money, even if an
# importer receives batches in reverse order. Spec evidence survives by version.
later=now+91*86400
old=[]
fresh=[]
for i in range(30):
    row=original.copy()
    row[2]=i%5+1
    row[3]+=i
    old.append(row)
    row=row.copy()
    row[4]=later
    fresh.append(row)
assert compile_rows(fresh,allowed,later)
for sequence in (old+fresh,fresh+old):
    assert not compile_rows(sequence,allowed,later,counts)
    assert counts=={(route,1):{"Druid/Feral":30}}
print('Community round trip, 27 spec promotions, duplicate rejection and corrections passed')
