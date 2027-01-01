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

# The shipped menu in a synthetic focus-aware edit box. No OS clipboard,
# browser, form service or personal history is touched.
menu = section('   title(page,16,16,440,"Community Upload")', '\n  end\n  local report=CreateFrame')
vm.globals().payload = payload
vm.execute("""
local fields,buttons,notes={},{},{}
local db={history={},shareRuns=false}
local h={refresh=function() end}
local pages,tabs,rail={},{},{}
local ZFV={methods={["Zul'Farrak/Boss loop"]={version=1}}}
local function data() return db end
local function title() end
local function paint() end
local function pick() end
local function noop() end
local focused
local function box()
 return {
  SetSize=noop,SetPoint=noop,SetAutoFocus=noop,SetFontObject=noop,SetMaxLetters=noop,
  SetScript=function(f,k,v) f[k]=v end,
  SetShown=function(f,b) f.visible=b end,
  SetText=function(f,t) f.value=f.truncate and t:sub(1,45) or t end,
  GetText=function(f) return f.value end,
  EnableMouse=function(f,b) f.enabled=b end,
  ClearFocus=function(f) if focused==f then focused=nil f:OnEditFocusLost() end end,
  SetFocus=function(f) if focused then focused:ClearFocus() end focused=f end,
  HighlightText=function(f) f.selected=f.value end}
end
function CreateFrame(kind)
 local b=box()
 if kind=="EditBox" then fields[#fields+1]=b end
 return b
end
local page=box()
local function caption(_,x,y)
 notes[y]=box() return notes[y]
end
local function control(_,x,y,w,h,name,fn)
 local b=box() b.click=fn buttons[name]=b return b
end
function UnitClass() return "Druid","DRUID" end
function IsInGroup() return false end
function GetPrimaryTalentTree() return 2 end
function date(_,t) return tostring(t) end
""" +section('local function earned(r)','local function zfMoney')+
section('function ZFV.finished(r)','local function averages')+
section('-- Optional numeric reporting','-- Only the positioning preview')+
menu+"""
local click=buttons["Community Upload"].click
local toggle=buttons["Sharing off"].click
local clear=buttons["Clear pending data"]
local link,batch=fields[1],fields[2]
click()
assert(not link.enabled and not batch.enabled and not clear.visible)
toggle() assert(db.shareRuns and not link.enabled)
local r={stage=9,seconds=750,resetAt=100,sold=10000,expenses=300,raw=500,
 finds={{id=9467,n=3},{id=9640,n=4}},
 killed={[8127]=true,[7272]=true,[7271]=true,[7797]=true,[7267]=true,[7795]=true,[7273]=true}}
db.history[1]=r ZFV.trackShare(db,r,true)
r.share.key=tonumber(payload:match("^%d+,%d+,%d+,%d+,%d+,%d+,%d+,(%d+)"))
click()
assert(clear.visible and not link.enabled and batch.enabled and not focused)
assert(notes[92].value:find("100") and not payload:find("Zul"))
ZFV.formURL="https://example.invalid/test"
click() link:OnMouseUp()
assert(focused==link and link.selected==ZFV.formURL and notes[92].value:find("Ctrl+C",1,true))
link:OnEscapePressed()
assert(not focused)
batch:OnMouseUp()
assert(focused==batch and batch.selected==payload and link.value==ZFV.formURL)
batch:SetText("altered") batch:OnTextChanged(true)
assert(batch.value==payload)
page:OnHide()
assert(not focused and r.share)
click() batch:OnMouseUp()
assert(batch.selected==payload)
batch:OnEnterPressed() assert(not focused)
batch.truncate=true click() assert(not batch.enabled)
batch.truncate=false click() assert(batch.enabled)
clear.click()
assert(not clear.visible and db.shareRuns and not r.share and r.sold==10000)
ZFV.trackShare(db,r,false) assert(not r.share)
for i=1,50 do
 local row=setmetatable({finds={},resetAt=i},{__index=r})
 db.history[i]=row ZFV.trackShare(db,row,true)
end
click()
local full=batch.value
assert(batch.enabled and select(2,full:gsub(";",""))==49)
for _,row in ipairs(db.history) do
 for i=1,160 do row.finds[i]={id=5000000+i,n=1} end
end
click() assert(not batch.enabled and clear.visible and notes[92].value:find("too large"))
toggle()
assert(not link.enabled and not batch.enabled and not clear.visible)
toggle()
for _,r in ipairs(db.history) do
 ZFV.trackShare(db,r,false)
 assert(not r.share and r.finds[160])
end
assert(ZFV.shareText(db)=="")
""")

# Check the final Lua source after replacing the reviewed release snapshot.
def benchmark(source):
    begin = source.index(' ZFV.reports={\n')
    end = source.index('\nend\n-- Optional numeric reporting', begin)
    return LuaRuntime().execute("""
local id="Zul'Farrak/Boss loop"
local ZFV={methods={[id]={version=1}}}
function ZFV.forecast() return 7 end
""" + source[begin:end] + """
return function(now,private,version)
 ZFV.methods[id].version=version
 return ZFV.benchmark(id,now,private)
end
""")


reviewed = [r.copy() for r in old]
for i,r in enumerate(reviewed):
    r[5] = 400 + 60*i
    r[6] = -1000 if i%2 else 7000
fallback=(7,"Estimate",0)
for subset in (reviewed[:29],[r[:2]+[1+i%4]+r[3:] for i,r in enumerate(reviewed)]):
    temp=snapshot(src,subset,now)
    assert benchmark(temp)(now,False,1)==fallback
    assert badge_source(temp)(route,1,"Druid/Feral",True)==("green",len(subset))
published=snapshot(src,reviewed+reviewed,now)
assert all(str(r[3]) not in published for r in reviewed)
assert published==snapshot(published,reviewed,now)
read=benchmark(published)
weighted=.36*sum(r[6] for r in reviewed)/sum(r[5] for r in reviewed)
assert read(now,False,1)==(weighted,"Community",30)
assert read(now+90*86400,False,1)==read(now,False,1)
for args in ((now+90*86400+1,False,1),(now-1,False,1),(now,True,1),(now,False,2)):
    assert read(*args)==fallback
assert benchmark(snapshot(published,reviewed[1:],now))(now,False,1)==fallback
reviewed[0][6]-=10000
replacement=snapshot(published,reviewed,now)
assert benchmark(replacement)(now,False,1)[0]<weighted
assert benchmark(snapshot(replacement,reviewed,later))(later,False,1)==fallback
assert badge_source(snapshot(replacement,reviewed,later))(route,1,"Druid/Feral",False)==("green",30)

begin=src.index("   function ZFV.hasClear(")
end=src.index("   local detail=caption(reports",begin)
LuaRuntime().execute("local ZFV={}\n"+src[begin:end]+"""
local row={"Druid","Balance","Feral","Restoration"}
local video={["Druid/Balance"]={video="clip",clear=1}}
local text,vid=ZFV.sources(row,video,{["Druid/Feral"]=1,["Druid/Balance"]=2})
assert(text=="Community clear  •  Balance, Feral" and vid=="Video clear  •  Balance")
assert(not ZFV.sources(row,video,{}))
""")
print("Community selection, cancellation, size limits, source separation, weighted releases and withdrawal passed")
