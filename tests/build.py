"""Create a game-only ZIP after verifying the exact contents and guide behavior."""
from pathlib import Path
import os, time, subprocess, sys, tempfile, zipfile, hashlib
root=Path(__file__).resolve().parents[1]
for suite in ('auctions','dmn','economy','route_audit','terrace_audit','encounter_audit','install_audit','reset_audit','detour_audit','ledger_audit','window_audit','circuits','specproof'):
    subprocess.run([sys.executable,f'tests/{suite}.py'],cwd=root,check=True)
subprocess.run([sys.executable,'tests/encounters.py'],cwd=root,check=True)
subprocess.run([sys.executable,'tests/community.py'],cwd=root,check=True)
subprocess.run([sys.executable,'tests/earnings.py'],cwd=root,check=True)
subprocess.run([sys.executable,'tests/releases.py'],cwd=root,check=True)
subprocess.run([sys.executable,'tests/coverage_camera.py'],cwd=root,check=True)
subprocess.run([sys.executable,'tests/reserve_camera.py'],cwd=root,check=True)
addon=root/'SoloGoldAtlas'
toc=addon/'SoloGoldAtlas.toc'
version=next(s.split(': ',1)[1] for s in toc.read_text().splitlines() if s.startswith('## Version:'))
out=root/'dist'
out.mkdir(exist_ok=True)
with tempfile.TemporaryDirectory(dir=out) as d:
    package=Path(d)/('GoldieDaCoPilot-'+version+'.zip')
    report=package.with_suffix('.json')
    with zipfile.ZipFile(package,'w') as archive:
        for path in (addon/'Main.lua',toc):
            entry=zipfile.ZipInfo('SoloGoldAtlas/'+path.name)
            entry.create_system=3
            entry.external_attr=0o100644 << 16
            archive.writestr(entry,path.read_bytes(),compress_type=zipfile.ZIP_DEFLATED)
    subprocess.run([sys.executable,'tests/validate.py','--zip',str(package),'--report',str(report)],cwd=root,check=True)
    subprocess.run([sys.executable,'tests/hygiene.py','--zip',str(package)],cwd=root,check=True)
    subprocess.run([sys.executable,'tests/benchmark_expiry.py',str(package),
                    os.environ.get('GOLDIE_REVIEWED_ROWS','-'),str(int(time.time()))],cwd=root,check=True)
    print(package.name,hashlib.sha256(package.read_bytes()).hexdigest())
    report.replace(out/report.name)
    package.replace(out/package.name)
