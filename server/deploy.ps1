# Sends the current game code to the island server and restarts it.
# First time:  .\server\deploy.ps1 -Server ubuntu@SERVER.IP -Setup
# Updates:     .\server\deploy.ps1 -Server ubuntu@SERVER.IP
# Uses Windows' built-in ssh/scp and the key in ~\.ssh\monkey_island_oracle (if present).
# The island save is never touched.
param(
    [Parameter(Mandatory = $true)][string]$Server,
    [string]$Key = (Join-Path $HOME ".ssh\monkey_island_oracle"),
    [switch]$Setup
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$pkg = Join-Path $env:TEMP "monkey-island-server.tgz"
$sshArgs = @("-o", "StrictHostKeyChecking=accept-new")
if (Test-Path $Key) { $sshArgs += @("-i", $Key) }

Write-Host "Packing game code..."
Push-Location $root
tar -czf $pkg project.godot main.tscn scripts server
Pop-Location

Write-Host "Uploading to $Server..."
scp @sshArgs $pkg "${Server}:/tmp/monkey-island-server.tgz"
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
# run as root via sudo (Oracle's Ubuntu logs in as 'ubuntu')
($remote -replace "`r", "") | ssh @sshArgs $Server "sudo bash -s"
if ($LASTEXITCODE -ne 0) { throw "Remote step failed" }
Write-Host "Island server updated."
