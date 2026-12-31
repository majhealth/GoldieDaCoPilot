-- One fresh Lua 5.1 environment per profile. Never loads SavedVariables.
local m={}
local function noop() end
function CreateFrame(kind,name,parent,template)
 local b=setmetatable({scripts={},attr={},visible=true},{__index=function(_,k)
  if m[k] then return m[k] end
  if k:match("^Set") or k:match("^Register") or k=="EnableMouse" or k=="ClearAllPoints" then return noop end
 end})
 if name then _G[name]=b end
 if template=="SecureHandlerBaseTemplate" then controller=b end
 return b
end
function m:CreateTexture() return CreateFrame() end
fontList={}
function m:CreateFontString()
 local t=CreateFrame()
 fontList[#fontList+1]=t
 return t
end
function showing(text)
 for _,t in ipairs(fontList) do if t.visible and t.alpha~=0 and type(t.text)=="string" and has(t.text,text) then return true end end
end
function m:SetScript(k,fn)self.scripts[k]=fn end
function m:HookScript(k,fn)self.scripts[k]=fn end
function m:SetAttribute(k,v) assert(not combat,"insecure combat write") self.attr[k]=v end
function m:GetAttribute(k)return self.attr[k] end
function m:IsShown()return self.visible end
function m:Show()self.visible=true end
function m:Hide()self.visible=false end
function m:GetWidth()return 1920 end
function m:GetHeight()return 1080 end
function m:IsMouseOver()return false end
function m:SetText(v)self.text=v end
function m:GetText()return self.text end
function m:SetTexture(v) self.tex=v end
function m:GetTexture()return self.tex end
function m:SetTextColor(r,g,b,a)self.alpha=a end
function m:SetColorTexture(r,g,b)self.color={r,g,b} end
UIParent=CreateFrame()
ZFSoloGuide=CreateFrame()
SlashCmdList={} UISpecialFrames={}
LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
LOOT_ITEM_SELF="You receive loot: %s."
function UnitClass()return cls,cls end
function UnitLevel()return 60 end
function UnitPowerMax()return (cls=="WARRIOR" or cls=="ROGUE") and 0 or 100 end
function UnitPower()return mp end
function UnitHealthMax()return 100 end
function UnitHealth()return hp end
function GetTime()return 100 end
function GetInstanceInfo()return "ZF",nil,nil,nil,nil,nil,nil,zone end
function IsInGroup()return grouped end
function IsInInstance()return zone==209 end
function InCombatLockdown()return combat end
boundKeys={}
function GetBindingAction(key)return (conflict or busyKey==key) and "OTHER" or "" end
function SetOverrideBindingClick(owner,_,key,name)assert(not combat) binding=key bound=name boundKeys[key]=name end
function ClearOverrideBindings(owner)assert(not combat) if owner==controller then boundKeys={} end binding=nil end
function SecureHandlerWrapScript(b,script,owner,body)
 assert(script=="OnClick" and owner==b and not combat and not b.testClick)
 b.testClick=assert(loadstring("return function(self,button,down) "..body.." end"))()
end
function RegisterStateDriver(b,key,rule)b.rule=rule end
C_Timer={After=function(_,fn)fn()end}
Enum={SpellBookSpellBank={Player=1},SpellBookItemType={FutureSpell=99}}
C_SpellBook={
 GetNumSpellBookSkillLines=function()return 2 end,
 GetSpellBookSkillLineInfo=function(i)return {itemIndexOffset=0,numSpellBookItems=#book,isOffSpec=i==2}end,
 GetSpellBookItemInfo=function(i)return {spellID=i,itemType=1,isOffSpec=blocked[book[i]]}end}
C_Spell={GetSpellName=function(i)return book[i]end, GetSpellTexture=function(s)return s end,GetSpellInfo=function(s)return {spellID=1,iconID=1}end}
function GetInventoryItemID(_,slot)return gear[slot]end
C_Item={GetItemCount=function(id)return stock[id] or 0 end,
 GetItemInfo=function(id)return "Item",0,0,1,1,nil,nil,nil,nil,nil,id end,
 GetItemIconByID=function(id)return id end,
 GetItemInfoInstant=function(id)return id,nil,nil,id==42 and "INVTYPE_SHIELD" or "INVTYPE_WEAPON",nil,id==42 and 4 or 2,id==43 and 15 or 7 end}
C_SpecializationInfo={GetActiveSpecGroup=function()return group end}
C_ClassTalents={GetActiveConfigID=function()return 1 end}
C_Traits={GetConfigInfo=function()return {treeIDs={1}}end, GetTreeNodes=function()return {1}end,
 GetNodeInfo=function()return {ranksPurchased=5,activeEntry={entryID=1}}end,
 GetEntryInfo=function()return {definitionID=treeID}end}
function event(e)controller.scripts.OnEvent(controller,e)end
function tile(i)return _G["ZFSoloKeyTile"..i]end
function macro(i)local b=tile(i) return b and b.visible and b.attr.macrotext or "" end
function tick(h,m)hp=h mp=m controller.scripts.OnUpdate(controller,.3)end
function has(s,x)return s:find(x,1,true)~=nil end
function check(condition,msg)if not condition then error(spec.." / "..msg,2)end count=count+1 end
function diagnostics()
 local output={}
 local old=print
 print=function(...)output[(...)]=select(2,...) if (...)=="Plan" then output.source=select(5,...) end end
 SlashCmdList.ZFSOLOCHECK()
 print=old
 return output
end
count=0 group=1 zone=209 hp=100 mp=100
blocked={} gear={[16]=43,[17]=shield and 42 or 43}
stock={[9240]=1,[3928]=3,[9421]=1,[13443]=3}
ZFSoloLog={fight={sequence="off",items={[3928]=true,[9421]=true,[13443]=true},slots={}}}
if spec=="Feral Bear" then ZFSoloLog.fight.slots[1]=4 end

-- Synthetic power costs exercise boundaries without pinning balance tuning.
ZFSoloGuide.resourceText=CreateFrame()
local cat=cls=="DRUID" and index==3
local bear=cls=="DRUID" and index==4
kind=(cls=="WARRIOR" or bear) and 1 or (cls=="ROGUE" or cat) and 3 or 0
points=3 energy=100 rage=100 now=0
function GetTime()return now end
function UnitPower(_,k)
 if hiddenPower then error("protected power") end
 if k==1 then return rage end
 if k==3 then return energy end
 if k==4 then return points end
 return mp
end
local manaSpells={Rejuvenation=true,Regrowth=true,["Healing Touch"]=true,["Moonkin Form"]=true,["Cat Form"]=true,["Bear Form"]=true,["Dire Bear Form"]=true}
function C_Spell.GetSpellPowerCost(id)
 if hiddenCost then error("protected cost") end
 if missingCost then return nil end
 local spell=book[id]
 local isForm=spell and (spell:find(" Form") or spell=="Shadowform")
 local t=manaSpells[spell] and 0 or kind
 local n=isForm and 30 or spell=="Barkskin" and 0 or spell==rescue and 25 or spell==sustain and 15 or 10
 if expensive and spell==expensive then n=99 end
 if customCost and spell==chain:match("[^,]+") then n=customCost end
 if discount then n=math.floor(n*discount) end
 if freeCast then n=0 end
 return {{type=t,minCost=t==0 and n+7 or n,cost=t==0 and n or n+40},{type=t,requiredAuraID=7,hasRequiredAura=false,cost=200}}
end
