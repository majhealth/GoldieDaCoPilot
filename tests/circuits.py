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
""")
