"""Compare pin pools using the same pose grid, scan budget and marker noise."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
import sys,re
p=(Path(__file__).resolve().parents[1]/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
src=p[p.index("local locator={}"):p.index("do\n local S,N=C_SuperTrack")].replace("local extra={","locator.extra={").replace("{landmarks,extra}","{landmarks,locator.extra}")
extra=[]
if len(sys.argv)>1:
    for line in Path(sys.argv[1]).read_text(encoding='utf8').splitlines():
        if re.match(r'\s*\[\d+\] = {',line):
            i,_,_,x,y,z=map(float,re.findall(r'-?\d+(?:\.\d+)?',line.split('}')[0]))
            extra.append('{%d,%.1f,%.1f,%.1f}'%(i,x,y,z))
LuaRuntime().execute(src+"""
local more={"""+','.join(extra)+"""}
local function bench(label)
 local hits,total,scans,err,heading=0,0,0,0,0
 for _,pitch in ipairs({.12,.35,.65,1,1.35}) do
  for i=0,23 do
   local yaw=i*math.pi/12
   local seed={n=1237,w=826,z=16,pitch=pitch,yaw=yaw}
   local nodes=locator.plan(seed,nil,true,0)
   for trial=1,5 do
    local rows={}
    total=total+1
    for j,a in ipairs(nodes) do
     local dn,dw,dz=a[2]-seed.n,a[3]-seed.w,a[4]-seed.z
     local h=math.cos(yaw)*dn+math.sin(yaw)*dw
     local r=math.sin(yaw)*dn-math.cos(yaw)*dw
     local u,d=math.sin(pitch)*h+math.cos(pitch)*dz,math.cos(pitch)*h-math.sin(pitch)*dz+25
     local noise=.08*math.sin(trial*45+a[1])
     if d<0 then
      rows[#rows+1]=locator.bearing(a,1691.66667*math.atan2(r,-d)/math.rad(89)+noise,-705,1706.66667,720,15,90)
     elseif u>0 then rows[#rows+1]=locator.bearing(a,r*705/u+noise,705,1706.66667,720,15,90) end
     if (j>=9 and j%4==1) or j==28 then
      local p=locator.acquire(rows,25,seed,209)
      if p then
       hits=hits+1
       scans=scans+j
       err=err+math.sqrt((p.n-seed.n)^2+(p.w-seed.w)^2)
       heading=heading+math.abs((p.yaw-yaw+math.pi)%(2*math.pi)-math.pi)
       break
      end
     end
    end
   end
  end
 end
 print(label,#locator.nodes+#locator.extra,hits,total,scans/hits,err/hits,math.deg(heading/hits))
 if label=="expanded pool" then
  assert(hits==total and scans/hits<10 and err/hits<.3)
 end
end
-- A pin arrives every two frames at 60fps. Keep the previous position
-- for each batch while the camera rotates and the player runs at 7 yd/s.
local function turns()
 local count,miss,worst,gap,longest=0,0,0,0,0
 for _,pitch in ipairs({.12,.35,.65,1,1.35}) do
  for _,sign in ipairs({-1,1}) do
   gap=0
   for batch=0,9 do
    local seed={n=1218+batch*2.1,w=842-batch*.56,z=16,pitch=pitch,yaw=sign*batch*math.pi/5}
    local nodes=locator.plan(seed,nil,true,0)
    for j=1,9 do
     local a=nodes[j]
     local yaw=seed.yaw+sign*j*math.pi/45
     local dn,dw,dz=a[2]-seed.n-j*7/30,a[3]-seed.w+j*.56/9,a[4]-seed.z
     local h=math.cos(yaw)*dn+math.sin(yaw)*dw
     local r=math.sin(yaw)*dn-math.cos(yaw)*dw
     local u,d=math.sin(pitch)*h+math.cos(pitch)*dz,math.cos(pitch)*h-math.sin(pitch)*dz+25
     local ray
     if d<0 then ray=locator.bearing(a,1691.66667*math.atan2(r,-d)/math.rad(89),-705,1706.66667,720,15,90)
     elseif u>0 then ray=locator.bearing(a,r*705/u,705,1706.66667,720,15,90) end
     local result=locator.heading(ray,seed,25)
     count=count+1
     if result then
      worst=math.max(worst,math.deg(math.abs((result-yaw+math.pi)%(math.pi*2)-math.pi)))
      gap=0
     else
      miss=miss+1
      gap=gap+1
      longest=math.max(longest,gap)
     end
    end
   end
  end
 end
 print("moving heading",count,miss,worst,longest)
 assert(count==900 and miss<=135 and worst<.1 and longest<=3)
end
turns()
local saved=locator.extra
locator.extra={}
bench("original pool")
locator.extra=saved
bench("expanded pool")
if #more>0 then
 local seen={}
 for _,set in ipairs({locator.nodes,saved}) do for _,a in ipairs(set) do seen[a[1]]=true end end
 for _,a in ipairs(more) do if not seen[a[1]] then table.insert(locator.extra,a) end end
 bench("all available")
end
""")
