"""Offline preflight for tracked release files and, optionally, a candidate ZIP.

Run python tests/hygiene.py [--zip dist/GoldieDaCoPilot-....zip].
No remote requests or updates. Diagnostic output never includes matched secrets.
"""
import argparse
import re
import struct
import subprocess
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HOME = "https://github.com/majhealth/GoldieDaCoPilot"
BUG = HOME + "/issues/new?template=bug_report.md"
ADDON = ("SoloGoldAtlas/Main.lua", "SoloGoldAtlas/SoloGoldAtlas.toc")
CHECKS = {
    "personal email": r"[\w.+-]+@[\w.-]+\.[a-z]{2,}",
    "user directory": r"(?:[a-z]:[/\\]Users[/\\]|/(?:Users|home)/)[^/\\\s]+",
    "private key": r"-----BEGIN [\w ]*PRIVATE KEY-----",
    "access token": r"\b(?:gh[pousr]_|github_pat_|sk-)[a-z0-9_-]{20,}",
    "cloud key": r"\b(?:AKIA|ASIA)[A-Z0-9]{16}\b",
    "URL credentials": r"https?://[^/\s]+:[^/\s]+@",
    "obsolete repository": r"github\.com/majhealth/ZF-Solo-Farm\b",
    "player GUID": r"\bPlayer-\d{2,}-[a-f0-9]{8,}\b",
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def scan(name, body):
    for label, pattern in CHECKS.items():
        require(not re.search(pattern, body, re.I), f"{name}: {label}")
    if name.startswith(".github/workflows/"):
        require(not re.search(r"\b(pull_request_target|issue_comment|issues|discussion_comment)\b",
                              body), "Review untrusted workflow triggers before shipping")


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True, encoding="utf8").strip()


def main(archive):
    files = git("ls-files", "--cached", "--others", "--exclude-standard", "-z").rstrip("\0").split("\0")
    for name in files:
        path = ROOT/name
        require(not path.is_symlink(), "Unexpected symlink")
        require(not re.search(r"(^|/)(WTF|SavedVariables|\.env|\.venv|dist)(/|\.|$)|"
                              r"\.(bak|log|pem|pfx|key|zip|sqlite|csv)$", name, re.I),
                "Private data or binary archive in release tree")
        if name == "release/GoldieDaCoPilot.png":
            logo = path.read_bytes()
            require(logo.startswith(b"\x89PNG\r\n\x1a\n") and
                    struct.unpack_from(">II", logo, 16) == (512, 512), "Check logo format")
            offset = 8
            while offset < len(logo):
                size, kind = struct.unpack_from(">I4s", logo, offset)
                require(kind not in (b"eXIf", b"iTXt", b"tEXt", b"zTXt"), "Review logo metadata")
                offset += 12 + size
        else:
            scan(name, path.read_text(encoding="utf8"))

    lua, toc = ((ROOT/f).read_text(encoding="utf8") for f in ADDON)
    require("## SavedVariablesPerCharacter: SoloGoldAtlasLog" in toc and
            "## SavedVariables:" not in toc, "Saved data isolation changed")
    require("## Title: GoldieDaCoPilot" in toc, "Wrong display name")
    require(not re.search(r"\b(?:GetRealmName|GetNormalizedRealmName|BNGetInfo|SetCVar|"
                          r"SetBinding|SetBindingClick|SaveBindings|EquipItemByName)\s*\("
                          r"|\b(?:UnitName|UnitFullName)\s*\(\s*['\"]player['\"]", lua),
            "Review player identity or global client changes")
    require(set(re.findall(r"\b([A-Z]+)=\d+", lua.split("local classes={", 1)[1].split("}", 1)[0])) ==
            set("WARRIOR PALADIN HUNTER ROGUE PRIEST SHAMAN MAGE WARLOCK DRUID".split()),
            "Check reporting class map")
    for name in ("README.md", "docs/Home.md", ADDON[0]):
        require(BUG in (ROOT/name).read_text(encoding="utf8"), f"{name}: issue link mismatch")
    require((ROOT/".github/ISSUE_TEMPLATE/bug_report.md").is_file(), "Missing issue template")
    for name in ("release/CurseForge.md", "release/Description.md"):
        text = (ROOT/name).read_text(encoding="utf8")
        require(HOME+"/issues" in text and HOME+"/blob/main/docs/Home.md" in text,
                f"{name}: project links missing")
    for remote in (git("remote", "get-url", "origin"), git("remote", "get-url", "--push", "origin")):
        require(remote.removesuffix(".git") in (HOME, HOME.replace("https://github.com/", "git"+"@github.com:")),
                "Check origin ownership and name")
    print(f"Offline source hygiene passed for {len(files)} non-ignored paths")
    if archive:
        with zipfile.ZipFile(archive) as z:
            require(sorted(z.namelist()) == list(ADDON) and not z.comment, "Unexpected ZIP contents")
            for name in ADDON:
                info = z.getinfo(name)
                require(not info.extra and not info.comment and info.file_size==(ROOT/name).stat().st_size,
                        "Unexpected archive metadata or size")
                require(z.read(name)==(ROOT/name).read_bytes(), f"{name}: candidate differs from source")
        print("Candidate matches audited game files")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--zip", type=Path)
    main(parser.parse_args().zip)
