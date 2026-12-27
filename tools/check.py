#!/usr/bin/env python3
"""One-command pass/fail check. Prints PASS or FAIL plus the first few errors.

    python tools/check.py          (Windows: tools\\check.bat)

Steps: import project, load every script/scene, rules self-test, boot a headless
server, connect a headless client to it, boot the offline client, and the bot tests. Needs Godot 4.8:
uses $GODOT, then PATH, then the winget install on Windows, then (Linux only) downloads
the official 4.8 build into ~/.cache after checking its SHA-512.

Godot runs with a throwaway user folder inside .godot, so a check never reads or changes your
real saves and settings, and works in a sandbox that can only write to the project.
"""
import threading, os, re, shutil, socket, subprocess, sys, time, urllib.request, uuid, zipfile, hashlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VER = "4.8-stable"
LINUX_ZIP = f"Godot_v{VER}_linux.x86_64.zip"
LINUX_SHA512 = "3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b"
URL = f"https://github.com/godotengine/godot-builds/releases/download/{VER}/{LINUX_ZIP}"
# Lines in Godot's output that mean something is broken.
BAD = re.compile(r"SCRIPT ERROR|Parse Error|^ERROR:|Failed to load|Cannot (call|infer|get|set)|Invalid (call|access|assignment|get|set)|Identifier .* not declared|BAD (SCRIPT|SCENE)|FAIL |Segmentation|CRASH|Condition .* is true", re.M)
NOISE = re.compile(r"ObjectDB instances leaked|resources still in use|leaked at exit|Pages in use|WARNING:", re.I)
# A sandboxed Windows account can't open the system certificate store. The game makes no HTTPS calls,
# so exactly this line is reported as a note instead of a failure.
CERT = "ERROR: Failed to read the root certificate store."
notes = set()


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


def run(godot, args, timeout, env, log, user=()):
    """Returns (exit code, output). The exit code is None if it hung and was killed."""
    cmd = [godot, "--headless", "--path", ROOT] + args + (["--"] + list(user) if user else [])
    # Output goes to a file, not a pipe, so what was printed before a hang is still there.
    with open(log, "wb") as f:
        try:
            rc = subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, env=env, timeout=timeout).returncode
        except subprocess.TimeoutExpired:
            rc = None
    with open(log, encoding="utf-8", errors="replace") as f:
        return rc, f.read()


def errors(out):
    found = []
    for l in (l.strip() for l in out.splitlines()):
        if l == CERT:
            notes.add("this account can't read the Windows certificate store (ignored: the game makes no HTTPS calls)")
        elif BAD.search(l) and not NOISE.search(l):
            found.append(l)
    return found


def main():
    godot = find_godot()
    fails = []  # (step, lines)
    # Not tempfile.mkdtemp: on Windows it makes a folder that only its owner can use, which locks out sandbox accounts.
    tmp = os.path.join(ROOT, ".godot", "check-" + uuid.uuid4().hex[:8])
    user_dir = os.path.join(tmp, "user")
    os.makedirs(user_dir)
    # Where Godot puts user:// (saves, logs, settings): APPDATA on Windows, XDG_* on Linux.
    env = dict(os.environ, APPDATA=user_dir, XDG_DATA_HOME=user_dir, XDG_CONFIG_HOME=user_dir, XDG_CACHE_HOME=user_dir)
    log = os.path.join(tmp, "step.log")
    srv = None

    def keep(name, out):
        path = os.path.join(ROOT, ".godot", "check-failed-%s-%s.log" % (os.path.basename(tmp), name.replace(" ", "-")))
        with open(path, "w", encoding="utf-8") as f:
            f.write(out)
        notes.add("full log kept: " + path)

    def step(name, rc, out, ok_rc=0, only=None):
        errs = [l for l in errors(out) if only is None or only.search(l)]
        if rc != ok_rc or errs:
            last = out.strip().splitlines()[-5:]
            if rc is None:
                fails.append((name, ["hung and was stopped"] + errs[:6] + ["last output:"] + last))
            else:
                fails.append((name, [f"exit code {rc}"] + (errs or last)[:6]))
            keep(name, out)   # the whole log: a crash that goes away on the next run can still be read
        print(("ok   " if not (rc != ok_rc or errs) else "FAIL ") + name)

    try:
        rc, out = run(godot, ["--import"], 300, env, log)
        step("import project", rc, out)
        rc, out = run(godot, ["-s", "res://tests/check_scripts.gd"], 120, env, log)
        step("load all scripts and scenes", rc, out)
        rc, out = run(godot, ["-s", "res://tests/selftest.gd"], 1800, env, log)
        step("rules self-test", rc, out, only=re.compile(r"^FAIL |SCRIPT ERROR|Parse Error|couldn't save the island"))  # fake peers make harmless RPC ERRORs

        rc, out = run(godot, ["-s", "res://tests/bot_checks.gd"], 600, env, log)
        step("bot checks", rc, out)

        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.bind(("127.0.0.1", 0)); port = s.getsockname()[1]
        save = os.path.join(tmp, "check.save")
        srv = subprocess.Popen([godot, "--headless", "--path", ROOT, "--", "--server", "--port", str(port), "--island", "sector1", "--save", save],
                               stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace", env=env)
        lines = []
        # Read the server's output as it arrives: on Windows terminate() is a hard kill and would lose buffered output.
        threading.Thread(target=lambda: [lines.append(l) for l in srv.stdout], daemon=True).start()
        time.sleep(3)
        rc, cout = run(godot, [], 120, env, log, ["--connect", f"127.0.0.1:{port}", "--name", "CheckBot", "--bot", "--quit-after", "25"])
        if "left the island" in cout:   # a client dropped after joining looks like a clean run otherwise
            rc = rc or 1
        step("client joins server", rc, cout)
        if rc != 0 or errors(cout):
            keep("server side of that join", "".join(lines))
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
            keep("server boot", sout)
            fails.append(("server boot", [("server exited early" if not alive else "no startup line")] + (errors(sout) or sout.strip().splitlines()[-5:])[:6]))
        print(("FAIL " if bad_srv else "ok   ") + "server boots and stays up")

        rc, out = run(godot, [], 60, env, log, ["--solo", "--bot", "--quit-after", "5"])
        step("offline client boots", rc, out)
    finally:
        if srv is not None and srv.poll() is None:
            srv.kill()
        shutil.rmtree(tmp, ignore_errors=True)

    for n in sorted(notes):
        print("note: " + n)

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
