#!/usr/bin/env python3
"""One-command pass/fail check. Prints PASS or FAIL plus the first few errors.

    python tools/check.py          (Windows: tools\\check.bat)

Steps: import project, load every script/scene, rules self-test, boot a headless
server, connect a headless client to it, boot the offline client. Needs Godot 4.8:
uses $GODOT, then PATH, then the winget install on Windows, then (Linux only) downloads
the official 4.8 build into ~/.cache after checking its SHA-512.
"""
import threading, os, re, shutil, socket, subprocess, sys, tempfile, time, urllib.request, zipfile, hashlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VER = "4.8-stable"
LINUX_ZIP = f"Godot_v{VER}_linux.x86_64.zip"
LINUX_SHA512 = "3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b"
URL = f"https://github.com/godotengine/godot-builds/releases/download/{VER}/{LINUX_ZIP}"
# Lines in Godot's output that mean something is broken.
BAD = re.compile(r"SCRIPT ERROR|Parse Error|^ERROR:|Failed to load|Cannot (call|infer|get|set)|Invalid (call|access|assignment|get|set)|Identifier .* not declared|BAD (SCRIPT|SCENE)|FAIL |Segmentation|CRASH|Condition .* is true", re.M)
NOISE = re.compile(r"ObjectDB instances leaked|resources still in use|leaked at exit|Pages in use|WARNING:", re.I)


def find_godot():
    g = os.environ.get("GODOT")
    if g and os.path.exists(g):
        return g
    for n in ("godot", "godot4", f"Godot_v{VER}_win64_console.exe", f"Godot_v{VER}_linux.x86_64"):
        p = shutil.which(n)
        if p:
            return p
    la = os.environ.get("LOCALAPPDATA")
    if la:
        p = os.path.join(la, "Microsoft", "WinGet", "Packages",
                         "GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe", f"Godot_v{VER}_win64_console.exe")
        if os.path.exists(p):
            return p
    if sys.platform.startswith("linux"):
        d = os.path.expanduser("~/.cache/monkey-island-godot")
        exe = os.path.join(d, f"Godot_v{VER}_linux.x86_64")
        if not os.path.exists(exe):
            os.makedirs(d, exist_ok=True)
            z = os.path.join(d, LINUX_ZIP)
            urllib.request.urlretrieve(URL, z)
            if hashlib.sha512(open(z, "rb").read()).hexdigest() != LINUX_SHA512:
                os.remove(z)
                sys.exit("FAIL: downloaded Godot has the wrong checksum")
            zipfile.ZipFile(z).extractall(d)
            os.chmod(exe, 0o755)
        return exe
    sys.exit("FAIL: Godot not found. Set GODOT to the path of the Godot 4.8 console exe.")


def run(godot, args, timeout, user=()):
    cmd = [godot, "--headless", "--path", ROOT] + args + (["--"] + list(user) if user else [])
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, errors="replace")
    return p.returncode, p.stdout + p.stderr


def errors(out):
    return [l.strip() for l in out.splitlines() if BAD.search(l) and not NOISE.search(l)]


def main():
    godot = find_godot()
    fails = []  # (step, lines)
    tmp = tempfile.mkdtemp()
    srv = None

    def step(name, rc, out, ok_rc=0, only=None):
        errs = [l for l in errors(out) if only is None or only.search(l)]
        if rc != ok_rc or errs:
            tail = errs or out.strip().splitlines()[-5:]
            fails.append((name, [f"exit code {rc}"] + tail[:6]))
        print(("ok   " if not (rc != ok_rc or errs) else "FAIL ") + name)

    try:
        rc, out = run(godot, ["--import"], 300)
        step("import project", rc, out)
        rc, out = run(godot, ["-s", "res://tests/check_scripts.gd"], 120)
        step("load all scripts and scenes", rc, out)
        rc, out = run(godot, ["-s", "res://tests/selftest.gd"], 180)
        step("rules self-test", rc, out, only=re.compile(r"^FAIL |SCRIPT ERROR|Parse Error"))  # fake peers make harmless RPC ERRORs

        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.bind(("127.0.0.1", 0)); port = s.getsockname()[1]
        save = os.path.join(tmp, "check.save")
        srv = subprocess.Popen([godot, "--headless", "--path", ROOT, "--", "--server", "--port", str(port), "--save", save],
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace")
        lines = []
        # Read the server's output as it arrives: on Windows terminate() is a hard kill and would lose buffered output.
        threading.Thread(target=lambda: [lines.append(l) for l in srv.stdout], daemon=True).start()
        time.sleep(3)
        rc, cout = run(godot, [], 60, ["--connect", f"127.0.0.1:{port}", "--name", "CheckBot", "--bot", "--quit-after", "6"])
        step("client joins server", rc, cout)
        alive = srv.poll() is None
        if alive:
            srv.terminate()
        try:
            srv.wait(timeout=10)
        except subprocess.TimeoutExpired:
            srv.kill(); srv.wait()
        time.sleep(0.5)
        sout = "".join(lines)
        bad_srv = (not alive) or errors(sout) or "island server running" not in sout
        if bad_srv:
            fails.append(("server boot", [("server exited early" if not alive else "no startup line")] + (errors(sout) or sout.strip().splitlines()[-5:])[:6]))
        print(("FAIL " if bad_srv else "ok   ") + "server boots and stays up")

        rc, out = run(godot, [], 60, ["--solo", "--bot", "--quit-after", "5"])
        step("offline client boots", rc, out)

        # art kit showcase: builds the map, paints it by terrain; every cell must get a tile (no 2x2 corner
        # block may need a blend that the TileSet lacks)
        rc, out = run(godot, [], 60, ["--artkit", "--quit-after", "3"])
        step("art kit showcase builds", rc, out)
        rc, out2 = run(godot, ["-s", "res://tests/artkit_button.gd"], 60)
        step("art kit menu button opens and closes", rc, out2)
        if " 0 left empty" not in out:
            fails.append(("art kit terrain", [l for l in out.splitlines() if "[kit]" in l][:3] or ["no [kit] output"]))
            print("FAIL art kit terrain autotiling")
        else:
            print("ok   art kit terrain autotiling has no holes")
    except subprocess.TimeoutExpired as e:
        fails.append(("timeout", [f"hung: {' '.join(map(str, e.cmd[-4:]))}"]))
    finally:
        if srv is not None and srv.poll() is None:
            srv.kill()
        shutil.rmtree(tmp, ignore_errors=True)

    if fails:
        print("\nFAIL")
        for name, lines in fails:
            print(f"- {name}:")
            for l in lines:
                print(f"    {l[:200]}")
        sys.exit(1)
    print("\nPASS")


if __name__ == "__main__":
    main()
