from pathlib import Path
from lupa.lua51 import LuaRuntime
p=(Path(__file__).resolve().parent.parent/'ZulFarrakSolo/Main.lua').read_text(encoding='utf8')
L=LuaRuntime()
L.compile(p)
v=p[:p.index('do\n-- Map-space')]
L.execute("""local function no() return false end
local function yes() return true end
local function nilf() end
local items={}
local gold=100
GetMoney=function() return gold end
GetTime=function() return 1 end
time=GetTime
GetCoinTextureString=tostring
GetInstanceInfo=function() return 1,2,3,4,5,6,7,209 end
LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
LOOT_ITEM_SELF="You receive loot: %s."
SlashCmdList={}
local handler
local controls={}
UISpecialFrames={}
local function stub()
 local o=setmetatable({scripts={}}, {__index=function() return nilf end})
 o.CreateTexture=stub o.CreateFontString=stub
 function o:SetText(t) controls[t]=self end
 function o:SetScript(k,v) if k=="OnEvent" then handler=v end self.scripts[k]=v end
 function o:SetPoint(pt,frame,_,x,y) if pt=="TOPLEFT" and frame==20 then controls[_]=self end end
 return o
end
CreateFrame=function(t,n) local o=stub() if n then controls[n]=o end return o end
local function click(k) local o=assert(controls[k],k) o.scripts.OnClick(o) end
C_Timer={After=function(t,f) f() end}
C_Item={DoesItemExist=function(l)return l and items[l]~=nil end,GetItemGUID=function(l)return items[l].g end,GetItemInfo=function(l) local o=items[l] return "item",nil,o.quality,nil,nil,nil,nil,nil,nil,nil,30,o.class,0,o.bind end}
C_Container={GetContainerNumSlots=function(b)return b==0 and 12 or 0 end,GetContainerItemInfo=function(b,s)return items[s] end,GetContainerItemPurchaseInfo=nilf,GetBackpackSellJunkDisabled=no,GetContainerItemQuestInfo=function(b,s)return items[s].q end,UseContainerItem=function(b,s)gold=gold+30*items[s].stackCount items[s]=nil end}
ItemLocation={CreateFromBagAndSlot=function(_,b,s)return s end,CreateFromEquipmentSlot=nilf}
NaowhForever=nil
EUI_CategoryManager={IsJunkBlocked=no,GetSetGearLookup=function() return {[6]=true} end,GetAssignment=nilf}
EUI_Bags={IsItemProtected=no,IsItemPinned=no,PinnedItems=nilf,IsShown=no}
MerchantFrame={IsShown=yes,selectedTab=1}
InCombatLockdown=no CursorHasItem=no UnitIsDeadOrGhost=no IsShiftKeyDown=no
local function put(s,id,q,c,bind,n)
 items[s]={itemID=id,quality=q,class=c,bind=bind,stackCount=n or 1,hyperlink=s,isBound=bind==1,g="guid"..s}
end
local function receipt(id,n)
 handler(nil,"CHAT_MSG_LOOT","You receive loot: |Hitem:"..id..":0|h[Example]|h"..(n and "x"..n or "")..".")
end
"""+v+"""
data().openRun=7
put(1,18082,3,2,1)
handler(nil,"PLAYER_ENTERING_WORLD")
put(2,18082,3,2,1) receipt(18082)
put(3,9906,2,4,2) receipt(9906)
put(4,4338,1,7,0,8) receipt(4338,8)
put(5,1520,0,15,0,3) receipt(1520,3)
put(6,983,3,4,1) receipt(983)
put(7,925,1,0,0) items[7].q={isQuestItem=true} receipt(925)
put(8,100,0,4,0)
assert(ZFV.category(18082,0,2)=="vendor" and not ZFV.category(18082,0,1))
assert(ZFV.category(4338,0,4)=="hold")
C_Container.GetContainerNumFreeSlots=function(b) return b==0 and 3 or 5,b==0 and 0 or 32 end
put(9,121,0,15,0) receipt(121)
local free,rows,value=ZFV.space()
assert(free==3 and #rows==2 and rows[1].s==9 and rows[2].v==90 and value==150)
items[9].isLocked=true assert(#select(2,ZFV.space())==1)
items[9].isLocked=false items[9].q={isQuestItem=true} assert(#select(2,ZFV.space())==1)
items[9].q=nil items[9].stackCount=2 assert(#select(2,ZFV.space())==1)
items[9]=nil
data().openRun=8 assert(#select(2,ZFV.space())==0) data().openRun=7
print("Bag review, stack cost, provenance and exclusions passed")
SlashCmdList.ZFSOLOV("off") handler(nil,"MERCHANT_SHOW") assert(gold==100)
SlashCmdList.ZFSOLOV("on") IsShiftKeyDown=yes handler(nil,"MERCHANT_SHOW") assert(gold==100)
IsShiftKeyDown=no MerchantFrame.IsShown=no handler(nil,"MERCHANT_SHOW") assert(gold==100)
MerchantFrame.IsShown=yes handler(nil,"MERCHANT_SHOW")
assert(gold==100)
click("ZFSoloMerchant")
assert(gold==100)
click(-80)
click("Sell checked stacks")
assert(gold==190 and items[2] and not items[5])
click("ZFSoloMerchant")
items[2]=nil
handler(nil,"BAG_UPDATE_DELAYED")
click("Sell checked stacks")
assert(gold==190 and items[1] and not items[2] and not items[5] and items[3] and items[4] and items[6] and items[7] and items[8])
assert(#ZFSoloLog.zfVendor.sales==1)
print("Simulated vendor protections passed")
""")
L.execute("""function UnitClass() return "Druid","DRUID" end local m={}
local function stub() return setmetatable({handlers={}}, {__index=function(_,k) return m[k] or function() end end}) end
m.CreateMaskTexture=stub m.CreateTexture=stub m.CreateFontString=stub m.CreateLine=stub
function m:SetScript(k,f) self.handlers[k]=f end
function m:SetText(t) self.txt=t end function m:GetCenter() return 1200,800 end
function m:GetWidth() return 3400 end
function m:GetHeight() return 1440 end
function m:SetEndPoint(_,_,x,y) self.x=x self.y=y end
local ZFV={toggleDesk=function() end}
UIParent=stub()
CreateFrame=stub
function InCombatLockdown() return false end
function GetTime() return 100 end
function IsFalling() return false end
""" +p[p.index('local entrance={'):p.index('local function update(_,dt)')]+"""
DungeonNavData={[209]={terrain={{209802,0,0,1066.67},{209810,1066.67,1066.67,1066.67}}}} db={} live=true run={}
build()
for i=1,9 do stage(i) guide({x=1200,y=1800,err=1,age=.1,f=0}) end
panel.handlers.OnDragStart(panel) panel.handlers.OnDragStop(panel)
assert(db.zfCard)
resetLayout()
assert(not db.zfCard)
function InCombatLockdown() return true end
local enemy="Greater Healing Ward" local spell
function UnitName() return enemy end
function UnitExists(u) return u=="target" end
function UnitCanAttack()return true end
function UnitIsDeadOrGhost() return false end
function UnitCastingInfo() return spell end
function UnitPowerMax()return 100 end
function UnitPower()return 70 end
function UnitHealthMax()return 100 end
function UnitHealth()return 80 end
stage(1) encounter(1) assert(headline.txt=="Destroy the healing ward")
spell="Healing Wave" encounter(1) assert(headline.txt==spell)
spell=nil enemy=nil
panel.moonRoute=true
do
 local old=InCombatLockdown
 InCombatLockdown=function() return false end
 rare.cave({x=1793,y=1710,err=1,age=.1}) assert(panel.cavePull==true)
 InCombatLockdown=function() return true end
 rare.cave(nil) assert(panel.cavePull==true)
 InCombatLockdown=function() return false end
 rare.cave({x=1646,y=1711,err=1,age=.1}) assert(panel.cavePull==false)
 InCombatLockdown=old
end
do
 local oldRun,oldLive,oldDead,oldTime=run,live,UnitIsDeadOrGhost,time
 live=true run={} time=function() return 10 end
 for id,name in pairs(rare.names) do
  enemy=name rare.check() encounter(1)
  assert(rare.id==id and step==1 and run.rares[id].stage==1)
  assert(headline.txt:find(name) and note.txt:find(name))
 end
 enemy="Zerillis" rare.check()
 stage(4) assert(note.txt:find("seam"))
 stage(1)
 UnitIsDeadOrGhost=function() return true end
 rare.check() assert(not rare.id and run.rares[10082].dead)
 enemy=nil
 RARESCANNER_BUTTON={entityID=10082,IsShown=function() return true end}
 rare.check() assert(not rare.id)
 RARESCANNER_BUTTON.entityID=10081
 rare.check() assert(rare.id==10081 and rare.source=="Scanner")
 RARESCANNER_BUTTON=nil rare.check() assert(not rare.id and step==1)
 run,live,UnitIsDeadOrGhost,time=oldRun,oldLive,oldDead,oldTime
 print("Rare targets, scanner fallback, wall priority and corpse suppression passed")
end
stage(4) assert(note.txt:find("seam"))
stage(8) assert(note.txt:find("water"))
stage(1) enemy="Antu'sul" encounter(1) assert(panel.onAntu and detail.txt:find("Wrath"))
enemy="Greater Healing Ward" encounter(1) assert(headline.txt=="Destroy the healing ward")
panel.moonRoute=false enemy=nil stage(1) assert(note.txt==steps[1][3])
local units={target="Antu sul",nameplate1="Antu sul",nameplate2="Sul'lithuz Broodling",nameplate3="Sul'lithuz Broodling",nameplate4="dead",nameplate5="idle",nameplate6="other",nameplate7="Greater Healing Ward"}
function UnitExists(u)return units[u]~=nil end
function UnitName(u)return units[u] end
function UnitIsDeadOrGhost(u)return units[u]=="dead" end
function UnitIsUnit(a,b)return a=="nameplate1" and b=="target" end
function UnitAffectingCombat(u)return units[u]~="idle" end
function UnitThreatSituation(w,u) if units[u]~="other" then return 0 end end
local total,brood,unknown=packCount()
assert(total==3 and brood==2 and not unknown)
units.nameplate3="dead" assert(packCount()==2)
do
 local oldGroup,oldThreat,oldMatch=IsInGroup,UnitThreatSituation,UnitIsUnit
 IsInGroup=function()return false end
 UnitThreatSituation=function()error("unavailable")end
 UnitIsUnit=function()error("unavailable")end
 C_NamePlate={GetNamePlates=function()return {{namePlateUnitToken="nameplate1"},{UnitFrame={unit="nameplate2"}},{namePlateUnitToken="nameplate2"},{namePlateUnitToken="nameplate3"},{namePlateUnitToken="nameplate5"},{namePlateUnitToken="nameplate7"}}end}
 local n,b,estimated=packCount()
 assert(n==2 and b==1 and estimated)
 UnitDetailedThreatSituation=function()return false,0 end
 n,b,estimated=packCount() assert(n==2 and not estimated)
 IsInGroup,UnitThreatSituation,UnitIsUnit=oldGroup,oldThreat,oldMatch
 C_NamePlate=nil UnitDetailedThreatSituation=nil
end
units={target="Antu'sul",nameplate1="Greater Healing Ward"}
function UnitAffectingCombat(u) return u=="target" end
encounter(1) assert(headline.txt=="Destroy the healing ward")
assert(panel.wardSeen=="Greater Healing Ward" and not panel.wardSelected)
units.nameplate1="dead" encounter(1) assert(headline.txt~="Destroy the healing ward" and type(panel.wardSeen)~="string")
units={} print("Pack counts, target duplicate, unrelated enemy, ward, idle and corpses passed")
for i=1,9 do stage(i) encounter(1) if i~=4 then assert(headline.txt==focus[i][1]) end end
function InCombatLockdown() return false end
print("Tested ward alert, cast priority, route phases")\nfor pass=1,2 do db.zfWide=pass==2 for s,path in ipairs(paths) do stage(s) demo() for i=1,#path,2 do guide({x=path[i],y=path[i+1],err=.2,age=.1,f=0,at=100}) end end end
stage(4)
candidate={x=912,y=1662,f=0,err=1,at=98}
nextBtn.handlers.OnClick()
assert(step==5 and db.jump)
stage(4)
guide({x=914,y=1663,err=1,age=.1,f=0,at=100})
resetWall()
local actual=pos
local function point(x,y,face)
 return {x=x,y=y,z=5,f=face or 0,age=.05,err=.25,at=100,mount=true}
end
local here=point(950,1662)
pos=function()return here end
gateOrRetry()
recordApproach(point(938,1662))
recordApproach(point(926,1664))
here=point(912,1662)
capture()
assert(wall.markedPath and #wall.markedPath==8)
here.mount=true trackWall(here)
local flight=point(912,1656)
function IsFalling()return true end
trackWall(flight)
flight.mount=false trackWall(flight)
assert(wall.crossing and candidate.manual)
function IsFalling()return false end
guide(point(912,1650))
assert(nav.txt:find("Checking height"))
confirm()
here=point(910,1640)
nextBtn.handlers.OnClick()
assert(step==5 and db.jumpGate.x==950 and db.jumpApproach[7]==912)
guide(here) assert(nav.txt:find("opening"))
guide(point(950,1640)) assert(not wall.landing)
stage(4)
guide(point(974,1662)) assert(nav.txt:find("Gate"))
guide(point(950,1662)) assert(nav.txt:find("Saved path"))
guide(point(912,1662)) assert(wall.phase=="launch")
guide(point(914,1662,math.pi/2)) assert(nav.txt:find("Fwd 1.0") and nav.txt:find("Turn R 90"))
wall.crossing=true guide(point(910,1640))
gateOrRetry()
assert(not wall.crossing and not candidate and db.jump.x==912 and db.jumpApproach)
wall.track={950,1662} recordApproach(point(910,1662)) assert(not wall.track)
pos=actual
-- No calls to gate, capture, confirm or Landed throughout these flights.
do
 local clock,oldtime=100,GetTime
 function GetTime()return clock end
 local function sample(x,y,z,mount,falling,dt,age,err)
  clock=clock+(dt or .1)
  local v=point(x,y,0)
  v.at=clock v.z=z v.mount=mount v.age=age or 0 v.err=err or .2
  IsFalling=function()return falling end
  trackWall(v)
  return v
 end
 local function start()
  for y=1698,1662,-4 do sample(912,y,10,true,false) end
  sample(912,1658,11,true,true)
  sample(912,1654,12,false,true)
  assert(wall.crossing)
 end
 local function flat(z,mount)
  for i=1,6 do sample(912,1650,z,mount,false) end
 end
 db={} resetWall()
 start() flat(7,false)
 assert(step==4 and not wall.crossing and not db.jump)
 start() flat(10,false)
 assert(step==4 and not db.jump)
 sample(912,1650,10,true,false)
 assert(not wall.crossing)
 start() flat(nil,false)
 assert(step==4 and not db.jump)
 start() sample(912,1650,14,false,false,.9) flat(14,false)
 assert(step==4 and not db.jump)
 start() for i=1,6 do sample(912,1650,14,false,false,.1,.45,3) end
 assert(step==4 and not db.jump)
 start() sample(912,1650,14,false,false)
 for i=1,5 do sample(912,1650,14,false,false,.04,i*.04) end
 assert(step==4 and not db.jump)
 sample(912,1650,15,false,true)
 flat(14,false)
 assert(step==5 and run.stage==5 and db.jump.auto and db.jump.y==1662 and db.jumpLanding.z==14)
 local good,route=db.jump,db.jumpApproach
 assert(route and #route>=6 and route[#route]==1662)
 stage(4)
 guide(point(912,1694))
 assert(nav.txt:find("Saved path"))
 start() flat(5,false)
 assert(step==4 and db.jump==good and db.jumpApproach==route)
 start() guide(point(912,1653)) assert(nav.txt:find("Saved landing"))
 flat(14,false)
 assert(step==5)
 SlashCmdList.ZFSUNDOJUMP()
 assert(step==4 and db.jump==good and db.jumpApproach==route and not db.jumpBackup)
 stage(4)
 local manual=point(936,1660)
 db.jump=manual db.jumpApproach=nil
 start() flat(14,false)
 assert(step==5 and db.jump==manual)
 stage(4) db={} resetWall()
 start() sample(912,1650,16,false,false)
 function InCombatLockdown()return true end
 flat(16,false)
 function InCombatLockdown()return false end
 assert(step==4 and not db.jump)
 GetTime=oldtime
 print("Hands-free wall learning, failed jumps, replay, stale fixes and manual calibration passed")
end
print("Passed all 9 stages, gate replay, dismount, retry, turn and gap rejection")
""")
L.execute("""local now=0
function time() return now end
ZFSoloLog=nil
"""+p[p.index('local function data()'):p.index('local function zfMoney')]+"""
local d=data()
for i=1,5 do
 now=i*600 local r=newEntry(d,now,500)
 r.raw=100 r.last=now+10 r.vendor=35000
 assert(newEntry(d,now+20,600)==r)
 recordSale(r.id,200)
 assert(earned(r)==300)
 confirmReset(d,now+40) confirmReset(d,now+41)
end
local n,wait,resets=capacity()
assert(n==5 and wait==1200 and resets==5)
now=4200 assert(capacity()==4)
ZFSoloLog=nil now=5000
d=data()
newEntry(d,now,1000)
ForeverAIOCharDB={instances={entries={{id=209,t=1400},{id=209,t=1490},{id=209,t=3000},{id=33,t=4900}},current={id=209,counted=true,start=3000}}}
NaowhForever={InstanceTracker={HourEntries=function() return {{map=209,at=3002},{map=209,at=1493}} end}}
local n,w,r,left=capacity() assert(n==2 and w==90 and left==3)
now=5090 n,w,r,left=capacity() assert(n==1 and w==1510 and left==4)
now=6600 n,w,r,left=capacity() assert(n==0 and left==5)
print("Run resume, tracker merge, proceeds, reset deduplication and hourly expiry passed")
""")
L.execute("""local cls
function UnitClass()return cls,cls end
C_Spell={GetSpellInfo=function()return {spellID=1}end}
C_SpellBook={IsSpellKnown=function()return true end}
function UnitLevel() return 60 end
function UnitPowerMax()return 2000 end
local bag={[9240]=1,[13443]=2,[13444]=6,[14530]=4,[3928]=1,[9421]=1}
C_Item={GetItemCount=function(id,bank)return (bag[id] or 0)+(bank and (bag[-id] or 0) or 0) end,GetItemInfo=function(id)return 'Test',0,0,1,1,nil,nil,nil,nil,nil,id end}
for _,name in ipairs({"DRUID","HUNTER","PRIEST","SHAMAN","WARLOCK","ROGUE","PALADIN","WARRIOR","MAGE"}) do
cls=name ZFSoloLog={}
local opts
"""+p[p.rindex(' local class=select'):p.rindex(' local function read(hot)')]+"""
settings() assert(#heals>=2 and not choose())
assert(not malletRow())
bag[9240]=0 bag[-9240]=1
assert(malletRow().task=="Bring" and shoppingRows()[1].where=="Bank")
bag[-9240]=0 bag[9241]=1
assert(malletRow().task=="Finish" and malletRow().where=="Sacred")
bag[9241]=0 bag[-9241]=1
assert(malletRow().task=="Finish" and malletRow().where=="Bank")
bag[-9241]=0
C_QuestLog={IsQuestFlaggedCompleted=function(id)return id==2770 end}
assert(malletRow().task=="Obtain" and malletRow().quest:find("completed"))
C_QuestLog={IsOnQuest=function(id)return id==2770 end}
assert(malletRow().quest:find("active") and shortages()[1]:find("Mallet"))
C_QuestLog=nil bag[9240]=1 assert(not malletRow())
if name=="DRUID" then print("Mallet bag, bank, ingredient, quest and missing checks passed") end
opts.minimum={[13443]=5} assert(#shortages()==1 and shortages()[1]:find("2/5"))
assert(shoppingRows()[1].need==3 and shoppingRows()[1].id==13443) assert(not allowed(13443)) opts.minimum[13443]=2 assert(#shortages()==0)
opts.minimum[13443]=0 bag[13443]=0 assert(#shortages()==0) bag[13443]=2
opts.items[13443]=true assert(choose()==13443)
bag[13443]=0 assert(not choose()) bag[13443]=2
opts.items[13444]=true assert(choose()==13443)
opts.items[14530]=true opts.items[3928]=true opts.items[9421]=true
settings()
if name=="ROGUE" then assert(heals[opts.heal]=="Evasion" and heals[opts.rescue]=="Healing potion") end
if name=="WARLOCK" then assert(heals[opts.rescue]=="Healthstone") end
assert(validKey("`") and validKey("F6") and validKey("G") and not validKey("ESCAPE"))
assert(castAdvice(20,30,.9)=="Rescue now" and castAdvice(45,30,.5)=="Finish cast, then sustain")
assert(#guarded(attacks())<=255 and not guarded(attacks()):find("stopcasting"))
local saved=opts.mode
if name~="DRUID" then opts.mode=3 end
opts.ward=true
local body=guarded(attacks())
assert(body:find("channeling") and #body<=255)
assert(not body:find("/target ",1,true) and not body:find("/targetexact",1,true))
assert(body:find("[@mouseover,combat,harm,nodead]",1,true))
assert(body:find("[harm,nodead]",1,true))
if name=="DRUID" then
 assert(body:gsub(", ",","):find("Wrath,Starfire,Starfire",1,true))
 assert(not body:find("Rejuvenation") and pullMacro(1,flow,attacks()):find("Rejuvenation,null",1,true))
 local before=C_SpellBook.IsSpellKnown
 C_SpellBook.IsSpellKnown=function()return false end
 learned={Moonfire=true,Wrath=true}
 assert(attacks():find("Moonfire, Wrath",1,true))
 C_SpellBook.IsSpellKnown=before
end
local example
C_ClassTalents={GetActiveConfigID=function()return 1 end}
C_Traits={GetConfigInfo=function()return {treeIDs={1}}end,GetTreeNodes=function()return {1}end,
 GetNodeInfo=function()return {ranksPurchased=5,activeEntry={entryID=1}}end,
 GetEntryInfo=function()return {definitionID=example}end}
for j,id in ipairs({134384,134399,134370}) do
 example=id settings() assert(selected==trees[class][j] and detection=="talents")
end
C_Traits=nil
local all=C_SpellBook.IsSpellKnown
local groupID=1
C_SpecializationInfo={GetActiveSpecGroup=function()return groupID end}
for i,v in ipairs(plans[class]) do
 ZFSoloLog={fight={slots={[1]=i}}}
 learned={} settings()
 assert(selected==i and opts.mode==4 and compile(i,flow),v[1])
 assert(#guarded(attacks())<=255 and attacks():find("harm,nodead",1,true),v[1])
 if class=="DRUID" and i==2 then assert(not attacks():find("Insect Swarm") and not attacks():find("Starfire")) end
 pack=packSpell(i)
if pack then
 assert(packCue(5,0,false) and not packCue(1,0,false) and not packCue(5,2,true))
 assert(#guarded(packAction(pack))<=255)
 if name=="DRUID" and i==1 then
  assert(packCue(3,0,false) and not packCue(2,1,false))
  assert(packAction(pack)=="/cast [@player] Hurricane")
  flow.packAt=5 assert(not packCue(4,0,false) and packCue(5,0,false)) flow.packAt=nil
 end
else assert(not packCue(8,2,false)) end
if pack then assert(packCue(3,0,false) and not packCue(2,0,false)) end
 if name=="PRIEST" then assert(not attacks():find("Renew") and pullMacro(i,flow,attacks()):find("Renew,null",1,true)) end
 if name=="PALADIN" and i==2 then
  GetInventoryItemID=function()return 42 end
  C_Item.GetItemInfoInstant=function()return 42,nil,nil,"INVTYPE_WEAPON" end
  assert(not opener(i))
  C_Item.GetItemInfoInstant=function()return 42,nil,nil,"INVTYPE_SHIELD" end
  assert(opener(i)=="Holy Shield")
  GetInventoryItemID=nil
 end
 if (name=="DRUID" and i<=2) or (name=="PRIEST" and i==3) then
  local list={}
  local tick=10
  function GetTime()return tick end
  C_UnitAuras={GetAuraDataByIndex=function(unit,num,filter)
   assert(unit=="player" and filter=="HELPFUL|PLAYER")
   return list[num]
  end}
  local hotName=name=="DRUID" and "Rejuvenation" or "Renew"
  assert(not hotStatus() and recommend(opts.hp,100,hotStatus())==2)
  list[1]={name=hotName,sourceUnit="party1",expirationTime=30}
  assert(not hotStatus())
  list[2]={name=hotName,sourceUnit="player",expirationTime=15}
  local hot,seconds=hotStatus()
  assert(hot==hotName and seconds==5)
  assert(recommend(opts.crit+1,100,hot)==1 and recommend(opts.crit,100,hot)==3)
  if name=="DRUID" then
   list[3]={name="Regrowth",sourceUnit="player",expirationTime=18}
   tick=16 assert(hotStatus()=="Regrowth")
  end
  tick=18 assert(not hotStatus() and recommend(opts.hp,100,hotStatus())==2)
  assert(recommend(opts.hp+1,100,hotStatus())==1)
  tick=10 list[3]=nil
  issecretvalue=function(v)return v==hotName end
  assert(not hotStatus()) issecretvalue=nil
  C_UnitAuras.GetAuraDataByIndex=function()error("restricted")end
  assert(not hotStatus()) C_UnitAuras=nil
  print(name,v[1],"HoT overlap, expiry, source, rescue and restricted data passed")
 end
 local function button()
  return {SetAttribute=function(t,k,v)t[k]=v end,GetAttribute=function(t,k)return t[k] end}
 end
 local function phase(b,state)
  b["state-zfphase"]=state
  assert(loadstring("return function(self,newstate) "..b["_onstate-zfphase"].." end"))()(b,state)
 end
 function RegisterStateDriver(b,key,rule)
  assert(key=="zfphase" and rule=="[combat,noform,harm,nodead] unshifted; [combat,harm,nodead] fight; [combat] seek; [harm,nodead] pull; ready")
  phase(b,"pull")
 end
 local attackTile=button()
 local healTile=button()
 local rescueTile=button()
 healTile:SetAttribute("macrotext",guarded(recovery(heals[opts.heal],false)))
 rescueTile:SetAttribute("macrotext",guarded(recovery(heals[opts.rescue],true)))
 local sustain,emergency=healTile.macrotext,rescueTile.macrotext
 assert(recommend(opts.crit,0)==3 and recommend(opts.hp,0)==2)
 assert(recommend(opts.crit+1,100)==2 and recommend(opts.hp+1,100)==1)
 assert(#sustain<=255 and #emergency<=255)
 local dmg=attacks()
 local pull=pullMacro(i,flow,dmg)
 assert(not dmg:find("Rejuvenation") and not dmg:find("Power Word: Shield"))
 if name=="DRUID" then
  assert(pull:find("Rejuvenation,null",1,true))
  local shift=({"Moonkin Form","","Cat Form","Dire Bear Form"})[i]
  if shift~="" then assert(pull:find("Rejuvenation")<pull:find("!"..shift,1,true)) else assert(not pull:find("!Moonkin")) end
  if i<=2 then
   assert(sustain:find("/cancelform [form]",1,true) and sustain:find("[@player] "..v[6],1,true))
   assert(emergency:find("/cancelform [form]",1,true) and emergency:find("[@player] "..v[7],1,true))
  end
  assert(not recovery("Barkskin",false):find("cancelform"))
 elseif name=="PRIEST" then
  assert(pull:find("Renew,null",1,true)<pull:find("Power Word: Shield,null",1,true))
  if i==1 then assert(pull:find("Power Word: Shield",1,true)<pull:find("!Shadowform",1,true))
  else assert(not pull:find("!Shadowform",1,true)) end
  assert(emergency:find("/cancelaura Shadowform",1,true) and emergency:find("[@player] Flash Heal",1,true))
  assert(not recovery("Power Word: Shield",false):find("cancelaura"))
 end
 assert(not recovery("Healing potion",true):find("cancel"))
 for step=0,#prepSteps(i) do
  armAttack(attackTile,dmg,pull)
  phase(attackTile,"pull")
  assert(attackTile.macrotext==guarded(pull or dmg) and #attackTile.macrotext<=255)
  local progress=0
  for _,row in ipairs(prepSteps(i)) do
   if progress==step then break end
   assert(attackTile.macrotext:find(row.name,1,true))
   progress=progress+1
  end
  assert(progress==step)
  phase(attackTile,"fight")
  assert(attackTile.macrotext==guarded(dmg))
  if name=="DRUID" or name=="PRIEST" then
   for _,row in ipairs(prepSteps(i)) do assert(not attackTile.macrotext:find(row.name,1,true)) end
  end
  phase(attackTile,"unshifted")
  local form=({DRUID={[1]="Moonkin Form",[3]="Cat Form",[4]="Dire Bear Form"},PRIEST={"Shadowform"}})[name]
  local desired=form and form[i]
  if desired then
   assert(attackTile.macrotext==guarded("/cast [combat,noform,harm,nodead] !"..desired))
   assert(recommend(opts.hp,100)==2 and recommend(opts.crit,100)==3 and recommend(opts.hp+1,100)==1)
   flow.reform=false armAttack(attackTile,dmg,pull)
   assert(attackTile.macrotext==guarded(dmg))
   flow.reform=true armAttack(attackTile,dmg,pull)
   assert(attackTile.macrotext:find(desired,1,true))
  else assert(attackTile.macrotext==guarded(dmg)) end
  phase(attackTile,"fight") assert(attackTile.macrotext==guarded(dmg))
  assert(healTile.macrotext==sustain and rescueTile.macrotext==emergency)
  for _,s in ipairs({sustain,emergency,attackTile.macrotext}) do
   assert(s:find("/stopmacro [channeling]",1,true)==1 and not s:find("stopcasting"))
  end
 end
 armAttack(attackTile,dmg,nil) phase(attackTile,"pull")
 assert(attackTile.macrotext==guarded(dmg))
 RegisterStateDriver=nil
 armAttack(attackTile,dmg,pull)
 assert(attackTile.macrotext==guarded(dmg))
 local pool=allowedSpells()
 assert(#pool<=10 and #flow.steps<=8)
 local universe,seen={},{}
 for _,spell in ipairs(flow.steps) do if not seen[spell] then table.insert(universe,spell) seen[spell]=true end end
 for k=2,#profile do if not seen[profile[k]] then table.insert(universe,profile[k]) seen[profile[k]]=true end end
 C_SpellBook.IsSpellKnown=function()return false end
 for mask=0,2^#universe-1 do
  local book={["test passive"]=true}
  for j,s in ipairs(universe) do if math.floor(mask/2^(j-1))%2==1 then book[s]=true end end
  C_SpellBook.GetNumSpellBookSkillLines=function()return 1 end
  Enum={SpellBookSpellBank={Player=1}}
  C_SpellBook.GetSpellBookSkillLineInfo=function()return {itemIndexOffset=0,numSpellBookItems=1} end
  C_SpellBook.GetSpellBookItemInfo=function()return {spellID=42} end
  C_Spell.GetSpellName=function()return "test passive" end
  local oldRefresh=refreshBook
  refreshBook=function() learned=book end
  settings()
  refreshBook=oldRefresh
  local shift=returnForm(i) assert(not shift or book[shift])
  local a=preset(i)
  for _,s in ipairs(a.steps) do assert(book[s],s) end
  for _,s in ipairs({heals[opts.heal],heals[opts.rescue]}) do assert(book[s] or s=="Unavailable" or supply(s),s) end
  local macro=compile(i,a)
  for _,step in ipairs(prepSteps(i)) do assert(book[step.name],step.name) end
  if macro then
   local pull=pullMacro(i,a,macro)
   if opener(i) then assert(pull and #guarded(pull)<=255,v[1]) end
  end
  if macro then assert(#guarded(macro)<=255 and #a.steps>0) else assert(#a.steps==0,v[1]) end
  cases=(cases or 0)+1
 end
 C_SpellBook.GetNumSpellBookSkillLines=nil
 C_SpellBook.IsSpellKnown=all learned={}
 profilesTested=(profilesTested or 0)+1
end
ZFSoloLog={} settings()
for mode=1,3 do
 opts.mode=mode
 for _,ward in ipairs({false,true}) do
  opts.ward=ward
  local current=guarded(attacks())
  assert(#current<=255,name.." "..mode.." "..#current)
  assert(not current:find("/target ",1,true) and current:find("harm,nodead",1,true))
 end
end
opts.ward=false assert(not attacks():find("@mouseover",1,true))
opts.items[3928]=false settings() assert(action("Healing potion")=="/stopmacro")
end assert(profilesTested==28) print(profilesTested,cases,"spellbook subsets") print("Combat form return, opt-out, sustain, rescue, form safety and priority passed") print("Nine class profiles, cast cues, key validation and item allowlists passed")""")

layout=p[p.rindex('local hidden,watched='):]
assert 'EllesmereUIDMFrame' not in layout and 'QuestTracker' not in layout and 'ObjectiveTracker' not in layout
assert 'ZFSoloGuide:IsShown()' in layout and 'ForeverAIOInstTimer' in layout

assert 'SLASH_ZFSOLOSHOP1="/zfshop"' in p and 'SLASH_ZFSOLOMENU1="/zfsmenu"' in p
print("Standalone routing, supply deficit and command checks passed")
