from pathlib import Path
from lupa.lua51 import LuaRuntime
src=(Path(__file__).resolve().parents[1]/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
for cls in "DRUID MAGE HUNTER WARLOCK ROGUE PRIEST WARRIOR SHAMAN PALADIN".split():
    L=LuaRuntime()
    L.globals().cls=cls
    L.execute("""
local m={}
frames={}
function CreateFrame(kind,name,parent,template)
 assert(not template or not template:find("Secure"))
 local o=setmetatable({scripts={},events={},visible=true,parent=parent},{__index=function(_,k)
  if m[k] then return m[k] end
  if k:match("^Set") or k:match("^Register") or k=="EnableMouse" or k=="ClearAllPoints" or k=="AddMaskTexture" then return function() end end
 end})
 if name then _G[name]=o end
 frames[#frames+1]=o
 return o
end
function m:CreateTexture() return CreateFrame() end
m.CreateFontString=m.CreateTexture m.CreateMaskTexture=m.CreateTexture m.CreateLine=m.CreateTexture
function m:RegisterEvent(e)self.events[e]=true end
function m:HighlightText() self.selected=true end
function m:ClearFocus() self.focus=false end
function m:SetFocus() self.focus=true end
function m:SetText(s) self.text=s end
function m:HookScript(k,f)self.scripts[k]=f end
m.SetScript=m.HookScript
function m:Show()self.visible=true end
function m:Hide()self.visible=false end
function m:SetShown(v)self.visible=v end
function m:IsShown()return self.visible end
m.IsVisible=m.IsShown
function m:GetHeight()return self.screenHeight or 1080 end
function m:SetPoint(...) self.point={...} end
function m:StartMoving() self.drag=true end
function m:StopMovingOrSizing() self.drag=false end
function m:GetCenter() return 1440,540 end
function m:GetWidth()return 1920 end
function m:GetFrameLevel()return 1 end
function event(e,...)
 for _,o in ipairs(frames) do if o.events[e] then o.scripts.OnEvent(o,e,...) end end
end
function click(parent,s)
 for _,o in ipairs(frames) do if o.parent==parent and o.text==s and o.scripts.OnClick then o.scripts.OnClick(o) return end end
 error(s)
end
UIParent=CreateFrame() Minimap=CreateFrame()
UISpecialFrames={} SlashCmdList={}
function strtrim(s)return s end
function UnitClass()return cls,cls end
function GetInstanceInfo()return nil,nil,nil,nil,nil,nil,nil,1 end
function IsInInstance()return false end
function IsInGroup()return false end
function InCombatLockdown()return false end
function IsShiftKeyDown()return false end
function CStub()return 0 end\nC_Container={GetContainerNumSlots=CStub}\nfunction GetTime()return 100 end time=GetTime
function GetMoney()return 123 end
C_Timer={After=function(_,f)f()end}
C_Item={GetItemCount=function()return 0 end,GetItemInfo=function(id)return tostring(id)end,GetItemIconByID=function()return 1 end}
SoloGoldAtlasLog={fight={minimum={[3928]=3}},jump={x=1}}
""")
    L.execute(src)
    L.execute("""
StaticPopupDialogs={}
local notices=0
function StaticPopup_Show(key) assert(key=="SGA_NAV_MISSING") notices=notices+1 end
event("PLAYER_LOGIN") assert(notices==1 and StaticPopupDialogs.SGA_NAV_MISSING.text:find("DungeonNav"))
DungeonNavLocator={} DungeonNavData={[209]={}}
event("PLAYER_LOGIN") assert(notices==1)
event("PLAYER_ENTERING_WORLD")
assert(not SoloGoldAtlasLog.profile and not SoloGoldAtlasLog.healAt)
assert(SoloGoldAtlasLog.jump.x==1 and SoloGoldAtlasLog.minimum[3928]==3 and not SoloGoldAtlasLog.fight)
assert(SoloGoldAtlasShopping.visible and SoloGoldAtlasMinimapButton.visible)
assert(SLASH_SGA1=="/gdcfarm" and SLASH_SGA2=="/goldatlas")
local cmd=SlashCmdList.SGA
cmd("menu") assert(SoloGoldAtlasHub.visible)
do
local journal=SoloGoldAtlasHub
local rail
for _,f in ipairs(frames) do if f.text=="Farm Journal" then rail=f.parent end end
assert(journal.active==1)
local savedResets=SoloGoldAtlasLog.resets
SoloGoldAtlasLog.resets={time()-3300,time()-120}
journal.refresh()
local lights=journal.resetLights
assert(#lights==5 and lights[1].state=="soon" and lights[2].state=="spent" and lights[3].state=="ready")
SoloGoldAtlasLog.resets=savedResets journal.refresh()
click(rail,"Settings") assert(journal.active==4)
local fullChoice=false
for _,f in ipairs(frames) do
 if f.text=="Alerts off" then fullChoice=true end
 assert(f.text~="Full UI + DBM")
end
assert(fullChoice)
click(rail,"Supplies & loot") assert(journal.active==2)
click(rail,"Alert options")
local alertPage
for _,o in ipairs(frames) do if o.text=="Test & move alerts" then alertPage=o.parent end end
local msg=SoloGoldAtlasWarning
local sounds=0
function PlaySound()sounds=sounds+1 end
assert(not msg.visible and not SoloGoldAtlasLog.noticePulse)
click(alertPage,"Test & move alerts")
assert(msg.visible and msg.test and sounds==1)
msg.scripts.OnDragStart(msg) msg.scripts.OnDragStop(msg)
assert(SoloGoldAtlasLog.noticeX==.75 and SoloGoldAtlasLog.noticeY==.5)
click(alertPage,"Reset position")
assert(not msg.visible and not SoloGoldAtlasLog.noticeX)
click(alertPage,"Sound   •   On")
click(alertPage,"Red screen pulse   •   Off")
local clock=GetTime
GetTime=function()return 103 end
click(alertPage,"Test & move alerts")
assert(msg.visible and sounds==1 and SoloGoldAtlasLog.noticePulse)
GetTime=function()return 119 end
msg.scripts.OnUpdate(msg)
assert(not msg.visible)
GetTime=clock
click(alertPage,"Red screen pulse   •   On")
click(alertPage,"Sound   •   Off")
click(rail,"Earnings") assert(journal.active==3)
click(rail,"Farm Journal") assert(journal.active==1)
local history=SoloGoldAtlasLog.history
SoloGoldAtlasLog.history={{resetAt=10,stage=9,seconds=1800,raw=10000},{resetAt=12,stage=9,seconds=1800,sold=30000},{stage=9,seconds=5,raw=1000000}}
journal.refresh()
local found=false
for _,f in ipairs(frames) do if f.text=="4.0" then found=true end end
assert(found)
SoloGoldAtlasLog.history=history journal.refresh()
 click(SoloGoldAtlasHub,"Report a bug")
 local box
 for _,o in ipairs(frames) do if o.text=="https://github.com/majhealth/ZF-Solo-Farm/issues/new?template=bug_report.md" then box=o end end
 assert(box and box.selected and box.focus and box.parent.visible)
 box.scripts.OnEscapePressed()
 assert(not box.focus and not box.parent.visible)
 click(SoloGoldAtlasHub,"Report a bug")
 click(box.parent,"Done")
 assert(not box.parent.visible and not box.focus)
end
cmd("menu") assert(not SoloGoldAtlasHub.visible)
cmd("spec")
click(SoloGoldAtlasShopping,"Sale list")
assert(SoloGoldAtlasShopping.heading.text:find("Sale list"))
click(SoloGoldAtlasShopping,"Shopping")
cmd("sales") assert(SoloGoldAtlasShopping.heading.text:find("Sale list"))
click(SoloGoldAtlasShopping,"Drop history")
assert(SoloGoldAtlasShopping.heading.text:find("History"))
cmd("sales") assert(SoloGoldAtlasShopping.heading.text:find("Sale list"))
cmd("history") assert(SoloGoldAtlasShopping.heading.text:find("History"))
cmd("shop") assert(SoloGoldAtlasShopping.heading.text:find("Shopping"))
local state=SoloGoldAtlasLog
state.history={{id=12,seconds=1800,raw=10000,sold=10000}}
cmd("account 12 5000 15000 1800")
cmd("account 12 5000 15000 1800")
cmd("account 12 -1 12 1")
state.history[1].splits={[2]=300}
cmd("trim 12 400") cmd("trim 12 400") cmd("trim 12 1600") cmd("trim 13 30")
assert(state.history[1].excludedSeconds==400 and state.history[1].seconds==1800)
cmd("trim 12 0") assert(not state.history[1].excludedSeconds)
cmd("stats") assert(SoloGoldAtlasLedger.visible)
assert(SoloGoldAtlasLedger.head.text:find("3.00g",1,true) and SoloGoldAtlasLedger.head.text:find("3.0g/h",1,true))
assert(state.history[1].expenses==5000)
local link="|Hitem:100:0|h[Boots]|h"
state.zfVendor.archive={one={link=link,id=100,at=100,n=1}}
function GetInventoryItemLink(_,slot) if slot==8 then return link end end
cmd("history")
assert(SoloGoldAtlasShopping.heading.text:find("History"))
local row=SoloGoldAtlasShopping.rows[1]
assert(row.need.text=="Worn")
row.scripts.OnMouseUp(row,"RightButton")
assert(state.zfVendor.keep[100] and row.kept)
row.scripts.OnMouseUp(row,"RightButton")
assert(not state.zfVendor.keep[100])
cmd("shop")
local combat,group,map=false,false,1
function InCombatLockdown()return combat end
function IsInGroup()return group end
function GetInstanceInfo()return nil,nil,nil,nil,nil,nil,nil,map end
ForeverAIOInstTimer=CreateFrame()
ForeverDungeonRoutesMini=CreateFrame()
ForeverAIODungeonMiniMap=CreateFrame()
DBM={on=true,Disable=function(self,force)assert(force==false)self.on=false end,Enable=function(self)self.on=true end,IsEnabled=function(self)return self.on end}
SoloGoldAtlasGuide=CreateFrame()
cmd("clean") assert(DBM.on)
local journalOpen,jrun=true,{}
NaowhForever={Journal={Runs={Open=function()return jrun end,On=function()return true end,Inside=function()return true end},RunPanel={IsShown=function()return journalOpen end}}}
function NaowhForever_ToggleRunPanel() journalOpen=not journalOpen end
map=209 SoloGoldAtlasLayout() assert(DBM.on and journalOpen)
assert(ForeverAIOInstTimer.visible and ForeverDungeonRoutesMini.visible and ForeverAIODungeonMiniMap.visible)
combat=true
local signals={}
function UnitCanAttack(_,u)return u=="target" end
function UnitIsDeadOrGhost()return false end
function UnitName()return "Greater Healing Ward" end
ChatTypeInfo={RAID_WARNING={}} RaidWarningFrame={}
function SoloGoldAtlasWarning.label:SetText(msg)
 signals[#signals+1]=msg
 self.text=msg
end

event("UNIT_SPELLCAST_SUCCEEDED","target","cast",11899)
assert(#signals==1)
event("UNIT_SPELLCAST_START","target","cast",4971)
event("PLAYER_TARGET_CHANGED")
event("UNIT_SPELLCAST_SUCCEEDED","target","cast",11894)
event("UNIT_SPELLCAST_START","player","cast",12491)
assert(#signals==2 and signals[1]=="Destroy the healing ward")
local savedClock=GetTime
function GetTime() return 106 end
function UnitExists(u)return u=="nameplate1" end
function UnitCanAttack(_,u)return u=="nameplate1" end
function UnitIsDeadOrGhost()return true end
local function tick()
 for _,o in ipairs(frames) do
  if o.events.NAME_PLATE_UNIT_ADDED and o.scripts.OnUpdate then o.scripts.OnUpdate(o,1) end
 end
end
tick() assert(#signals==2)
function UnitIsDeadOrGhost()return false end
tick() tick() assert(#signals==3 and signals[3]==signals[1])
GetTime=savedClock
function UnitCanAttack(_,u)return u=="target" end
event("UNIT_SPELLCAST_START","target","cast",17843)
assert(#signals==4 and signals[4]=="Interrupt Flash Heal")
event("UNIT_SPELLCAST_START","target","cast",12491)
event("UNIT_SPELLCAST_SUCCEEDED","target","cast",11086)
assert(#signals==5 and signals[5]=="Interrupt Healing Wave")
assert(SoloGoldAtlasGuide.mechanic:find("Healing Wave"))
function UnitName()return "Ward of Zum'rah" end
function GetTime()return 125 end
function UnitCanAttack(_,u)return u=="nameplate1" end
tick() tick() assert(#signals==6 and signals[6]=="Destroy Ward of Zum'rah")
function UnitCanAttack(_,u)return u=="target" end
do
 local button=CreateFrame()
 EABButton6=button
 function button:GetEffectiveAlpha()return 1 end
 function button:GetAttribute()return 81 end
 function button:GetEffectiveScale()return 1 end
 UIParent.GetEffectiveScale=button.GetEffectiveScale
 local kit={DRUID=8983,MAGE=2139,ROGUE=1766,WARRIOR=6552,PRIEST=15487,WARLOCK=19647,HUNTER=34490,SHAMAN=8042,PALADIN=853}
 local id=kit[cls]
 local known,range,cd,immune=true,true,0,false
 function GetActionInfo(s)assert(s==81) if cls=="DRUID" then return "macro",id,"spell" end return "macro",3 end
 function GetMacroSpell(index)assert(index==3) return id end
 function IsSpellKnown(n)return known and n==id end
 function UnitExists()return true end
 C_Spell={GetSpellName=function(n)return "Test"..n end,GetSpellInfo=function()return nil end,IsSpellUsable=function()return true end,
 GetSpellCooldown=function()return {startTime=0,duration=cd} end,IsSpellInRange=function()return range end}
 function UnitCastingInfo()return "Healing Wave",nil,nil,124000,127000,nil,"guid",immune,12491 end
 local timer,outline
 for k,o in ipairs(frames) do
  if o.events.PLAYER_TARGET_CHANGED and not o.events.NAME_PLATE_UNIT_ADDED and o.scripts.OnUpdate then timer=o outline=frames[k-5] end
 end
 local function pulse()timer.scripts.OnUpdate(timer,.2) end
 known=false pulse() assert(#signals==6)
 known=true range=false pulse() assert(#signals==6)
 event("UNIT_SPELLCAST_START","target","cast",17843)
 assert(#signals==7 and signals[7]=="Flash Heal incoming" and not outline:IsShown())
 event("UNIT_SPELLCAST_SUCCEEDED","target","cast",11086)
 assert(#signals==7 and SoloGoldAtlasGuide.mechanic:find("Flash Heal incoming"))
 signals[7]=nil
 range=true cd=150 pulse() assert(#signals==6)
 cd=0 immune=true pulse() assert(#signals==6)
 immune=false
 local heal=UnitCastingInfo
 function UnitCastingInfo()return "Shadow Bolt",nil,nil,124000,127000,nil,"guid",false,12739 end
 pulse() assert(#signals==6 and not outline:IsShown())
 UnitCastingInfo=heal pulse() pulse()
 assert(#signals==7 and signals[7]:find("Test"..id) and outline:IsShown(),cls)
 assert(SoloGoldAtlasGuide.mechanic==signals[7] and SoloGoldAtlasGuide.mechanicUntil==127)
 if cls=="DRUID" then assert(signals[7]:find("Try control")) end
 event("UNIT_SPELLCAST_START","target","cast",12491)
 assert(#signals==7 and SoloGoldAtlasGuide.mechanic==signals[7])
 UnitCastingInfo=nil pulse() assert(not outline:IsShown() and not SoloGoldAtlasGuide.mechanicUntil)
 EABButton6=nil signals[7]=nil C_Spell=nil
end
combat=true group=true SoloGoldAtlasLayout()
event("UNIT_SPELLCAST_START","target","cast",12491)
assert(#signals==6)
GetTime=savedClock
SoloGoldAtlasLayout() assert(DBM.on and journalOpen)
combat=false event("PLAYER_REGEN_ENABLED") assert(DBM.on and journalOpen)
group=false DBM.on=false SoloGoldAtlasLayout() cmd("full") assert(not DBM.on)
DBM.on=true cmd("clean") assert(DBM.on and journalOpen)
event("PLAYER_LEAVING_WORLD") assert(DBM.on)
map=1 event("PLAYER_ENTERING_WORLD")
for i=1,1000 do SoloGoldAtlasLayout() end
assert(DBM.on)

local ledger=SoloGoldAtlasLedger
assert(ledger.point[5]==128)
ledger.scripts.OnDragStart(ledger)
assert(ledger.drag)
ledger.scripts.OnDragStop(ledger)
assert(not ledger.drag and state.ledgerPoint[1]==0.25)
cmd("stats") assert(not SoloGoldAtlasLedger.visible)
cmd("stats") assert(ledger.point[4]==480)
UIParent.screenHeight=720
cmd("resetui") assert(not state.ledgerPoint and ledger.point[5]==40)
UIParent.screenHeight=1080
cmd("stats")
cmd("supplies")
for _,s in ipairs({"Mana","Health","Stones","Next","Back","Bandages","Close"}) do click(SoloGoldAtlasTargets,s) end
cmd("shop") assert(not SoloGoldAtlasShopping.visible)
cmd("shop") assert(SoloGoldAtlasShopping.visible)
cmd("icon") assert(not SoloGoldAtlasMinimapButton.visible)
cmd("icon") assert(SoloGoldAtlasMinimapButton.visible)
event("PLAYER_REGEN_DISABLED") assert(not SoloGoldAtlasShopping.visible)
""")
print("Menu, pack targets, ledger, migration and shopping passed across nine classes")
