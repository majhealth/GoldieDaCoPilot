"""G076. No WoW process, user data, filesystem writes or addon dependencies."""
import ast
import re
from pathlib import Path

from lupa.lua51 import LuaRuntime


root = Path(__file__).resolve().parents[1]
folder = root / "SoloGoldAtlas"
assert {p.name for p in folder.iterdir()} == {"Main.lua", "SoloGoldAtlas.toc"}
toc = (folder / "SoloGoldAtlas.toc").read_text(encoding="utf8")
assert [line for line in toc.splitlines() if line and not line.startswith("#")] == ["Main.lua"]
assert re.findall(r"^## SavedVariables.*", toc, re.M) == ["## SavedVariablesPerCharacter: SoloGoldAtlasLog"]
assert not re.search(r"^## (?:Dependencies|RequiredDeps):", toc, re.M)
src = (folder / "Main.lua").read_text(encoding="utf8")
assert set(re.findall(r'\bSLASH_\w+\s*=\s*"([^"]+)"', src)) == {"/gdcfarm", "/goldatlas"}
assert not re.search(
    r"\b(?:Set(?:Override)?Binding\w*|SaveBindings|LoadBindings|CreateMacro|EditMacro|"
    r"DeleteMacro|RunMacro\w*|PlaceAction|PickupAction|UseAction|CastSpell\w*|"
    r"TargetUnit|TargetNearest\w*|TargetByName|StartAttack|AttackTarget|"
    r"(?:Enable|Disable)AddOn|SetCVar|SecureActionButtonTemplate|SecureHandler\w*)\b"
    r"|/(?:cast(?:sequence)?|target(?:exact)?|startattack|zfs)\b", src, re.I)

# Reuse only the static WoW API stub, never the previous suite's saved state.
ui = ast.parse((root / "tests/ui.py").read_text(encoding="utf8"))
stub, = [n.value for n in ast.walk(ui) if isinstance(n, ast.Constant)
         and isinstance(n.value, str) and "function CreateFrame(kind,name" in n.value]
stub = stub.split("SoloGoldAtlasLog={fight=")[0]
classes = dict(WARRIOR=1, PALADIN=2, HUNTER=3, ROGUE=4, PRIEST=5,
               SHAMAN=7, MAGE=8, WARLOCK=9, DRUID=11)


def login(cls, spec, saved=None):
    lua = LuaRuntime()
    g = lua.globals()
    g.cls, g.spec, g.standalone = cls, spec, True
    lua.execute(stub)
    assert g.SoloGoldAtlasLog is None
    if saved is not None:
        g.SoloGoldAtlasLog = lua.table_from(saved, recursive=True)
    lua.execute("""
    function print() end
    function GetPrimaryTalentTree() return spec end
    function PlaySound() notices=(notices or 0)+1 end
    sentinels={}
    for _,key in ipairs({"DBM","BigWigs","RareScanner","DungeonNav","EllesmereUI"}) do
      _G[key]=setmetatable({}, {
        __index=function() error("external read "..key) end,
        __newindex=function() error("external write "..key) end
      })
      sentinels[key]=_G[key]
    end
    """)
    lua.execute(src + "\n_test=ZFV")
    lua.execute("""
    event("PLAYER_LOGIN")
    event("PLAYER_ENTERING_WORLD",true,false)
    event("PLAYER_ENTERING_WORLD",false,true)
    local d=SoloGoldAtlasLog
    assert(not d.fight and not d.cameraProbe and not d.shareRuns)
    assert(not d.healAt and not d.profile)
    assert(not d.openRun and #d.entries==0)
    assert(SLASH_SGA1=="/gdcfarm" and SLASH_SGA2=="/goldatlas")
    SlashCmdList.SGA("menu")
    assert(SoloGoldAtlasHub.visible)
    local r={}
    _test.trackShare(d,r,true)
    assert(not r.share)
    _test.warn("Move away from the ward")
    assert(SoloGoldAtlasWarning.visible and SoloGoldAtlasWarning.label.text=="Move away from the ward")
    _test.clearNotice()
    assert(not SoloGoldAtlasWarning.visible)
    for key,sentinel in pairs(sentinels) do assert(_G[key]==sentinel and not next(sentinel)) end
    """)
    return lua


def snapshot(value):
    if hasattr(value, "items"):
        return {k: snapshot(v) for k, v in value.items()}
    assert isinstance(value, (int, float, str, bool))
    return value


def clean(lua):
    lua.execute("""
    local d=SoloGoldAtlasLog
    assert(#d.history==0 and #d.resets==0 and not next(d.minimum))
    assert(not d.zfVendor.pause and not d.zfVendor.reviewOnly and not d.zfVendor.allMargins)
    assert(not next(d.zfVendor.items) and not next(d.zfVendor.sales))
    assert(not d.zfVendor.keep and not next(d.zfVendor.quotes or {}) and not d.jump and not d.styles and not d.shopHidden)
    assert(not d.fullUI and not d.muteNotice and notices==1)
    """)


for cls, class_id in classes.items():
    for spec in range(1, 4):
        fresh = login(cls, spec)
        clean(fresh)
        fresh.execute("""
        local r={}
        _test.trackShare({shareRuns=true},r,true)
        assert(r.share.class==... and r.share.spec==spec)
        """, class_id)
        legacy = {
            "fight": {"minimum": {3928: 7}, "rotation": True},
            "cameraProbe": True, "resets": {1: 45}, "serial": 11,
            "history": {1: {"id": 11, "raw": 300, "sold": 80, "stage": 9,
                            "seconds": 602, "resetAt": 45, "splits": {1: 91},
                            "finds": {"test": {"id": 4338, "n": 4, "at": 23}}}},
            "zfVendor": {"items": {"old": {"id": 9640, "n": 1, "at": 12,
                                           "protectedByBags": True}},
                         "sales": {1: {"id": 123, "copper": 80}}, "reviewOnly": True,
                         "keep": {456: True}, "allMargins": True,
                         "quotes": {"4338|Cloth": {"market": {"value": 300, "since": 15}}}},
            "jump": {"x": 17, "y": 20}, "styles": {"Journal": 2, "Guide": 4},
            "shopHidden": True, "muteNotice": True, "noticeX": .25, "noticeY": .7,
        }
        upgraded = login(cls, spec, legacy)
        saved = snapshot(upgraded.globals().SoloGoldAtlasLog)
        for field in ("history", "serial", "jump", "styles", "shopHidden", "resets", "muteNotice",
                      "noticeX", "noticeY"):
            assert saved[field] == legacy[field], field
        assert saved["minimum"] == {3928: 7}
        assert upgraded.globals().notices is None
        vendor = saved["zfVendor"]
        for field in ("sales", "keep", "reviewOnly", "allMargins", "quotes"):
            assert vendor[field] == legacy["zfVendor"][field], field
        assert vendor["items"]["old"].get("manualReview")
        assert "protectedByBags" not in vendor["items"]["old"]
        # A different character sees none of the migrated history or options.
        clean(login("MAGE" if cls != "MAGE" else "ROGUE", 1))
        reloaded = login(cls, spec % 3 + 1, saved)
        assert snapshot(reloaded.globals().SoloGoldAtlasLog) == saved

print("G076 passed 27 clean installs, 27 upgrades, 27 alt logins and 27 new-VM spec reloads")

partial = login("HUNTER", 2, {
    "zfVendor": {"keep": {500: True}, "pause": True},
    "minimum": {3928: 3}, "fight": {"minimum": {3928: 9}},
})
partial.execute("""
local d=SoloGoldAtlasLog
assert(d.minimum[3928]==3 and not d.fight)
assert(d.zfVendor.pause and d.zfVendor.keep[500])
assert(not next(d.zfVendor.items) and not next(d.zfVendor.sales))
""")
print("Sparse vendor settings and newer pack targets survived migration")
