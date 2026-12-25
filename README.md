# Beyond the Reef

A small multiplayer survival game made in Godot 4.8. A plane has crashed and the survivors wash up on an island. There isn't enough food and water for everyone, so you scavenge the wreck, build a stash, and decide who to trust. Alliances form, and they break.

See `DESIGN.md` for the game idea and `PLAY.md` for the full controls.

## Running it

You need **Godot 4.8** (standard, not .NET). The `.bat` files expect it where `winget install GodotEngine.GodotEngine` puts it. If yours is somewhere else, edit the path in the two `.bat` files, or just open the folder in the Godot editor and press F5.

- **`Play.bat`** opens the menu: type a name, press Play (joins the island server), or practice offline.
- **`Test server.bat`** runs a local island server plus two player windows, exactly like the real setup.
- **`Test 2 players.bat`** the old LAN way (one window hosts, one joins), still handy for quick tests.

## Playing together

There's one always-on island server, on a free Oracle Cloud machine. Everyone's game connects to it by itself: open, type a name, Play.
The island keeps running while nobody is on. How to set up and update the server: [`server/README.md`](server/README.md).

## Working on it

- Game rules and numbers (drain rates, loot, timings) live in `scripts/tune.gd`.
- The island art (ground, giant trees, palms) is pixel art in `art/`, painted by `tools/gen_island_art.py` (Python with numpy and Pillow). Change the script and run `python tools/gen_island_art.py` to repaint it; it also writes the tree list in `scripts/forest.gd`.
- **Pass/fail check** (run before calling any change done): `python tools/check.py` (Windows: `tools\check.bat`, which also works where the `python` command doesn't). It uses a temporary user folder, so your saves and settings are left alone. Imports the project, loads every script and scene, runs the rules self-test, boots a headless server, joins it with a headless client, and boots the offline client. Prints `PASS`, or `FAIL` with the first errors. About 45 s. On Linux it downloads Godot 4.8 by itself; elsewhere set `GODOT` to the console exe if it isn't found.
- Rules self-test:
  ```
  Godot_v4.8-stable_win64_console.exe --headless --path . -s res://tests/selftest.gd
  ```
- The `.godot/` folder is a cache Godot rebuilds itself, so it isn't in git.
- Pull before you start, and commit small changes often. Two people editing the same `.tscn` scene at once is the most common source of merge conflicts, so say who's on what.
