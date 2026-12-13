# Monkey Island

A small multiplayer survival game made in Godot 4.7.2. A plane has crashed and the survivors wash up on an island. There isn't enough food and water for everyone, so you scavenge the wreck, build a stash, and decide who to trust. Alliances form, and they break.

See `DESIGN.md` for the game idea and `PLAY.md` for the full controls.

## Running it

You need **Godot 4.7.2** (standard, not .NET). The `.bat` files expect it where `winget install GodotEngine.GodotEngine` puts it. If yours is somewhere else, edit the path in the two `.bat` files, or just open the folder in the Godot editor and press F5.

- **`Play.bat`** opens the menu: Play solo, Host a game, or Join.
- **`Test 2 players.bat`** opens two windows on one PC (one hosts, one joins) to try multiplayer alone.

## Playing together

1. One person clicks **Host a game**. Their IP shows in the top-right corner.
2. Everyone else types that IP and clicks **Join**.

Same Wi-Fi works directly. Over the internet, the easiest way is for everyone to install [Tailscale](https://tailscale.com/) and join using the host's Tailscale IP. The game uses UDP port 24565; allow Godot through the Windows firewall when asked.

## Working on it

- Game rules and numbers (drain rates, loot, timings) live in `scripts/tune.gd`.
- Rules self-test:
  ```
  Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://tests/selftest.gd
  ```
- The `.godot/` folder is a cache Godot rebuilds itself, so it isn't in git.
- Pull before you start, and commit small changes often. Two people editing the same `.tscn` scene at once is the most common source of merge conflicts, so say who's on what.
