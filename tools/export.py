"""Export the game for Windows AND Linux in one go.

    python tools/export.py "D:/Monkey Island/experimental" BeyondTheReef-experimental-2

writes <name>.exe and <name>-linux.tar.gz (the Linux program plus a how-to-start text).
--linux-only leaves the Windows exe alone (only for a change that cannot alter the game).
Godot gets a throwaway user folder in .godot, so nothing is written to AppData.
"""
import argparse, io, os, shutil, subprocess, sys, tarfile

from check import ROOT, find_godot

HOWTO = """Unpack this file, open the folder in a terminal and type: ./{exe}
If it will not start, type: chmod +x {exe}   and then try again.
"""


def export(godot, env, preset, path, log):
    if os.path.exists(path):
        os.remove(path)
    with open(log, "wb") as f:
        rc = subprocess.run([godot, "--headless", "--path", ROOT, "--export-release", preset, path],
                            stdout=f, stderr=subprocess.STDOUT, env=env).returncode
    if rc != 0 or not os.path.exists(path):
        sys.exit(f"FAIL: {preset} export, see {log}")


def pack(exe, archive):
    name = os.path.basename(exe)
    folder = name.rsplit(".", 1)[0] + "-linux"
    with tarfile.open(archive, "w:gz") as tar:
        for arc, data, mode in ((name, open(exe, "rb").read(), 0o755),
                                ("HOW-TO-START.txt", HOWTO.format(exe=name).encode(), 0o644)):
            info = tarfile.TarInfo(f"{folder}/{arc}")
            info.size, info.mode, info.mtime = len(data), mode, int(os.path.getmtime(exe))
            tar.addfile(info, io.BytesIO(data))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("folder")
    ap.add_argument("name")
    ap.add_argument("--linux-only", action="store_true")
    a = ap.parse_args()
    godot = find_godot()
    work = os.path.join(ROOT, ".godot", "export")
    home = os.path.join(work, "home")
    os.makedirs(os.path.join(home, "Godot"), exist_ok=True)
    # the Windows icon step needs the editor settings; they are only read from the real folder
    real = os.path.join(os.environ.get("APPDATA", ""), "Godot")
    if os.path.isdir(real):
        for f in os.listdir(real):
            if f.startswith("editor_settings-"):
                shutil.copy(os.path.join(real, f), os.path.join(home, "Godot", f))
    env = dict(os.environ, APPDATA=home, LOCALAPPDATA=home, XDG_DATA_HOME=home, XDG_CONFIG_HOME=home)
    out = os.path.abspath(a.folder)
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(work, "import.log"), "wb") as f:
        subprocess.run([godot, "--headless", "--path", ROOT, "--import"], stdout=f, stderr=subprocess.STDOUT, env=env)
    if not a.linux_only:
        export(godot, env, "Windows Desktop", os.path.join(out, a.name + ".exe"), os.path.join(work, "windows.log"))
    linux = os.path.join(work, a.name + ".x86_64")
    export(godot, env, "Linux", linux, os.path.join(work, "linux.log"))
    pack(linux, os.path.join(out, a.name + "-linux.tar.gz"))
    print("PASS: exported to", out)


if __name__ == "__main__":
    main()
