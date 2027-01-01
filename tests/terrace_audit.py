"""Replay the recorded upper-wall fragments against both guide position sources.

Run python tests/terrace_audit.py with the regular Lua test dependency.
A change of objective is not proof of a kill, a jump landing or a traversable
link. The stage-five trace contains a substantial gap. Test the intervening corridor independently with the Feral minimap.
"""
import json
import math

from route_audit import ROOT, LuaRuntime, require, section


# Two separate pieces of one stage-five recording. Only XY was retained.
FRAGMENTS = [
    [(924,1671),(938,1673),(948,1670),(956,1676),(964,1684),(971,1692),
     (977,1700),(982,1710),(988,1719),(995,1726)],
    [(1028,1811),(1032,1821),(1032,1831),(1030,1842),(1031,1827),(1029,1816),
     (1023,1795),(1024,1785),(1030,1776),(1039,1772),(1048,1778),(1055,1786),
     (1062,1794),(1069,1802),(1076,1809),(1084,1816),(1092,1822),(1101,1829),
     (1109,1835),(1118,1841),(1127,1847)],
]


def make_replay():
    lua = LuaRuntime(unpack_returned_tuples=True)
    return lua.execute("""
        local panel,nav,note,rare,locator,db,step={},{},{},{},{},{},5
        local function noop() end
        local function demo() end
        local plot={goal={Hide=noop}}
        local dot={Hide=noop}
        panel.zoom={Hide=noop,Show=noop}
        function nav:SetText(t) self.text=t end
        function note:SetText(t) self.text=t end
        local function InCombatLockdown() return false end
        function locator.display() return locator.fix end
        function locator.read() return locator.fix end
        local function ribbon(p,x,y,gap,k,ax,ay,free)
            if wall.landing and step==5 then assert(free and not k)
            else assert(not free and k,"Missing filmed path") end
        end
    """ + section('local entrance={','-- Navigation stages include')
        + section('local function nearest(', 'local hud')
        + section('local function routeNote()', 'function rare.unit(')
        + section('local function distance(a,b)', 'local function resetWall()')
        + section('local returnPath={}', '-- Stage 4 is the only place')
        + """
        return steps,paths,function(s,x,y,bearing,reset)
            step=s
            if reset then
                wall={landing={x=x,y=y}}
                panel.wallText=nil
                panel.waitStage=nil
                routeNote()
            end
            nav.text=nil
            locator.fix={w=(3200-x)/2,n=(16000/3-y)/2,yaw=0}
            if bearing then waiting()
            else guide({x=x,y=y,f=0,age=0,err=0}) end
            return nav.text,note.text
        end
        """)


def main():
    steps,paths,guide=make_replay()
    route=json.loads((ROOT/'docs/visual-routes.json').read_text(encoding='utf8'))["Zul'Farrak / Boss loop"]
    timing=next(row['seconds'] for row in route if row['video']=='NBk53EO7ozQ')
    # Reviewed Warrior sequence in Video-review.md. The footage establishes
    # encounter order and landmark identity but supplies no numeric map fixes.
    require(113<=timing['seam']<=138 and 168<=timing['terrace']<=202
            and 205<=timing['pool']<=224, "Terrace chronology changed")
    for stage,words in [(5,('braziers','arch','shadowhunters')),(6,('terrace','adds')),
                        (7,('arch','brazier','drop','pool'))]:
        text=steps[stage][3].lower()
        require(all(w in text for w in words),f"Missing stage {stage} instructions")
        require((len(paths[stage])==2)==(stage==6),"Missing arch or pool route")
    start=FRAGMENTS[0][0]
    gap=math.dist(FRAGMENTS[0][-1],FRAGMENTS[1][0])/2
    require(45<gap<46,"Recording gap changed")
    for strategy in ('native','bearing','switch','alternating'):
        for part,fragment in enumerate(FRAGMENTS):
            for i,(x,y) in enumerate(fragment):
                bearing=(strategy=='bearing' or strategy=='switch' and (part or i>1)
                         or strategy=='alternating' and i%2==1)
                cue,note=guide(5,x,y,bool(bearing),part==0 and i==0)
                near=math.dist(start,(x,y))<28
                expected='jars' if near else 'braziers' if not part else 'arch'
                require(expected in cue.lower() and expected in note.lower(),
                        f"{strategy} at {x},{y} expected {expected}, got {cue!r}, {note!r}")
    # Pool center on six Feral frames at 506.75s through 531.75s.
    # Recover a second trace without importing the route as test inputs.
    from route_audit import distance,points
    upper=points(paths[5])
    for i,(px,py) in enumerate([(72,165),(51,153),(40,143),(32,129),(20,125)]):
        x,y=1158-4.55*(px-25),1871-4.55*(py-125)
        require(distance((x,y),upper)<18,f"Outside filmed upper passage {i}")
        for mode in (True,False):
            cue,_=guide(5,x,y,mode,False)
            require('arch' in cue or 'Boss area' in cue,cue)
    back=points(paths[7])
    for i,(px,py) in enumerate([(25,125),(39,135),(62,153),(71,126),(77,115),(96,105)]):
        x,y=1158-4.55*(px-25),1871-4.55*(py-125)
        require(distance((x,y),back)<14,f"Missed pool departure {i}")
        for mode in (True,False):
            cue,_=guide(7,x,y,mode,False)
            require('pool' in cue or (i==5 and 'Boss area' in cue),cue)
    for bearing in (True,False):
        guide(5,*start,not bearing,True)
        cue,note=guide(5,start[0]+28,start[1],bearing,False)
        require('braziers' in cue and 'braziers' in note, "Landing cue persists at 14 yards")
        cue,note=guide(5,*start,bearing,False)
        require('jars' not in cue and 'jars' not in note,"Expired landing cue returned")
        cue,_=guide(7,1129,1853,bearing,False)
        require('pool' in cue.lower(),"Missing pool direction on terrace departure")
    print(f"Passed 124 terrace replays, four handoff boundaries and two pool departure checks. "
          f"Native gap {gap:.2f} yards. 11 filmed samples replayed in both modes.")


if __name__=="__main__":
    main()
