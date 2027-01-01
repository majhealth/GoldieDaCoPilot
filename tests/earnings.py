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


def parse_batch(text, batch, received):
    """Parse an untrusted single form answer before manual review, without evaluating it."""
    import re
    if len(text)>50000 or text.count(';')>=50:
        raise ValueError('Oversized answer')
    result=[]
    for line in text.split(';'):
        fields=line.split(',')
        if len(fields)<13 or any(not re.fullmatch(r'-?[0-9]{1,14}',v) for v in fields):
            raise ValueError('Malformed numeric answer')
        schema,route,version,cls,spec,seconds,net,receipt,raw,sold,settled,costs,count,*pairs=map(int,fields)
        if (schema,route,version)!=(2,209,1) or cls not in (1,2,3,4,5,7,8,9,11):
            raise ValueError('Unsupported method or class')
        for money in (raw,sold,settled,costs):
            number(money,0,10**10)
        if net!=raw+sold+settled-costs:
            raise ValueError('Receipt does not reconcile')
        number(spec,1,3)
        number(seconds,1,86400)
        number(net,-10**10,10**10)
        number(receipt,10**13,10**14-1)
        if len(pairs)!=2*count or len(set(pairs[::2]))!=count:
            raise ValueError('Invalid item count')
        items=[[number(i,1,99999999),number(q,1,999999)] for i,q in zip(pairs[::2],pairs[1::2])]
        result.append(["Zul'Farrak/Boss loop",version,number(batch),receipt,number(received),seconds,net,items,cls,spec])
    return result


trees = {
    1: ("Warrior","Arms","Fury","Protection"),
    2: ("Paladin","Holy","Protection","Retribution"),
    3: ("Hunter","Beast Mastery","Marksmanship","Survival"),
    4: ("Rogue","Assassination","Combat","Subtlety"),
    5: ("Priest","Discipline","Holy","Shadow"),
    7: ("Shaman","Elemental","Enhancement","Restoration"),
    8: ("Mage","Arcane","Fire","Frost"),
    9: ("Warlock","Affliction","Demonology","Destruction"),
    11: ("Druid","Balance","Feral","Restoration"),
}


def compile_rows(rows, allowed, asof, clears=None):
    number(asof)
    seen, totals, accepted = {}, {}, {}
    for row in rows:
        method, version, batch, receipt, finished, seconds, net, items, *identity = row
        if identity and (len(identity)!=2 or number(identity[0]) not in trees or not number(identity[1],1,3)):
            raise ValueError('Invalid run identity')
        if not isinstance(method,str) or (method, version) not in allowed:
            raise ValueError('Unknown method or version')
        for n in (version, batch, receipt, finished):
            number(n)
        if finished > asof:
            raise ValueError('Future report')
        number(seconds, 1, 86400)
        number(net, -10**10, 10**10)
        if type(items) is not list:
            raise ValueError('Invalid loot')
        pairs = sorted((number(item),number(quantity)) for item,quantity in items)
        if len({item for item,_ in pairs}) != len(pairs):
            raise ValueError('Duplicate item')
        signature = (method,version,seconds,net,pairs,identity)
        if receipt in seen:
            oldtime,oldbatch,oldsignature=seen[receipt]
            if oldsignature != signature:
                raise ValueError('Conflicting duplicate receipt')
            # Re-pasting cannot refresh an expired earnings sample or add a batch.
            if (finished,batch)>=(oldtime,oldbatch):
                continue
        seen[receipt] = (finished,batch,signature)
    for finished,batch,(method,version,seconds,net,_,identity) in seen.values():
        # A completed route stays possible after its earning data goes stale.
        if identity and clears is not None:
            cls, spec = identity
            name = trees[cls][0] + "/" + trees[cls][spec]
            counts = accepted.setdefault((method, version), {})
            counts[name] = counts.get(name, 0) + 1
        if asof-finished > 90*86400:
            continue
        g = totals.setdefault((method, version), [set(), 0, 0, 0, 0])
        g[0].add(batch)
        g[1] += 1
        g[2] += seconds
        g[3] += net
        g[4] = max(g[4], finished)
    result = []
    published = set()
    for (method, version), (batches, loops, seconds, net, latest) in sorted(totals.items()):
        if loops >= 30 and len(batches) >= 5:
            if method in published:
                raise ValueError("Select one release version per method")
            published.add(method)
            result.append(f'  [{json.dumps(method)}]={{version={version},loops={loops},'
                          f'batches={len(batches)},seconds={seconds},net={net},asof={latest}}},\n')
    # Publish only after validating the entire replacement. Never append to a
    # prior snapshot or retain an early promotion after a later conflict.
    if clears is not None:
        clears.clear()
        clears.update(accepted)
    return ''.join(result)


def snapshot(source, rows, asof):
    before, rest = source.split(start)
    old, after = rest.split(end)
    clears = {}
    text = compile_rows(rows, {("Zul'Farrak/Boss loop",1)}, asof, clears)
    prefix, tail = after.split("   local approved={")
    _, suffix = tail.split("}\n   local evidence,labels,community=", 1)
    by_method = {}
    for (method, version), counts in sorted(clears.items()):
        values = ",".join(f"[{json.dumps(name)}]={n}" for name,n in sorted(counts.items()))
        by_method.setdefault(method, []).append(f"[{version}]={{{values}}}")
    approved = [f"[{json.dumps(method)}]={{"+",".join(values)+"}" for method,values in by_method.items()]
    return (before+start+text+end+prefix+"   local approved={"+",".join(approved)
            +"}\n   local evidence,labels,community="+suffix)


def check():
    k = "Zul'Farrak/Boss loop"
    rows = [[k,1,i%5+1,i+1,100,300+10*i,10000,[[9467,1]]] for i in range(30)]
    def run(r):
        return compile_rows(r, {(k,1)}, 110)
    src = (root/"SoloGoldAtlas/Main.lua").read_text(encoding="utf8")
    clear = rows[0]+[11,2]
    one = snapshot(src, [clear]*30, 110)
    assert '["Druid/Feral"]=1' in one and start+end in one
    assert one == snapshot(one,[clear],110)
    assert '["Druid/Feral"]=1' not in snapshot(one,[],110)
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
        rows = json.loads(Path(path).read_text(encoding='utf8'))
        updated = snapshot(source.read_text(encoding='utf8'), rows, int(timestamp))
        source.write_bytes(updated.encode('utf8'))
