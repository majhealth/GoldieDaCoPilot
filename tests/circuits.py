"""Reject proofs from a different route, partial loot or mixed attempts."""
from pathlib import Path
from lupa.lua51 import LuaRuntime
src = (Path(__file__).resolve().parents[1]/"SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
LuaRuntime().execute(src[src.index("local ZFV={}"):src.index("-- Optional numeric reporting")] + """
local caster="Dire Maul East/Caster route"
assert(not ZFV.listings[caster] and not ZFV.methods[caster].profile)
local seen={"entry","lamp","hydrospawn","price-edit","zevrim","trickster","pimgib","lethtendris","bag","journal"}
assert(ZFV.replay(caster,seen)[1]=="water-loot")
local sequence={"entry","lamp","hydrospawn","water-loot","zevrim","zevrim-loot","trickster","satyr-loot","pimgib","lethtendris","final"}
assert(ZFV.replay(caster,sequence)==nil)
sequence[11]="journal"
assert(ZFV.replay(caster,sequence)[1]=="final")
table.insert(sequence,8,"reset")
assert(ZFV.replay(caster,sequence)[1]=="entry")
local check=ZFV.circuit
local p="Maraudon/Princess loop"
local m="Maraudon/Three bosses and herbs"
local e="Dire Maul East/Lasher packs"
local h=e.." with Herbalism"
assert(not check("unknown",{}))
assert(not check(p,{"entry","bridge","princess","lake"}).complete)
assert(check(p,{"entry","bridge","princess","loot"}).complete)
local video={"entry","gizlock","final","bridge","princess","loot","lake","rotgrip","rotgrip-loot"}
assert(not check(m,video).complete)
local path={"entry","overlook","tag","gizlock","gizlock-loot","ridge","arena","rotgrip","princess","rotgrip-loot","loot","bank"}
assert(check(m,path).next=="herb-loot")
table.insert(path,5,"herb-loot")
assert(check(m,path).complete)
local short={"entry","bridge","princess","loot"}
assert(not check(p,short).routeComplete and not check(m,path).routeComplete)
local portal={"entry","scepter-portal","bridge","rising-bridge","grassy-arena","princess","loot"}
local lake={"entry","earth-song-falls","herb-loot","elementals","overlook","tag","gizlock","gizlock-loot","ridge","upper-path","arena","rotgrip","princess","rotgrip-loot","loot","low-passage","bank"}
assert(check(p,portal).routeComplete and not check(m,portal).routeComplete)
assert(check(m,portal).nextLandmark=="earth-song-falls")
assert(check(m,lake).routeComplete and not check(p,lake).routeComplete)
local swapped={unpack(lake)}
swapped[14],swapped[15]="loot","rotgrip-loot"
assert(check(m,swapped).routeComplete)
table.insert(swapped,"reset")
for _,v in ipairs(lake) do table.insert(swapped,v) end
assert(check(m,swapped).routeComplete)
for _,case in ipairs({{p,portal},{m,lake}}) do
 local method,steps=unpack(case)
 for index=1,#steps do
  local gap={unpack(steps)}
  table.remove(gap,index)
  assert(not check(method,gap).routeComplete,steps[index])
 end
end
for _,wrong in ipairs({"trickster","zevrim-loot","kill:9568","loot:9568","wyrmthalak","lake","bridge","hydrospawn","pack","herb-loot","garden","boss-loot"}) do
 local extra={unpack(portal)}
 table.insert(extra,3,wrong)
 assert(not check(p,extra).routeComplete,wrong)
end
local early={unpack(lake)}
table.remove(early,3)
table.insert(early,2,"herb-loot")
assert(check(m,early).complete and not check(m,early).routeComplete)
local noise={unpack(lake)}
table.insert(noise,2,"camera")
assert(check(m,noise).routeComplete)
local late={unpack(lake)}
table.insert(late,11,table.remove(late,10))
assert(check(m,late).complete and not check(m,late).routeComplete)
local stale={unpack(portal)}
table.insert(stale,"reset-confirmed")
for _,event in ipairs(short) do table.insert(stale,event) end
assert(check(p,stale).complete and not check(p,stale).routeComplete)
assert(check(p,stale).nextLandmark=="scepter-portal")
assert(not check(p,path).complete)
local wrongOrder={"entry","gizlock","final","bridge","princess","loot","herb-loot","lake","rotgrip","rotgrip-loot","gizlock","final"}
assert(not check(m,wrongOrder).complete and check(m,wrongOrder).conflict)
assert(not check(m,{"entry","bridge","princess","loot","lake","rotgrip","rotgrip-loot","gizlock","final","herb-loot"}).complete)
assert(ZFV.methods[p].stages[4][3]:find("Skip the lake"))
assert(ZFV.methods[m].stages[4][2]:find("Gizlock"))
table.insert(path,6,"reset")
assert(not check(m,path).complete and not check(m,path).gathered)
local log={"entry","garden","pack","pack-loot","circuit","pack","last-pack","loot"}
assert(check(e,log).next=="pack-loot")
table.insert(log,7,"pack-loot")
assert(check(e,log).complete and check(e,log).packs==3)
assert(not check(h,log).complete)
table.insert(log,6,"herb-loot")
assert(check(h,log).complete and not check(e,log).gathered)
assert(not check(e,log).complete)
-- Pickup evidence alone cannot prove the player followed the garden route.
local sparse={"entry","garden","pack","pack-loot","circuit","last-pack","loot"}
assert(check(e,sparse).complete and not check(e,sparse).routeComplete)
assert(not check(h,log).routeComplete and check(h,log).nextLandmark=="bent-tree")
local filmedGarden={"entry","garden","bent-tree","pack","pack-loot","circuit","lamp","pack","pack-loot","pillar","last-pack","loot"}
for _,event in ipairs({"kill:9568","princess","zevrim-loot","rotgrip"}) do
 local different={unpack(filmedGarden)}
 table.insert(different,4,event)
 assert(not check(e,different).routeComplete,event)
end
for _,id in ipairs({e,h}) do
 local track={unpack(filmedGarden)}
 if id==h then table.insert(track,7,"herb-loot") end
 local full=check(id,track)
 assert(full.routeComplete and full.checkedPacks==3 and full.packs==3 and not full.nextLandmark)
 for i=1,#track do
  local gap={unpack(track)}
  table.remove(gap,i)
  assert(not check(id,gap).routeComplete,id..i)
  local split={unpack(track)}
  table.insert(split,i,"reset-confirmed")
  if i>1 then assert(not check(id,split).routeComplete) end
 end
 assert(not check(id,{"group",unpack(track)}).routeComplete)
 assert(check(id,{"entry","garden","bent-tree","reset",unpack(track)}).routeComplete)
end
local sparseSites={"entry","garden","bent-tree","pack","pack-loot","circuit","lamp","pillar","last-pack","loot"}
assert(not check(e,sparseSites).routeComplete)
local reversed={unpack(filmedGarden)}
reversed[7],reversed[10]=reversed[10],reversed[7]
assert(not check(e,reversed).routeComplete)
local empty={unpack(filmedGarden)}
empty[5],empty[9],empty[12]="pack-empty","pack-empty","pack-empty"
local cleared=check(e,empty)
assert(cleared.routeComplete and cleared.checkedPacks==3 and cleared.packs==0)
for i=1,5 do
 table.insert(empty,7,"pack-loot")
 table.insert(empty,7,"pack")
 local varied=check(e,empty)
 assert(varied.routeComplete and varied.checkedPacks==3+i and varied.packs==i)
end
table.insert(empty,5,"pack-loot")
assert(not check(e,empty).routeComplete and check(e,empty).conflict)
assert(check(e,{"entry","garden","bent-tree","pack","pack-empty","circuit"}).nextLandmark=="lamp")
assert(check(e,{"entry","garden","bent-tree","pack","pack-empty","circuit","pack","lamp","pack-loot"}).nextLandmark=="pillar")
local plain={unpack(log)}
table.remove(plain,6)
local early={unpack(plain)}
table.insert(early,2,"herb-loot")
assert(not check(h,early).complete)
for _,bad in ipairs({"pack","last-pack","boss-loot","hydrospawn","zevrim","water-loot","satyr-loot"}) do
 local mixed={unpack(log)}
 table.insert(mixed,8,bad)
 assert(check(h,mixed).conflict and not check(h,mixed).complete)
 assert(check(h,{"entry",bad,"reset",unpack(log)}).complete)
end
table.remove(path,6)
for id,route in pairs({[p]=short,[m]=path,[e]=plain,[h]=log}) do
 assert(check(id,route).complete)
 for i=2,#route do
  for _,boundary in ipairs({"entry","reset","reset-confirmed","group"}) do
   local partial={unpack(route)}
   table.insert(partial,i,boundary)
   if boundary=="group" then table.insert(partial,i+1,"group-left") end
   if boundary~="entry" or i>2 then assert(not check(id,partial).complete,id..boundary..i) end
  end
 end
 assert(check(id,{"group","reset",unpack(route)}).grouped)
 assert(not check(id,{"group","reset",unpack(route)}).complete)
 assert(check(id,{"group","reset-confirmed","group-left",unpack(route)}).complete)
end
for _,key in ipairs({p,m,e,h}) do assert(not ZFV.listings[key]) end
print("Circuit replay passed for two garden and two Maraudon drafts")
local proof=ZFV.spireProof
local lbrs="Lower Blackrock Spire/"
local one=lbrs.."Wyrmthalak only"
local two=lbrs.."Two bosses"
local three=lbrs.."Three-boss proposal"
local filmed={"entry","mother","mother-loot","ramp","zigris","potions","city","pillar","loot"}
local pending,done=ZFV.replay(three,filmed)
assert(not pending and done==9 and not ZFV.listings[three])
filmed[7]="reset"
assert(ZFV.replay(three,filmed)[1]=="entry")
local routes={
 [one]={"entry","skip:10596","skip:9736","kill:9568","loot:9568"},
 [two]={"entry","skip:10596","kill:9736","loot:9736","kill:9568","loot:9568"},
 [three]={"entry","kill:10596","loot:10596","kill:9736","loot:9736","kill:9568","loot:9568"}
}
local landmarks={
 [one]={"entry","spider","skip:10596","skip","skip:9736","pillar","kill:9568","loot","loot:9568"},
 [two]={"entry","spider","skip:10596","zigris","kill:9736","potions","loot:9736","pillar","kill:9568","loot","loot:9568"},
 [three]={"entry","mother","kill:10596","mother-loot","loot:10596","ramp","zigris","kill:9736","potions","loot:9736","city","pillar","kill:9568","loot","loot:9568"}
}
for id,track in pairs(landmarks) do
 assert(proof(id,track).routeComplete and not proof(id,track).nextLandmark)
 assert(not proof(id,routes[id]).routeComplete)
 for i=1,#track do
  local partial={unpack(track)}
  table.remove(partial,i)
  assert(not proof(id,partial).routeComplete,id..i)
 end
 local late={unpack(track)}
 late[2],late[3]=late[3],late[2]
 assert(proof(id,late).complete and not proof(id,late).routeComplete)
 assert(proof(id,{"entry","group","group-left","reset-confirmed",unpack(track)}).routeComplete)
 assert(not proof(id,{"buyer-joined",unpack(track)}).routeComplete)
end
assert(proof(three,{"entry","mother","kill:10596","mother-loot","loot:10596"}).nextLandmark=="ramp")
assert(not proof("unknown",{}))
for id,events in pairs(routes) do
 assert(not ZFV.listings[id] and proof(id,events).complete)
 for other in pairs(routes) do
  if other~=id then assert(proof(other,events).conflict and not proof(other,events).complete) end
 end
 for index=1,#events do
  local gap={unpack(events)}
  table.remove(gap,index)
  assert(not proof(id,gap).complete)
  for _,split in ipairs({"reset","reset-confirmed","entry"}) do
   local interrupted={unpack(events)}
   table.insert(interrupted,index+1,split)
   if index>1 or split~="entry" then assert(not proof(id,interrupted).complete) end
  end
 end
 local grouped={unpack(events)}
 table.insert(grouped,#grouped-1,"buyer-joined")
 table.insert(grouped,"asking-price:150")
 local buyer=proof(id,grouped)
 assert(buyer.groupComplete and not buyer.complete and buyer.buyerIncome==0)
 assert(proof(id,{"group","reset",unpack(events)}).groupComplete)
 assert(proof(id,{"group","reset","group-left",unpack(events)}).complete)
 table.insert(grouped,"group-left")
 assert(proof(id,grouped).groupComplete)
end
local footage={"entry","target:9736","target:9568","loot:9568","reset","entry","kill:10596","loot:10596"}
assert(not proof(two,footage).complete and proof(three,footage).next=="kill:9736")
local mix={"entry","skip:10596","kill:9736","loot:9568","loot:9736","kill:9568","loot:9568"}
assert(proof(two,mix).conflict and not proof(two,mix).complete)
assert(not proof(one,{"entry","spider","skip","pillar","loot"}).complete)
print("LBRS solo, group, split attempts and per-boss receipts passed")
""")
