"""Build a WoW Forever release and optionally submit it to CurseForge."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED

ADDON = Path("BurgersGrimoire")
TOC = ADDON / "BurgersGrimoire.toc"
PROJECT = 1877727
API = "https://wow.curseforge.com/api"
# Interface number -> (client version, CurseForge Forever version type)
CLIENTS = {"16001": ("1.60.1", 88568)}


def field(manifest, key):
    values = re.findall(rf"^## {key}:\s*([^\r\n]+)$", manifest, re.M)
    if len(values) != 1:
        raise ValueError(f"Expected one {key} field in {TOC}")
    return values[0].strip()


def version(manifest):
    value = field(manifest, "Version")
    if not re.fullmatch(r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}", value):
        raise ValueError("Use a three-part addon version, for example 8.0.1.")
    return value


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


def should_submit(previous, current):
    if not previous:
        return False
    if not re.fullmatch("[a-f0-9]{40}", previous) or previous == "0" * 40:
        raise ValueError("Missing original main commit. Check the previous release first.")
    old = version(git("show", f"{previous}:{TOC}"))
    if old == current:
        return False
    if tuple(map(int, current.split("."))) < tuple(map(int, old.split("."))):
        raise ValueError("The release version cannot go backwards.")
    if git("tag", "--list", f"v{current}"):
        print(f"v{current} is already tagged. Skipping submission.")
        return False
    return True


def build(directory, manifest, current):
    scripts = [s.strip() for s in manifest.splitlines()
               if s.strip() and not s.lstrip().startswith("#")]
    if not scripts or len(set(scripts)) != len(scripts) or any(
            not re.fullmatch(r"[A-Za-z0-9_]+\.lua", s) for s in scripts):
        raise ValueError("Review the Lua file list in the addon manifest.")
    expected = [TOC, ADDON / "Read me.txt", *(ADDON / s for s in scripts)]
    if ADDON.is_symlink() or set(ADDON.iterdir()) != set(expected) or any(
            p.is_symlink() or not p.is_file() for p in expected):
        raise ValueError("Addon files do not match the manifest.")
    notes = Path(f"docs/Changes-{current}.md")
    if notes.is_symlink() or not notes.is_file() or not notes.read_text().strip():
        raise ValueError(f"Add release notes in {notes}.")
    client = CLIENTS.get(field(manifest, "Interface"))
    if not client:
        raise ValueError("Check the new WoW Forever version before publishing.")
    archive = directory / f"BurgersGuides-{current}.zip"
    with ZipFile(archive, "x", ZIP_DEFLATED, compresslevel=9) as out:
        for path in expected:
            out.write(path)
    with ZipFile(archive) as package:
        if package.namelist() != list(map(str, expected)) or any(
                package.read(str(p)) != p.read_bytes() for p in expected):
            raise ValueError("The ZIP does not match the tested addon.")
    print(f"{archive.name} ({len(expected)} files) SHA256 {hashlib.sha256(archive.read_bytes()).hexdigest()}")
    return archive, notes.read_text().strip(), client


def request(endpoint, *args):
    env = os.environ.copy()
    token = env.pop("CURSEFORGE_TOKEN", "")
    if not token:
        raise ValueError("Configure the CURSEFORGE_TOKEN Actions secret.")
    result = subprocess.run(
        ["curl", "--disable", "--silent", "--show-error", "--fail",
         "--connect-timeout", "15", "--max-time", "120", "--header", "@-",
         *args, API + endpoint],
        input=f"X-Api-Token: {token}\n", text=True, env=env,
        stdout=subprocess.PIPE, check=True)
    return json.loads(result.stdout)


def publish(archive, notes, client, current, submit):
    name, game_type = client
    ids = [v["id"] for v in request("/game/versions")
           if v["name"] == name and v["gameVersionTypeID"] == game_type]
    if len(ids) != 1:
        raise ValueError(f"Cannot uniquely identify WoW Forever {name}.")
    metadata = {
        "displayName": f"Burger's Guides {current}",
        "changelog": notes, "changelogType": "markdown",
        "gameVersions": ids, "releaseType": "release",
        "isMarkedForManualRelease": False,
        "relations": {"projects": [
            {"slug": slug, "type": "optionalDependency"}
            for slug in ("auctionator", "tomtom")]},
    }
    print(f"Verified WoW Forever {name} on CurseForge for project {PROJECT}.")
    if not submit:
        print("Checks only. No file submitted.")
        return
    # Never retry a POST automatically. A lost response can follow a successful upload.
    result = request(f"/projects/{PROJECT}/upload-file",
                     "--form-string", "metadata=" + json.dumps(metadata),
                     "--form", f"file=@{archive};type=application/zip")
    if not isinstance(result.get("id"), int) or result["id"] < 1:
        raise ValueError("No file ID returned. Check the author portal before retrying.")
    print(f"Submitted {current} to CurseForge as file {result['id']}. Approval is separate.")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--previous", help="Main commit before this push")
    parser.add_argument("--check-api", action="store_true")
    args = parser.parse_args()
    manifest = TOC.read_text(encoding="utf-8-sig")
    current = version(manifest)
    submit = should_submit(args.previous, current)
    with tempfile.TemporaryDirectory() as directory:
        package = build(Path(directory), manifest, current)
        if args.check_api or submit:
            publish(*package, current, submit)
    if os.getenv("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a") as output:
            print("submitted=" + (current if submit else ""), file=output)


if __name__ == "__main__":
    main()
