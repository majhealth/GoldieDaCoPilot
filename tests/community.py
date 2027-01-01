"""Replay opt-in and run evidence through the shipped Lua and strict offline reader."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
from earnings import parse_batch, compile_rows, snapshot, trees

src=(Path(__file__).resolve().parents[1]/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
def section(a,b):
    return src[src.index(a):src.index(b,src.index(a))]

vm=LuaRuntime()
payload=vm.execute("""local ZFV={methods={["Zul'Farrak/Boss loop"]={version=1}}}
local group,tree,token=false,2,"DRUID"
local eventHandler
function CreateFrame() return { RegisterEvent=function() end,
 SetScript=function(_,_,f) eventHandler=f end } end
local zone=209
function GetInstanceInfo() return nil,nil,nil,nil,nil,nil,nil,zone end
function UnitClass() return "Localized name",token end
function IsInGroup() return group end
function GetPrimaryTalentTree() return tree end
""" + section('local function window(t,now)','local function recordSale')+
section('local function earned(r)','local function zfMoney')+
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
r.bags={{id=888888,n=999}} r.playerName="Private" r.vendor=555555
assert(text==ZFV.shareText(d))
r.finds.one.n=1.5 assert(ZFV.shareText(d)=="") r.finds.one.n=1
r.expenses=12000 r.settled=12
local loss=ZFV.shareText(d)
r.expenses=300 r.settled=nil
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
d.history[2]=r
local t,count=ZFV.shareText(d)
assert(count==1 and t~="")
d.history[2]=setmetatable({seconds=751},{__index=r})
assert(ZFV.shareText(d)=="")
d.history[2]=nil
-- Run the real entry/reload and reset code. Never look up identity from the
-- current player when exporting an older clear.
local db={history={},entries={},resets={},shareRuns=true}
SoloGoldAtlasLog=db
for _,name in ipairs({"WARRIOR","PALADIN","HUNTER","ROGUE","PRIEST","SHAMAN","MAGE","WARLOCK","DRUID"}) do
 token=name
 for i=1,3 do
  tree=i
  local at=#db.history*1000+1000
  local session=newEntry(db,at,100,false)
  ZFV.trackShare(db,session,true)
  local saved=session.share.key
  local resumed=newEntry(db,at+10,100,true)
  ZFV.trackShare(db,resumed,false)
  assert(resumed.share.key==saved)
  session.stage=9 session.killed=r.killed session.seconds=500
  assert(select(2,ZFV.shareText(db))==#db.history-1)
  confirmReset(db,at+500)
  tree=4 eventHandler(nil,"PLAYER_TALENT_UPDATE")
  assert(session.share and session.share.spec==i)
 end
end
local batch,total=ZFV.shareText(db)
assert(total==27)
tree=2
local open=newEntry(db,31000,0,false)
local function restart() ZFV.trackShare(db,open,true) assert(open.share) end
restart()
group=true eventHandler(nil,"GROUP_ROSTER_UPDATE") group=false
ZFV.trackShare(db,open,false) assert(not open.share)
restart()
tree=3 eventHandler(nil,"PLAYER_TALENT_UPDATE") tree=2
ZFV.trackShare(db,open,false) assert(not open.share)
restart()
eventHandler(nil,"ACTIVE_TALENT_GROUP_CHANGED",1,2) assert(not open.share)
restart()
zone=1 tree=1 eventHandler(nil,"PLAYER_TALENT_UPDATE") assert(open.share.spec==2)
zone=209
GetPrimaryTalentTree=nil
local pts={2,40,1}
function GetTalentTabInfo(i) return "tree","icon",pts[i] end
restart() assert(open.share.spec==2)
function GetTalentTabInfo(i) return i,"tree","desc","icon",pts[i] end
pts={1,5,45} restart() assert(open.share.spec==3)
pts={20,20,0} ZFV.trackShare(db,open,true) assert(not open.share)
pts={0,0,0} ZFV.trackShare(db,open,true) assert(not open.share)
pts={0,30,0} restart()
open.stage=9 open.seconds=500
for _,id in ipairs({595,596,597,600,593,594}) do
 eventHandler(nil,"ENCOUNTER_END",id,"",1,1,0)
 assert(not open.share.objectives)
end
for _,id in ipairs({595,596,597,600,593,594}) do
 eventHandler(nil,"ENCOUNTER_END",id,"",1,1,1)
end
assert(open.share.objectives[7267] and not open.share.objectives[7797])
local dead=false
function UnitExists() return true end
function UnitIsDeadOrGhost() return dead end
function UnitGUID() return "Creature-0-1-209-5-7797-111" end
eventHandler(nil,"UNIT_HEALTH","nameplate3")
assert(not open.share.objectives[7797])
dead=true
eventHandler(nil,"UNIT_HEALTH","nameplate3")
assert(open.share.objectives[7797] and not open.killed)
confirmReset(db,31500)
assert(select(2,ZFV.shareText(db))==28)
open.share.objectives[7797]=nil
assert(select(2,ZFV.shareText(db))==27)
ZFV.clearShare(d)
assert(not r.share and r.sold==10000 and r.finds.one.n==1)
return {text,batch,loss}
""")
batch=parse_batch(payload[2],1,1800000000)
assert len(batch)==len({row[3] for row in batch})==27
assert {tuple(row[-2:]) for row in batch}=={(cls,i) for cls in trees for i in (1,2,3)}
assert parse_batch(payload[3],2,1800000000)[0][6]==-1488
payload=payload[1]
assert payload.startswith("2,209,1,11,2,750,10200,")
assert payload.endswith(",500,10000,0,300,2,9467,3,9640,4")
for tampered in (payload.replace(",500,",",501,"),payload.replace(",300,",",-300,"),payload.replace(",9467,",",9640,"),payload.replace(",3,9640,",",1000000,9640,")):
    try: parse_batch(tampered,1,1800000000)
    except ValueError: continue
    raise AssertionError("Inconsistent receipt accepted")
legacy="1"+payload[1:].replace(",500,10000,0,300,",",")

rows=parse_batch(payload,1,1800000000)
assert rows[0][5:]==[750,10200,[[9467,3],[9640,4]],11,2]
assert not compile_rows(rows*50,{("Zul'Farrak/Boss loop",1)},1800000000)
for bad in (legacy,payload+';',payload+',0',payload+';=cmd',payload.replace(',11,2,',',11,0,'),'9'*50001):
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
