"""G118/G082: age one of five batches out of a zero-net route snapshot."""
from io import BytesIO
import json
from pathlib import Path
import sys
from zipfile import ZipFile

from lupa.lua51 import LuaRuntime

from earnings import compile_rows, root, start, end, snapshot


def verify_release(package, reviewed, asof):
    """Compare packaged evidence with a fresh compilation without writing any rows."""
    with ZipFile(package) as archive:
        if sorted(archive.namelist()) != ["SoloGoldAtlas/Main.lua", "SoloGoldAtlas/SoloGoldAtlas.toc"]:
            raise ValueError("Unexpected release contents")
        source = archive.read("SoloGoldAtlas/Main.lua").decode("utf8")
    if snapshot(source, reviewed, asof) != source:
        raise ValueError("Packaged evidence differs from reviewed data")


def check_archive(source, records, now):
    # Use distinct receipt times so recompiling tomorrow cannot silently redate the rate.
    rows = [r[:4] + [now - 20 - i] + r[5:] for i, r in enumerate(records)]
    published = snapshot(source, rows, now)
    assert f"loops=32,batches=5,seconds=9915,net=0,asof={now-20}" in published
    assert all(str(r[3]) not in published for r in rows)
    package = BytesIO()
    with ZipFile(package, "w") as archive:
        archive.writestr("SoloGoldAtlas/Main.lua", published)
        archive.writestr("SoloGoldAtlas/SoloGoldAtlas.toc", "Main.lua")
    verify_release(package, rows[::-1], now + 86400)
    corrected = [rows[0][:6] + [999] + rows[0][7:]] + rows[1:]
    for updated, at in ((corrected, now), (rows[2:], now), (rows, now + 90*86400), ([], now)):
        try:
            verify_release(package, updated, at)
        except ValueError as exc:
            assert "differs from reviewed data" in str(exc)
        else:
            raise AssertionError("Outdated release evidence accepted")
    print("Archive date, aggregate, correction, withdrawal and expiry checks passed")


def audit():
    route = "Zul'Farrak/Boss loop"
    now = 1800000000
    cutoff = now - 90 * 86400
    allowed = {(route, 1), (route, 2)}
    # Thirty recent rows in four batches. Two older rows are the fifth batch.
    # Earnings cancel exactly despite unequal durations and receipt amounts.
    rows = [[route, 1, i % 4 + 1, 10000000000000 + i, now,
             300 + i, 1000 if i % 2 else -1000, [], 4, 2] for i in range(30)]
    fifth = [[route, 1, 5, 20000000000000 + i, cutoff, 240,
              500 if i else -500, [], 8, 3] for i in range(2)]
    # An extra batch for another route version cannot unlock the first one.
    next_version = [[route, 2, 6, 30000000000000, now, 600, 500000, [], 1, 2]]
    source = (root / "SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
    check_archive(source, rows + fifth, now)
    begin = source.index(end, source.index(start))
    stop = source.index("\nend\n-- Optional numeric reporting", begin)
    for age in (0, 1):
        clears = {}
        records = rows + fifth + next_version
        report = compile_rows(records, allowed, now + age, clears)
        assert report == compile_rows(records[::-1], allowed, now + age)
        assert clears == {(route, 1): {"Rogue/Combat": 30, "Mage/Frost": 2},
                          (route, 2): {"Warrior/Fury": 1}}
        read = LuaRuntime().execute("""
local id="Zul'Farrak/Boss loop"
local ZFV={methods={[id]={version=1}}}
function ZFV.forecast() return 7 end
""" + start + report + source[begin:stop] + """
return function(now,private,version)
 ZFV.methods[id].version=version
 return ZFV.benchmark(id,now,private)
end
""")
        fallback = (7, "Estimate", 0)
        assert read(now + age, False, 1) == (fallback if age else (0, "Community", 32))
        assert read(now + age, True, 1) == fallback
        assert read(now + age, False, 2) == fallback
    both = rows + fifth + [[route, 2, i % 5 + 1, 40000000000000 + i, now,
                            300, 12345, []] for i in range(30)]
    for records in (both, both[::-1]):
        previous = {("previous", 1): {"Mage/Frost": 1}}
        try:
            compile_rows(records, allowed, now, previous)
        except ValueError as exc:
            assert "one release version" in str(exc)
        else:
            raise AssertionError("Two benchmarks would overwrite one Lua key")
        assert previous == {("previous", 1): {"Mage/Frost": 1}}
    print("Zero-net community benchmark, fifth-batch expiry and version isolation passed")


if __name__ == "__main__":
    audit()
    if len(sys.argv) > 1:
        # python tests/benchmark_expiry.py package.zip reviewed.json RELEASE_UNIX_SECONDS
        # Use - for a release with no reviewed contributions.
        package, reviewed, timestamp = sys.argv[1:]
        rows = [] if reviewed == "-" else json.loads(Path(reviewed).read_text(encoding="utf8"))
        verify_release(package, rows, int(timestamp))
        print("Packaged evidence matches the reviewed release dataset")
