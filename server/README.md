# The island server

One copy of the game runs with no screen (`--server`). It owns the island, keeps time running
while nobody is online, and saves every 20 seconds. Everyone's game connects to it by itself:
open the game, type a name, press Play.

**Live now:** Oracle Cloud Always Free, Frankfurt, VM.Standard.E2.1.Micro, public IP `92.6.143.21`, UDP 24565
(open in the subnet's security list and in iptables). Log in with `ssh -i ~/.ssh/monkey_island_oracle ubuntu@92.6.143.21`.
Oracle can reclaim an Always Free machine that stays nearly idle for 7 days; upgrading the account to Pay As You Go
(still free within Always Free limits) stops that. Back up `/var/lib/monkey-island/*.save` now and then.

There are two ways to run it.

## Fallback: free, on Biscu's PC (playit.gg)

The server runs on Biscu's PC, and [playit.gg](https://playit.gg)'s free plan gives it a public address
(free UDP tunnel, static address, no card). Friends install nothing.
**The island only runs while Biscu's PC is on and the server window is open.**
Time on the island stops while it's off, and continues when it's started again.

- Start: double-click `Start island server.bat` (in the game folder). Keep the window open.
- playit must be running too (installed once, starts with Windows, lives in the system tray).
- The playit tunnel is a **UDP** tunnel to local port **24565**. Its address (like `name.gl.at.ply.gg:12345`)
  is in `SERVER_ADDRESS` in `scripts/tune.gd`, so every exported zip connects to it.
- The save is `%APPDATA%\Godot\app_userdata\Monkey Island\island-server.save`. Delete it for a fresh island.
- Don't use "Test 2 players.bat" while the server runs: both want port 24565.
- If the tunnel is ever deleted and recreated, its address changes: update `SERVER_ADDRESS`, rebuild, resend the zip.
  (Or skip the rebuild: friends put a `server.txt` with the new address next to `MonkeyIsland.exe`.)

## Free and always on (Oracle Cloud Always Free), the one in use

Oracle's Always Free tier includes a small Arm Linux server that never expires. The island would then run
24/7 even when Biscu's PC is off. Downsides: signup needs a card (not charged), new servers often fail with
"out of capacity" (retry later or another region), and you must open UDP 24565 in Oracle's
"security list" as well as on the machine. `setup.sh` already supports Arm. Once you have it, the steps
below are the same. Any other Linux host (Hetzner, DigitalOcean, ~€4-6/month) works the same way.

## Always-on Linux server: first-time setup

1. Rent a small Linux server (Ubuntu 24.04, 1 GB RAM is plenty) and note its public IP.
2. In the host's firewall settings, allow **UDP port 24565** in.
3. From this folder's parent (the game folder), in PowerShell:
   ```powershell
   .\server\deploy.ps1 -Server ubuntu@YOUR.SERVER.IP -Setup
   ```
   It installs Godot 4.8 (headless), a `monkey-island` system service that restarts itself, and starts the island.
4. Put the server's IP in `SERVER_ADDRESS` in `scripts/tune.gd`, rebuild the Windows zip, and send it to friends.
   (Or, without rebuilding: a `server.txt` file next to `MonkeyIsland.exe` containing the IP.)

## Updating the game

1. Change code, test locally (`Test server.bat`).
2. If the change affects what client and server send each other, bump `PROTOCOL` in `scripts/tune.gd`
   so old copies get a "please download the new version" message.
3. `.\server\deploy.ps1 -Server ubuntu@YOUR.SERVER.IP` (players are dropped for ~5 seconds and press Play again).
4. Rebuild and send the zip if the client changed.

## Looking after it

- Logs: `ssh -i ~/.ssh/monkey_island_oracle ubuntu@IP sudo journalctl -u monkey-island -f`
- Restart: `ssh -i ~/.ssh/monkey_island_oracle ubuntu@IP sudo systemctl restart monkey-island`
- Which island: `MI_ISLAND=small`, `MI_ISLAND=big` or `MI_ISLAND=sector1` in `/var/lib/monkey-island/server.env`, then restart. Each island
  keeps its own save (`small.save`, `big.save`), so switching loses nothing.
- The saves are `/var/lib/monkey-island/*.save` (plain text). Copy them off to back them up;
  delete one and restart for a fresh island.
- The world from before 2026-12-23 (old big island, Godot 4.7.2) is in `/var/backups/monkey-island/2026-12-23-before-update/`.
  To go back to it: `sudo bash /var/backups/monkey-island/2026-12-23-before-update/restore.sh` (players then need the old exe).
- Time speed, live: island admins press **T** (faster) or **Shift+T** (slower) in the game. Admins are the names in
  `server/admins.txt`, or in `/var/lib/monkey-island/admins.txt` on the server (that one survives updates).
  A name only counts once its owner has played under it, so nobody else can take it. The speed is saved with the island.
- Time speed at startup: a new world starts at x60; add `--speed N` (1, 10, 60, 600) to `ExecStart` in `monkey-island.service`, redeploy.

## The XP record
A server or a hosted game (not "Practise alone") writes one line per player, XP bar and 10 minutes to
`stats/xp-YYYY-MM-DD.jsonl` (UTC) in its user folder: `%APPDATA%\Godot\app_userdata\Monkey Island\` on Windows, under
`/var/lib/monkey-island` on the Oracle server (find it with `sudo find /var/lib/monkey-island -name 'xp-*.jsonl'`).
Files older than 30 days are deleted when the host starts. A host that is killed, not closed, loses its current block.
It is never sent to players.

- `t`: start of the 10 minutes (unix time). `who`: first 8 characters of the sha256 of the player's name, never the name.
- `bar`: the XP bar. `mins`: minutes spent on it (each gap since the player's last skill XP, at most 2 minutes).
- `plain`: XP without the daily drop. `got`: XP given. `plain - got` is what the drop cost.
- `low`: lowest percent in the block. `gained`: levels counted today so far. `lv`: level at the end.
