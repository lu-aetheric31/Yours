"""Build separate desktop depots with Godot's official release templates."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import sys
import zipfile

root = Path(__file__).resolve().parents[1]
godot = os.environ.get("GODOT", "godot")
targets = {"macOS": ("macos.zip", "app"),
           "Windows": ("windows_release_x86_64.exe", "exe"),
           "Linux": ("linux_release.x86_64", "x86_64")}
selected = sys.argv[1:] or list(targets)
out = root / "build"
out.mkdir(exist_ok=True)
(out / ".gdignore").touch()
with tempfile.TemporaryDirectory(prefix="floe-build-") as temp:
    work = Path(temp)
    for folder in ["game", "art"]:
        shutil.copytree(root / folder, work / folder)
    shutil.copy(root / "project.godot", work)
    presets = (root / "export_presets.cfg").read_text()
    if "TEMPLATES" in os.environ:
        for name, (filename, _) in targets.items():
            template = (Path(os.environ["TEMPLATES"]) / filename).resolve()
            presets = presets.replace('custom_template/release=""',
                                      'custom_template/release="'+template.as_posix()+'"', 1)
    (work / "export_presets.cfg").write_text(presets)
    def run(*args):
        subprocess.run([godot, "--headless", "--path", str(work), *args], check=True)
    run("--import")
    for name in selected:
        filename, extension = targets[name]
        staging = out / name
        staging.mkdir(exist_ok=True)
        target = staging / ("Floe Post."+extension)
        run("--export-release", name, str(target))
        if not target.exists(): raise RuntimeError("No export at "+str(target))
        if name == "Linux": target.chmod(0o755)
        shutil.copy(root / "docs/GODOT-NOTICES.txt", staging)
        if (root / "docs/Play.txt").exists(): shutil.copy(root / "docs/Play.txt", staging)
        if name == "macOS" and sys.platform=="darwin":
            subprocess.run(["codesign","--verify","--deep","--strict",str(target)],check=True)
            executable = target / "Contents/MacOS/Floe Post"
            subprocess.run([str(executable),"--headless","--","--test","--check-delivery"],check=True,timeout=25)
        with zipfile.ZipFile(out / ("Floe-Post-"+name+".zip"),"w",zipfile.ZIP_DEFLATED) as archive:
            for file in sorted(staging.rglob("*")):
                if file.is_file() and file.name!=".DS_Store": archive.write(file,file.relative_to(staging))

if set(selected)==set(targets):
    # Build from the individual archives so that platform files and permissions
    # stay identical to the single-platform downloads.
    prefix = "Floe Post Playtest/"
    with zipfile.ZipFile(out / "Floe-Post-Playtest.zip", "w", zipfile.ZIP_DEFLATED) as combined:
        combined.write(root / "docs/Playtest.txt", prefix+"START HERE.txt")
        for platform in targets:
            with zipfile.ZipFile(out / ("Floe-Post-"+platform+".zip")) as source:
                for entry in source.infolist():
                    data = source.read(entry)
                    entry.filename = prefix + platform + "/" + entry.filename
                    combined.writestr(entry, data)
