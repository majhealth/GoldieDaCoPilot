"""Exercise the two unpublished North routes with four independent door choices."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

src = (Path(__file__).resolve().parents[1] / "SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
LuaRuntime().execute(src[src.index("local ZFV={}"):src.index("-- Optional numeric reporting")] + """
local plan=ZFV.tributePlan
local compare=ZFV.tributeComparison
local options={pick=true,[4398]=true,[15871]=true}
local events={"entry","skip:14326","loot:18266","gate-open","past-slipkik","ramp"}
assert(not plan("not-a-tool",options))
assert(plan("charge",{[15871]=true}).blocked and plan("smith",{[4398]=true}).blocked)
assert(plan("pick",{}).blocked and plan("charge",nil).blocked)
assert(plan("guard",nil,{"entry","kill:14326","loot:18266"}).next=="loot:18268")
assert(plan("guard",nil,{"entry","loot:18268","kill:14326"}).next=="loot:18268")
assert(plan("guard",nil,{"entry","kill:14326","loot:18268"}).next=="loot:18266")
assert(plan("pick",options,{"entry","kill:14326"}).blocked)
local cast={unpack(events)}
table.insert(cast,"used:charge")
local wait=plan("charge",options,cast)
assert(wait.next=="inner-open" and not wait.text:find("Use one"))
assert(plan("charge",{},cast).next=="inner-open")
assert(plan("charge",{},events).blocked)
local conflict={unpack(cast)}
table.insert(conflict,"used:smith")
table.insert(conflict,"inner-open")
assert(plan("charge",options,conflict).blocked)
local reverse={unpack(events)}
for _,v in ipairs({"used:smith","used:charge","inner-open"}) do table.insert(reverse,v) end
assert(plan("charge",options,reverse).blocked,"mixed access must be rejected in either order")
assert(plan("charge",true,events).blocked)
table.insert(cast,"inner-open")
assert(plan("charge",options,cast).next=="past-captain")
assert(plan("charge",{},cast).next=="past-captain")
table.insert(cast,"reset-confirmed")
table.insert(cast,"past-captain")
assert(plan("charge",options,cast).next=="entry")
assert(plan("charge",{},cast).blocked)
table.insert(cast,"entry")
assert(plan("charge",options,cast).next=="skip:14326")
for _,pull in ipairs({"aggro:kreeg","aggro:fengus","aggro:slipkik","aggro:kromcrush","aggro:14326","observer-dead"}) do
 local log={"entry",pull,"entry","skip:14326","loot:18266"}
 assert(plan("pick",options,log).blocked,pull)
 table.insert(log,"reset-confirmed")
 table.insert(log,"entry")
 assert(plan("pick",options,log).next=="skip:14326")
 assert(plan("guard",nil,{"entry",pull}).blocked or pull=="aggro:14326")
end
assert(plan("guard",nil,{"entry","aggro:14326","kill:14326","loot:18268","loot:18266"}).text:find("northwest"))
for _,mode in ipairs({"pick","charge","smith","guard"}) do
 local log={}
 for i,v in ipairs(events) do
  if i==2 and mode=="guard" then
   table.insert(log,"kill:14326")
   table.insert(log,"loot:18268")
  else table.insert(log,v) end
 end
 local p=plan(mode,options,log)
 assert(p.step==6 and not p.blocked and p.next=="used:"..mode)
 assert(not ZFV.listings[p.id] and not ZFV.methods[p.id].profile)
 assert(ZFV.methods[p.id].method==(mode=="guard" and "Mol'dar key and reduced tribute" or "Tribute with inner-door bypass"))
 table.insert(log,"inner-open")
 table.insert(log,mode=="guard" and "used:pick" or "used:guard")
 assert(plan(mode,options,log).blocked)
 table.remove(log)
 assert(plan(mode,options,log).next=="used:"..mode)
 for _,v in ipairs({"used:"..mode,"inner-open","past-captain","king-down","observer-alive","king-loot","mizzle"}) do
  table.insert(log,v)
  local step=plan(mode,nil,log)
  assert(not step.blocked)
  if v=="king-down" then assert(step.text:find("survived")) end
  if v=="king-loot" then assert(step.text:find("Speak to Mizzle")) end
  if v=="mizzle" then assert(step.text:find("Open the tribute chest")) end
 end
 table.insert(log,"outside")
 assert(plan(mode,options,log).next=="tribute-loot")
 table.insert(log,"observer-dead")
 assert(plan(mode,options,log).blocked)
 table.remove(log)
 table.insert(log,"tribute-loot")
 assert(plan(mode,options,log).next=="outside")
 table.insert(log,"reset-confirmed")
 assert(plan(mode,options,log).next=="entry" and not plan(mode,options,log).complete)
 table.remove(log)
 table.insert(log,"outside")
 assert(plan(mode,options,log).next=="reset-confirmed")
 local reentry={unpack(log)}
 table.insert(reentry,"entry")
 assert(plan(mode,options,reentry).next=="outside")
 table.insert(reentry,"reset-confirmed")
 assert(not plan(mode,options,reentry).complete)
 table.insert(log,"reset-confirmed")
 assert(plan(mode,options,log).complete)
 assert(plan(mode,nil,log).complete)
 table.insert(log,"entry")
 local again=plan(mode,options,log)
 assert(again.step==2 and not again.complete and not again.blocked)
 if mode~="guard" then assert(plan(mode,nil,log).blocked) end
end
assert(not compare("smith") and not compare("charge",-1) and not compare("guard",0))
assert(not compare("pick",0,0) and not compare("pick",0,100,0/0))
assert(not compare("pick",0,false) and not compare("pick",0,900,false))
local pick,key,cutoff=compare("pick")
assert(pick==67 and math.abs(key-54.65268)<.001 and math.abs(cutoff-30868)<1)
assert(compare("charge",2500)==66)
assert(compare("smith",math.floor(cutoff))>key and compare("smith",math.ceil(cutoff))<key)
local fast,slow=compare("charge",2500,600,1200)
assert(fast==82.5 and math.abs(slow-46.455)<.01)
print("Tribute drafts passed: four access plans, key/door/chest evidence, exit, reset, break-even")
""")
