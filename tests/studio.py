from pathlib import Path
from lupa.lua51 import LuaRuntime
p=(Path(__file__).resolve().parent.parent/'ZulFarrakSolo/Main.lua').read_text(encoding='utf8')
L=LuaRuntime()
logic=p[p.rindex(' local class=select'):p.rindex(' local function read(hot)')]
ui=p[p.index(' local function paint(o,x') if ' local function paint(o,x' in p else p.index(' local function paint(o,r,g,b,a)',p.index('SLASH_ZFSOLOKEY1')):p.index(' local function drawShop()')]
L.execute("""
local cls,slot,combat="DRUID",1,false
function UnitClass()return cls,cls end
C_SpecializationInfo={GetActiveSpecGroup=function()return slot end}
function InCombatLockdown()return combat end
C_Spell={GetSpellInfo=function(s)return {spellID=1,iconID=42}end}
C_SpellBook={IsSpellKnown=function()return true end}
C_Item={GetItemCount=function()return 0 end}
local nodes,buttons={},{}
local m={}
function m:SetScript(k,v) self[k]=v end
function m:CreateTexture() return self end
function m:CreateFontString() return CreateFrame("Text") end
function m:SetText(t) self.text=t end
function m:IsMouseOver()return self.over end
function m:Show() self.visible=true end
function m:Hide() self.visible=false if self.OnHide then self:OnHide() end end
function m:SetEnabled(b)self.enabled=b end
function CreateFrame(t,n)
 local x=setmetatable({},{__index=function(_,k) if m[k] then return m[k] end if k:match("^Set") or k:match("^Register") or k=="EnableMouse" then return function()end end end})
 if t=="Button" then table.insert(buttons,x) end
 return x
end
UISpecialFrames={} SlashCmdList={} GameTooltip=CreateFrame()
local function find(t)for _,b in ipairs(buttons) do if b.text==t then return b end end error(t) end
local function click(t) local b=find(t) b:OnClick("LeftButton") end
local opts
""" + logic + """
local function setup()settings()end
local function config()end
""" + ui + """
openFlow()
assert(editor.visible and selected==1)
for _,b in ipairs(buttons)do if b.OnDragStart then table.insert(nodes,b)end end
assert(#nodes==18)
click("Return   On") click("Pre-pull    /    On")
click("Pack   /   3+ seen    >    Hurricane at feet")
click("Apply to this group") assert(flow.reform==false and flow.packAt==4 and not pullMacro(selected,flow,attacks()))
openFlow()
local first=nodes[1].name
nodes[1]:OnDragStart() nodes[3].over=true nodes[1]:OnDragStop() nodes[3].over=false
assert(nodes[3].name==first)
nodes[3]:OnClick("RightButton") assert(not nodes[8].name)
nodes[9]:OnDragStart() nodes[2].over=true nodes[9]:OnDragStop() nodes[2].over=false
assert(nodes[2].name==first)
click("Defaults") assert(nodes[1].name==first)
click("Next spec  >") assert(nodes[2].name=="Wrath")
click("Apply to this group") assert(selected==2 and not attacks():find("Insect Swarm"))
slot=2 settings() assert(selected==1 and attacks():find("Starfire"))
slot=1 settings() assert(selected==2)
openFlow() click("Hostile hover    On") click("Apply to this group") assert(not opts.ward)
openFlow() click("Revert") click("<  Previous") click("Close") assert(selected==2)
combat=true openFlow() assert(not editor.visible)
combat=false
local names={"Wrath","Moonfire","Starfire","Insect Swarm","Regrowth","Swiftmend","Healing Touch"}
C_SpellBook.GetNumSpellBookSkillLines=function()return 2 end
C_SpellBook.GetSpellBookSkillLineInfo=function(line)return {itemIndexOffset=0,numSpellBookItems=7,isOffSpec=line==2}end
C_SpellBook.GetSpellBookItemInfo=function(i)return {spellID=i,isOffSpec=i==3,itemType=i==4 and 99 or 1}end
C_Spell.GetSpellName=function(i)return names[i]end
Enum={SpellBookSpellBank={Player=1},SpellBookItemType={FutureSpell=99}}
ZFSoloLog={} settings() assert(selected==2 and not trained("Starfire") and not trained("Insect Swarm"))
assert(not attacks():find("Insect Swarm") and attacks():find("Wrath"))
local def=134384
C_ClassTalents={GetActiveConfigID=function()return 25 end}
C_Traits={GetConfigInfo=function()return {treeIDs={5}}end,GetTreeNodes=function()return {23}end,
 GetNodeInfo=function()return {ranksPurchased=5,activeEntry={entryID=9}}end,
 GetEntryInfo=function()return {definitionID=def}end}
C_SpellBook.GetNumSpellBookSkillLines=nil
ZFSoloLog={} openFlow()
nodes[1]:OnClick("RightButton")
click("Apply to this group")
assert(flow.custom and selected==1 and flow.steps[1]=="Insect Swarm")
local user=flow
local stamp=table.concat(user.steps,",")
def=134370 settings()
assert(selected==2 and not attacks():find("Insect Swarm") and not attacks():find("Starfire"))
def=134384 settings()
assert(selected==1 and flow==user and table.concat(flow.steps,",")==stamp)
C_SpellBook.GetNumSpellBookSkillLines=function()return 1 end
settings() assert(not attacks():find("Insect Swarm") and not attacks():find("Starfire") and attacks():find("Wrath"))
assert(table.concat(user.steps,",")==stamp)
openFlow() click("Defaults") click("Close") settings() assert(flow==user and table.concat(user.steps,",")==stamp)
C_SpellBook.GetNumSpellBookSkillLines=nil settings()
assert(attacks():find("Starfire") and flow==user)
print("Re-entry, respec, temporary missing talents and custom preservation passed")
print("Studio drag, insertion, deletion, defaults, groups, hostile hover, combat lock, inactive and future spell exclusion passed")
""")

# Test the combat display with a mocked secure state and readable health.
L.execute('''
local active,packNow,opts=true,true,{key="F6"}
local idx=3
local function read() return idx end
local function castingHint() end
local mockHot,remaining
local function hotStatus()return mockHot,remaining end
function InCombatLockdown() return true end
local tiles={}
for i=1,5 do
 tiles[i]={IsMouseOver=function()return false end,
 bg={SetColorTexture=function(self,r)self.red=r end},
 txt={SetText=function(self,v)self.value=v end},
 icon={SetTexture=function(self,v)self.value=v end}}
end
local b=tiles[1]
b.GetAttribute=function(self,k)return self.phase end
b.returnSpell="Moonkin Form" b.phase="unshifted" b.shiftTexture=2 b.baseTexture=1 b.baseLabel="F6"
''' + p[p.index(' local function tint()'):p.index(' local function create(i)')] + '''
tint() assert(b.txt.value=="Shift" and b.icon.value==2 and tiles[3].bg.red==.76)
opts.numbers=true b.showShift=false tint() assert(b.txt.value=="1 Form") opts.numbers=nil
idx=2 tint() assert(tiles[2].bg.red==.02 and b.bg.red==.035)
tiles[2].baseLabel="Sustain"
mockHot="Regrowth" remaining=7
idx=1 tint() assert(b.bg.red==.02 and tiles[5].bg.red==.035 and tiles[2].txt.value=="HoT 7")
remaining=nil idx=3 tint() assert(tiles[3].bg.red==.76 and tiles[2].txt.value=="HoT up")
mockHot=nil idx=2 tint() assert(tiles[2].bg.red==.02 and tiles[2].txt.value=="Sustain")
idx=1
b.phase="fight" tint() assert(b.txt.value=="F6" and b.icon.value==1 and tiles[5].bg.red==.02)
b.GetAttribute=function()error("restricted") end
idx=3 tint() assert(tiles[3].bg.red==.76)
print("Return tile, health priority and restored pack highlight passed")
''')
