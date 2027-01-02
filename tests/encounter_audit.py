"""G042/G070/G071. Replay actual encounter code in isolated Lua 5.1 sessions, no client input."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

source = (Path(__file__).resolve().parents[1] / "SoloGoldAtlas/Main.lua").read_text(encoding="utf8")


def section(start, end):
    i = source.index(start)
    return source[i:source.index(end, i)]


environment = """
local ZFV,step,db,run,live={},1,{},{},true
local now,combat,zone,dead,party,visible,busy=100,true,209,false,false,true,false
local messages,units={},{}
local function count() return #messages end
function ZFV.warn(s) table.insert(messages,s) end
function ZFV.endCast() end
function ZFV.noticeBusy() return busy end
function GetTime() return now end
time=GetTime
function InCombatLockdown() return combat end
function IsInGroup() return party end
function GetInstanceInfo() return nil,nil,nil,nil,nil,nil,nil,zone end
function CreateFrame()
 return {SetScript=function(f,k,v) f[k]=v end, RegisterEvent=function() end,
 IsShown=function() return visible end,SetText=function(f,s) f.text=s end}
end
local panel,note,nav=CreateFrame(),CreateFrame(),CreateFrame()
SoloGoldAtlasGuide=panel
SoloGoldAtlasLog=db
local function routeNote() end
local function stage(n) step=n end
function UnitExists(u) return units[u]~=nil end
function UnitName(u) return units[u].name end
function UnitHealth() return units.target.hp end
function UnitHealthMax() return 100 end
function UnitIsDeadOrGhost(u)
 if u=="player" then return dead end
 return units[u] and units[u].dead or false
end
function UnitAffectingCombat(u) return units[u] and not units[u].idle end
function UnitCanAttack(_,u) return units[u] and not units[u].friendly end
function UnitGUID(u) return "Creature-0-1-209-1-"..units[u].id.."-1234" end
local cast
function UnitCastingInfo()
 if cast then return "spell",nil,nil,nil,cast.finish*1000,nil,cast.key,cast.locked,cast.id end
end
""" + section("local steps={\n {\"Antu'sul\"", "-- Navigation stages") + \
    section("local rare={names=", "rare.tips=") + \
    section("function rare.unit(", "-- A read-only layer.") + \
    section("local encounterStage=", "-- Rejoin the scarab") + \
    section("local function guide(p)", "\n panel.cleanup=nil") + "\nend\n" + \
    section(' local w=CreateFrame("Frame")\n local leaving=false', ' local hooked') + """
local function health() watcher:OnEvent("UNIT_HEALTH","target") end
local function encounter(id,result)
 watcher:OnEvent(result==nil and "ENCOUNTER_START" or "ENCOUNTER_END",id,"Encounter",1,1,result)
end
local function expect(s)
 assert(messages[#messages] and messages[#messages]:find(s,1,true),s.." / "..tostring(messages[#messages]))
end
local function advance(s)
 now=now+s
 ticker:OnUpdate(s)
 alerts:OnUpdate(s)
end
"""


def replay(body):
    LuaRuntime().execute(environment + body)


# Run the production one-second completion gate without UI rendering or position polling.
completion = section('local function update(_,dt)\n if live and panel:IsShown()', '  run.last=time()')
replay("""
local function tally() end
local function tick()
""" + completion[completion.index('  pcall(rare.check)'):] + """
end
local function loot()
 for _,e in ipairs({"LOOT_READY","LOOT_OPENED","LOOT_CLOSED"}) do
  watcher:OnEvent(e)
  tick()
 end
end
-- A passing pack can interrupt the approach without becoming a boss or rare.
assert(steps[1][3]:find("patrol") and steps[2][3]:find("patrol") and steps[7][3]:find("patrol"))
units.target={id=1,name="Patrol caster",idle=true}
combat=false
watcher:OnEvent("PLAYER_TARGET_CHANGED")
tick()
assert(not rare.id and count()==0)
combat=true units.target.idle=false
alerts:OnEvent("UNIT_SPELLCAST_START","target","trash",8600)
expect("Fevered Plague")
units.target.dead=true health() loot()
combat=false tick()
assert(step==1 and not completed and not run.killed and not rare.id)

-- Late adds and loot events must not advance the guide while combat continues.
combat=true
encounter(595)
units.target={id=8127,name="Antu'sul",dead=true}
units.nameplate1={id=1,name="Servant of Antu'sul"}
units.nameplate2={id=2,name="Servant of Antu'sul"}
advance(1) expect("Multiple servants")
health() encounter(595,1)
expect("Clear surviving servants")
loot() guide()
assert(step==1 and completed==1 and note.text==aftermath[1])
units.nameplate2.name="Sul'lithuz Broodling"
advance(1) expect("Servant and broodlings")
stage(2)
units.nameplate1.dead=true
advance(1) expect("Clear the broodlings")
tick() assert(step==2 and completed==1)
units.nameplate2.dead=true combat=false
tick() tick() loot()
assert(step==2 and not completed)
local before=count()
advance(6) assert(count()==before)

-- Final loot cannot move the guide to the exit during the pool fight.
step=8 combat=true
encounter(594) encounter(594,1)
loot() guide()
assert(step==8 and completed==8 and note.text:find("before looting"))
combat=false tick() tick()
assert(step==9 and not completed)
""")
print("G042/G070 replay passed: patrol, late add overlap, stage change, combat loot and safe exit")


replay("""
for index,id in pairs({[1]=595,[2]=596,[3]=597,[6]=600,[7]=593,[8]=594}) do
 step=index
 units.target={id=steps[index][2],name=steps[index][1]}
 messages={} completed=nil
 encounter(id) encounter(id,0) encounter(999,1)
 assert(not completed and count()==0)
 zone=429 encounter(id,1) zone=209
 live=false encounter(id,1) live=true
 assert(not completed and count()==0)
 encounter(id) encounter(id,1) encounter(id,1)
 assert(completed==step and count()==1,steps[index][1].." duplicate")
 expect(aftermath[index] or "Chief down")
 if id==600 then
  panel.cleanup=nil
  encounter(id,1)
  assert(count()==1,"Chief success repeated after guide cleanup")
 end
 encounter(id) completed=nil messages={} dead=true
 encounter(id,1)
 assert(count()==0,steps[index][1].." player dead")
 dead=false completed=nil
 encounter(id) encounter(id,1)
 assert(count()==1,steps[index][1].." recovery")
end
-- Missing ENCOUNTER_END. A death may only credit the current boss.
for i=1,9 do
 step=i completed=nil run.killed=nil messages={}
 units.target={id=999,dead=true} health()
 assert(not completed and not run.killed)
 if steps[i][2]~=0 then
  units.target={id=steps[i][2]} health() assert(not completed)
  units.target.dead=true health() health()
  assert(completed==i and run.killed[steps[i][2]])
  assert(count()==(aftermath[i] and 1 or 0))
 end
end
""")

replay("""
step=5
encounter(600)
units.target={name="Ruuzlu",id=7797,dead=true}
health() guide()
assert(step==6)
units.target={name="Chief Ukorz Sandscalp",id=7267,hp=36}
guide() assert(count()==0)
units.target.hp=35
guide() guide() expect("Chief low") assert(count()==1)
encounter(600,0) encounter(600)
dead=true guide() assert(count()==1)
dead=false encounter(600,0) encounter(600) guide() assert(count()==2)
encounter(600,1) guide()
assert(panel.cleanup and note.text:find("Clear remaining adds"))
units.nameplate1={id=1,name="Sandfury Slave"}
advance(1) expect("Sandfury adds active")
""")

replay("""
units.target={id=8127,name="Antu'sul"}
local ncast,ninstant=0,0
for id,msg in pairs(casts) do
 ncast=ncast+1
 now=now+5 messages={}
 cast={id=id,finish=now+2,key=id,locked=false}
 alerts:OnEvent("UNIT_SPELLCAST_START","target","cast",id)
 alerts:OnEvent("UNIT_SPELLCAST_START","target","cast",id)
 assert(count()==1,id) expect(msg)
 cast=nil advance(3)
end
for id,msg in pairs(instant) do
 ninstant=ninstant+1
 now=now+5 messages={}
 alerts:OnEvent("UNIT_SPELLCAST_SUCCEEDED","target","cast",id)
 alerts:OnEvent("UNIT_SPELLCAST_SUCCEEDED","target","cast",id)
 assert(count()==1,id) expect(msg)
end
assert(ncast==13 and ninstant==6)
messages={} now=now+10
alerts:OnEvent("UNIT_SPELLCAST_START","target","cast",999)
assert(count()==0)
cast={id=11895,finish=now+2,key="missed",locked=true}
advance(.2) assert(count()==0)
cast.locked=false
advance(.2) advance(.2) expect("Interrupt Healing Wave") assert(count()==1)
units.nameplate1={id=1,name="Healing Ward"}
units.nameplate2={id=2,name="Servant of Antu'sul"}
alerts:OnEvent("NAME_PLATE_UNIT_ADDED","nameplate1")
advance(.7) assert(count()==1)
advance(1) expect("Destroy the healing ward")
assert(not activeCast and count()==2)
units.nameplate1=nil advance(1) expect("Switch to the summoned adds")
dead=true advance(6) assert(count()==3)
dead=false advance(1) assert(count()==4)
units.nameplate2.idle=true advance(6)
alerts:OnEvent("NAME_PLATE_UNIT_ADDED","nameplate2")
assert(count()==4,"Idle servant")
units.nameplate2=nil
cast={id=17843,finish=now+20,key="retarget",locked=false}
advance(.2) expect("Interrupt Flash Heal")
ticker:OnEvent("PLAYER_TARGET_CHANGED") assert(not activeCast)
advance(.2) assert(count()==5)
dead=true advance(.2) assert(not activeCast)
dead=false cast=nil
for _,mode in ipairs({"hidden","party","disabled","other","dead","friendly","idle"}) do
 visible=mode~="hidden" party=mode=="party" db.fullUI=mode=="disabled"
 zone=mode=="other" and 429 or 209 dead=mode=="dead"
 units.target.friendly=mode=="friendly" combat=mode~="idle"
 advance(10)
 alerts:OnEvent("UNIT_SPELLCAST_SUCCEEDED","target","cast",11902)
 assert(count()==5,mode)
end
""")

replay("""
for name,expected in pairs({
 ["Earthgrab Totem"]="Earthgrab totem active",
 ["Greater Healing Ward"]="Destroy the healing ward",
 ["Greater Healing Totem"]="Destroy the healing ward",
 ["Healing Ward"]="Destroy the healing ward",
 ["Ward of Zum'rah"]="Destroy Ward of Zum'rah",
 ["Servant of Antu'sul"]="Switch to the summoned adds",
 ["Sul'lithuz Broodling"]="Clear the broodlings",
 ["Sandfury Slave"]="Sandfury adds active",
}) do
 panel.chief=true messages={} now=now+10
 units.target={id=1,name=name,dead=true}
 alerts:OnEvent("PLAYER_TARGET_CHANGED")
 assert(count()==0,name)
 units.target.dead=false
 alerts:OnEvent("PLAYER_TARGET_CHANGED")
 alerts:OnEvent("PLAYER_TARGET_CHANGED")
 expect(expected) assert(count()==1,name)
end
""")

replay("""
for id,name in pairs(rare.names) do
 step=1 rare.id=nil units.target={id=id,name=name} messages={}
 combat=true rare.check()
 combat=false busy=true rare.check()
 busy=false step=4 rare.check() step=5 rare.check()
 assert(count()==0)
 step=7 rare.check() rare.check()
 expect(name) assert(count()==1 and step==7)
 units.target.dead=true rare.check()
 assert(not rare.id and run.rares[id].dead and step==7)
end
""")
print("G071 passed: 7 boss deaths, 6 encounter IDs, 19 spell triggers, recoveries, overlap and 3 rare detours")
