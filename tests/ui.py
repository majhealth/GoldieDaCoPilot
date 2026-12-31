from pathlib import Path
from lupa.lua51 import LuaRuntime
src=(Path(__file__).resolve().parents[1]/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
for cls in "DRUID MAGE HUNTER WARLOCK ROGUE PRIEST WARRIOR SHAMAN PALADIN".split():
    L=LuaRuntime()
    L.globals().cls=cls
    L.execute("""
local m={}
local frames={}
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
function m:SetText(s) self.text=s end
function m:HookScript(k,f)self.scripts[k]=f end
m.SetScript=m.HookScript
function m:Show()self.visible=true end
function m:Hide()self.visible=false end
function m:SetShown(v)self.visible=v end
function m:IsShown()return self.visible end
m.IsVisible=m.IsShown
function m:GetHeight()return 1080 end
function m:GetWidth()return 1920 end
function m:GetFrameLevel()return 1 end
function event(e)
 for _,o in ipairs(frames) do if o.events[e] then o.scripts.OnEvent(o,e) end end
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
event("PLAYER_ENTERING_WORLD")
assert(not SoloGoldAtlasLog.profile and not SoloGoldAtlasLog.healAt)
assert(SoloGoldAtlasLog.jump.x==1 and SoloGoldAtlasLog.minimum[3928]==3 and not SoloGoldAtlasLog.fight)
assert(SoloGoldAtlasShopping.visible and SoloGoldAtlasMinimapButton.visible)
assert(SLASH_SGA1=="/gdcfarm" and SLASH_SGA2=="/goldatlas")
local cmd=SlashCmdList.SGA
cmd("menu") assert(SoloGoldAtlasHub.visible)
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
cmd("stats") assert(SoloGoldAtlasLedger.visible)
cmd("stats") assert(not SoloGoldAtlasLedger.visible)
cmd("supplies")
for _,s in ipairs({"Mana","Health","Stones","Next","Back","Bandages","Close"}) do click(SoloGoldAtlasTargets,s) end
cmd("shop") assert(not SoloGoldAtlasShopping.visible)
cmd("shop") assert(SoloGoldAtlasShopping.visible)
cmd("icon") assert(not SoloGoldAtlasMinimapButton.visible)
cmd("icon") assert(SoloGoldAtlasMinimapButton.visible)
event("PLAYER_REGEN_DISABLED") assert(not SoloGoldAtlasShopping.visible)
""")
print("Menu, pack targets, ledger, migration and shopping passed across nine classes")
