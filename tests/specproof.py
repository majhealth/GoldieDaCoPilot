"""G108. Compile synthetic reviews into memory-only ZIPs and click the real class rows."""
import ast
from io import BytesIO
from zipfile import ZipFile

from lupa.lua51 import LuaRuntime

from benchmark_expiry import verify_release
from earnings import parse_batch, root, snapshot


def frame_stubs():
    # Reuse the UI suite's Lua client fixture without executing its test matrix.
    tree = ast.parse((root / "tests/ui.py").read_text(encoding="utf8"))
    fixture, = [s.value for s in ast.walk(tree) if isinstance(s, ast.Constant)
                and isinstance(s.value, str) and "function CreateFrame(" in s.value]
    return fixture


def package(source, reviews, now):
    archive = BytesIO()
    with ZipFile(archive, "w") as z:
        z.writestr("SoloGoldAtlas/Main.lua", snapshot(source, reviews, now))
        z.write(root / "SoloGoldAtlas/SoloGoldAtlas.toc", "SoloGoldAtlas/SoloGoldAtlas.toc")
    verify_release(archive, reviews, now)
    with ZipFile(archive) as z:
        code = z.read("SoloGoldAtlas/Main.lua").decode("utf8")
    assert all(str(row[3]) not in code for row in reviews)
    return code


def display(code, fixture, promoted):
    vm = LuaRuntime()
    vm.globals().cls = "HUNTER"
    vm.globals().standalone = True
    vm.globals().promoted = promoted
    vm.globals().print = lambda *args: None
    vm.execute(fixture)
    vm.execute(code + "\n_testAtlas=ZFV")
    vm.execute("""
StaticPopupDialogs={}
event("PLAYER_LOGIN")
event("PLAYER_ENTERING_WORLD")
SlashCmdList.SGA("menu")
local hub=SoloGoldAtlasHub
local route="Zul'Farrak/Boss loop"
local function inspect(class,spec,expected,source,video)
 local row
 for _,f in ipairs(frames) do
  if f.text==class and f.parent and f.parent.scripts.OnClick and f.parent.selected then
   row=f.parent
  end
 end
 assert(row and row.parent.visible,class)
 row.scripts.OnClick(row)
 assert(row.selected.visible)
 local mark,community,film
 for _,f in ipairs(frames) do
  local t=f.text or ""
  if f.parent==row and t:sub(1,#spec+2)==spec.."  " then mark=t end
  if f.parent==row.parent then
   if t:find("Community clear",1,true) then community=t end
   if t:find("Video clear",1,true) then film=t end
  end
 end
 assert(mark and mark:find(expected,1,true),tostring(mark))
 if source then assert(community and community:find(spec,1,true))
 else assert(not community,community) end
 if video then assert(film and film:find("Balance",1,true))
 else assert(not film,film) end
end
local function show(sharing,method,version)
 SoloGoldAtlasLog.shareRuns=sharing
 _testAtlas.methods[route].version=version
 hub.showSpecs(1,"Zul'Farrak",method)
 assert(hub.active==7)
end
local yes="ReadyCheck-Ready"
local no="ReadyCheck-NotReady"
for pass=1,2 do
 show(true,"Boss loop",1)
 inspect("Mage","Fire",promoted=="Fire" and yes or no,promoted=="Fire")
 inspect("Druid","Feral",promoted=="Feral" and yes or "?",promoted=="Feral",promoted=="Feral")
 inspect("Hunter","Survival","?")
 assert(select(2,_testAtlas.benchmark(route,time(),false))=="Estimate")
 show(false,"Boss loop",1)
 inspect("Mage","Fire",no)
 inspect("Druid","Feral","?")
 inspect("Druid","Balance",yes)
 show(true,"Graveyard",1)
 inspect("Mage","Fire","?")
 inspect("Druid","Feral","?")
 show(true,"Boss loop",2)
 inspect("Mage","Fire","?")
 inspect("Druid","Balance","?")
 inspect("Druid","Feral","?")
end
""")


def audit():
    now = 1800000000
    fixture = frame_stubs()
    source = (root / "SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
    # Synthetic blocker only in the test copy. No real method is labeled impossible.
    anchor = 'local confirmed={["Zul\'Farrak/Boss loop"]={'
    assert source.count(anchor) == 1
    source = source.replace(anchor, anchor + '\n    ["Mage/Fire"]={blocker="test",source="fixture"},')
    clear = parse_batch("2,209,1,11,2,320,88,12345678901234,88,0,0,0,0", 1, now)[0]
    corrected = clear[:-2] + [8, 2]
    empty = package(source, [], now)
    display(empty, fixture, None)
    first = package(empty, [clear, clear], now)
    assert first.count('["Druid/Feral"]=1') == 1
    assert first == package(first, [clear], now)
    display(first, fixture, "Feral")
    for rejected in ([clear, corrected], [[clear[0], 2] + clear[2:]],
                     [["Zul'Farrak/Graveyard"] + clear[1:]]):
        try:
            package(first, rejected, now)
        except ValueError:
            continue
        raise AssertionError("A conflicting or unsupported contribution was accepted")
    second = package(first, [corrected], now)
    display(second, fixture, "Fire")
    assert second == package(second, [corrected], now + 91 * 86400)
    withdrawn = package(second, [], now)
    assert withdrawn == empty
    display(withdrawn, fixture, None)
    print("G108 packaged class reports passed promotion, correction, withdrawal, privacy and method isolation")


if __name__ == "__main__":
    audit()
