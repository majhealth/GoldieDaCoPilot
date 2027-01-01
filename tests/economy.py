"""Audit per-route copper expectations independently of the live Lua calculation."""
from fractions import Fraction as Q
from math import isclose
from pathlib import Path

from lupa.lua51 import LuaRuntime


def audit():
    src = (Path(__file__).resolve().parents[1] / "SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
    z = LuaRuntime().execute(src[src.index("local ZFV={}"):src.index("-- Optional numeric reporting")] + "return ZFV")
    # Frozen, independently summed weighted copper per NPC. Keep the source
    # counts and valuation policy in docs/Earnings.md when rebasing.
    zf = {
        8127: Q("16345.2719"), 7272: Q("9596.1689"), 7271: Q("13329.0560"),
        7797: Q("16829.2059"), 7267: Q("24315.7837"), 7795: Q("12308.5819"),
        7273: Q("15468.5350"),
    }
    overlord = Q(351758579, 11403)
    zigris = Q(60315628 + 3*4567500, 12202)
    garden = 70 * Q(840*1728*2 + 558*3070*3//2 + 347*6142, 8168)
    cases = {
        "Zul'Farrak/Boss loop": (720, 0, 0, zf, 23),
        "Dire Maul North/Tribute with inner-door bypass": (900, 190000, 25000, {}, 0),
        "Dire Maul North/Mol'dar key and reduced tribute": (1020, 160000, 22500, {14326: Q(54875700, 3163)}, 10),
        "Dire Maul East/Lasher packs": (720, 0, 0, {13022: garden}, 3),
        "Dire Maul East/Lasher packs with Herbalism": (720, 0, 0, {13022: garden}, 3),
        "Maraudon/Princess loop": (720, 35000, 0, {}, 0),
        "Maraudon/Three bosses and herbs": (720, 81500, 0, {}, 0),
        "Lower Blackrock Spire/Wyrmthalak only": (720, 0, 0, {9568: overlord}, 7),
        "Lower Blackrock Spire/Two bosses": (720, 0, 0, {9568: overlord, 9736: zigris}, 14),
    }
    assert set(cases) == set(z.forecasts), "Each additional forecast needs an independent expectation"
    for name, (seconds, gross, costs, weights, item_count) in cases.items():
        f = z.forecasts[name]
        assert z.methods[name] and (f.seconds, f.gross or 0, f.cost or 0) == (seconds, gross, costs), name
        groups, seen = {}, set()
        for i in range(1, len(f.loot or [])+1):
            npc = f.loot[i]
            assert npc[1] not in groups and (npc.kills or 1) == (70 if npc[1] == 13022 else 1)
            groups[npc[1]] = 0
            for j in range(2, len(npc)+1):
                d = npc[j]
                pair = (npc[1], d[1])
                assert pair not in seen and 0 < d[2] <= 10000 and d[3] > 0 and (d[4] or 1) >= 1, pair
                seen.add(pair)
                groups[npc[1]] += (npc.kills or 1)*d[2]*d[3]*(d[4] or 1)/10000
        assert len(seen) == item_count and groups.keys() == weights.keys(), name
        for npc, expected in weights.items():
            assert isclose(groups[npc], float(expected), abs_tol=1e-7), (name, npc)
        per_cycle = (Q(gross-costs) + sum(weights.values()))/10000
        for cycle in (seconds, seconds+180, 600):
            f.seconds = cycle
            expected = per_cycle * min(5, Q(3600, cycle))
            assert isclose(z.forecast(name), float(expected), abs_tol=1e-9), (name, cycle)
        f.seconds = seconds
        print(f"{name}  {float(per_cycle):.4f}g/loop  {z.forecast(name):.2f}g/h")
    assert z.forecast("Unknown/Unknown") is None
    print("Nine route forecasts passed 27 cycle checks")


if __name__ == "__main__":
    audit()
