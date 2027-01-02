"""Replay actual ZF encounter handlers, native loot provenance and warning priority."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

source = (Path(__file__).resolve().parents[1]/"SoloGoldAtlas/Main.lua").read_text(encoding="utf-8")


def section(a, b):
    return source[source.index(a):source.index(b, source.index(a))]


LuaRuntime().execute("""
local ZFV,run,step,live,db={}, {id=1},1,true,{}
local messages,plates,clock,dead,party,slots={},{},100,false,false,{}
local function data() return {history={run},openRun=run.id} end
function ZFV.warn(text) messages[#messages+1]=text end
function GetInstanceInfo() return nil,nil,nil,nil,nil,nil,nil,209 end
function IsInGroup() return party end
function InCombatLockdown() return true end
function GetTime() return clock end
time=GetTime
function UnitExists(u) return plates[u]~=nil end
function UnitCanAttack(_,u) return UnitExists(u) end
function UnitIsDeadOrGhost(u) return u=="player" and dead or u=="corpse" end
function UnitName(u) return plates[u] end
function UnitAffectingCombat(u) return UnitExists(u) end
function GetNumLootItems() return #slots end
function GetLootSlotLink(s) return slots[s][1] end
function GetLootSourceInfo(s) return unpack(slots[s],2) end
function CreateFrame()
 return {RegisterEvent=function() end,SetScript=function(f,k,v) f[k]=v end,IsShown=function()return true end}
end
local panel=CreateFrame()
SoloGoldAtlasGuide=panel
SoloGoldAtlasLog=db
local steps={{"Antu'sul",8127}}
""" + section("local rare={names=", "rare.tips=") +
section("function rare.unit(", "function rare.check(") +
section(" local function rememberDrop(", " local function receipt(") +
section("local encounterStage=", "local encounterHints=") +
section(" local w=CreateFrame(\"Frame\")\n local leaving=false", " local hooked") + """
local function finish(ok) watcher:OnEvent("ENCOUNTER_END",595,"Antu'sul",1,5,ok) end
finish(0) assert(not completed and #messages==0)
finish(1) finish(1) assert(completed==1 and #messages==1 and messages[1]:find("surviving"))
local function scan(text)
 local n=#messages
 clock=clock+1
 alerts:OnUpdate(1)
 if text then assert(#messages==n+1 and messages[#messages]:find(text),messages[#messages])
 else assert(#messages==n) end
end
plates.nameplate1="Servant of Antu'sul"
plates.nameplate2="Servant of Antu'sul"
plates.nameplate3="Greater Healing Ward"
scan("healing ward") scan()
plates.nameplate3=nil
scan("Multiple servants") scan()
plates.nameplate2="Sul'lithuz Broodling"
scan("Servant and broodlings")
plates.nameplate1=nil
dead=true scan()
dead=false scan("broodlings")
party=true scan()
party=false panel.cleanup=true plates.nameplate2="Sandfury Slave"
scan("Sandfury adds")
plates.nameplate2=nil
local link="|Hitem:123|h[Example]|h"
local guid="Creature-0-1-209-1-10082-002"
local function open()
 watcher:OnEvent("LOOT_CLOSED")
 watcher:OnEvent("LOOT_READY")
end
plates.nameplate1="Zerillis"
local reset,corpse=false,false
function UnitGUID()return guid end
function UnitIsDeadOrGhost(u)return u=="nameplate1" and corpse end
function UnitAffectingCombat()return not reset end
local function health()watcher:OnEvent("UNIT_HEALTH","nameplate1")end
do
 local original=guid
 for _,bad in ipairs({"Player-1-1234","Pet-0-1-209-1-10082-002","Creature-invalid","Creature-0-1-209-1-10082-","Creature-0-1-209-1-8127-002"}) do
  guid=bad
  assert(not rare.observe("nameplate1") and not run.rares)
 end
 guid=nil
 assert(not rare.observe("nameplate1") and not run.rares)
 local api=UnitGUID
 UnitGUID=nil
 UnitPlayerControlled=function() return true end
 assert(not rare.observe("nameplate1") and not run.rares)
 UnitPlayerControlled=nil
 UnitIsPlayer=function() return true end
 assert(not rare.observe("nameplate1") and not run.rares)
 UnitIsPlayer=nil
 assert(rare.unit("nameplate1")==10082)
 UnitGUID=api
 plates.nameplate1="Karaburan"
 guid="Creature-0-1-209-1-10081-002"
 assert(rare.unit("nameplate1")==10081)
 guid=original
 plates.nameplate1="Zerillis"
end
party=true health() assert(not run.rares)
party=false health() assert(run.rares[10082].engagedAt==clock)
clock=clock+6 reset=true health() assert(not run.rares[10082].engagedAt)
clock=clock+17 reset=false health()
clock=clock+9 corpse=true health() assert(run.rares[10082].observedSeconds==9)
slots={{link,guid,2}}
open()
rememberDrop(123,link,2)
watcher:OnEvent("LOOT_OPENED")
assert(rememberDrop(123,link,2)==false)
assert(not ZFV.rareReceipt(run,123,2))
assert(run.rares[10082].finds[123]==2 and run.finds["123|Example"].n==2)
assert(run.rares[10082].lootedAt==clock and run.rares[10082].deadAt==clock)
open() assert(not ZFV.rareReceipt({id=2},123,2))
watcher:OnEvent("PLAYER_LEAVING_WORLD") assert(not ZFV.rareReceipt(run,123,2))
open() assert(not ZFV.rareReceipt(run,123,1))
slots={{link,guid,2,guid,2}} open() assert(not ZFV.rareReceipt(run,123,2))
slots={{link,guid,2},{link,guid,2}} open() assert(not ZFV.rareReceipt(run,123,2))
slots={{link,"Creature-0-1-209-1-8127-002",2}} open() assert(not ZFV.rareReceipt(run,123,2))
slots={{link,guid,2}}
party=true open() assert(not ZFV.rareReceipt(run,123,2))
party=false
slots={{link,"Creature-0-1-429-1-10082-002",2}} open() assert(not ZFV.rareReceipt(run,123,2))
for _,npc in ipairs({10080,10081}) do
 slots={{link,"Creature-0-1-209-1-"..npc.."-002",1}}
 run.rares[npc]={stage=step,at=clock-12,engagedAt=clock-4}
 open()
 local before=run.finds["123|Example"].n
 assert(rememberDrop(123,link,1)==npc)
 assert(rememberDrop(123,link,1)==false)
 assert(run.finds["123|Example"].n==before+1)
 assert(run.rares[npc].observedSeconds==4 and run.rares[npc].finds[123]==1)
end
GetLootSourceInfo=nil open() rememberDrop(123,link,1)
assert(run.rares[10082].finds[123]==2 and run.finds["123|Example"].n==5)
""")
print("Encounter cleanup, ward priority, overlap and rare loot provenance passed")
