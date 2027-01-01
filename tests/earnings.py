"""Compile reviewed, anonymous complete loops offline. Never execute submissions."""
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
start = ' ZFV.reports={\n'
end = ' }\n function ZFV.benchmark'


def number(n, lo=1, hi=2**53-1):
    if type(n) is not int or not lo <= n <= hi:
        raise ValueError('Invalid integer')
    return n


def compile_rows(rows, allowed, asof):
    number(asof)
    seen, totals = {}, {}
    for row in rows:
        method, version, batch, receipt, finished, seconds, net, items = row
        if (method, version) not in allowed:
            raise ValueError('Unknown method or version')
        for n in (version, batch, receipt, finished):
            number(n)
        if finished > asof:
            raise ValueError('Future report')
        number(seconds, 1, 86400)
        number(net, -10**10, 10**10)
        if type(items) is not list:
            raise ValueError('Invalid loot')
        for item, quantity in items:
            number(item)
            number(quantity)
        signature = row[:2] + row[4:]
        if receipt in seen:
            if seen[receipt] != signature:
                raise ValueError('Conflicting duplicate receipt')
            continue
        seen[receipt] = signature
        if asof-finished > 90*86400:
            continue
        g = totals.setdefault((method, version), [set(), 0, 0, 0, 0])
        g[0].add(batch)
        g[1] += 1
        g[2] += seconds
        g[3] += net
        g[4] = max(g[4], finished)
    result = []
    for (method, version), (batches, loops, seconds, net, latest) in sorted(totals.items()):
        if loops >= 30 and len(batches) >= 5:
            result.append(f'  [{json.dumps(method)}]={{version={version},loops={loops},'
                          f'batches={len(batches)},seconds={seconds},net={net},asof={latest}}},\n')
    return ''.join(result)


def check():
    k = "Zul'Farrak/Boss loop"
    rows = [[k,1,i%5+1,i+1,100,300+10*i,10000,[[9467,1]]] for i in range(30)]
    def run(r):
        return compile_rows(r, {(k,1)}, 110)
    assert not run(rows[:-1]+[rows[0]])
    assert not run([r[:2]+[1]+r[3:] for r in rows])
    assert not compile_rows(rows, {(k,1)}, 100+91*86400)
    assert 'seconds=13350,net=300000' in run(rows)
    assert run(rows)==run(rows+[rows[0][:2]+[6]+rows[0][3:]])
    for bad in (rows[0][:6]+[999,[]], rows[0][:7]+[[[True,1]]], [k,2]+rows[0][2:]):
        try:
            run(rows+[bad])
        except ValueError:
            continue
        raise AssertionError('Accepted invalid receipt')


if __name__ == '__main__':
    check()
    if len(sys.argv)>1:
        path, timestamp = sys.argv[1:]
        source = root/'SoloGoldAtlas/Main.lua'
        before, rest = source.read_text(encoding='utf8').split(start)
        old, after = rest.split(end)
        # Allow only reviewed release IDs, never an arbitrary submitted Lua key.
        text = compile_rows(json.loads(Path(path).read_text(encoding='utf8')),
                            {("Zul'Farrak/Boss loop",1)}, int(timestamp))
        source.write_bytes((before+start+text+end+after).encode('utf8'))
