from pathlib import Path
from lupa.lua51 import LuaRuntime
src=(Path(__file__).resolve().parents[1]/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
assert all(x not in src for x in ("rare.layout", "GetMacroSpell(", "EABButton", "DBM:Disable"))
assert 'UnitClass(' not in src.split('-- Optional numeric reporting')[0]+src.split('-- Only the positioning preview')[1]
from itertools import product
for standalone,cls in product((True, False), "DRUID MAGE HUNTER WARLOCK ROGUE PRIEST WARRIOR SHAMAN PALADIN EMPTY MIXED".split()):
    L=LuaRuntime()
    L.globals().cls=cls
    L.globals().standalone=standalone
    L.execute("""
local m={}
frames={}
LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
LOOT_ITEM_SELF="You receive loot: %s."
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
function m:CreateTexture() return CreateFrame(nil,nil,self) end
function m:CreateLine(name,layer,...)
 assert(name==nil and select("#",...)==0,"expected unnamed line and draw layer")
 local line=CreateFrame(nil,nil,self) line.layer=layer line.order=0 return line
end
function m:SetDrawLayer(layer,order) self.layer=layer self.order=order end
function m:SetStartPoint(_,_,x,y) self.x1=x self.y1=-y end
function m:SetEndPoint(_,_,x,y) self.x2=x self.y2=-y end
function m:SetThickness(w) self.lineWeight=w end
function m:GetParent() return self.parent end
m.CreateFontString=m.CreateTexture m.CreateMaskTexture=m.CreateTexture
function m:RegisterEvent(e)self.events[e]=true end
function m:HighlightText() self.selected=true end
function m:ClearFocus() self.focus=false end
function m:SetFocus() self.focus=true end
function m:GetText()return self.text or "" end
function m:SetText(s) self.text=s end
function m:HookScript(k,f)self.scripts[k]=f end
m.SetScript=m.HookScript
function m:SetWidth(x) self.width=x end
function m:SetSize(w,h) self.width=w self.height=h end
function m:SetScale(v) self.scale=v end
function m:Show()self.visible=true end
function m:Hide()self.visible=false end
function m:SetShown(v)self.visible=v end
function m:IsShown()return self.visible end
m.IsVisible=m.IsShown
function m:GetHeight()return self.screenHeight or self.height or 1080 end
function m:SetPoint(...) self.point={...} end
function m:StartMoving() self.drag=true end
function m:StopMovingOrSizing() self.drag=false end
function m:GetCenter() return 1440,540 end
function m:GetWidth()return self.width or 1920 end
function m:GetFrameLevel()return 1 end
function event(e,...)
 for _,o in ipairs(frames) do if o.events[e] then o.scripts.OnEvent(o,e,...) end end
end
function click(parent,s)
 for _,o in ipairs(frames) do if o.parent==parent and (o.text==s or o.symbol==s) and o.scripts.OnClick then o.scripts.OnClick(o) return end end
 error(s)
end
-- Exercise complete and unusable native maps without depending on an addon.
tileCount=0
function m:GetTextureFileID() return self.file end
function m:SetTexture(file)
 if recovered or cls=="PRIEST" or cls=="DRUID" or (cls=="ROGUE" and file~=209811) then self.file=file end
 if type(file)=="number" and file>=91000001 and file<=91000012 then
  tileCount=tileCount+1
 end
end
if cls~="PALADIN" then
 C_Map={
  GetMapInfo=function(id)
   assert(id==219)
   if cls=="PRIEST" then return nil end
   return {name=cls=="MAGE" and "Other dungeon" or "Zul'Farrak"}
  end,
  GetMapArtLayerTextures=function(id,layer)
   assert(id==219 and layer==1)
   if cls=="ROGUE" then error("unavailable") end
   if cls=="SHAMAN" then return nil end
   local t={}
   for i=1,(cls=="HUNTER" and 11 or 12) do t[i]=91000000+i end
   if cls=="WARLOCK" then t[8]=0 end
   return t
  end
 }
end
UIParent=CreateFrame() Minimap=CreateFrame()
UISpecialFrames={} SlashCmdList={}
function strtrim(s)return s end
function UnitClass()return cls,cls end
function GetPrimaryTalentTree()return 2 end
function GetInstanceInfo()return nil,nil,nil,nil,nil,nil,nil,1 end
function IsInInstance()return false end
function IsInGroup()return false end
function InCombatLockdown()return false end
function IsShiftKeyDown()return false end
function GetInventoryItemID()return nil end function CStub()return 0 end\nC_Container={GetContainerNumSlots=CStub,GetContainerNumFreeSlots=CStub}\nfunction GetTime()return 100 end time=GetTime
function GetMoney()return 123 end
C_Timer={After=function(_,f)f()end}
C_Item={GetItemCount=function()return 0 end,GetItemInfo=function(id)return tostring(id)end,GetItemIconByID=function()return 1 end}
SoloGoldAtlasLog={fight={minimum={[3928]=3}},jump={x=1}}
""")
    if cls == "DRUID":
        L.execute("""C_AddOns={GetAddOnMetadata=function(addon,key)
 assert(addon=="SoloGoldAtlas" and key=="Version") return "0.2.0-beta.46"
end}""")
    else:
        L.execute("""function GetAddOnMetadata() return "0.2.0-beta.46" end""")
    L.execute(src + "\n_testAtlas=ZFV")
    if cls in ("EMPTY", "MIXED"):
        L.execute("""
GetAddOnMetadata=function()return "1.0.0" end
StaticPopupDialogs={}
local a=_testAtlas
local selected
if cls=="MIXED" then
 for _,id in ipairs({"Zul'Farrak/Boss loop","Dire Maul North/Tribute with inner-door bypass",
  "Dire Maul North/Mol'dar key and reduced tribute","Dire Maul East/Lasher packs",
  "Dire Maul East/Lasher packs with Herbalism","Maraudon/Princess loop","Lower Blackrock Spire/Two bosses",
  "Maraudon/Three bosses and herbs","Lower Blackrock Spire/Three-boss proposal"}) do
  a.listings[id]="approved"
  if not a.methods[id].profile then
   a.register(-8,id,{{1}},{{1}},"vendor")
   a.methods[id].profile.openJournal=function(h,r,origin) assert(origin==8) selected=r.farm.id end
  end
 end
end
event("PLAYER_LOGIN") event("PLAYER_ENTERING_WORLD") SlashCmdList.SGA("menu")
local h=SoloGoldAtlasHub local cards=h.farmCards local directory=cards[1].parent
local function search(text)
 local e=h.filters.query e:SetText(text) e.scripts.OnTextChanged(e)
end
if cls=="EMPTY" then
 local notice=false
 for _,o in ipairs(frames) do if o.parent==directory and o.text=="No approved farms in this build." then notice=o.visible end end
 assert(notice)
else
 assert(cards[6].visible)
 click(directory,"Next") assert(cards[1].visible and cards[3].visible and not cards[4].row)
 local id=cards[1].row.farm.id
 cards[1].scripts.OnClick(cards[1]) assert(selected==id and h.active==8)
 h.refresh() assert(cards[1].row.farm.id==id)
 click(directory,"Previous") assert(cards[6].visible)
 click(directory,"Next") search("Dire Maul North")
 assert(cards[1].row[2]=="Spare the guard" and cards[2].row[2]=="Take the key" and not cards[3].visible)
 local bypass,key=cards[1].row,cards[2].row
 assert(bypass.avg==66 and bypass.lo==66 and bypass.hi==66)
 assert(math.abs(key.avg-54.6527)<.001 and key.lo==key.avg and key.hi==key.avg)
 search("Maraudon")
 local short,long=cards[1].row,cards[2].row
 assert(short.lo==14 and short.hi==17.5 and short.avg==17.5)
 assert(long.avg==40.75 and long.lo==long.avg and long.hi==long.avg)
 search("Lower Blackrock Spire")
 assert(cards[1].row.lo==14.76 and cards[1].row.hi==18.46)
 assert(not cards[2].row.avg and cards[2].status.text=="Awaiting data")
 local minimum=h.filters.low minimum:SetText("1") minimum.scripts.OnTextChanged(minimum)
 assert(cards[1].visible and not cards[2].row)
 search("zzzz")
end
for _,b in ipairs(cards) do assert(not b.visible and not b.row) end
""")
        continue
    L.execute("""
StaticPopupDialogs={}
local notices=0
function StaticPopup_Show(key) assert(key=="SGA_NAV_MISSING") notices=notices+1 end
event("PLAYER_LOGIN") assert(notices==0)
assert(not StaticPopupDialogs.SGA_NAV_MISSING)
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
assert(journal.active==8)
for _,b in ipairs(frames) do
 if b.text=="Previous step" or b.text=="Select farm" then assert(not b.parent.visible,"detail overlay on first open") end
end
do
 local old=_testAtlas.activeGuide
 cmd("felwood")
 local w=GoldieFelwood
 assert(w.visible and w.direction.text:find("Travel"))
 local x,y=.496,.23
 local pin=nil
 C_Map={GetBestMapForUnit=function()return 1448 end,GetPlayerMapPosition=function()return {GetXY=function()return x,y end}end,SetUserWaypoint=function(p)pin=p end}
 UiMapPoint={CreateFromCoordinates=function(m,a,b)return {m,a,b} end}
 w.scripts.OnUpdate(w,1)
 assert(w.destination.text:find("West bank"),w.destination.text)
 click(w,"Set waypoint") assert(pin[1]==1448 and math.abs(pin[2]-.4834)<.001)
 click(w,"Next spot") assert(w.destination.text:find("Southwest"))
 click(w,"Back") assert(w.destination.text:find("West bank"))
 click(w,"close") assert(not w.visible and not SoloGoldAtlasLog.felwoodActive and old==_testAtlas.activeGuide)
 C_Map=nil UiMapPoint=nil
end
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
local function pageOf(label)
 for _,v in ipairs(frames) do if v.text==label and v.scripts.OnClick then return v.parent end end
 error(label)
end
local communityPage=pageOf("Sharing off")
assert(not communityPage:IsShown(), "Community fields visible on startup")
click(rail,"Community Upload") assert(journal.active==10 and communityPage:IsShown())
local function reportAccess()
 click(rail,"Report a bug")
 local report=pageOf("Done")
 assert(report.visible)
 click(report,"Done")
 assert(not report.visible)
end
reportAccess()
click(communityPage,"Sharing off") assert(SoloGoldAtlasLog.shareRuns)
reportAccess()
click(rail,"Community Upload") assert(journal.active==10)
do
 local d=SoloGoldAtlasLog
 local old,form=d.history,_testAtlas.formURL
 local link,batch
 for _,box in ipairs(frames) do
  if box.parent==communityPage and box.scripts.OnMouseUp and box.original then
   if box.original=="Form unavailable during testing" then link=box else batch=box end
  end
 end
 assert(link and batch and not link.ready and not batch.ready)
 local function receipt(key)
  return {id=key,method="Zul'Farrak/Boss loop",routeVersion=1,stage=9,seconds=700,resetAt=100,
   share={key=key,class=1,spec=2},raw=1000,
   killed={[8127]=true,[7272]=true,[7271]=true,[7797]=true,[7267]=true,[7795]=true,[7273]=true}}
 end
 local a,b=receipt(11000000000001),receipt(11000000000002)
 d.history={a,b}
 click(rail,"Community Upload")
 assert(not link.ready and batch.ready and batch.text==_testAtlas.shareText(d))
 _testAtlas.formURL="https://example.invalid/fixture"
 click(rail,"Community Upload")
 local export,n=_testAtlas.shareText(d)
 assert(n==2 and link.ready and batch.ready and batch.text==export and export:find(";"))
 for _,box in ipairs({link,batch,batch}) do
  box.selected=false
  box.scripts.OnMouseUp(box)
  assert(box.selected and box.focus and box.text==box.original)
  box:SetText("changed")
  box.scripts.OnTextChanged(box,true)
  assert(box.text==box.original)
  box.scripts.OnEscapePressed(box)
  assert(not box.focus and batch.text==export and link.text==_testAtlas.formURL)
 end
 click(communityPage,"Clear pending data")
 assert(d.shareRuns and not a.share and not b.share and not batch.ready and batch.text~=export)
 assert(d.history[1]==a and a.raw==1000 and d.history[2]==b)
 d.history[3]=receipt(11000000000003)
 click(rail,"Community Upload")
 assert(batch.ready)
 batch.scripts.OnMouseUp(batch)
 click(communityPage,"Sharing on")
 assert(not d.shareRuns and not link.ready and not batch.ready and not batch.focus)
 assert(not d.history[3].share and #d.history==3 and d.history[3].seconds==700)
 click(communityPage,"Sharing off")
 assert(not batch.ready and link.ready and _testAtlas.shareText(d)=="")
 d.history,_testAtlas.formURL=old,form
end
click(communityPage,"Sharing on") assert(not SoloGoldAtlasLog.shareRuns)
click(rail,"Settings")
local farm,supply,stats,prefs=pageOf("Check supplies"),pageOf("Shopping list"),pageOf("Run ledger"),pageOf("Automatic")
for _,v in ipairs(frames) do
 if v.parent==prefs then assert(v.text~="Wall jump" and v.text~="Pack targets") end
end
do
local cards=journal.farmCards
click(rail,"Farm Journal")
local directory=cards[1].parent
assert(journal.active==8 and cards[1].row[1]=="Zul'Farrak" and cards[2].row.world)
for _,b in ipairs(frames) do assert(b.text~="Dungeon list") end
do
 local a=_testAtlas
 assert(#a.browserEntries("1.0.0")==0 and #a.browserEntries(nil)==0)
 local original=a.listings
 local bypass="Dire Maul North/Tribute with inner-door bypass"
 local key="Dire Maul North/Mol'dar key and reduced tribute"
 local zf="Zul'Farrak/Boss loop"
 a.listings={[zf]="approved",[bypass]="excluded",[key]="approved"}
 local stable=a.browserEntries("1.0.0")
 assert(#stable==1 and stable[1].farm.id==zf)
 for _,r in ipairs(a.browserEntries("0.2.0-beta.46")) do assert(r.farm.id~=bypass) end
 a.register(-8,key,{{1}},{{1}},"vendor")
 assert(#a.browserEntries("1.0.0")==1,"missing map handler must not open ZF")
 a.methods[key].profile.openJournal=function() end
 stable=a.browserEntries("1.0.0")
 assert(#stable==2 and stable[2].farm.id==key and stable[2][2]=="Take the key")
 a.methods[key].profile=nil a.profiles[-8]=nil a.listings=original
end
local function set(k,v)
 local e=journal.filters[k] e:SetText(v) e.scripts.OnTextChanged(e)
end
set("query","IRONtree") assert(cards[1].row.world and not cards[2].visible)
set("query","Caster route")
assert(cards[1].row and cards[1].row.farm.id=="Dire Maul East/Caster route" and not cards[2].visible)
assert(cards[1].status.text=="Awaiting data" and not cards[1].row.avg)
set("query","Bosses + satyrs") assert(cards[1].row and cards[1].row.preview and not cards[2].visible)
set("query","Lasher packs") assert(cards[1].row and cards[2].row and not cards[3].visible)
set("query","IRONtree")
set("low","99") assert(not cards[1].visible)
click(directory,"Reset") set("high","40") assert(cards[1].row.world)
click(directory,"Reset")
local menus=journal.farmMenus
local function toggle(k)
 local m=menus[k]
 m.trigger.scripts.OnClick(m.trigger)
 return m.popup
end
local function check(k,label)
 local row=menus[k].rows[label]
 assert(menus[k].popup.visible and row)
 row.scripts.OnClick(row)
end
local types=toggle("kind")
check("kind","Open world") assert(cards[1].row.world and not cards[2].visible)
check("kind","Dungeon") assert(cards[2].visible and types.visible)
assert(menus.kind.rows.Dungeon.check.visible and menus.kind.rows["Open world"].check.visible)
click(types,"Close") assert(not types.visible)
local zones=toggle("zone")
check("zone","Tanaris") check("zone","Felwood")
assert(cards[2].visible and not cards[3].visible)
check("zone","Tanaris") assert(cards[1].row.world and not cards[2].visible)
local lands=toggle("land") assert(not zones.visible)
if cls=="DRUID" then
 check("land","Eastern Kingdoms") assert(not cards[1].visible)
 check("land","Kalimdor") assert(cards[1].row.world)
 check("land","Kalimdor") assert(not cards[1].visible)
 toggle("zone") click(zones,"Clear") assert(cards[1].row[1]=="Lower Blackrock Spire")
else
 check("land","Kalimdor") assert(cards[1].row.world)
end
click(directory,"Reset")
for _,m in pairs(menus) do assert(not m.popup.visible and next(m.checked)==nil) end
for _,label in ipairs({"Top GPH","Low GPH","Name","Default"}) do
 toggle("sort") check("sort",label) assert(not menus.sort.popup.visible)
 for i=2,6 do
  local a,b=cards[i-1].row,cards[i].row
  if b then
   if label=="Name" then assert(a.farm.id<b.farm.id)
   elseif label=="Low GPH" then assert(not b.avg or a.avg and a.avg<=b.avg)
   elseif label=="Top GPH" then assert(not b.avg or a.avg and a.avg>=b.avg) end
  end
 end
end
local function open(i) local b=cards[i] b.scripts.OnClick(b) end
open(2)
local detail=pageOf("Next step")
assert(journal.active==11 and not SoloGoldAtlasLog.plannedFarm)
IsSpellKnown=function(id)return id==18960 end
click(detail,"Select farm")
assert(SoloGoldAtlasLog.plannedFarm=="felwood" and GoldieFelwood.visible)
assert(GoldieFelwood.direction.text=="Teleport to Moonglade")
IsSpellKnown=nil
local zone=1450
C_Map={GetBestMapForUnit=function()return zone end,GetPlayerMapPosition=function()return {GetXY=function()return .51,.29 end}end}
local w=GoldieFelwood
w.scripts.OnUpdate(w,1)
assert(w.direction.text:find("Head S$") and w.detail.text:find("Talonbranch") and w.destination.text:find("47.9"))
do
 local old,oldPoint=UnitFactionGroup,UiMapPoint
 local dest
 UiMapPoint={CreateFromCoordinates=function(...)return {...}end}
 C_Map.SetUserWaypoint=function(p)dest=p end
 click(w,"Set waypoint") assert(dest[1]==1450 and math.abs(dest[2]-.479)<.001)
 UnitFactionGroup=function()return "Horde" end
 click(w,"Set waypoint") assert(math.abs(dest[2]-.322)<.001 and w.detail.text:find("Bloodvenom"))
 UnitFactionGroup=old
 local position,taxi=C_Map.GetPlayerMapPosition,UnitOnTaxi
 local function visit(z,x,y)
  zone=z
  C_Map.GetPlayerMapPosition=function()return {GetXY=function()return x,y end}end
  w.scripts.OnUpdate(w,1)
 end
 visit(1450,.479,.671)
 assert(w.direction.text=="Fly to Talonbranch Glade" and not w.nextSpot.visible)
 UnitOnTaxi=function()return true end
 visit(1448,.50,.23)
 assert(w.direction.text=="Flight in progress" and not w.total.text:find("in bags"))
 UnitOnTaxi=taxi
 visit(1448,.625,.242)
 click(w,"Set waypoint")
 assert(dest[1]==1448 and w.nextSpot.visible and w.direction.text:find("Head W") and w.destination.text:find("East bank"),w.direction.text)
 assert(not w.total.text:find("in bags"))
 visit(1448,.54,.2342)
 assert(not w.total.text:find("in bags"),w.total.text)
 do
  local old=UnitIsDeadOrGhost
  UnitIsDeadOrGhost=function()return true end
  visit(1448,.514,.2342)
  assert(not w.total.text:find("in bags") and w.direction.text=="Return to your body")
  UnitIsDeadOrGhost=old
 end
 visit(1448,.514,.2342)
 assert(w.total.text:find("in bags"),w.total.text)
 do
  local money,info,get,clock=GetMoney,C_Item.GetItemInfo,C_Item.GetItemCount,time
  local start=time()
  time=function()return start+120 end
  GetMoney=function()return 5123 end
  C_Item.GetItemCount=function(id)return id==7080 and 1 or 5 end
  C_Item.GetItemInfo=function()return "Loot",nil,nil,nil,nil,nil,nil,nil,nil,nil,100 end
  local function loot(msg) w.scripts.OnEvent(w,"CHAT_MSG_LOOT",msg) end
  loot("You receive loot: |Hitem:7080|h[Essence]|h.")
  loot("You receive loot: |Hitem:7079|h[Globe]|hx3.")
  loot("Other receives loot: |Hitem:7079|h[Globe]|h.")
  visit(1448,.514,.2342)
  assert(w.earn.text=="Wallet +0.50g    Loot 2.88g",w.earn.text)
  assert(w.help.text:find("101.4 GPH"),w.help.text)
  GetMoney,C_Item.GetItemInfo,C_Item.GetItemCount,time=money,info,get,clock
 end
 for _,event in ipairs({"MAIL_SHOW","AUCTION_HOUSE_SHOW"}) do
  visit(1446,.51,.30)
  w.scripts.OnEvent(w,event)
  visit(1446,.51,.30)
  assert(w.destination.text and not w.earn.text:find("Wallet"))
  visit(1448,.514,.2342)
 end
 local guid,dead=UnitGUID,UnitIsDeadOrGhost
 UnitGUID=function(u) return u=="mouseover" and "Creature-0-1-2-3-7132-ABC" or "Creature-0-1-2-3-71320-ABC" end
 UnitIsDeadOrGhost=function()return false end
 visit(1448,.514,.2342) assert(w.detail.text:find("Toxic Horror spotted"))
 local before=w.destination.text
 UnitIsDeadOrGhost=function(u)return u=="player" end
 visit(1448,.496,.230)
 assert(w.destination.text==before and w.direction.text=="Return to your body" and w.earn.text:find("Wallet") and not w.detail.text:find("spotted"))
 UnitIsDeadOrGhost=function(u)return u=="mouseover" end
 visit(1448,.514,.2342) assert(not w.detail.text:find("spotted"))
 UnitGUID,UnitIsDeadOrGhost=guid,dead
 C_Map.GetUserWaypoint=function()return {uiMapID=dest[1],position={GetXY=function()return dest[2],dest[3] end}} end
 local banks={{.5106,.2342,"East bank"},{.496,.23,"North bank"},{.4834,.2434,"West bank"},
              {.4909,.2656,"Southwest shallows"},{.50,.271,"South bank"},{.5077,.2703,"Southeast bank"}}
 for i,bank in ipairs(banks) do
  local nextBank=banks[i%#banks+1]
  if i==3 then dest={1448,.45,.45} end
  visit(1448,bank[1],bank[2])
  if i==3 then assert(dest[2]==.45) else assert(math.abs(dest[2]-nextBank[1])<.00001) end
  assert(w.destination.text:find(nextBank[3]),w.destination.text)
  assert(w.total.text:find("in bags"),w.total.text)
  click(w,"Set waypoint")
  assert(dest[1]==1448 and math.abs(dest[2]-nextBank[1])<.00001 and math.abs(dest[3]-nextBank[2])<.00001,nextBank[3])
 end
 visit(1448,.5106,.2342)
 assert(w.destination.text:find('North bank'))
 visit(1448,.480,.240)
 assert(w.destination.text:find("West bank"),w.destination.text)
 click(w,"Back")
 visit(1448,.480,.240)
 assert(w.destination.text:find("North bank"),w.destination.text)
 C_Map.GetUserWaypoint=nil
 -- Restart at a different approach so the previous circuit cannot choose the first bank.
 click(w,"close")
 C_Map.GetPlayerMapPosition,UiMapPoint=position,oldPoint
 cmd("felwood")
end
zone=1448
w.scripts.OnUpdate(w,1)
assert(w.destination.text:find("Southeast") and w.direction.text:find("Head N"),w.destination.text)
do
 C_Map.GetPlayerMapPosition=function()return {GetXY=function()return .473,.253 end}end
 w.scripts.OnUpdate(w,1)
 local clock,get,info,money=time,C_Item.GetItemCount,C_Item.GetItemInfo,GetMoney
 local now=time()
 local original,away=UnitIsAFK,true
 UnitIsAFK=function()return away end
 time=function() return now+600 end
 w.scripts.OnEvent(w,"PLAYER_FLAGS_CHANGED","player")
 time=function() return now+1500 end
 w.scripts.OnUpdate(w,1)
 assert(w.total.text:find("10:00") and w.help.text:find("AFK"))
 away=false
 w.scripts.OnEvent(w,"PLAYER_FLAGS_CHANGED","player")
 time=function() return now+1515 end
 UnitIsAFK=original
 GetMoney=function() return 5123 end
 C_Item.GetItemCount=function(id)return id==7080 and 2 or 10 end
 C_Item.GetItemInfo=function()return "Water",nil,nil,nil,nil,nil,nil,nil,nil,nil,132 end
 local log=SoloGoldAtlasLog
 local prev,sample=log.waterHistory,log.waterSample
 log.waterHistory,log.waterSample=nil,nil
 w.scripts.OnEvent(w,"CHAT_MSG_LOOT","You receive loot: |Hitem:4791|h[Water]|hx4.")
 w.scripts.OnEvent(w,"PLAYER_LOGOUT")
 w.scripts.OnEvent(w,"PLAYER_LOGOUT")
 assert(#log.waterHistory==1)
 local r=log.waterHistory[1]
 assert(r.elapsed==1515 and r.seconds==615)
 assert(r.items[4791]==4 and r.vendor==528 and r.cash==5000 and r.units==2)
 assert(log.waterSample.otherCopper==5528 and log.waterSample.units==2)
 -- Start paused with existing stock, resume briefly, then save while away.
 local afk=UnitIsAFK
 away=true
 UnitIsAFK=function()return away end
 w.scripts.OnUpdate(w,1)
 assert(w.help.text:find("AFK") and w.total.text:find("0:00"))
 local t=now+1515
 time=function()return t+10 end
 away=false
 w.scripts.OnEvent(w,"PLAYER_FLAGS_CHANGED","player")
 time=function()return t+25 end
 away=true
 w.scripts.OnEvent(w,"PLAYER_FLAGS_CHANGED","player")
 time=function()return t+33 end
 w.scripts.OnUpdate(w,1)
 assert(w.total.text:find("0:15") and w.help.text:find("AFK"))
 w.scripts.OnEvent(w,"PLAYER_LOGOUT")
 local short=log.waterHistory[1]
 assert(short.seconds==15 and short.elapsed==33 and short.cash==0 and short.units==0 and short.vendor==0)
 assert(#log.waterHistory==2 and log.waterSample.seconds==615 and log.waterSample.units==2)
 w.scripts.OnUpdate(w,1)
 time=function()return t+1233 end
 w.scripts.OnEvent(w,"PLAYER_LOGOUT")
 assert(#log.waterHistory==2 and log.waterSample.seconds==615 and log.waterSample.units==2)
 time=function()return t+33 end
 UnitIsAFK=afk
 -- Mixed inventory: nine old waters, four acquired, three sold, one retained.
 local slots,slotInfo=C_Container.GetContainerNumSlots,C_Container.GetContainerItemInfo
 C_Container.GetContainerNumSlots=function(bag)return bag==0 and 1 or 0 end
 C_Container.GetContainerItemInfo=function()return {itemID=4791,stackCount=9}end
 local qty,wallet=9,5123
 GetMoney=function()return wallet end
 C_Item.GetItemCount=function(id)return id==7080 and 2 or qty end
 w.scripts.OnUpdate(w,1)
 qty=13
 w.scripts.OnEvent(w,"CHAT_MSG_LOOT","You receive loot: |Hitem:4791|h[Water]|hx4.")
 w.scripts.OnUpdate(w,1)
 assert(w.earn.text:find("Loot 0.05g",1,true),w.earn.text)
 qty,wallet=10,5519
 time=function()return t+633 end
 w.scripts.OnEvent(w,"PLAYER_LOGOUT")
 local mixed=log.waterHistory[1]
 assert(mixed.cash==396 and mixed.vendor==132 and mixed.items[4791]==4 and mixed.units==0)
 assert(log.waterSample.otherCopper==5528+528)
 C_Container.GetContainerNumSlots,C_Container.GetContainerItemInfo=slots,slotInfo
 log.waterHistory,log.waterSample=prev,sample
 time,C_Item.GetItemCount,C_Item.GetItemInfo,GetMoney=clock,get,info,money
end
C_Map=nil
click(GoldieFelwood,"close")
cmd("menu") click(rail,"Farm Journal")
local id="Felwood/Toxic Horrors"
local d=SoloGoldAtlasLog
local old=d.shareRuns d.shareRuns=true
_testAtlas.reports[id]={version=1,loops=30,batches=5,seconds=3600,net=400000,asof=time()}
journal.refresh() assert(cards[2].row.avg==40 and cards[2].row.source=="Community")
_testAtlas.finishFelwood(600,2)
journal.refresh() assert(cards[2].row.source=="Your loot" and math.abs(cards[2].row.avg-34.2)<.001)
do
 local water=_testAtlas.waterPrice
 _testAtlas.waterPrice=function()return 3.25,true end
 journal.refresh()
 assert(cards[2].row.avg==39 and cards[2].row.unitPrice==3.25 and cards[2].row.localPrice)
 assert(d.waterSample.seconds==600 and d.waterSample.units==2)
 _testAtlas.waterPrice=water
end
do
 local wallet,info=GetMoney,C_Item.GetItemInfo
 local sample={units=3}
 assert(not _testAtlas.reportWater(sample,"4","4.1"))
 assert(_testAtlas.reportWater(sample,"2","3.35") and sample.listPrice==33500)
 assert(_testAtlas.waterValue(sample,1)==7.365)
 assert(_testAtlas.waterSettle(sample,"2","6.3650"))
 assert(not sample.reported and _testAtlas.waterValue(sample,1)==7.365)
 local partial={units=6,sold=1,net=20000}
 assert(_testAtlas.reportWater(partial,"4","10") and _testAtlas.waterValue(partial,1)==41)
 assert(_testAtlas.waterSettle(partial,"2","11.5") and partial.reported==3)
 assert(_testAtlas.waterSettle(partial,"2","11.5") and _testAtlas.waterValue(partial,1)==41)
 assert(_testAtlas.waterSettle(partial,"0","0") and not partial.reported)
 local funds=1000
 GetMoney=function() return funds end
 C_Item.GetItemInfo=function(item) if item==7080 then return "Essence of Water" end return info(item) end
 local kind="seller"
 GetInboxInvoiceInfo=function()return kind,"Essence of Water",nil,nil,nil,75,nil,nil,nil,nil,1 end
 GetInboxHeaderInfo=function()return nil,nil,nil,nil,35075 end
 local s=d.waterSample
 _testAtlas.waterMail(1) _testAtlas.waterPaid("MAIL_FAILED")
 funds=funds+35075 _testAtlas.waterPaid("PLAYER_MONEY") assert(not s.mailCount)
 kind="buyer" _testAtlas.waterMail(1) funds=funds+35075 _testAtlas.waterPaid("PLAYER_MONEY") assert(not s.mailCount)
 kind="seller" _testAtlas.waterMail(1) funds=funds+1 _testAtlas.waterPaid("PLAYER_MONEY") assert(not s.mailCount)
 _testAtlas.waterMail(1) funds=funds+35075 _testAtlas.waterPaid("PLAYER_MONEY") _testAtlas.waterPaid("PLAYER_MONEY")
 assert(s.mailCount==1 and s.mailNet==35000 and not s.sold)
 GetInboxHeaderInfo,GetInboxInvoiceInfo=nil,nil
 GetMoney,C_Item.GetItemInfo=wallet,info
 click(rail,"Earnings")
 click(stats,"Save sale totals") click(stats,"Save sale totals")
 assert(s.sold==1 and s.net==35000 and not s.mailCount)
 assert(_testAtlas.waterValue(s,3)==6.5)
 assert(not _testAtlas.waterSettle(s,"3","12") and not _testAtlas.waterSettle(s,"1","-2"))
 assert(not _testAtlas.waterSettle(s,"1","2.00001") and s.net==35000)
 assert(_testAtlas.waterSettle(s,"2","7.1234"))
 assert(_testAtlas.waterValue(s,99)==7.1234)
 click(rail,"Farm Journal")
 assert(math.abs(cards[2].row.avg-7.1234*6)<.00001)
 assert(_testAtlas.waterSettle(s,"0","0"))
end
_testAtlas.finishFelwood(600,0,{cash=-2000,vendor=12000})
journal.refresh() assert(math.abs(cards[2].row.avg-20.1)<.001)
for i=1,25 do _testAtlas.finishFelwood(700,3,{partial=true,ended=i}) end
assert(#d.waterHistory==20 and d.waterHistory[1].ended==25 and d.waterSample.units==2)
d.waterHistory=nil
d.waterSample=nil d.shareRuns=old _testAtlas.reports[id]=nil journal.refresh()
if cls=="DRUID" then
 local entries=_testAtlas.browserEntries("0.2.0-beta.46")
 local active=_testAtlas.activeGuide
 assert(#entries==10)
 local seen={}
 for _,r in ipairs(entries) do assert(not seen[r.farm.id]) seen[r.farm.id]=true end
 assert(seen["Dire Maul East/Caster route"] and not seen["Lower Blackrock Spire/Two bosses"] and not seen["Lower Blackrock Spire/Wyrmthalak only"])
 for j=3,#entries do
  if j==7 then click(directory,"Next") end
  local i=(j-1)%6+1
  local r=entries[j]
  if r.farm.id=="Lower Blackrock Spire/Three-boss proposal" then
   assert(not cards[i].row.avg and cards[i].status.text=="Awaiting data")
  end
  assert(cards[i].row[1]==r[1] and r.preview and #r.preview>1)
  open(i)
  local function verify(k)
   assert(journal.active==11 and _testAtlas.activeGuide==active and not r.farm.profile)
   local found=false
   for _,b in ipairs(frames) do if b.parent==detail then
    if b.text==r.preview[k][3] then found=true end
    if b.text=="Select farm" then assert(not b.visible) end
   end end
   assert(found)
  end
  verify(1)
  for k=2,#r.preview do click(detail,"Next step") verify(k) end
  click(detail,"Class reports") assert(journal.active==7)
  click(pageOf("Back"),"Back") verify(#r.preview)
  for k=#r.preview-1,1,-1 do click(detail,"Previous step") verify(k) end
  click(detail,"All farms")
  assert(cards[i].row.farm.id==r.farm.id)
 end
 click(directory,"Previous")
end
open(1) assert(journal.active==9 and not rail.visible)
local mapPage=pageOf("Next boss")
C_Map={GetBestMapForUnit=function()return 1446 end,GetPlayerMapPosition=function()return {GetXY=function()return .51,.29 end}end}
click(mapPage,"Select farm")
assert(GoldieFelwood.visible and SoloGoldAtlasLog.plannedFarm=="zf" and GoldieFelwood.direction.text:find("Head NW"))
click(GoldieFelwood,"close") C_Map=nil
cmd("menu") click(rail,"Farm Journal") open(1)
click(mapPage,"Overview") assert(journal.active==1)
end
click(farm,"Map & loot") assert(journal.active==9 and not rail.visible)
local atlas=pageOf("Next boss")
local pins=0
for _,b in ipairs(frames) do
 if b.bossIndex then pins=pins+1 b.scripts.OnClick(b) assert(b.selected.visible) end
end
assert(pins==14)
do
 local pos,badges={},{}
 for _,b in ipairs(frames) do
  if b.bossIndex then
   local x,y=b.point[2]+8,8-b.point[3]
   assert(x>=8 and y>=8 and x<=340 and y<=224)
   for _,p in pairs(pos) do assert(math.abs(x-p[1])>=16 or math.abs(y-p[2])>=16,"overlapping encounters") end
   pos[b.bossIndex]={x,y}
   assert(b.width==16 and b.height==16)
   if b.bossIndex<=7 or b.bossIndex>11 then
    assert(b.badge and b.badge.text==(b.bossIndex<=7 and tostring(b.bossIndex) or "R"))
    assert(b.badge.point[1]=="CENTER")
    badges[b.bossIndex]={x+b.badge.point[2],y-b.badge.point[3]}
    local pieces=0
    for _,part in ipairs(frames) do
     if part.parent==b and part.point and part.point[1]=="TOPLEFT" and part.height==2 then
      assert(part.point[2]>=0 and part.point[2]+part.width<=16)
      assert(part.point[3]<=0 and part.height-part.point[3]<=16)
      pieces=pieces+1
     end
    end
    assert(pieces>=5)
   else
    assert(not b.badge)
   end
   if b.bossIndex>11 then
    GameTooltip=CreateFrame("Frame")
    local hints={}
    function GameTooltip:SetOwner(owner,side) assert(owner==journal and side=="ANCHOR_TOP") end
    function GameTooltip:AddLine(s) hints[#hints+1]=s end
    b.scripts.OnEnter(b)
    assert(hints[3]:find(({[12]="tents",[13]="huts",[14]="slope"})[b.bossIndex]))
    assert(hints[1]:find("Search area") and hints[2]:find("Possible location"))
    assert(hints[1]:find(({[12]="Pool exit route",[13]="Huts beyond graveyard",[14]="Slope west of fork"})[b.bossIndex]))
    b.scripts.OnLeave(b)
    assert(not GameTooltip.visible)
   end
  end
 end
 assert(pos[13][1]>pos[3][1] and pos[13][2]<pos[3][2])
 for i,p in pairs(badges) do
  assert(p[1]>=7 and p[1]<=341 and p[2]>=8 and p[2]<=224)
  for j,q in pairs(pos) do
   assert(math.abs(p[1]-q[1])>=15 or math.abs(p[2]-q[2])>=16,"badge overlaps icon "..i.."/"..j)
  end
  for j,q in pairs(badges) do
   assert(i==j or math.abs(p[1]-q[1])>=14 or math.abs(p[2]-q[2])>=16,"overlapping badges "..i.."/"..j)
  end
 end
 assert(pos[12][2]>pos[14][2] and pos[14][1]>pos[2][1])
 GameTooltip=nil
end
local terrain=(cls=="DRUID" or cls=="PRIEST")
assert(tileCount==0,cls.." tile count "..tileCount)
local legend=false
for _,o in ipairs(frames) do
 if o.parent==atlas and type(o.text)=="string" and o.text:find(terrain and "Pool to portal" or "Take the south ravine") then legend=true end
end
assert(legend,"missing terrain fallback indicator")
local painted=0
for _,obj in ipairs(frames) do
 if obj.parent and obj.parent.parent==atlas and obj.visible and type(obj.file)=="number" and obj.file>=209802 and obj.file<=209822 then
  painted=painted+1
  assert(obj.width>0 and obj.height>0 and obj.width<146 and obj.height<146)
 end
end
assert(painted==(terrain and 6 or 0),"unexpected minimap tiles "..painted)
local labels=0
for _,o in ipairs(frames) do
 if o.parent and o.parent.parent==atlas and o.text=="Entrance" then labels=labels+1 end
end
assert(labels==1,"entrance label")
local routes,stops=_testAtlas.overview(.136,168,24)
local pool,back=routes[8],routes[9]
assert(back[1]==pool[#pool-1] and back[2]==pool[#pool],"Exit must begin at the pool")
assert(back[#back-1]==routes[1][1] and back[#back]==routes[1][2])
for j=1,#back-2,2 do assert((back[j]-back[j+2])^2+(back[j+1]-back[j+3])^2<14^2,"Exit gap") end
-- Compare the search leader with first combat contact, not the kill position.
local contact=false
local lines={}
for _,line in ipairs(frames) do
 if line.parent and line.parent.parent==atlas and line.layer=="OVERLAY" and line.order==5 and line.x1 and line.x1>210 then
  local x,y=3200-2*898.69,16000/3-2*1707.17
  assert(math.abs((line.x2-168)/.136+1300-x)<1 and math.abs((line.y2-24)/.136+1500-y)<1,"Zerillis leader misses slope")
  contact=true
 end
 if line.parent and line.parent.parent==atlas and line.layer=="OVERLAY" and (line.order==0 or line.order==2) then
  lines[#lines+1]=line
 end
end
local index=0
for i,p in ipairs(routes) do
 for j=1,#p-2,2 do
  index=index+1
  local l=lines[index]
  local shared=i==1 and j<27
  assert(l and l.lineWeight==(i==9 and 2 or shared and 8 or 3))
  if i==9 and j>#p-28 then
   local forward=lines[(#p-j-1)/2]
   assert(forward.x1==l.x2 and forward.y1==l.y2 and forward.x2==l.x1 and forward.y2==l.y1)
   assert(forward.lineWeight-l.lineWeight>=6 and forward.order<l.order)
  end
  assert(l.x1==p[j] and l.y1==p[j+1] and l.x2==p[j+2] and l.y2==p[j+3],"Journal path deviates from guide")
 end
end
assert(contact,"missing slope leader")
assert(index>0 and index==#lines,"unexpected connector")
for _,pin in ipairs(frames) do
 if pin.bossIndex and pin.bossIndex<=7 then
  pin.scripts.OnClick(pin)
  local expected=stops[_testAtlas.stopStages[pin.bossIndex]][3]
  local found=false
  for _,label in ipairs(frames) do
   if label.parent==atlas and type(label.text)=="string" and label.text:find(expected,1,true) then found=true end
  end
  assert(found,"wrong boss at "..expected)
 end
end
for i=1,14 do click(atlas,"Next boss") end
for i=1,14 do click(atlas,"Previous boss") end
click(atlas,"Return") assert(journal.active==1 and rail.visible)
recovered=true
click(farm,"Map & loot") assert(journal.active==9)
local restored,exitText=0,false
for _,obj in ipairs(frames) do
 if obj.parent and obj.parent.parent==atlas and obj.visible and type(obj.file)=="number" and obj.file>=209802 and obj.file<=209822 then restored=restored+1 end
 if obj.parent==atlas and type(obj.text)=="string" and obj.text:find("Pool to portal") then exitText=true end
end
assert(restored==6 and exitText,"terrain did not recover on second visit")
recovered=nil
click(atlas,"Return") assert(journal.active==1)
click(rail,"Farm Journal") journal.farmCards[1].scripts.OnClick(journal.farmCards[1]) click(atlas,"Overview")
click(farm,"Class reports") assert(journal.active==7)
local reports=pageOf("Back")
local count=0
for _,b in ipairs(frames) do
 if b.parent==reports and b.scripts.OnClick and b.text=="" then
  b.scripts.OnClick(b) assert(b.selected.visible)
  count=count+1
 end
end
assert(count==9)
local yes,no,unknown=0,0,0
for _,v in ipairs(frames) do
 if v.parent and v.parent.parent==reports and type(v.text)=="string" then
  if v.text:find("ReadyCheck-Ready",1,true) then yes=yes+1
  elseif v.text:find("ReadyCheck-NotReady",1,true) then no=no+1
  elseif v.text:sub(-1)=="?" then unknown=unknown+1 end
 end
end
assert(yes==6 and no==0 and unknown==21)
assert(_testAtlas.specMark({video="attempt"})=="?")
do
 local rejected={blocker="barrier",source="documented"}
 local bundle={loop={[1]={["Mage/Fire"]=1}}}
 local function count(key,v,name) return _testAtlas.methodClears(bundle,key,v)[name] end
 for i=1,2 do
  local clear=count("loop",1,"Mage/Fire")
  assert(_testAtlas.specMark(nil,clear):find("ReadyCheck-Ready",1,true))
  assert(_testAtlas.specMark(rejected,clear):find("ReadyCheck-Ready",1,true))
 end
 assert(not count("loop",1,"Mage/Frost") and not count("other",1,"Mage/Fire") and not count("loop",2,"Mage/Fire"))
 for _,invalid in ipairs({0,-1,.5,"1",true}) do assert(_testAtlas.specMark(nil,invalid)=="?") end
 bundle.loop[1]={}
 assert(_testAtlas.specMark(rejected,count("loop",1,"Mage/Fire")):find("NotReady"))
end
assert(_testAtlas.specMark({blocker="immune"})=="?")
assert(_testAtlas.specMark({blocker="immune",source="proof"}):find("NotReady"))
assert(_testAtlas.specMark({blocker="conflict",source="proof",video="test",clear=1})=="?")
click(reports,"Back") assert(journal.active==1)
click(rail,"Settings")
click(prefs,"Appearance")
local appearance=pageOf("Grove")
assert(journal.active==6)
local function styleCard(n)
 for _,v in ipairs(frames) do
  if v.text==n and v.parent and v.parent.parent==appearance then return v.parent end
 end
 error(n)
end
for k,name in ipairs({"Modern","Expedition","Royal","Classic"}) do
 click(appearance,"All")
 click(styleCard(name),"Apply to All")
 click(styleCard(name),"In use")
 for _,mod in ipairs({"Guide","Loot","Ledger","Alerts","Journal"}) do
  assert(SoloGoldAtlasLog.styles[mod]==k)
  click(appearance,mod=="Journal" and "Menu" or mod)
  click(styleCard(k==1 and "Classic" or "Modern"),"Apply")
  assert(SoloGoldAtlasLog.styles[mod]==(k==1 and 4 or 1))
  click(styleCard(name),"Apply")
 end
end
click(appearance,"All")
click(styleCard("Expedition"),"Apply to All")
for _,name in ipairs({"Frost","Grove","Ember","Journal"}) do
 click(appearance,name) click(appearance,name)
 assert(SoloGoldAtlasLog.theme==name and journal.visible and journal.active==6)
 local colors={Journal="ffcf77",Frost="92eaff",Grove="bef68d",Ember="ffb992"}
 assert(SoloGoldAtlasShopping.heading.text:find(colors[name]))
end
click(appearance,"Settings")
for _,choice in ipairs({"Off","Review first","Automatic","Any AH profit","ZF quick sales","Alerts off","Guide alerts"}) do
 click(prefs,choice) click(prefs,choice) assert(journal.visible and journal.active==4)
end
click(rail,"Farm Journal") journal.farmCards[1].scripts.OnClick(journal.farmCards[1]) click(atlas,"Overview") click(farm,"Check supplies")
assert(journal.active==2)
local shop=SoloGoldAtlasShopping
for _,v in ipairs({{"Shopping list","Shopping"},{"Sale list","Sale list"},{"Drop history","History"},{"Shopping list","Shopping"}}) do
 for i=1,2 do
  click(supply,v[1]) click(shop,"gear")
  assert(shop.visible and shop.heading.text:find(v[2]) and journal.visible and journal.active==2)
 end
end
click(shop,"Set pack targets")
assert(journal.detail==SoloGoldAtlasTargets and journal.detail.point[2]==journal)
UIParent.width=980 event("UI_SCALE_CHANGED")
assert(journal.scale<1 and journal.detail.scale==journal.scale and journal.point[4]<0)
UIParent.width=1920 event("UI_SCALE_CHANGED")
assert(journal.scale==1 and journal.point[4]==0)
click(supply,"Pack targets") click(supply,"Pack targets")
local targets=SoloGoldAtlasTargets
assert(targets.visible and journal.visible)
for _,v in ipairs(frames) do if v.id==2455 and v.parent==targets then
 local before=SoloGoldAtlasLog.minimum[v.id] or 0
 click(v,"+") assert(SoloGoldAtlasLog.minimum[v.id]==before+1)
 click(v,"-") assert(SoloGoldAtlasLog.minimum[v.id]==before)
end end
do
 local seen={}
 for _,label in ipairs({"Mana","Health","Stones","Next","Bandages","Next"}) do
  click(targets,label)
  for _,v in ipairs(frames) do
   if v.parent==targets and v.id and v.visible then
    assert(not seen[v.id])
    seen[v.id]=v.name.text
    if v.id==9421 then
     click(v,"+") click(v,"+") assert(SoloGoldAtlasLog.minimum[v.id]==1) click(v,"-")
    end
    local old=SoloGoldAtlasLog.minimum[v.id] or 0
    click(v,"+") assert(SoloGoldAtlasLog.minimum[v.id]==old+1)
    click(v,"-") assert(SoloGoldAtlasLog.minimum[v.id]==old)
   end
  end
 end
 local n=0 for _ in pairs(seen) do n=n+1 end
 assert(n==37 and seen[9421]:find("Base") and seen[19012]:find("+1",1,true) and seen[19013]:find("+2",1,true))
 click(targets,"Mana")
end
click(targets,"close")
click(supply,"Bag space") click(supply,"Bag space")
assert(SoloGoldAtlasSpace.visible and journal.visible)
click(supply,"Preview vendor list")
assert(SoloGoldAtlasReview.visible and not SoloGoldAtlasSpace.visible)
click(supply,"Preview vendor list")
click(SoloGoldAtlasReview,"Cancel")
assert(not SoloGoldAtlasReview.visible)
click(supply,"Selling settings") assert(journal.active==4 and not SoloGoldAtlasSpace.visible)
click(rail,"Earnings")
click(stats,"Run ledger") click(stats,"Run ledger")
assert(journal.visible and SoloGoldAtlasLedger.visible)
click(SoloGoldAtlasLedger,"close")
click(stats,"Drop history") click(stats,"Drop history")
assert(shop.visible and shop.heading.text:find("History") and journal.visible)
click(rail,"Supplies & loot") click(supply,"Shopping list") assert(journal.active==2)
click(rail,"Alert options")
local alertPage
for _,o in ipairs(frames) do if o.text=="Test & move alerts" then alertPage=o.parent end end
local msg=SoloGoldAtlasWarning
local sounds=0
function PlaySound()sounds=sounds+1 end
assert(not msg.visible and not SoloGoldAtlasLog.noticePulse)
for _,name in ipairs({"Warning text","Large type"}) do
 click(alertPage,name.."   •   On") click(alertPage,name.."   •   Off")
end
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
click(rail,"Farm Journal") assert(journal.active==8)
local history=SoloGoldAtlasLog.history
local savedPrivacy=SoloGoldAtlasLog.shareRuns
SoloGoldAtlasLog.shareRuns=false
SoloGoldAtlasLog.history={} journal.refresh()
do
 local seed,tag=false,false
 for _,f in ipairs(frames) do
  if f.text=="54.1" then seed=true end
  if f.text=="Est. vendor g/h" then tag=true end
 end
 assert(seed and tag)
 SoloGoldAtlasLog.shareRuns=savedPrivacy
end
SoloGoldAtlasLog.history={{resetAt=10,stage=9,seconds=1800,raw=10000},{resetAt=12,stage=9,seconds=1800,sold=30000},{stage=9,seconds=5,raw=1000000}}
journal.refresh()
local found=false
for _,f in ipairs(frames) do if f.text=="4.0" then found=true end end
assert(found)
SoloGoldAtlasLog.history=history journal.refresh()
 click(rail,"Report a bug")
 local box
 for _,o in ipairs(frames) do if o.text=="https://github.com/majhealth/GoldieDaCoPilot/issues/new?template=bug_report.md" then box=o end end
 assert(box and box.selected and box.focus and box.parent.visible)
 box.scripts.OnEscapePressed()
 assert(not box.focus and not box.parent.visible)
 click(rail,"Report a bug")
 click(box.parent,"Done")
 assert(not box.parent.visible and not box.focus)
end
cmd("menu") assert(SoloGoldAtlasHub.visible)
click(SoloGoldAtlasHub,"close") assert(not SoloGoldAtlasHub.visible)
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
local journalOpen,jrun=true,{}
if not standalone then
ForeverAIOInstTimer=CreateFrame()
ForeverDungeonRoutesMini=CreateFrame()
ForeverAIODungeonMiniMap=CreateFrame()
DBM={on=true,Disable=function(self,force)assert(force==false)self.on=false end,Enable=function(self)self.on=true end,IsEnabled=function(self)return self.on end}
cmd("clean") assert(DBM.on)
NaowhForever={Journal={Runs={Open=function()return jrun end,On=function()return true end,Inside=function()return true end},RunPanel={IsShown=function()return journalOpen end}}}
function NaowhForever_ToggleRunPanel() journalOpen=not journalOpen end
end
local function checkPeers()
 if standalone then
  assert(not (DBM or NaowhForever or ForeverAIOInstTimer or ForeverDungeonRoutesMini or ForeverAIODungeonMiniMap or TSM_API or AucAdvanced))
 else
  assert(DBM.on and journalOpen)
  assert(ForeverAIOInstTimer.visible and ForeverDungeonRoutesMini.visible and ForeverAIODungeonMiniMap.visible)
 end
end
SoloGoldAtlasGuide=SoloGoldAtlasGuide or CreateFrame()
map=209 SoloGoldAtlasLayout() checkPeers()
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
 local immune=true
 function UnitCastingInfo()return "Healing Wave",nil,nil,124000,127000,nil,"guid",immune,12491 end
 local timer
 for _,o in ipairs(frames) do
  if o.events.PLAYER_TARGET_CHANGED and not o.events.NAME_PLATE_UNIT_ADDED and o.scripts.OnUpdate then timer=o end
 end
 local function pulse()timer.scripts.OnUpdate(timer,.2) end
 pulse() assert(#signals==6)
 local heal=UnitCastingInfo
 function UnitCastingInfo()return "Shadow Bolt",nil,nil,124000,127000,nil,"guid",false,12739 end
 pulse() assert(#signals==6)
 immune=false UnitCastingInfo=heal pulse() pulse()
 assert(#signals==7 and signals[7]=="Interrupt Healing Wave",cls)
 assert(SoloGoldAtlasGuide.mechanic==signals[7] and SoloGoldAtlasGuide.mechanicUntil==127)
 event("UNIT_SPELLCAST_START","target","cast",12491)
 assert(#signals==7)
 UnitCastingInfo=nil pulse() assert(not SoloGoldAtlasGuide.mechanicUntil)
 signals[7]=nil
end
combat=true group=true SoloGoldAtlasLayout()
event("UNIT_SPELLCAST_START","target","cast",12491)
assert(#signals==6)
GetTime=savedClock
SoloGoldAtlasLayout() checkPeers()
combat=false event("PLAYER_REGEN_ENABLED") checkPeers()
group=false
if DBM then DBM.on=false end
SoloGoldAtlasLayout() cmd("full")
if not standalone then assert(not DBM.on) DBM.on=true end
cmd("clean") checkPeers()
event("PLAYER_LEAVING_WORLD") checkPeers()
map=1 event("PLAYER_ENTERING_WORLD")
for i=1,1000 do SoloGoldAtlasLayout() end
checkPeers()

local ledger=SoloGoldAtlasLedger
assert(ledger.point[5]==128)
ledger.scripts.OnDragStart(ledger)
assert(ledger.drag)
ledger.scripts.OnDragStop(ledger)
assert(not ledger.drag and state.ledgerPoint[1]==0.25)
cmd("stats") assert(SoloGoldAtlasLedger.visible)
click(ledger,"close") assert(not ledger.visible)
cmd("stats") assert(ledger.point[4]==480)
UIParent.screenHeight=720
cmd("resetui") assert(not state.ledgerPoint and ledger.point[5]==40)
UIParent.screenHeight=1080
cmd("stats")
cmd("supplies")
for _,s in ipairs({"Mana","Health","Stones","Next","Back","Bandages","close"}) do click(SoloGoldAtlasTargets,s) end
cmd("shop") assert(SoloGoldAtlasShopping.visible)
local shop=SoloGoldAtlasShopping
IsInInstance=function()return true end
event("PLAYER_ENTERING_WORLD") assert(shop.visible)
click(shop,"minimize") assert(not shop.visible and shop.restore.visible)
IsInInstance=function()return false end
event("PLAYER_ENTERING_WORLD") assert(not shop.visible and shop.restore.visible)
shop.restore.scripts.OnClick() assert(shop.visible and not shop.restore.visible)
click(shop,"minimize") assert(not shop.visible)
cmd("shop") assert(SoloGoldAtlasShopping.visible)
cmd("icon") assert(not SoloGoldAtlasMinimapButton.visible)
cmd("icon") assert(SoloGoldAtlasMinimapButton.visible)
event("PLAYER_REGEN_DISABLED") assert(not SoloGoldAtlasShopping.visible)
event("PLAYER_REGEN_ENABLED") assert(shop.visible and state.shopOpen)
click(shop,"minimize") assert(state.shopHidden and not state.shopOpen)
event("PLAYER_ENTERING_WORLD") assert(shop.restore.visible and not shop.visible)
""")
print("Standalone and coexistence UI scenarios passed across nine classes")
