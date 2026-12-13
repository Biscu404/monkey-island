# Sends the current game code to the island server and restarts it.
# First time:  .\server\deploy.ps1 -Server root@YOUR.SERVER.IP -Setup
# Updates:     .\server\deploy.ps1 -Server root@YOUR.SERVER.IP
# Needs Windows' built-in ssh/scp (Windows 10+). The island save is never touched.
param(
    [Parameter(Mandatory = $true)][string]$Server,
    [switch]$Setup
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$pkg = Join-Path $env:TEMP "monkey-island-server.tgz"

Write-Host "Packing game code..."
Push-Location $root
tar -czf $pkg project.godot main.tscn scripts server
Pop-Location

Write-Host "Uploading to $Server..."
scp $pkg "${Server}:/tmp/monkey-island-server.tgz"
if ($LASTEXITCODE -ne 0) { throw "Upload failed" }

$remote = @'
set -e
mkdir -p /opt/monkey-island/game
cd /opt/monkey-island/game
rm -rf scripts server
tar -xzf /tmp/monkey-island-server.tgz
sed -i "s/\r$//" server/*.sh server/*.service
SETUP_PLACEHOLDER
chown -R island:island /opt/monkey-island/game
sudo -u island HOME=/var/lib/monkey-island /opt/monkey-island/godot --headless --path /opt/monkey-island/game --import >/dev/null 2>&1 || true
systemctl restart monkey-island
sleep 3
systemctl --no-pager --lines=8 status monkey-island
'@
$remote = $remote.Replace("SETUP_PLACEHOLDER", $(if ($Setup) { "bash server/setup.sh" } else { "" }))
ssh $Server ($remote -replace "`r", "")
if ($LASTEXITCODE -ne 0) { throw "Remote step failed" }
Write-Host "Island server updated."
