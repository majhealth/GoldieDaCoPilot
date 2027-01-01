"""Offline ZF test. Supply a local anchors file only for the optional paired comparison."""
import re, sys
from pathlib import Path
from lupa.lua51 import LuaRuntime
p=(Path(__file__).resolve().parents[1]/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
src=p[p.index("local locator={}"):p.index("do\n local S,N=C_SuperTrack")]
rt=LuaRuntime()
rt.globals().comparison=None
if len(sys.argv)>1:
    # Numeric fields only. Never load third-party Lua or put its data in the ZIP.
    points=[]
    groups=Path(sys.argv[1]).read_text(encoding='utf8').split('AreaPOI =')
    assert len(groups)==2
    for kind,group in enumerate(groups):
        for line in group.splitlines():
            if re.match(r'\s*\[\d+\]',line):
                i,x,y,z,_=map(float,re.findall(r'-?\d+(?:\.\d+)?',line))
                points.append(rt.table_from([int(i)+kind*100000,x,y,z]))
    assert len(points)>=28
    rt.globals().comparison=rt.table_from(points)
    src=src.replace("local extra={","locator.extra={").replace("{landmarks,extra}","{landmarks,locator.extra}")
rt.execute(src+"""
local function assess(q)
 local rows={}

 for j=1,28 do
  local a=q[j]
  if a then
   rows[#rows+1]=a
  end
  if (j>=9 and j%4==1) or j==28 then
   local r=locator.acquire(rows,25,q.seed,209)
   if r then
    local e=math.sqrt((r.n-q.seed.n)^2+(r.w-q.seed.w)^2)
    return {1,e<=1 and 1 or 0,e,j}
   end
  end
 end
 return {0,0,0,28}
end
local function grid(test,use,paired)
 local cases={}
 for _,pos in ipairs({{1237,826},{1626,1091},{1577,957},{1662,912},{1871,1162},{1947,850},{1943,774}}) do
 for _,pitch in ipairs({.12,.35,.65,1,1.35}) do
 for i=0,23 do
 local yaw=(i+test*(paired and .137 or .129))*math.pi/12
 local seed={n=pos[1]+test*(paired and 2.4 or 7),w=pos[2]-test*(paired and 1.9 or 4),z=16+test*2,pitch=pitch+test*(paired and .008 or .017),yaw=yaw}
 local nodes=locator.plan(seed,nil,true,0)
 if use then
  local extended=locator.extend(nodes,seed,nil,1)
  assert(#extended==28)
  for k=1,9 do assert(extended[k]==nodes[k]) end
  for _,node in ipairs(locator.extend(nodes,seed,nil,nil)) do assert(not node[5]) end
  nodes=extended
 end
 for trial=1,5 do
 local q={seed=seed}
 for j,a in ipairs(nodes) do
 local dn,dw,dz=a[2]-seed.n,a[3]-seed.w,a[4]-seed.z
 local h=math.cos(yaw)*dn+math.sin(yaw)*dw
 local r=math.sin(yaw)*dn-math.cos(yaw)*dw
 local u,d=math.sin(pitch)*h+math.cos(pitch)*dz,math.cos(pitch)*h-math.sin(pitch)*dz+25
 local noise=.08*math.sin(trial*45+j+test*2.7)
 if d<0 then q[j]=locator.bearing(a,1691.66667*math.atan2(r,-d)/math.rad(89)+noise,-705,1706.66667,720,15,90)
 elseif u>0 then q[j]=locator.bearing(a,r*705/u+noise,705,1706.66667,720,15,90) end
 end
 cases[#cases+1]=q
 end end end end
 return cases
end
local function report(cases,label)
 local h,g,e,rear=0,0,0,0
 for _,q in ipairs(cases) do
 local m=assess(q)

 h=h+m[1] g=g+m[2] e=e+m[3]
 if m[1]==0 then
 local all=true
 for j=1,28 do if q[j] and not q[j].back then all=false end end
 if all then rear=rear+1 end
 end
 end
 print(label,h,g,e/h,rear) return h,g
end
for test=0,3 do
 local h,g=report(grid(test,false),'base')
 local expanded,accurate=report(grid(test,true),'reserve')
 assert(expanded>h and accurate>=g)
end
if comparison then
 local function paired(use)
  local hits,good=0,0
  for t=4,5 do
   local h,g=report(grid(t,use,true),use and "candidate" or "local reference pool")
   hits,good=hits+h,good+g
  end
  return hits,good
 end
 local h,g=paired(true)
 for i=1,28 do locator.nodes[i]=comparison[i] end
 locator.extra={}
 for i=29,#comparison do locator.extra[i-28]=comparison[i] end
 local base,within=paired(false)
 assert(h-base>=8.4 and g>=within,"ZF reference comparison below release margin")
end
""")
