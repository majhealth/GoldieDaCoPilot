"""Regenerate the timeline from the categorized checklist or check it for drift."""
import argparse, datetime, hashlib, json, re
from pathlib import Path

docs = Path(__file__).resolve().parents[1] / 'docs'
plan = json.loads((docs / 'releases.json').read_text(encoding='utf8'))
target = docs / 'Releases.md'

def require(ok, message):
    if not ok:
        raise ValueError(message)

def check_variants(methods, done_ids, resolved):
    # A named boss subset must not disappear from the catalog or silently
    # inherit another variant's evidence, even if assigned a later sprint.
    for key, dungeon, expected in (
        ('G094', 'Lower Blackrock Spire', ('Two bosses', 'Three-boss proposal', 'Wyrmthalak only')),
        ('G095', 'Maraudon', ('Princess loop', 'Three bosses and herbs')),
    ):
        prefix = dungeon + ' / '
        variants = {name for name in methods if name.startswith(prefix)}
        require({prefix + name for name in expected} <= variants, 'Missing route assignment '+key)
        if key in done_ids:
            for name in sorted(variants):
                require(resolved(name), 'Missing playable release evidence or exclusion for '+key+' '+name)

def check_film(method, evidence, reviewed, linked):
    # One film can cover multiple routes only with a separate review for each.
    ids = set(re.findall(r'youtube.com/watch[?]v=([A-Za-z0-9_-]{11})',evidence))
    require(ids and ids <= linked and ids <= reviewed.get(method,set()),
            'Missing completed video review for '+method)

def check_objective(group, name, targets, reviewed):
    # Milestones can be interleaved (for example gathering between pulls).
    run=group.get("review", {})
    require(run.get("video") in reviewed.get(name,set()), "No matching reviewed video for "+name)
    times=run.get("seconds",{})
    expected={"entry","finish",*targets.get(name,[])}
    require(expected<=set(times) and all(type(t) is int and t>=0 for t in times.values()),
            "Missing entry, objective or finish for "+name)
    require(times["entry"]<times["finish"] and min(times.values())==times["entry"]
            and max(times.values())==times["finish"], "Invalid footage bounds for "+name)

def check_winner_review(group, name, targets, reviewed, visual):
    check_objective(group, name, targets, reviewed)
    run=group['review']
    matches=[r for r in visual.get(name,[]) if r['video']==run['video']]
    require(len(matches)==1 and all(matches[0]['seconds'].get(k)==v for k,v in run['seconds'].items()),
            'Comparison differs from reviewed timeline for '+name)

def video_queue(text, leads):
    """An inspected mismatch cannot qualify a method or erase another pending film."""
    ids=set()
    for line in text.splitlines():
        if not line.startswith('- ['):
            continue
        match=re.match(r'^- \[([ x-])\] \[[^]]+\]\(https://www.youtube.com/watch\?v=([A-Za-z0-9_-]{11})(?:&[^)]*)?\)',line)
        require(match, 'Expected one video and review state per queue row')
        state,video=match.groups()
        ids.add(video)
        if state=='-':
            require(re.search(r'Inspected mismatch = \d+:[0-5]\d\s+\S.+',line) and 'Verified method' not in line,
                    'Inspected mismatch requires timestamp and reason')
    require(ids==leads,'Video queue and footage index differ')

def check_video_gate(complete, queue, reviewed, pending_methods, signed):
    require(signed<=set(reviewed), 'Method signed off without reviewed footage')
    if complete:
        require(not any(line.startswith('- [ ] ') for line in queue.splitlines()),
                'G001 has pending video inspections')
        require(pending_methods<=set(reviewed), 'G001 missing visual review for a non-excluded method')

def efficient_methods(comparisons, methods):
    """Compare pooled realized income over the whole cycle within each access group."""
    winners = set()
    seen = set()
    for group in comparisons:
        scope = tuple(group[k] for k in ('dungeon','build','objective','access'))
        require(all(isinstance(k,str) and k.strip() for k in scope) and scope not in seen, 'Missing or duplicate efficiency scope')
        seen.add(scope)
        totals = {}
        for loop in group['loops']:
            name = loop['method']
            require(name in methods and name.startswith(scope[0]+' / '), 'Unknown or unrelated method')
            require(loop.get('complete') is True and loop.get('evidence','').startswith('https://'), 'Missing complete-loop evidence')
            receipt, cost, seconds = (loop[k] for k in ('receivedCopper','costCopper','totalSeconds'))
            require(all(type(n) is int and n>=0 for n in (receipt,cost,seconds)) and seconds>0, 'Invalid currency or time')
            net, duration = totals.get(name,(0,0))
            totals[name] = net+receipt-cost,duration+seconds
        alt=group.get('alternative',{})
        floor=alt.get('netCopperPerHour')
        require(type(floor) is int and floor>0 and alt.get('evidence','').startswith('https://')
                and alt.get('effortReview','').strip() and type(alt.get('worthwhile')) is bool,
                'Missing alternative and effort review')
        best = group['incumbent']
        require(best in totals, 'Unmeasured incumbent')
        for name,(net,duration) in totals.items():
            if net*totals[best][1] > totals[best][0]*duration:
                best=name
        require(best==group['winner'], 'Lower yield or tied challenger selected')
        net,seconds=totals[best]
        if alt['worthwhile'] and net*3600>=floor*seconds:
            winners.add(best)
    return winners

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
    require('1.0' in versions and 'G112' in {k for k,_,_ in versions['1.0']}, 'Missing public v1 coverage gate')
    roster=set()
    for line in (docs/'Dungeons.md').read_text(encoding='utf8').split('\n|---|---|---|---|---|\n',1)[1].split('\n\n',1)[0].splitlines():
        name,method=[v.strip() for v in line.split('|')[1:3]]
        roster.add(name+(' '+method if name=='Scarlet Monastery' else ''))
    require(len(roster)>=34,'Incomplete dungeon roster')
    for file in ('README.md','docs/Home.md','release/Description.md'):
        entries=(docs.parent/file).read_text(encoding='utf8').splitlines()
        require('## Planned dungeons and wings for v1' not in entries and any('confirmed solo farms' in s for s in entries), 'Check curated scope in '+file)
    addon=(docs.parent/'SoloGoldAtlas/Main.lua').read_text(encoding='utf8')
    require(all(('{"'+name.replace('Scarlet Monastery ','Scarlet Monastery","')+'"') in addon for name in roster), 'Missing in-game dungeon')
    launch=next(i for i,p in enumerate(plan['phases']) if p['version']=='1.0')
    if 'G112' in done_ids or plan['phases'][launch]['state']=='Released':
        require('G091' in done_ids and all(p['state']=='Released' for p in plan['phases'][:launch]),'Public v1 requires all beta gates and farm coverage')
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
    catalog=addon.split('for _,pair in ipairs({',1)[1].split(' }) do',1)[0]
    ids=[d+' / '+m for d,m in re.findall(r'\{"([^"]+)","([^"]+)"\}',catalog)]
    require(sorted(ids)==sorted(methods),'Game catalog and method register differ')
    footage=(docs/'Footage.md').read_text(encoding='utf8')
    footage_rows=[r.split('|')[1].strip() for r in footage.splitlines() if r.startswith('| ')][2:]
    require(sorted(footage_rows)==sorted(methods),'Missing method footage review row')
    def video_ids(text):
        return set(re.findall(r'youtube.com/watch[?]v=([A-Za-z0-9_-]{11})',text))
    video_queue(review.split('## Method sign-off')[0],video_ids(footage))
    require(names and sorted(names)==sorted(methods), 'Method register and visual queue differ')
    linked={r.split('|')[1].strip():video_ids(r) for r in footage.splitlines() if r.startswith('| ') and video_ids(r)}
    require(set(linked)==set(methods),'Method missing footage leads')
    reviewed={}
    for line in review.split('## Method sign-off')[0].splitlines():
        if not line.startswith('- [x] '):
            continue
        method,sep,notes=line.partition(' · Verified method = ')
        name=notes.split(' · ')[0]
        require(sep and name in methods and video_ids(method) <= linked[name] and
                len(video_ids(method))==1 and ' · ' in notes and re.search(r'\d+:\d+',notes),
                'Completed video needs a matching method and timed notes')
        reviewed.setdefault(name,set()).update(video_ids(method))
    comparisons=json.loads((docs/'route-comparisons.json').read_text(encoding='utf8'))
    targets=json.loads((docs/'farm-objectives.json').read_text(encoding='utf8'))
    visual=json.loads((docs/'visual-routes.json').read_text(encoding='utf8'))
    require(set(visual)==set(reviewed),'Missing timed visual route')
    for name,runs in visual.items():
        require(len(runs)==len(reviewed[name]) and {run['video'] for run in runs}==reviewed[name],
                'Video timeline mismatch for '+name)
        for run in runs:
            check_objective({'review':run},name,targets,reviewed)
    require(set(targets)<=set(methods),'Unknown farm objective')
    for name,row in methods.items():
        if not row[0].startswith('Excluded '):
            require(name in targets,'Missing objectives for '+name)
    for name,points in targets.items():
        require(len(points)>=2 and len(set(points))==len(points) and
                all(isinstance(s,str) and s.strip() and s not in ('entry','finish') for s in points),
                'Invalid objectives for '+name)
    objective_lua=addon.split(' ZFV.objectives={',1)[1].split(' }',1)[0]
    runtime={d+' / '+m:json.loads('['+points+']')
             for d,m,points in re.findall(r'\[key\("([^"]+)","([^"]+)"\)\]=\{(.*?)\},',objective_lua)}
    require(runtime==targets, 'Game objectives differ from the review register')
    winners=efficient_methods(comparisons,methods)
    for group in comparisons:
        if group['winner'] in efficient_methods([group],methods):
            check_winner_review(group,group['winner'],targets,reviewed,visual)
    for name,row in methods.items():
        if row[0].startswith('Qualified'):
            check_film(name,row[0],reviewed,linked[name])
            require(name in winners, 'Missing winning complete-loop comparison for '+name)
    def verified(row):
        return row[0].startswith('Qualified') and all('](' in x for x in row)
    required_routes = {
        'G092': ("Dire Maul North / Tribute with inner-door bypass", "Dire Maul North / Mol'dar key and reduced tribute"),
        'G093': ("Dire Maul East / Lasher packs", "Dire Maul East / Lasher packs with Herbalism"),
    }
    def excluded(row):
        return row[0].startswith('Excluded ') and '](' in row[0] and bool(row[0][9:].split('[')[0].strip())
    check_video_gate('G001' in done_ids, review.split('## Method sign-off')[0], reviewed,
                     {name for name,row in methods.items() if not excluded(row)},
                     {line[6:] for line in queue.splitlines() if line.startswith('- [x] ')})
    for key,routes in required_routes.items():
        require(key in seen, 'Missing delivery commitment '+key)
        for name in routes:
            require(name in methods and key in methods[name][3], 'Missing route assignment '+name)
            if key in done_ids:
                require(verified(methods[name]) or excluded(methods[name]), 'Missing playable release evidence or exclusion for '+key)
    for key in ('G094','G095'):
        require(key in seen, 'Missing delivery commitment '+key)
    listed={name.replace('/',' / ',1):state for name,state in
            re.findall(r'\["([^"]+)"\]="([^"]+)"',addon.split(' ZFV.listings={',1)[1].split(' }',1)[0])}
    check_variants(methods, done_ids, lambda name: excluded(methods[name]) or
                   (verified(methods[name]) and listed.get(name)=='approved'))
    for name,state in listed.items():
        if state=='beta' and name=="Zul'Farrak / Boss loop" and 'G112' not in done_ids:
            continue
        require(state=='approved' and name in methods and verified(methods[name]), 'Unqualified Journal listing '+name)
    if 'G112' in done_ids:
        require(listed and set(listed)=={name for name,row in methods.items() if verified(row)},'Journal coverage mismatch')
    if 'G091' in done_ids:
        require({'G092','G093','G094','G095','G096'} <= done_ids, 'Named delivery or discovery incomplete')
        for name,row in methods.items():
            if excluded(row):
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
        if v=='1.0' and state!='Released':
            date='After dungeon review'
        if v=='1.1' and state!='Released':
            date='After dungeon v1'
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
    replays = re.findall(r'^ replay\("([^"]+)",\{', (docs.parent/'tests/check.py').read_text(encoding='utf8'), re.M)
    drafts={name.replace('/',' / ',1) for name in replays}
    require(len(drafts)==len(replays) and drafts <= set(methods),'Repeated or unknown draft replay')
    details += ['## Dungeon review by wing', '',
        'Each count represents methods. Draft replays test landmark order only. They can overlap video reviews and do not enable navigation. A video lead earns no confirmation. A beta guide may precede final evidence. Release requires a verified method with delivery links.', '',
        '| Dungeon or wing | Candidates | Excluded | Draft replays | Video confirmed | Beta guides | Released |',
        '| --- | ---: | ---: | ---: | ---: | ---: | ---: |']
    totals=[0]*6
    for dungeon in sorted(roster):
        rows=[(n,r) for n,r in methods.items() if
              (n.replace(' / ',' ') if n.startswith('Scarlet Monastery / ') else n.split(' / ')[0])==dungeon]
        require(rows,'No method review for '+dungeon)
        excluded_count=sum(excluded(r) for _,r in rows)
        counts=[len(rows)-excluded_count,excluded_count,sum(n in drafts for n,_ in rows),sum(n in reviewed for n,_ in rows),
                sum(listed.get(n)=='beta' for n,_ in rows),sum(verified(r) for _,r in rows)]
        totals=[a+b for a,b in zip(totals,counts)]
        details.append('| '+dungeon+' | '+' | '.join(map(str,counts))+' |')
    require(sum(totals[:2])==len(methods),'Unmapped farm method')
    details.append('| **Total** | '+' | '.join(map(str,totals))+' |')
    return '\n'.join(out+details).rstrip()+'\n'

def regression(source):
    a,b="Test / Normal","Test / Detour"
    video='12345678901'
    evidence='Qualified [review](https://www.youtube.com/watch?v='+video+')'
    check_film(a,evidence,{a:{video}},{video})
    # Missing exit footage is fine. A missing chest or entry is not.
    def review(times):
        check_objective(dict(review=dict(video=video,seconds=times)),a,{a:['chest']},{a:{video}})
    review(dict(entry=0,chest=920,finish=930))
    approved=dict(video=video,seconds=dict(entry=0,chest=920,finish=930))
    def compare(times, films):
        check_winner_review(dict(review=dict(video=video,seconds=times)),a,{a:['chest']},{a:{video}},films)
    compare(approved['seconds'],{a:[approved]})
    for times, films in ((dict(approved['seconds'],chest=900),{a:[approved]}),
                         (approved['seconds'],{b:[approved]}),(approved['seconds'],{a:[approved,approved]})):
        try:
            compare(times,films)
        except ValueError:
            continue
        raise AssertionError('Incorrect winner footage accepted')
    rejected=f'- [-] [Test](https://www.youtube.com/watch?v={video}) Inspected mismatch = 0:25 group enters'
    video_queue(rejected,{video})
    for row in (rejected.replace('0:25',''),rejected.replace('[-]','[?]'),rejected+' Verified method', 'notes '+rejected):
        try:
            video_queue(row,{video})
        except ValueError:
            continue
        raise AssertionError('Invalid inspection accepted')
    check_video_gate(True,'- [x] reviewed' ,{a:{video}},{a},{a})
    for done,queue,methods,signed in ((True,'- [ ] pending',{a},set()),(True,'',{a,b},set()),(False,'',{a,b},{b})):
        try:
            check_video_gate(done,queue,{a:{video}},methods,signed)
        except ValueError:
            continue
        raise AssertionError('Premature video or method approval')
    for bad in (dict(chest=1,finish=2),dict(entry=1,finish=2),dict(entry=1,chest=3,finish=2)):
        try:
            review(bad)
        except ValueError:
            continue
        raise AssertionError('Incomplete footage promoted')
    for reviewed,linked in [({}, {video}),({b:{video}}, {video}),({a:{video}},set())]:
        try:
            check_film(a,evidence,reviewed,linked)
        except ValueError:
            continue
        raise AssertionError('Unreviewed or unrelated footage accepted')
    def sample(name,copper,cost,seconds):
        return dict(method=name,complete=True,evidence="https://example.org/test",
                    receivedCopper=copper,costCopper=cost,totalSeconds=seconds)
    alt=dict(netCopperPerHour=3500,evidence='https://example.org/alternative',effortReview='Comparable access',worthwhile=True)
    group=dict(alternative=alt,dungeon="Test",build="1",objective="solo",access="standard",incumbent=a,winner=a,
               loops=[sample(a,100,0,100),sample(b,200,10,200),sample(b,5,0,1)])
    require(efficient_methods([group],{a,b})=={a},'Pooled return test failed')
    for alternative in (dict(alt,netCopperPerHour=3601),dict(alt,worthwhile=False)):
        require(not efficient_methods([dict(group,alternative=alternative)],{a,b}),'Weak local winner promoted')
    for bad in (dict(group,alternative={}),dict(group,winner=b),dict(group,loops=[sample(a,100,0,100),sample(b,200,0,200)],winner=b),
                dict(group,loops=[sample(a,100,0,100),dict(sample(b,400,0,200),complete=False)])):
        try:
            efficient_methods([bad],{a,b})
        except ValueError:
            continue
        raise AssertionError('Invalid route promotion')
    better=dict(group,winner=b,access='gathering',loops=[sample(a,100,0,100),sample(b,201,0,200)])
    require(efficient_methods([group,better],{a,b})=={a,b},'Access-specific comparison failed')
    variants = {"Lower Blackrock Spire / Two bosses", "Lower Blackrock Spire / Three-boss proposal",
                "Lower Blackrock Spire / Wyrmthalak only", "Maraudon / Princess loop",
                "Maraudon / Three bosses and herbs"}
    check_variants(variants, {'G094','G095'}, variants.__contains__)
    for missing in variants:
        key = 'G095' if missing.startswith('Maraudon / ') else 'G094'
        for catalog in (variants, variants - {missing}):
            try:
                check_variants(catalog, {key}, lambda name: name!=missing)
            except ValueError as exc:
                require(key in str(exc), str(exc))
            else:
                raise AssertionError('Missing variant accepted '+missing)
    for key in ('G092','G093','G094','G095'):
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
    active_version=next(p['version'] for p in plan['phases'] if p['state']=='Active')
    active_rows=[x for x in source.splitlines() if x.startswith(('- [ ]','- [x]')) and ' · '+active_version+'**' in x]
    line=next((x for x in active_rows if x.startswith('- [ ]')),active_rows[0])
    if '- [ ] **G112' in source and not all(p['state']=='Released' for p in plan['phases'][:next(i for i,p in enumerate(plan['phases']) if p['version']=='1.0')]):
        try:
            render(source.replace('- [ ] **G112','- [x] **G112'),plan)
        except ValueError as exc:
            require('Public v1 requires' in str(exc),str(exc))
        else:
            raise AssertionError('Premature v1 approval')
    for bad in (source.replace('G100 ·','G999 ·'), source+'\n'+line, source+'\n- [ ] Unassigned',
                source.replace(line, line+' Extra scope'), source.replace(line, ''),
                source+'\n'+re.sub(r'G[0-9]+', 'G9999999', line)):
        try:
            render(bad,plan)
        except ValueError:
            continue
        raise AssertionError('Invalid intake accepted')
    if line.startswith('- [ ]') and 'G09' not in line and 'G001' not in line:
        finished=source.replace(line,line.replace('[ ]','[x]'))
        render(finished,plan)
        if sum(x.startswith('- [ ]') for x in active_rows)==1:
            regression(finished)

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
