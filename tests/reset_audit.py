"""G032 / G069. Replay actual Lua handlers against a simulated clock, no WoW client."""

from pathlib import Path
from lupa.lua51 import LuaRuntime

SOURCE = (Path(__file__).resolve().parents[1] / 'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')


def section(start, end):
    at = SOURCE.index(start)
    return SOURCE[at:SOURCE.index(end, at)]


def main():
    runtime = LuaRuntime(unpack_returned_tuples=True)
    dispatch, reset_history, inspect, read_slot = runtime.execute(r"""
local now,map=10000,209
local function time() return now end
local function GetInstanceInfo() return nil,nil,nil,nil,nil,nil,nil,map end
local function InCombatLockdown() return false end
local function issecretvalue(value) return value=="private" end
local function CreateFrame()
 local f={events={}}
 function f:RegisterEvent(event) self.events[event]=true end
 function f:SetScript(script,fn) self[script]=fn end
 function f:fire(event,...)
  if self.events[event] then self.OnEvent(self,event,...) end
 end
 return f
end
local function UnitIsDeadOrGhost() return false end
local notices=0
local function print() notices=notices+1 end
local INSTANCE_RESET_SUCCESS="%s has been reset."
local Theme={apply=function() end}
local ZFV={}
local live,step,panel,rare=true,1,{},{}
local function stage(i) step=i end
""" + section("local function data()", "local function recordSale(")
        + """
local db=data()
local run=newEntry(db,now,100)
local frame,paused,resumingUI=CreateFrame(),nil,false
local function inside() return map==209 end
local function start()
 run=newEntry(data(),now,100,resumingUI)
 live=true
end
local function stop() live=false end
local C_Timer={After=function(_,callback) callback() end}
"""
        + section("local function sync()", "local function duration(s)")
        + section("local encounterStage=", "local encounterHints=")
        + section('local resetWatcher=CreateFrame(', 'SLASH_SGA1=')
        + section('function ZFV.finished(r)', 'function ZFV.sameRoute(')
        + r"""
local slots={hover=true}
local h={resetLights={}}
local GameTooltip={}
function GameTooltip:SetText(t) self.text=t self.rows={} end
function GameTooltip:AddLine(t) self.text=self.text.." "..t end
function GameTooltip:AddDoubleLine(k,v) self.rows[#self.rows+1]=v end
function GameTooltip:Show() end
for i=1,5 do
 local l={}
 function l:SetSize(w,h) self.w,self.h=w,h end
 function l:SetVertexColor(r,g,b) self.r,self.g,self.b=r,g,b end
 h.resetLights[i]=l
end
""" + section('  local function refreshLights()', '  slots:EnableMouse(true)')
        + r"""
local function drive()
 local ok=string.format(INSTANCE_RESET_SUCCESS,"Zul'Farrak")
 local function system(msg) resetWatcher:fire("CHAT_MSG_SYSTEM",msg) end
 local function unchanged()
  assert(db.openRun==run.id and not run.resetAt and #db.history==1 and #db.resets==0)
 end
 resetWatcher:fire("PLAYER_LOGIN")
 for _,pair in ipairs({{595,1},{596,2},{597,3},{600,5},{600,6},{593,7},{594,8}}) do
  local id=pair[1]
  step=pair[2]
  watcher:fire("ENCOUNTER_START",id,"name",1,1)
  if id==600 then assert(panel.chief) panel.late=true end
  watcher:fire("ENCOUNTER_END",id,"name",1,1,0)
  if id==600 then assert(not panel.chief and not panel.cleanup and not panel.late) end
  assert(step==pair[2] and not completed)
  unchanged()
 end
 step=1
 watcher:fire("ENCOUNTER_END",595,"name",1,1,1)
 assert(completed==1)
 unchanged()
 system(ok) -- a confirmation while still inside cannot reset this run
 unchanged()
 local original=run
 run.stage=2
 run.splits={23}
 for _,event in ipairs({"PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST"}) do
  watcher:fire(event) frame:fire(event) resetWatcher:fire(event)
  unchanged()
 end
 watcher:fire("PLAYER_LEAVING_WORLD")
 frame:fire("PLAYER_LEAVING_WORLD")
 map=1
 frame:fire("PLAYER_ENTERING_WORLD",false,false)
 assert(not live)
 for _,m in ipairs({"Reset failed", "Maraudon has been reset.", "private", ok.."!", "Too many instances"}) do
  system(m)
  unchanged()
 end
 now=now+120 map=209
 frame:fire("PLAYER_ENTERING_WORLD",false,false)
 assert(live and run==original and run.splits[1]==23 and run.stage==2)
 now=now+20
 frame:fire("PLAYER_LEAVING_WORLD")
 frame:fire("PLAYER_ENTERING_WORLD",false,true)
 assert(live and run==original and run.splits[1]==23 and run.stage==2)
 unchanged()
 map=1
 run.stage=1 run.seconds=140
 system(ok)
 assert(run.resetAt==now and not db.openRun and not ZFV.finished(run))
 assert(#db.resets==1 and notices==1)
 now=now+1 system(ok)
 assert(#db.resets==1)
 local duplicates=notices-1
 now=now+100 map=209
 local nextRun=newEntry(db,now,100)
 assert(nextRun~=run and #db.history==2 and #db.resets==1)
 nextRun.stage=9 nextRun.seconds=90
 now=now+90 map=1
 system(ok)
 assert(ZFV.finished(nextRun) and #db.resets==2)
 now=now+1 map=209
 local idle=newEntry(db,now,100)
 assert(newEntry(db,now+7200,100)~=idle and idle.closedForInactivity)
 assert(not idle.resetAt and #db.resets==2)
 return duplicates
end
return drive,function(...) db.resets={...} end,
 function(t)
  now=t
  local n,wait,_,free=capacity()
  refreshLights()
  return n,wait,free,GameTooltip.text
 end,
 function(i)
  local l=h.resetLights[i]
  return GameTooltip.rows[i],l.state,l.w,l.h,l.r,l.g,l.b
 end
""")
    duplicates=dispatch()
    assert duplicates==0, "Duplicate confirmation printed twice"
    # The oracle operates on expiry times independently of Lua's pruning and slotTime.
    # Exercise unseen history and over-capacity without filling from unrelated trackers.
    ticks=0
    for count in range(8):
        stamps=[10000+157*i for i in range(count)]
        reset_history(*stamps)
        moments={11100}
        for t in stamps:
            moments.update(t+offset for offset in (3299,3300,3301,3599,3600,3601))
        for now in sorted(moments):
            expiry=[t+3600-now for t in stamps if t+3600>now]
            visible=expiry[-5:]
            n,wait,free,title=inspect(now)
            assert "Local estimate" in title and "Earlier resets" in title and f"{free}/5" in title
            assert (n,wait,free)==(len(expiry),visible[0] if visible else 0,5-len(visible)), (count,now,n,wait,free)
            for i in range(5):
                seconds=visible[i] if i<len(visible) else 0
                if seconds==0:
                    expected=("Ready","ready",10,10,.24,.87,.55)
                else:
                    label=f"{seconds//60:02d}:{seconds%60:02d}"
                    expected=(label,"soon",10,6,1,.79,.18) if seconds<=300 else (label,"spent",10,3,1,.32,.32)
                actual=read_slot(i+1)
                assert actual==expected,(count,now,i,actual,expected)
                ticks+=1
    print(f"Reset replay passed seven failed encounter cases, re-entry and {ticks} slot snapshots")
    print("Duplicate confirmation suppressed and local-history warning shown")


if __name__=="__main__":
    main()
