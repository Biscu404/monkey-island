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
tar -czf $pkg --exclude=art/kit --exclude=art/kit-preview.png project.godot main.tscn scripts art server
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
systemctl is-active monkey-island
journalctl -u monkey-island --no-pager -n 3 -o cat
'@
$remote = $remote.Replace("SETUP_PLACEHOLDER", $(if ($Setup) { "bash server/setup.sh" } else { "" }))
# upload the steps as a file and run them as root (Oracle's Ubuntu logs in as 'ubuntu')
$steps = Join-Path $env:TEMP "monkey-island-deploy.sh"
[System.IO.File]::WriteAllText($steps, ($remote -replace "`r", ""))
scp @sshArgs $steps "${Server}:/tmp/monkey-island-deploy.sh"
if ($LASTEXITCODE -ne 0) { throw "Upload failed" }
ssh @sshArgs $Server "sudo bash /tmp/monkey-island-deploy.sh"
if ($LASTEXITCODE -ne 0) { throw "Remote step failed" }
Write-Host "Island server updated."
