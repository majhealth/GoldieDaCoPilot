"""G007. Compare the shipped route with independent geometry checks and saved observations."""
import json
import math
from pathlib import Path

from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "SoloGoldAtlas/Main.lua").read_text(encoding="utf8")


def section(start, end):
    i = SOURCE.index(start)
    return SOURCE[i:SOURCE.index(end, i)]


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def points(row):
    return [(row[j], row[j+1]) for j in range(1, len(row), 2)]


def distance(p, path):
    """Distance in yards to a polyline, independent of Goldie's look-ahead steering."""
    best = math.dist(p, path[0])
    for (x, y), (u, v) in zip(path, path[1:]):
        dx, dy = u-x, v-y
        require(dx or dy, "Repeating point")
        t = max(0, min(1, ((p[0]-x)*dx + (p[1]-y)*dy)/(dx*dx+dy*dy)))
        best = min(best, math.dist(p, (x+t*dx, y+t*dy)))
    return best/2


def samples(path):
    yield path[0]
    for a,b in zip(path,path[1:]):
        n = max(1, math.ceil(math.dist(a,b)/4))
        for i in range(1,n+1):
            yield (a[0]+(b[0]-a[0])*i/n, a[1]+(b[1]-a[1])*i/n)


def landmarks(p):
    # Frozen corridor windows from the recorded map revision. The film supplies
    # landmark order and turns, never numeric coordinates.
    require([i for i,path in enumerate(p,1) if len(path)==1]==[5,6,7], "Invented terrace crossing")
    for i in (1,2,3,7,8):
        require(p[i-1][-1]==p[i][0], f"Gap after stage {i}")
    require(p[8][-14:]==p[0][:14][::-1], "Ravine does not retrace entry")
    for i,path in enumerate(p,1):
        for a,b in zip(path,path[1:]):
            require(0<math.dist(a,b)<=144, f"Discontinuity in stage {i}")
    jump=p[3]
    west=min(range(len(jump)), key=lambda i:jump[i][0])
    require(distance((886,1618),jump)<=3 and 0<west<len(jump)-1, "Missing hillside bend")
    require(distance((1091,1626),jump[:west+1])<=4, "Early turn before gate")
    require(math.dist(jump[-1],(912,1662))<=6 and jump[-1][0]-jump[west][0]>=18,
            "High block must follow the west bend")
    out=p[8][:-14]
    south=max(range(len(out)),key=lambda i:out[i][1])
    require(0<south<len(out)-1 and distance((1096,2157),out[:south+1])<=5,
            "Exit cuts the southern ruins")
    require(out[south][1]-out[-1][1]>100 and out[south][0]<out[-1][0],
            "Missing northeast turn toward fork")


def main():
    lua = LuaRuntime(unpack_returned_tuples=True)
    raw, curves, steps, convert, project = lua.execute(
        "local W,H=322,139 local locator={}\n"
        "local function GetTime() return 0 end local function IsMounted() return true end\n"
        "local function GetPlayerFacing() return 0 end\n"
        +section('local entrance={','-- Navigation stages include')
        +section('local bends={','-- Both overview sizes')
        +section('local function nativePosition()', 'local function pos()')
        +section('function locator.project(p,z)','local function bindFollowTile')
        +"return paths,bends,steps,nativePosition,locator.project")
    require([steps[i][2] for i in range(1,len(steps)+1)]==
            [8127,7272,7271,0,7797,7267,7795,7273,0], "Wrong boss or skip order")
    times=json.loads((ROOT/'docs/visual-routes.json').read_text(encoding='utf8'))["Zul'Farrak / Boss loop"]
    t=next(v['seconds'] for v in times if v['video']=='NBk53EO7ozQ')
    order=['entry','cave','scarab field','graveyard','carved slab','seam','terrace','pool','summon','final loot','finish']
    require(all(t[a]<t[b] for a,b in zip(order,order[1:])), "Footage chronology")
    paths=[points(raw[i]) for i in range(1,10)]
    landmarks(paths)
    # A direct jump to the block, a cut to the fork and a phantom wall
    # crossing must fail even when every map renderer shares the bad data.
    for i,bad in [(3,paths[3][:16]+paths[3][-1:]), (8,paths[8][:1]+paths[8][-14:]),
                  (4,[paths[3][-1],paths[4][0]])]:
        copy=paths[:]
        copy[i]=bad
        try:
            landmarks(copy)
        except ValueError:
            continue
        raise AssertionError(f"Missed shortcut in stage {i+1}")
    worst=0
    for i,path in enumerate(paths,1):
        rounded=points(curves[i])
        for a,b in ((rounded,path),(path,rounded)):
            worst=max(worst,max(distance(pt,b) for pt in samples(a)))
    require(worst<1.5, f"Follow path displaced by {worst:.2f} yd")
    # Recorded solutions from the portal and two rear-bearing fixtures in check.py.
    offsets=[]
    for n,w,x,y in [(1216,842,1516,2901.33),(1237.23,826.25,1547.50,2858.87),
                    (1254.37,818.15,1563.70,2824.59)]:
        lua.globals().UnitPosition=lambda unit:(n,w,16,209)
        fix=convert()
        require(math.dist((fix.x,fix.y),(x,y))<.02, "Native axes or world scale changed")
        offsets.append(distance((x,y), paths[0][:4]))
        require(offsets[-1]<20, "Observed entrance outside ravine")
        require(distance((x+80,y), paths[0][:4])>25,"40-yard lateral control accepted")
        for zoom in (.38,1.05):
            for angle in range(0,360,15):
                fix.f=math.radians(angle)
                draw=project(fix,zoom)
                for bearing in (0,math.pi/2,math.pi,-math.pi/2):
                    theta=fix.f+bearing
                    u,v=draw(x-20*math.sin(theta),y-20*math.cos(theta))
                    expect=(161-20*zoom*math.sin(bearing),139*.72-12.4*zoom*math.cos(bearing))
                    require(math.dist((u,v),expect)<.03,"Heading, handedness or scale drift")
    print("ZF route audit passed: 576 bearing projections, 3 shortcut controls, "
          f"max sampled curve drift {worst:.2f} yd, entrance offsets {[round(v,2) for v in offsets]} yd")


if __name__=="__main__":
    main()
