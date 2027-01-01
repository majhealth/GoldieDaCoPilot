from pathlib import Path
import sys,zipfile,subprocess,argparse,json,hashlib,re
root=Path(__file__).resolve().parents[1]
args=argparse.ArgumentParser()
args.add_argument('--zip',type=Path,required=True)
args.add_argument('--report',type=Path,required=True)
a=args.parse_args()
files=['SoloGoldAtlas/Main.lua','SoloGoldAtlas/SoloGoldAtlas.toc']
with zipfile.ZipFile(a.zip) as z:
    if sorted(z.namelist())!=files or any(z.read(n)!=(root/n).read_bytes() for n in files):
        sys.exit('Unexpected package contents')
    for n in files:
        s=z.read(n).decode('utf8')
        for event in re.findall(r"UNIT_SPELLCAST_\w+",s):
            if event not in {"UNIT_SPELLCAST_START","UNIT_SPELLCAST_SUCCEEDED"}: sys.exit("Unexpected event "+event)
        # Only allow a literal target query for the terrace encounter. No player health logic.
        if re.search(r'\bUnitHealth(?:Max)?\s*\((?!"target"\))',s,re.I): sys.exit("Unexpected non-target health read")
        for x in ['DungeonNav','RARESCANNER_BUTTON','EUI_Bags','EUI_CategoryManager','NaowhForever.Journal','NaowhForever.AccountSettings','MajContinuity' ,'MajBagLog','nagaGrid','EllesmereUIDB','NaowhForeverDB','SetCVar','PlaceAction','UnitName("player"','UnitHealthPercent(', 'GetSpecialization(', 'buildInfo', 'showAlert(', 'SecureAction','SetOverrideBinding','SetBinding','CastSpell','TargetUnit','RunMacro','/click ','/cast','/target','/zfs','ZFSolo','CreateMacro','EditMacro','DeleteMacro','SendChatMessage','C_ChatInfo','https://','Bearer ','ghp_','github_pat_','PRIVATE KEY','Users/','Users'+chr(92)]:
            checked=s.replace('box:SetText("https://github.com/majhealth/GoldieDaCoPilot/issues/new?template=bug_report.md")','') if x=='https://' else s
            if x.lower() in checked.lower(): sys.exit('Unexpected '+x)
for test in ['check.py','ui.py']:
    subprocess.run([sys.executable,str(root/'tests'/test)],check=True,cwd=root)
a.report.write_text(json.dumps(dict(files=files,sha256=hashlib.sha256(a.zip.read_bytes()).hexdigest(),tests='PASS'),indent=2))
