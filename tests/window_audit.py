"""G074 window interaction replay with a full special-frame sweep and chained hooks."""
import ast
from pathlib import Path
from lupa.lua51 import LuaRuntime

root=Path(__file__).resolve().parents[1]
source=(root/"SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
ui=ast.parse((root/"tests/ui.py").read_text(encoding="utf8"))
# Reuse the frame declarations without running the UI suite or importing any tests.
fixture=next(node.value for node in ast.walk(ui) if isinstance(node,ast.Constant)
             and isinstance(node.value,str) and node.value.startswith("\nlocal m={}\nframes="))
vm=LuaRuntime()
vm.execute(fixture+"""
cls="DRUID" standalone=true
local function fire(f,key)
 local fn=f.scripts[key]
 if fn then fn(f) end
end
function m:HookScript(k,fn)
 local old=self.scripts[k]
 self.scripts[k]=function(...) if old then old(...) end fn(...) end
end
function m:Show()
 if self.visible then return end
 self.visible=true fire(self,"OnShow")
end
function m:Hide()
 if not self.visible then return end
 self.visible=false fire(self,"OnHide")
end
function m:SetShown(value) if value then self:Show() else self:Hide() end end
function m:GetText() return self.text end
function GetPlayerFacing() return 0 end
function IsFalling() return false end
function IsMounted() return false end
function UnitIsDeadOrGhost() return false end
function UnitExists() return false end
function GetInventoryItemID() end
function UnitPosition() return 1212,842,9,209 end
function GetInstanceInfo() return nil,nil,nil,nil,nil,nil,nil,zone or 1 end
Unrelated=CreateFrame("Frame","Unrelated",UIParent)
Unrelated:Hide()
table.insert(UISpecialFrames,"Unrelated")
function escape(expected)
 local hidden=0
 for _,key in ipairs(UISpecialFrames) do
  local f=_G[key]
  if f and f:IsShown() then
   assert(f==expected,"Unexpected Escape target: "..key)
   f:Hide() hidden=hidden+1
  end
 end
 assert(hidden==(expected and 1 or 0),"Wrong number of layers dismissed")
 assert(UISpecialFrames[1]=="Unrelated" and #UISpecialFrames==(SoloGoldAtlasDismiss and 2 or 1))
end
""")
vm.execute(source)
vm.execute("""
event("PLAYER_LOGIN") event("PLAYER_ENTERING_WORLD")
local cmd=SlashCmdList.SGA
local mini=SoloGoldAtlasMinimapButton
local function press(button) mini.scripts.OnClick(mini,button) end
local function twice(fn)
 fn() fn()
end
local function find(parent,label)
 for _,f in ipairs(frames) do
  if (not parent or f.parent==parent) and (f.text==label or f.symbol==label) and f.scripts.OnClick then return f end
 end
 error(label)
end
local function repeatClick(parent,label)
 twice(function() click(parent,label) end)
end
escape(nil)
twice(function() press("LeftButton") end)
local hub,shop=SoloGoldAtlasHub,SoloGoldAtlasShopping
local rail=find(nil,"Farm Journal").parent
local supplies=find(nil,"Shopping list").parent
local stats=find(nil,"Run ledger").parent
local farm=find(nil,"Check supplies").parent
assert(hub.visible and hub.active==8)
local zoneMenu=hub.farmMenus.zone
zoneMenu.trigger.scripts.OnClick(zoneMenu.trigger)
assert(zoneMenu.popup.visible)
escape(zoneMenu.popup)
assert(not zoneMenu.popup.visible and hub.visible and hub.active==8)
repeatClick(rail,"Supplies & loot")
twice(function() press("RightButton") end)
twice(function() cmd("menu") end)
assert(hub.visible and hub.active==2)
for _,p in ipairs({{"Shopping list","Shopping"},{"Sale list","Sale list"},{"Drop history","History"}}) do
 repeatClick(supplies,p[1])
 repeatClick(shop,"gear")
 assert(shop.visible and shop.heading.text:find(p[2]))
 assert(hub.visible and hub.active==2)
end
repeatClick(supplies,"Shopping list")
repeatClick(shop,"Set pack targets")
local targets=SoloGoldAtlasTargets
click(targets,"Stones") click(targets,"Next")
local label=targets.label.text
repeatClick(supplies,"Pack targets")
assert(targets.visible and targets.more.text=="Back" and targets.label.text==label)
assert(hub.detail==targets and hub.active==2)
repeatClick(rail,"Report a bug")
local report=find(nil,"Done").parent
assert(report.visible and targets.visible)
escape(report) assert(targets.visible and hub.visible)
escape(targets) assert(hub.visible and hub.active==2 and not hub.detail)
escape(hub) assert(shop.visible and not hub.visible)
escape(nil)
repeatClick(shop,"gear")
repeatClick(supplies,"Bag space")
local space=SoloGoldAtlasSpace
assert(hub.detail==space and space.visible)
escape(space) assert(hub.visible and hub.active==2 and not hub.detail)
-- Two unchanged bound dungeon drops, no merchant and no callable sale API.
function C_Container.GetContainerNumSlots(b) return b==0 and 2 or 0 end
function C_Container.GetContainerItemInfo(b,s)
 return {itemID=18082,hyperlink="|Hitem:18082|h[Example]|h",stackCount=1,quality=3,isBound=true}
end
function C_Container.GetContainerItemQuestInfo() end
function C_Container.GetContainerItemPurchaseInfo() end
function C_Container.GetBackpackSellJunkDisabled() return false end
function C_Item.GetItemInfo() return "Example",nil,3,nil,nil,nil,nil,nil,nil,nil,30,2,0,1 end
function C_Item.DoesItemExist() return true end
function C_Item.GetItemGUID(n) return "guid"..n end
ItemLocation={CreateFromBagAndSlot=function(_,b,s) return s end}
local vendor=SoloGoldAtlasLog.zfVendor
for i=1,2 do vendor.items["guid"..i]={id=18082,n=1,at=100} end
click(supplies,"Preview vendor list")
local review=SoloGoldAtlasReview
local choices={}
for _,f in ipairs(frames) do if f.parent==review and f.record then table.insert(choices,f) end end
assert(#choices==2 and choices[1].checked and choices[2].checked)
choices[1].scripts.OnClick(choices[1])
repeatClick(supplies,"Preview vendor list")
assert(review.visible and not choices[1].checked and choices[2].checked)
escape(review) assert(hub.visible and hub.active==2)
repeatClick(rail,"Earnings")
repeatClick(stats,"Run ledger")
twice(function() press("MiddleButton") end)
local ledger=SoloGoldAtlasLedger
assert(ledger.visible and hub.visible and hub.active==3)
escape(ledger) assert(hub.visible and hub.active==3)
escape(hub)
twice(function() cmd("stats") end)
escape(ledger) escape(nil)
twice(function() cmd("menu") end)
repeatClick(rail,"Farm Journal")
local card=hub.farmCards[1]
card.scripts.OnClick(card)
click(find(nil,"Overview").parent,"Overview")
click(farm,"Preview guide")
local guide=SoloGoldAtlasGuide
click(guide,"Next")
local stage=guide.routeStage
repeatClick(farm,"Preview guide")
assert(stage==2 and guide.routeStage==stage and guide.visible and hub.active==1 and hub.visible)
repeatClick(guide,"gear")
assert(hub.visible and hub.active==1 and guide.visible and guide.routeStage==stage)
escape(guide) assert(hub.visible and hub.active==1)
escape(hub)
zone=209
twice(function() press("LeftButton") end)
assert(guide.visible and guide.inspect.visible)
local inspect=guide.inspect
inspect.scripts.OnClick(inspect)
local look=guide.lookAhead
click(look,"Next")
inspect.scripts.OnClick(inspect)
assert(look.visible and look.index==2 and guide.routeStage==1)
escape(look) assert(guide.visible and guide.routeStage==1)
escape(nil)
assert(shop.visible and guide.visible)
""")
print("Repeat opens, unchanged selections, guide views, review, parent context and top-layer Escape passed")
