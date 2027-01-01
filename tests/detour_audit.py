"""G009/G013. Offline ZF directions and optional rare detour regression."""
from route_audit import LuaRuntime, section, require


def main():
    lua=LuaRuntime(unpack_returned_tuples=True)
    steps,simulate=lua.execute(r"""
local db,live,run,step,ZFV={},true,{},1,{}
local now,combat,group,last=100,false,false,0
local function time() return now end
local GetTime=time
local function data() return db end
local function IsInGroup() return group end
local function InCombatLockdown() return combat end
local function noop() end
local save,place=noop,noop
local f={SetAlpha=noop,EnableMouse=noop,SetShown=noop}
local sounds=0
local function PlaySound() sounds=sounds+1 end
local label,note,panel={},{},{}
function label:SetText(t) self.text=t self.count=(self.count or 0)+1 end
function note:SetText(t) self.text=t end
function panel:IsShown() return true end
local seen,dead
local function UnitExists(unit) return unit=="nameplate19" and seen~=nil end
local function UnitIsDeadOrGhost() return dead end
local function UnitGUID() return "Creature-0-0-209-0-"..seen.."-0001" end
local function UnitAffectingCombat() return combat end
""" + section('local entrance={','-- Navigation stages include')
        + section(' function ZFV.noticeBusy()', ' veil:SetScript("OnUpdate"')
        + section('local rare={names=', '-- A read-only layer.')
        + r"""
return steps,function(s,id)
 now=now+30
 step=s
 run={stage=step,splitAt=83,splits={31},killed={[8127]=true}}
 rare.id=nil
 dead,seen=false,nil
 panel.wallText=(s==4 or s==5) and "Wall safety" or nil
 routeNote()
 local baseline=note.text
 local before=label.count or 0
 local protected=s==4 or s==5
 seen=id
 group=true rare.check("nameplate19") group=false
 assert(not run.rares,"Group sighting")
 ZFV.warn("Interrupt",now+4)
 assert(label.count==before+1)
 rare.check("nameplate19")
 assert(run.rares[id] and run.rares[id].stage==s)
 assert(not run.rares[id].alerted and label.text=="Interrupt")
 local early=note.text~=baseline
 now=now+3.99 rare.check()
 assert(label.count==before+1,"Rare overlapped active warning")
 now=now+.01 rare.check()
 local missedSound=false
 if protected then
  assert(label.count==before+1 and note.text==baseline and not run.rares[id].alerted)
 else
  assert(label.count==before+2 and label.text:find(rare.names[id],1,true))
  assert(note.text:find(steps[s][1],1,true) and note.text:find(rare.tips[id],1,true))
  assert(note.text:find("Loot") and note.text:find("resume"))
  local previous=sounds
  now=now+.1 ZFV.warn("Interrupt now",now+1)
  assert(label.text=="Interrupt now")
  missedSound=previous==sounds
  local after=sounds
  ZFV.warn("Interrupt now",now+1)
  assert(sounds==after,"Duplicated sound during an active cast")
 end
 -- Walk away and return. Sightings have no power over the ledger.
 seen=nil rare.check()
 assert(note.text==baseline,"Skipped detour held stale instructions")
 now=now+10
 seen=id rare.check("nameplate19") rare.check()
 assert(label.count==before+(protected and 1 or 4),"Repeated rare announcement")
 combat=true rare.check("nameplate19")
 now=now+4 dead=true rare.check("nameplate19")
 combat=false rare.check()
 assert(run.rares[id].dead and math.abs(run.rares[id].observedSeconds-4)<.001)
 assert(step==s and run.stage==s and run.splitAt==83 and run.splits[1]==31 and run.killed[8127])
 local stale=note.text~=baseline
 now=now+10
 local shown=label.count
 run={stage=s}
 ZFV.warn("Interrupt",now+2)
 dead=false seen=id rare.check("nameplate19")
 seen=nil now=now+3 rare.check()
 assert(label.count==shown+1 and note.text==baseline and not run.rares[id].alerted,
        "Queued a vanished rare after urgent warning ended")
 seen=id db.muteNotice=true
 local previous=sounds
 ZFV.warn("Interrupt",now+2)
 assert(sounds==previous,"Priority override ignored mute")
 db.muteNotice=nil
 return early,missedSound,stale
end
""")
    instructions=[
        ("patrol","stealth","wait","clear blockers","cave"),
        ("loot","fork","scarabs"),
        ("graveyard","leave graves closed","zombies"),
        ("gate","pot","slab","block","seam","dismount"),
        ("brazier","arch","skip the pyramid","shadowhunters"),
        ("terrace","adds","loot","both bosses"),
        ("arch","brazier","pool","patrol","gong"),
        ("gong","mallet","knockback","loot","ravine"),
        ("huts","arches","exit before resetting","gadgetzan","return"),
    ]
    early=muted=stale=0
    for index,words in enumerate(instructions,1):
        text=steps[index][3].lower()
        require(all(word in text for word in words),f"Missing route instructions on stage {index}")
        for rare in (10080,10081,10082):
            a,b,c=simulate(index,rare)
            early+=a
            muted+=b
            stale+=c
    print("Nine stages, 27 detours. Early note replacements:",early,
          "missed urgent sounds:",muted,"stale notes:",stale)
    require((early,muted,stale)==(0,0,0),"Detour priority or recovery failure")


if __name__=="__main__":
    main()
