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
assert(check(m,video).next=="gizlock")
local path={"entry","bridge","princess","loot","lake","rotgrip","rotgrip-loot","gizlock","final"}
assert(check(m,path).next=="herb-loot")
table.insert(path,5,"herb-loot")
assert(check(m,path).complete)
table.insert(path,6,"reset")
assert(not check(m,path).complete and not check(m,path).gathered)
local log={"entry","garden","pack","pack-loot","circuit","pack","last-pack","loot"}
assert(check(e,log).next=="pack-loot")
table.insert(log,7,"pack-loot")
assert(check(e,log).complete and check(e,log).packs==3)
assert(not check(h,log).complete)
table.insert(log,6,"herb-loot")
assert(check(h,log).complete and not check(e,log).gathered)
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
