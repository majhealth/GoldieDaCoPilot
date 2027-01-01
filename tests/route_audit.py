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
    require([i for i,path in enumerate(p,1) if len(path)==1]==[6], "Chief should stay on terrace")
    require(p[4][0]==(924,1671) and p[4][-1]==(1162,1871),"Missing upper wall or yard")
    require(p[4][3:-1]==p[6][1:6][::-1],"Return does not reverse the guarded arch")
    require(distance((949,1866),p[6])<6,"Pool route misses brazier descent")
    for i in (1,2,3,6,7,8):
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


def filmed_exit(path):
    # North-up minimap, manual registration using pool corners, pillar,
    # sandstone walls and bridge. Relative pixels only, never native fixes.
    pixels=[(0,0),(8,10),(31,28),(55,45),(89,50),(115,44),(133,19),
            (157,33),(175,64),(179,96),(185,131),(182,167),(179,204),(176,239)]
    # Fit the two-axis scale to the existing pool and south entrance.
    dx,dy=1516-774,2908-1943
    scale=(dx*176+dy*239)/(176**2+239**2)
    trace=[(774+scale*x,1943+scale*y) for x,y in pixels]
    offsets=[distance(pos,path) for pos in trace]
    print("Feral return: pixels to map",round(scale,3),"offsets in yards", [round(o,1) for o in offsets])
    require(max(offsets[1:7])<16,"Turn beside the outcrop diverges from filmed return")
    require(max(offsets[7:])<30,"Filmed return misses recorded ravine")
    return trace


def motion(lua,trace):
    # Rounded XY only. A saved wall-stage re-entry, downsampled on straights.
    # Keep all observations around the two former handoff failures.
    wall=[
        (1532,2864),(1550,2805),(1553,2743),(1549,2683),(1553,2624),(1575,2570),
        (1577,2510),(1578,2448),(1588,2404),(1591,2394),(1593,2384),(1596,2374),
        (1598,2364),(1600,2354),(1602,2344),(1603,2334),(1600,2324),(1592,2317),
        (1583,2311),(1575,2304),(1567,2297),(1559,2291),(1550,2286),(1542,2279),
        (1515,2226),(1478,2178),(1465,2120),(1438,2064),(1432,2004),(1480,1969),
        (1541,1977),(1597,1954),(1591,1958),(1589,1954),(1568,1897),(1537,1845),
        (1500,1796),(1444,1748),(1398,1708),(1315,1646),(1298,1636),(1289,1631),
        (1280,1626),(1269,1622),(1262,1615),(1254,1609),(1245,1604),(1236,1598),
        (1229,1590),(1222,1583),(1214,1577),(1203,1570),(1194,1564),(1185,1559),
        (1177,1552),(1178,1539),(1174,1522),(1169,1540),(1150,1574),(1143,1582),
        (1136,1590),(1131,1599),(1125,1607),(1118,1615),(1110,1621),(1101,1625),
        (1091,1626),(1081,1625),(1071,1621),(1062,1617),(1052,1613),(1043,1608),
        (1034,1603),(1025,1599),(1016,1594),(1007,1589),(997,1584),(957,1577),
        (947,1580),(938,1585),(930,1592),(922,1598),(914,1605),(904,1608),
        (894,1611),(886,1618),(888,1628),(894,1637),(898,1646),(901,1656),
        (908,1664),(918,1666),
    ]
    # A separate recorded entry played in reverse. No recorded pool departure.
    reverse=[
        (1433,2000),(1423,2038),(1432,2068),(1443,2097),(1454,2127),(1465,2157),
        (1483,2181),(1512,2196),(1535,2239),(1531,2270),(1532,2302),(1532,2333),
        (1537,2366),(1553,2394),(1565,2424),(1576,2455),(1586,2484),(1588,2515),
        (1582,2545),(1576,2575),(1568,2605),(1556,2631),(1561,2661),(1550,2687),
        (1548,2720),(1539,2748),(1551,2776),(1551,2807),(1547,2838),(1532,2865),
        (1516,2903),
    ]
    steer=lua.execute("local locator,wall={},{}\n"
        +section('local entrance={','-- Navigation stages include')
        +section('local function nearest(', 'local hud')
        +section('local returnPath={}', '-- A pin identifies a landmark')
        +"""return function(s,x,y)
            local r=locator.recovery(s,x,y)
            return r~=nil,nearest(r or paths[s],x,y)
        end""")
    prev=0
    for i,(x,y) in enumerate(trace):
        recovery,u,v,gap,leg,sx,sy=steer(9,x,y)
        require(not recovery and leg>=prev, f"Reverse direction on filmed exit at {i}")
        if gap>12:
            require((u,v)==(sx,sy), "Exit rejoin misses nearest point")
        elif i+1<len(trace):
            nx,ny=trace[i+1]
            require((nx-x)*(u-sx)+(ny-y)*(v-sy)>0, f"Exit steers against rider at {i}")
        prev=leg
    for i,(x,y) in enumerate(wall):
        recovery,u,v,gap,leg,sx,sy=steer(4,x,y)
        require(recovery==(i<wall.index((1185,1559))), f"Wrong recovery at {x},{y}")
        require(gap<34 and math.dist((x,y),(u,v))<68, f"Distant steering at {x},{y}")
        if gap>12:
            require((u,v)==(sx,sy),"Off-route cue passed the nearest point")
    require(not steer(4,1645,2334)[0],"East shoulder override leaks beyond the recorded bend")
    prev=0
    for x,y in reverse:
        recovery,u,v,gap,leg,sx,sy=steer(9,x,y)
        require(not recovery and leg>=prev and gap<16,f"Exit rejoin at {x},{y}")
        require((u,v)==(sx,sy) if gap>12 else v>y, f"Exit aims away at {x},{y}")
        prev=leg
    require((u,v)==(1516,2908),"Exit does not finish at portal")
    print(f"Motion replay passed: {len(wall)} wall re-entry and {len(reverse)} reversed ravine samples")
    # The observed stage-3 return follows the same approach to Theka.
    # Replay as both stages, using their different handoff points.
    fork=[
        (1436,2015),(1448,1999),(1462,1982),(1481,1969),(1502,1975),(1523,1976),
        (1545,1975),(1565,1976),(1593,1976),(1597,1955),(1595,1934),(1585,1909),
        (1569,1896),(1555,1878),(1542,1861),(1528,1846),(1513,1830),(1497,1814),
        (1489,1806),(1482,1799),(1483,1780),(1446,1747),
    ]
    for stage,stop in [(2,(1483,1780)),(3,(1482,1799))]:
        for i,(x,y) in enumerate(fork):
            recovery,u,v,gap,*_=steer(stage,x,y)
            require(recovery==(i<fork.index(stop)), f"Bad stage {stage} fork handoff at {x},{y}")
            require(gap<20 and math.dist((x,y),(u,v))<40, f"Shortcut at {x},{y}")
            if x<1565 and y>1968:
                require(u>x,"Must travel east around the bend")
    detour=[
        (1500,1673),(1490,1677),(1478,1683),(1464,1687),(1453,1690),(1443,1693),
        (1432,1696),(1421,1699),(1410,1702),(1400,1699),(1389,1695),(1380,1690),
    ]
    for i,(x,y) in enumerate(detour):
        recovery,u,v,gap,*_=steer(3,x,y)
        require(recovery==(i<8) and u<x and gap<=12, f"Scarab detour at {x},{y}")
    for stage in (2,4,5,6,7,8,9):
        require(not steer(stage,*detour[0])[0],"Scarab detour leaked to another stage")
    require(not steer(3,1500,1630)[0],"Detour applied beyond recorded corridor")
    # Real stage-7 re-entry, terminating before the fork. No inference
    # of a walkable link to the pool or of a successful encounter.
    reentry=[
        (1518,2899),(1526,2869),(1537,2839),(1543,2807),(1545,2773),
        (1543,2741),(1543,2709),(1546,2677),(1551,2645),(1558,2615),
    ]
    for x,y in reentry:
        recovery,u,v,gap,*_=steer(7,x,y)
        require(recovery and gap<4 and v<y, f"Pool re-entry at {x},{y}")
    for stage in (5,6,7,8):
        require(not steer(stage,1427,2013)[0],"Unrecorded crossing after ravine")
    print(f"Detour replay passed: {2*len(fork)} fork, {len(detour)} scarab and {len(reentry)} pool re-entry cases")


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
    motion(lua,filmed_exit(paths[8]))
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
