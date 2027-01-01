"""Replay opt-in and run evidence through the shipped Lua and strict offline reader."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from earnings import parse_batch, compile_rows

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
print('Community round trip passed')
