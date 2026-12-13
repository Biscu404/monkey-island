# The island server

One always-on copy of the game runs on a small Linux server with no screen (`--server`).
It owns the island, keeps time running while nobody is online, and saves every 20 seconds.
Everyone's game connects to it by itself: open the game, type a name, press Play.

## First-time setup

1. Rent a small Linux server (Ubuntu 24.04, 1 GB RAM is plenty) and note its public IP.
2. In the host's firewall settings, allow **UDP port 24565** in.
3. From this folder's parent (the game folder), in PowerShell:
   ```powershell
   .\server\deploy.ps1 -Server root@YOUR.SERVER.IP -Setup
   ```
   It installs Godot 4.7.2 (headless), a `monkey-island` system service that restarts itself, and starts the island.
4. Put the server's IP in `SERVER_ADDRESS` in `scripts/tune.gd`, rebuild the Windows zip, and send it to friends.
   (Or, without rebuilding: a `server.txt` file next to `MonkeyIsland.exe` containing the IP.)

## Updating the game

1. Change code, test locally (`Test server.bat`).
2. If the change affects what client and server send each other, bump `PROTOCOL` in `scripts/tune.gd`
   so old copies get a "please download the new version" message.
3. `.\server\deploy.ps1 -Server root@YOUR.SERVER.IP` (players are dropped for ~5 seconds and press Play again).
4. Rebuild and send the zip if the client changed.

## Looking after it

- Logs: `ssh root@IP journalctl -u monkey-island -f`
- Restart: `ssh root@IP systemctl restart monkey-island`
- The island save is `/var/lib/monkey-island/island.save` (plain text). Copy it off to back it up;
  delete it and restart for a fresh island.
- Time speed: add `--speed 60` (or 1, 10, 600) to `ExecStart` in `monkey-island.service`, redeploy.
