"""Sequential profile checks on the packaged Lua, with synthetic WoW APIs."""
from pathlib import Path
import re, argparse, hashlib, json, subprocess, sys, zipfile
from lupa.lua51 import LuaRuntime
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
ADDON=ROOT/'ZulFarrakSolo'
source=(ADDON/'Main.lua').read_bytes()
rows=[r.split('|') for r in (HERE/'profiles.txt').read_text(encoding='utf8').splitlines() if r and not r.startswith('#')]
extras={
'DRUID':'Wrath,Moonfire,Rejuvenation,Regrowth,Healing Touch,Barkskin,Bear Form,Cat Form,Claw,Hurricane',
'ROGUE':'Sinister Strike,Eviscerate,Evasion,Sprint,Vanish',
'MAGE':'Frostbolt,Fireball,Arcane Missiles,Mana Shield,Arcane Explosion,Blizzard,Flamestrike',
'HUNTER':'Auto Shot,Arcane Shot,Mend Pet,Feign Death,Raptor Strike,Multi-Shot,Volley',
'PRIEST':'Smite,Renew,Power Word: Shield,Flash Heal,Greater Heal',
'SHAMAN':'Lightning Bolt,Flame Shock,Earth Shock,Chain Lightning,Healing Wave,Lesser Healing Wave',
'PALADIN':'Judgement,Holy Strike,Flash of Light,Holy Light,Divine Shield',
'WARRIOR':'Heroic Strike,Demoralizing Shout,Shield Wall,Cleave,Thunder Clap,Sunder Armor',
'WARLOCK':'Drain Life,Shadow Bolt,Death Coil,Demon Armor,Corruption,Immolate,Rain of Fire'}
# Per-tree fingerprints from the reference data, independent of runtime dispatch.
expected=['7957d7812c14ed75f3aaa04f4f971ad9404e2f2d29705afff310f846a194d868', '9448da8995ae444ed54f2443bc1bc1bdd1317df2a658bc220808f11581b17b8b', 'dedc0cf4fc15e12a8f2d184b7cf1868824abc0371d78c34c2232b29f8ffeb14b']
section=source.decode('utf8').split('local treeByID={}')[1].split('}) do for _,id')[0]
nodes=[sorted(map(int,a.split(','))) for a in re.findall(r'\{([0-9,]+)\}',section)]
assert [hashlib.sha256(','.join(map(str,a)).encode()).hexdigest() for a in nodes]==expected, 'Talent map drift'
assert len(set(sum(nodes,[])))==467
def run(row):
    cls,spec,index,tree,chain,sustain,rescue,pack,prep,hp,manual=row
    spells=set(','.join([chain,sustain,rescue,pack,prep,extras[cls]]).split(','))-{'-','Healing potion','Healthstone'}
    L=LuaRuntime()
    g=L.globals()
    g.cls,g.spec,g.index=cls,spec,int(index)
    g.treeID=[134384,134399,134370][int(tree)-1] # synthetic tree 1/2/3 labels
    g.nodeIDs=L.table_from(nodes[int(tree)-1])
    g.otherID=nodes[int(tree)%3][0]
    g.shield=spec=='Protection'
    g.book=L.table_from(sorted(spells))
    g.chain,g.sustain,g.rescue,g.pack,g.prep=chain,sustain,rescue,pack,prep
    g.high,g.low=map(int,hp.split(','))
    L.execute((HERE/'client.lua').read_text(encoding='utf8'))
    L.execute(source.decode('utf8'))
    L.execute((HERE/'profile.lua').read_text(encoding='utf8'))
    return g.count
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--only',help='Exact class or class and spec, e.g. "Druid Balance"')
    parser.add_argument('--report',type=Path)
    parser.add_argument('--zip',type=Path)
    args=parser.parse_args()
    if not __debug__: sys.exit('Tests require assertions enabled')
    if len(rows)!=28 or len(set((r[0],r[1]) for r in rows))!=28 or {r[0] for r in rows}!=set(extras): sys.exit('Profile manifest incomplete')
    if args.zip:
        with zipfile.ZipFile(args.zip) as z:
            names=['ZulFarrakSolo/Main.lua','ZulFarrakSolo/ZulFarrakSolo.toc']
            if sorted(z.namelist())!=names or any(z.read(n)!=(ROOT/n).read_bytes() for n in names):sys.exit('ZIP is not identical to source')
    version=next(l.split(': ',1)[1] for l in (ADDON/'ZulFarrakSolo.toc').read_text().splitlines() if l.startswith('## Version:'))
    results=[]
    for row in rows:
        name=row[0].title()+' '+row[1]
        if args.only and args.only.lower() not in [name.lower(),row[0].lower()]:continue
        record=dict(tree_cases=len(nodes[int(row[3])-1]),profile=name,live='PENDING',manual=row[-1])
        try:
            record.update(assertions=run(row),offline='PASS')
        except Exception as exc:
            record.update(offline='FAIL',reason=str(exc))
        results.append(record)
        print(name,record['offline'],record.get('assertions',record.get('reason','')),flush=True)
    if not results: sys.exit('Unknown profile')
    shared={}
    if not args.only:
        for suite in ('check.py','studio.py'):
            shared[suite]='PASS' if subprocess.run([sys.executable,str(HERE/suite)],cwd=ROOT).returncode==0 else 'FAIL'
    data=dict(talent_definitions=sum(map(len,nodes)),version=version,sha256=hashlib.sha256(source).hexdigest(),shared=shared,profiles=results)
    if args.report: args.report.write_text(json.dumps(data,indent=2)+'\n',encoding='utf8')
    failures=sum(r['offline']!='PASS' for r in results)
    print(f'{len(results)-failures}/{len(results)} offline profile passes. Live checks pending.')
    sys.exit(int(failures>0 or 'FAIL' in shared.values()))
