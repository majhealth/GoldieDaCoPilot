"""Regenerate the timeline from the categorized checklist or check it for drift."""
import argparse, datetime, hashlib, json, re
from pathlib import Path

docs = Path(__file__).resolve().parents[1] / 'docs'
plan = json.loads((docs / 'releases.json').read_text(encoding='utf8'))
target = docs / 'Releases.md'

def require(ok, message):
    if not ok:
        raise ValueError(message)

def render(source, plan):
    versions = {'Baseline': []}
    for phase in plan['phases']:
        v = phase['version']
        require(v not in versions, 'Duplicate version '+v)
        versions[v] = []
    seen = set()
    for line in source.splitlines():
        if not line.startswith('- ['):
            continue
        m = re.fullmatch(r'- \[([ x])\] \*\*(G\d+) · ([^*]+)\*\* (.+)', line)
        require(m, 'Missing ID or release on '+line)
        done, key, version, description = m.groups()
        require(key not in seen, 'Duplicate '+key)
        require(version in versions, 'Unknown release '+version)
        require(version != 'Baseline' or done == 'x', 'Schedule reopened baseline work for a release')
        seen.add(key)
        versions[version].append((key, done, description))
    require(seen, 'Empty checklist')
    done_ids = {k for rows in versions.values() for k,status,_ in rows if status=='x'}
    coverage = (docs/'Farm-coverage.md').read_text(encoding='utf8')
    review = (docs/'Video-review.md').read_text(encoding='utf8')
    method_rows = [line for line in coverage.split('## Method register')[-1].splitlines() if line.startswith('| ')][2:]
    queue = review.split('## Method sign-off')[1].split('## Timestamp notes')[0]
    names = [line[6:] for line in queue.splitlines() if line.startswith('- [')]
    methods = {}
    for line in method_rows:
        fields = [x.strip() for x in line.strip('|').split('|')]
        require(len(fields)==5 and all(fields), 'Missing method evidence')
        name, evidence, build, live, release = fields
        require(name not in methods, 'Duplicate method '+name)
        methods[name] = (evidence,build,live,release)
    require(names and sorted(names)==sorted(methods), 'Method register and visual queue differ')
    def verified(row):
        return row[0].startswith('Qualified') and all('](' in x for x in row)
    required_routes = {
        'G092': ("Dire Maul North / Tribute with inner-door bypass", "Dire Maul North / Mol'dar key and reduced tribute"),
        'G093': ("Dire Maul East / Lasher packs", "Dire Maul East / Lasher packs with Herbalism"),
    }
    for key, routes in required_routes.items():
        require(key in seen, 'Missing delivery commitment '+key)
        for name in routes:
            require(name in methods and key in methods[name][3], 'Missing route assignment '+name)
            if key in done_ids:
                require(verified(methods[name]), 'Missing playable release evidence for '+name)
    for key,prefix in [('G094','Lower Blackrock Spire / '),('G095','Maraudon / Princess loop')]:
        require(key in seen, 'Missing delivery commitment '+key)
        if key in done_ids:
            require(any(name.startswith(prefix) and verified(row) for name,row in methods.items()), 'Missing playable release evidence for '+key)
    if 'G091' in done_ids:
        require({'G092','G093','G094','G095','G096'} <= done_ids, 'Named delivery or discovery incomplete')
        for name,row in methods.items():
            if row[0].startswith('Excluded') and '](' in row[0]:
                continue
            require(verified(row), 'Unverified farm '+name)
    owners = {k:v for v,rows in versions.items() for k,_,_ in rows}
    follow = dict(zip("002 005 023 024 025 026 027 031 035 036 038 039 040 043 044 050 051 052 057 061 090".split(),
                      "003 006 075 074 075 075 075 032 065 037 041 072 072 001 045 078 055 056 058 060 065".split()))
    require(set(follow)=={k[1:] for k,_,_ in versions['Baseline']},'Missing baseline regression assignment')
    for record in ((docs/'Request-review.md').read_text(encoding='utf8'),coverage):
        for ref in re.findall(r'\bG[0-9]+\b',record):
            require(ref in seen, 'Missing checklist reference '+ref)
    qualified = {}
    for name,row in methods.items():
        refs = set(re.findall(r'\bG[0-9]+\b',row[3]))
        require(refs or '](' in row[3], 'Unscheduled method '+name)
        if row[0].startswith('Qualified'):
            delivery = refs - {'G001','G091','G096'}
            require(len(delivery)==1, 'Qualified method needs one delivery assignment '+name)
            key = delivery.pop()
            require(key not in qualified and owners[key]!='Baseline', 'Missing distinct delivery sprint for '+name)
            qualified[key]=name
    require(all('G'+k in seen for k in follow.values()),'Missing follow-up')
    start = datetime.date.fromisoformat(plan['start'])
    out = ['# GoldieDaCoPilot release schedule', '',
           '[Category checklist](Delivery.md) · [Release process](Release-process.md) · [Video register](Video-review.md)', '',
           'Targets use two-week sprints. Dates are forecasts, not publication approvals. Each release depends on the previous candidate passing its checks. A missed gate holds the build. Record delays explicitly instead of silently moving dates.', '',
           '| Version | Target | Deliverable | Scope | Checked |',
           '| --- | --- | --- | --- | --- |']
    details = []
    active = []
    for i, phase in enumerate(plan['phases']):
        v = phase['version']
        rows = versions[v]
        require(rows, 'Empty release '+v)
        state = phase['state']
        require(state in ('Active','Frozen','Planned','Released'), 'Invalid state')
        if state == 'Active':
            active.append(v)
        signature = {k:hashlib.sha256(d.encode()).hexdigest() for k,_,d in rows}
        if 'lock' in phase or state != 'Planned':
            require(phase.get('lock') == signature, 'Frozen scope changed for '+v+'. Schedule new work separately.')
        count = sum(done=='x' for _,done,_ in rows)
        if state == 'Released':
            require(count == len(rows) and phase.get('evidence'), 'Missing sign-off for '+v)
        date = start + datetime.timedelta(days=plan['days']*(i+1)-1)
        title = phase['title']
        out.append(f'| {v} | {date} | {title} | {state} | {count}/{len(rows)} |')
        details += [f'## {v} · {title}', '', phase['gate'], '']
        if phase.get('evidence'):
            details += [phase['evidence'], '']
        for k,done,d in rows:
            details.append(f"- **{k}** · {'Checked' if done=='x' else 'Open'} · {d}")
        details.append('')
    require(len(active)==1, 'Exactly one active release required')
    order = [dict(Released=0, Active=1, Frozen=2, Planned=3)[p['state']] for p in plan['phases']]
    require(order == sorted(order), 'Release phases out of order')
    out += ['', '**Current priority** · '+active[0], '', 'Already verified before scheduling · '+', '.join(k for k,_,_ in versions['Baseline']), '']
    details += ['## Baseline regression assignments', '', 'Each prior result is retained. Its follow-up must pass independently in the listed release.', '',
                '| Verified baseline | Next check | Release |','| --- | --- | --- |']
    for key,_,desc in versions['Baseline']:
        nxt='G'+follow[key[1:]]
        details.append(f'| {key} · {desc} | {nxt} | {owners[nxt]} |')
    return '\n'.join(out+details).rstrip()+'\n'

def regression(source):
    for key in ('G092','G093'):
        line_start = '- [ ] **'+key+' '
        if line_start not in source:
            continue
        try:
            render(source.replace(line_start, '- [x] **'+key+' '),plan)
        except ValueError as exc:
            require('Missing playable release evidence' in str(exc), str(exc))
        else:
            # A complete evidence set may legitimately precede the checkbox.
            require('Pending' not in '\n'.join(r for r in (docs/'Farm-coverage.md').read_text(encoding='utf8').splitlines() if r.startswith('| ') and key in r), 'Premature variant sign-off')
    line = next(x for x in source.splitlines() if x.startswith('- [ ]') and ' · '+next(p['version'] for p in plan['phases'] if p['state']=='Active')+'**' in x)
    for bad in (source.replace('G100 ·','G999 ·'), source+'\n'+line, source+'\n- [ ] Unassigned',
                source.replace(line, line+' Extra scope'), source.replace(line, ''),
                source+'\n'+re.sub(r'G[0-9]+', 'G9999999', line)):
        try:
            render(bad,plan)
        except ValueError:
            continue
        raise AssertionError('Invalid intake accepted')
    if 'G09' not in line:
        render(source.replace(line,line.replace('[ ]','[x]')),plan)

if __name__ == '__main__':
    flags = argparse.ArgumentParser()
    flags.add_argument('--write', action='store_true')
    args = flags.parse_args()
    source = (docs/'Delivery.md').read_text(encoding='utf8')
    for f in ('README.md','release/Description.md','release/CurseForge.md','docs/Installation.md','docs/Route.md','docs/Ledger.md','docs/Safety.md'):
        copy = (docs.parent/f).read_text(encoding='utf8')
        for old in ('DungeonNav','Dungeon Maps Navigation','RareScanner','Naowh Forever Dungeon Journal','Ellesmere protections','Naowh locks'):
            require(old.casefold() not in copy.casefold(), 'Retired integration in '+f)
    text = render(source,plan)
    if any(line.startswith('- [ ]') and ' · '+next(p['version'] for p in plan['phases'] if p['state']=='Active')+'**' in line for line in source.splitlines()):
        regression(source)
    if args.write:
        target.write_bytes(text.encode())
    require(target.read_text(encoding='utf8') == text, 'Run python tests/releases.py --write and review the timeline')
    print('Release assignments, frozen scopes and timeline verified')
