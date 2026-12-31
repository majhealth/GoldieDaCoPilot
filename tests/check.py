from pathlib import Path
from lupa.lua51 import LuaRuntime
p=(Path(__file__).resolve().parent.parent/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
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
SlashCmdList.SGAV("off") handler(nil,"MERCHANT_SHOW") assert(gold==100)
SlashCmdList.SGAV("on") IsShiftKeyDown=yes handler(nil,"MERCHANT_SHOW") assert(gold==100)
IsShiftKeyDown=no MerchantFrame.IsShown=no handler(nil,"MERCHANT_SHOW") assert(gold==100)
SlashCmdList.SGAV("review") MerchantFrame.IsShown=yes handler(nil,"MERCHANT_SHOW")
assert(gold==100)
click("SoloGoldAtlasMerchant")
assert(gold==100)
click(-80)
click("Sell checked stacks")
assert(gold==190 and items[2] and not items[5])
click("SoloGoldAtlasMerchant")
items[2]=nil
handler(nil,"BAG_UPDATE_DELAYED")
click("Sell checked stacks")
assert(gold==190 and items[1] and not items[2] and not items[5] and items[3] and items[4] and items[6] and items[7] and items[8])
assert(#SoloGoldAtlasLog.zfVendor.sales==1)
handler(nil,"MERCHANT_CLOSED")
SoloGoldAtlasLog.zfVendor.reviewOnly=nil
put(10,12470,3,4,1) receipt(12470)
EUI_CategoryManager.GetAssignment=function()return "Custom_99" end
assert(ZFV.category(12470,0,10)=="hold")
EUI_CategoryManager.GetAssignment=nilf
C_EquipmentSet={GetEquipmentSetIDs=function()return {1} end,GetItemIDs=function()return {12470} end}
assert(ZFV.category(12470,0,10)=="hold")
C_EquipmentSet=nil
assert(ZFV.category(12470,0,10)=="vendor")
put(11,155,0,15,0) receipt(155)
put(12,156,1,4,0) receipt(156)
local delayed
C_Timer.After=function(t,f) if t==1.8 then delayed=f else f() end end
handler(nil,"MERCHANT_SHOW") handler(nil,"MERCHANT_CLOSED") delayed()
assert(items[10] and items[11])
handler(nil,"MERCHANT_SHOW") items[11]=nil delayed()
assert(gold==220 and not items[10] and items[12] and items[6] and items[1] and items[3])
assert(#SoloGoldAtlasLog.zfVendor.sales==2)
handler(nil,"MERCHANT_CLOSED")
EUI_Bags=nil EUI_CategoryManager=nil
put(10,157,2,2,1) items[10].g="new10" receipt(157)
put(11,158,0,15,0) items[11].g="new11" receipt(158)
handler(nil,"MERCHANT_SHOW") delayed()
assert(gold==280 and not items[10] and not items[11] and items[12] and items[3])
print("Simulated vendor protections passed")
""")
L.execute("""function UnitClass() return "Druid","DRUID" end local m={}
local function stub() return setmetatable({handlers={}}, {__index=function(_,k) return m[k] or function() end end}) end
m.CreateMaskTexture=stub m.CreateTexture=stub m.CreateFontString=stub m.CreateLine=stub
function m:Hide() self.visible=false end function m:Show() self.visible=true end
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
function IsInGroup() return false end
local function tick() alerts.next=0 encounter() end
stage(1) tick() assert(alerts.title.txt=="Destroy the healing ward")
enemy="Sandfury Witch Doctor" spell="Flash Heal" tick() assert(alerts.title.txt=="Interrupt Flash Heal")
spell=nil enemy=nil
onCast(nil,"UNIT_SPELLCAST_SUCCEEDED","nameplate2",nil,8264)
tick() assert(alerts.title.txt=="Move out of the fire")
onCast(nil,"UNIT_SPELLCAST_SUCCEEDED","nameplate1",nil,11899)
tick() assert(alerts.title.txt=="Destroy the healing ward")
db.alerts=false tick() assert(not next(alerts.events))
db.alerts=true
local hidden={}
issecretvalue=function(v) return v==hidden end
C_Spell={GetSpellName=function(id) return hidden end}
onCast(nil,"UNIT_SPELLCAST_START","nameplate9",nil,hidden)
tick() assert(alerts.box.visible and alerts.text.txt==hidden and run.cues["Check the enemy cast bar"])
DBMWarning1Updater={IsShown=function() return true end}
tick() assert(not alerts.box.visible)
onCast(nil,"ENCOUNTER_START",595,"Antu'sul",1,5)
tick() assert(alerts.title.txt=="Group the broodlings")
alerts.opening=GetTime()-16
tick() assert(alerts.title.txt=="Check for healing wards")
alerts.opening=GetTime()-28
enemy="Antu'sul"
local oldHP=UnitHealth
local pct=76
function UnitHealth(u)if u=="player" then return 90 end return pct end
tick() assert(not alerts.checkpoint)
for i,v in ipairs({74,24,11}) do
 pct=v tick() assert(alerts.title.txt=="Check for servants" and alerts.checkpoint==i)
 alerts.events.servants=nil tick() assert(not alerts.events.servants)
end
enemy=nil UnitHealth=oldHP
C_SpecializationInfo={GetSpecialization=function()return 1 end,GetSpecializationInfo=function()return 105 end}
assert(detectBuild().name=="Restoration")
C_SpecializationInfo.GetSpecializationInfo=function()return 102 end
C_Spell.GetSpellInfo=function(name)return {spellID=name} end
IsPlayerSpell=function(id)return id=="Wrath" or id=="Starfire" end
buildInfo=detectBuild() routeNote()
assert(buildInfo.name=="Balance" and note.txt:find("Wrath") and note.txt:find("55%%"))
alerts.opening=GetTime()-34
tick() assert(alerts.title.txt=="Check health before the ward")
alerts.opening=GetTime()-42
tick() assert(alerts.title.txt=="Check for healing wards")
alerts.opening=GetTime()-28
enemy="Servant of Antu'sul"
tick() assert(alerts.title.txt=="Finish the servant")
local exists=UnitExists
function UnitExists(u) return u=="nameplate1" end
function UnitAffectingCombat()return true end
tick() assert(alerts.title.txt=="Switch to the servant")
enemy="Greater Healing Ward"
tick() assert(alerts.title.txt=="Switch to the healing ward")
function UnitHealth()return 55 end
tick() assert(alerts.title.txt=="Recover now")
function UnitHealth()return 35 end
tick() assert(alerts.title.txt=="Emergency")
function UnitHealth()return hidden end
tick() assert(alerts.title.txt=="Switch to the healing ward")
UnitExists=exists enemy=nil
onCast(nil,"CHAT_MSG_MONSTER_YELL",hidden)
tick() assert(alerts.title.txt=="Check for a servant")
alerts.events.servants=nil
do
 Enum={LuaCurveType={Step=1}}
 local pct=.45
 C_CurveUtil={CreateCurve=function()
  return {SetType=function()end,AddPoint=function(s,x,y)table.insert(s,{x,y})end}
 end}
 function m:SetAlpha(a)self.opacity=a end
 function UnitHealthPercent(u,_,curve)
  local a=0 for _,v in ipairs(curve) do if pct>=v[1] then a=v[2] end end return a
 end
 tick() assert(alerts.heal.frame.opacity==1 and alerts.rescue.frame.opacity==0)
 assert(run.lastPull.health=="curve submitted" and #run.lastPull.cues>0)
 pct=.35 tick() assert(alerts.heal.frame.opacity==0 and alerts.rescue.frame.opacity==1)
 pct=.56 tick() assert(alerts.heal.frame.opacity==0 and alerts.rescue.frame.opacity==0)
 pct=.55 tick() assert(alerts.heal.frame.opacity==1)
 function UnitExists(u) return u=="boss1" end
 pct=.74 tick() assert(alerts.add.frame.opacity==1 and alerts.final.frame.opacity==0)
 pct=.25 tick() assert(alerts.add.frame.opacity==0 and alerts.final.frame.opacity==1)
 pct=.12 tick() assert(alerts.final.frame.opacity==1)
 pct=0 tick() assert(alerts.final.frame.opacity==0)
 UnitExists=exists
 C_CurveUtil=nil UnitHealthPercent=nil
end
UnitHealth=oldHP C_SpecializationInfo=nil buildInfo=detectBuild()
alerts.opening=GetTime()-45
tick() assert(alerts.title.txt=="Check for healing wards")
onCast(nil,"ENCOUNTER_END",595,"Antu'sul",1,5,0)
assert(not alerts.completed and not alerts.box.visible)
onCast(nil,"ENCOUNTER_END",595,"Antu'sul",1,5,1)
assert(alerts.completed==1)
alerts.completed=nil DBMWarning1Updater=nil
onCast(nil,"ENCOUNTER_START",595,"Antu'sul",1,5)
alerts.opening=GetTime()-10
onCast(nil,"UNIT_SPELLCAST_SUCCEEDED","softenemy",nil,hidden)
tick() assert(alerts.spell.txt==hidden and alerts.title.txt=="Check for healing wards")
onCast(nil,"UNIT_SPELLCAST_SUCCEEDED","boss1",nil,11894)
tick() assert(alerts.title.txt=="Switch to the servant")
onCast(nil,"ENCOUNTER_END",595,"Antu'sul",1,5,0)
stage(2) onCast(nil,"ENCOUNTER_END",596,"Theka the Martyr",1,5,1)
assert(alerts.completed==2) alerts.completed=nil stage(1)
onCast(nil,"UNIT_SPELLCAST_STOP","nameplate9",nil,hidden)
tick() assert(not alerts.box.visible)
issecretvalue=nil
do
 local exists=UnitExists
 function UnitExists(u) return u=="nameplate2" or u=="nameplate4" end
 enemy="Sandfury Witch Doctor"
 alerts.pull=nil scout() tick()
 assert(alerts.doctors==2 and alerts.title.txt=="Focus the Witch Doctors")
 clearAlert() UnitExists=exists
end
local prev=UnitIsDeadOrGhost
UnitIsDeadOrGhost=function()return true end
enemy="Greater Healing Ward" tick() assert(not alerts.box.visible)
UnitIsDeadOrGhost=prev enemy=nil
do
 local oldRun,oldLive,oldDead,oldTime=run,live,UnitIsDeadOrGhost,time
 live=true run={} time=function() return 10 end
 for id,name in pairs(rare.names) do
  enemy=name rare.check() encounter(1)
  assert(rare.id==id and step==1 and run.rares[id].stage==1)
  assert(note.txt:find(name))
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
stage(8) assert(note.txt==steps[8][3])
stage(1) assert(note.txt==steps[1][3])
do
 local oldClass,oldHealth=UnitClass,UnitHealth
 local id,cls,points,form
 local expect={DRUID={102,103,105,104},HUNTER={253,254,255},MAGE={62,63,64},
 PALADIN={65,66,70},PRIEST={256,257,258},ROGUE={259,260,261},
 SHAMAN={262,263,264},WARLOCK={265,266,267},WARRIOR={71,72,73}}
 function UnitClass()return cls,cls end
 function GetShapeshiftFormID()return form end
 C_SpecializationInfo={GetSpecialization=function()return 1 end,GetSpecializationInfo=function()return id end}
 local total=0
 for c,ids in pairs(expect) do
  cls=c
  for i,n in ipairs(ids) do
   id=n
   IsPlayerSpell=function()return false end
   buildInfo=detectBuild()
   assert(buildInfo.name==builds[c][i][2] and buildInfo.source=="specialization")
   assert(not buildInfo.heal and not buildInfo.rescue and not buildInfo.interrupt)
   routeNote() assert(note.txt:find(buildInfo.tactic,1,true))
   IsPlayerSpell=function()return true end
   buildInfo=detectBuild()
   if id~=102 then assert(not buildInfo.tactic:find("Wrath")) end
   if id==104 then assert(buildInfo.ward=="Melee" and buildInfo.heal=="Frenzied Regeneration") end
   local cue
   for _,hp in ipairs({55,35}) do
    UnitHealth=function()return hp end
    alerts.sustain(function(v)cue=v end)
    assert(cue[1]==(hp==55 and 120 or 140))
   end
   print(c,buildInfo.name,"passed")
   total=total+1
  end
 end
 assert(total==28)
 C_ClassTalents={GetActiveConfigID=function()return 1 end}
 C_Traits={GetConfigInfo=function()return {treeIDs={7}} end,
 GetGroupDisplayInfoByTreeID=function()return {{groupID=10},{groupID=20},{groupID=30}} end,
 GetGroupCurrencyInfo=function()
  local r={} for i=3,1,-1 do table.insert(r,{traitNodeGroupID=i*10,currencyInfos={{spent=points[i]}}}) end return r
 end}
 id=0
 for c in pairs(expect) do
  cls=c
  for i=1,3 do points={1,1,1} points[i]=30 assert(detectBuild().name==builds[c][i][2]) end
 end
 cls="DRUID" points={10,10,0} assert(detectBuild().name=="General")
 points={0,30,1} form=5 assert(detectBuild().name=="Feral Tank")
 form=nil assert(detectBuild().name=="Feral")
 db.profile=3 assert(detectBuild().name=="Restoration") db.profile=nil
 points={31,0,0} assert(detectBuild().name=="Balance")
 points={0,0,31} assert(detectBuild().name=="Restoration")
 UnitClass,UnitHealth=oldClass,oldHealth
 C_Traits=nil C_ClassTalents=nil C_SpecializationInfo=nil GetShapeshiftFormID=nil
 buildInfo=detectBuild()
end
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
 SlashCmdList.SGAUNDOJUMP()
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
SoloGoldAtlasLog=nil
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
assert(n==5 and wait==1240 and resets==5)
now=3939 assert(slotTime(1,now)=="05:01")
now=3940 assert(slotTime(1,now)=="05:00")
now=4239 assert(capacity()==5 and slotTime(1,now)=="00:01")
now=4240 assert(capacity()==4 and slotTime(5,now)=="Ready")
SoloGoldAtlasLog=nil now=5000
d=data()
newEntry(d,now,1000)
ForeverAIOCharDB={instances={entries={{id=209,t=1400},{id=209,t=1490},{id=209,t=3000},{id=33,t=4900}},current={id=209,counted=true,start=3000}}}
NaowhForever={InstanceTracker={HourEntries=function() return {{map=209,at=3002},{map=209,at=1493}} end}}
local n,w,r,left=capacity() assert(n==0 and w==0 and left==5)
local first=d.history[1]
now=5090 assert(newEntry(d,now,1000)==first and capacity()==0)
now=9000 assert(newEntry(d,now,1000)==first and capacity()==0)
confirmReset(d,now)
assert(first.resetAt==now and capacity()==1)
assert(newEntry(d,now+5,1000)~=first and capacity()==1)
print("Run continuity, unrelated tracker entries, reset-only slots and rolling expiry passed")
""")

# Reload while carrying loot, followed by another wallet gain in combat.
L.execute(p[:p.index('local function confirmReset')] + """
local db={entries={},history={}}
local cash,count=3000,3
local live,run,baseline,delta=true
function time() return 102 end
function GetMoney() return cash end
function GetInventoryItemID()end
C_Container={GetContainerNumSlots=function(b)return b==0 and 1 or 0 end,
 GetContainerItemInfo=function()return {itemID=1,stackCount=count} end}
C_Item={GetItemInfo=function() return nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,125 end}
""" +p[p.index('local function inventory()'):p.index('local function summary(')] + """
local frame={SetScript=function()end}
local function enter()
""" +p[p.index('  run=newEntry(db,time()'):p.index('  frame:SetScript("OnUpdate",update)')] + """
end
enter() cash=3100 count=5 tally()
assert(run.raw==100 and run.vendor==250)
enter() tally()
assert(run.raw==100 and run.vendor==250 and #db.history==1)
cash=3250
local ev="PLAYER_MONEY"
local function inside()return true end
""" +p[p.index(' if ev=="PLAYER_MONEY"'):p.index(' elseif ev=="PLAYER_LEAVING_WORLD" then',p.index(' if ev=="PLAYER_MONEY"'))]+"""
end
assert(run.raw==250)
db.openRun=nil enter() tally()
assert(run.raw==0 and run.vendor==0)
""")

L.execute(p[p.index('local quiet={'):p.index('local function update(_,dt)')]+'''
local function mod(on)
 return {IsEnabled=function(s)return s.on end, on=on,Disable=function(s)s.on=false end,Enable=function(s)s.on=true end}
end
local a,b=mod(true),mod(false)
DBM=mod(true)
BigWigs=mod(true)
function BigWigs:GetBossModulesForInstanceID(id) assert(id==209) return {a,b} end
local show=true
local function yes() return true end
NaowhForever={Journal={RunPanel={IsShown=function()return show end},Runs={Open=function()return {start=9}end,Inside=yes,On=yes}},ToggleRunPanel=function() show=not show end}
quiet.apply(true) quiet.apply(true)
assert(not show and not DBM.on and not a.on and not b.on)
quiet.apply(false)
assert(show and DBM.on and a.on and not b.on)
DBM.on=false show=false
quiet.apply(true) quiet.apply(false)
assert(not show and not DBM.on)
DBM=nil BigWigs=nil NaowhForever=nil
quiet.apply(true) quiet.apply(false)
print("Quiet ZF suppression and restoration passed")
''')
