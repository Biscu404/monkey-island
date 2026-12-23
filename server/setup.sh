#!/usr/bin/env bash
# One-time setup of the Monkey Island server on a fresh Ubuntu/Debian machine. Run as root.
# deploy.ps1 runs this for you the first time; running it again is harmless.
set -euo pipefail

GODOT_VERSION="4.8-stable"
PORT="${PORT:-24565}"
case "$(uname -m)" in
  x86_64)  ARCH=x86_64 ;;
  aarch64) ARCH=arm64 ;;
  *) echo "Unsupported CPU: $(uname -m)"; exit 1 ;;
esac

# small machines (Oracle's free AMD micro has 1 GB): add 1 GB of swap so Godot never runs out of memory
if [ "$(awk '/MemTotal/ {print $2}' /proc/meminfo)" -lt 2000000 ] && ! swapon --show | grep -q .; then
  fallocate -l 1G /swapfile && chmod 600 /swapfile && mkswap /swapfile >/dev/null && swapon /swapfile
  grep -q "^/swapfile" /etc/fstab || echo "/swapfile none swap sw 0 0" >> /etc/fstab
fi

apt-get update -qq
apt-get install -y -qq unzip curl ca-certificates libfontconfig1 >/dev/null

id island >/dev/null 2>&1 || useradd --system --home /var/lib/monkey-island --shell /usr/sbin/nologin island
mkdir -p /opt/monkey-island/game /var/lib/monkey-island
chown -R island:island /var/lib/monkey-island

if [ ! -x /opt/monkey-island/godot ] || ! /opt/monkey-island/godot --version 2>/dev/null | grep -q "${GODOT_VERSION%-stable}"; then
  echo "Downloading Godot $GODOT_VERSION ($ARCH)..."
  tmp=$(mktemp -d)
  curl -fsSL -o "$tmp/godot.zip" "https://github.com/godotengine/godot/releases/download/$GODOT_VERSION/Godot_v${GODOT_VERSION}_linux.$ARCH.zip"
  unzip -q "$tmp/godot.zip" -d "$tmp"
  install -m 755 "$tmp"/Godot_v*_linux.$ARCH /opt/monkey-island/godot
  rm -rf "$tmp"
fi

# the server's own settings; kept across updates
[ -f /var/lib/monkey-island/server.env ] || echo "MI_ISLAND=small" > /var/lib/monkey-island/server.env

install -m 644 "$(dirname "$0")/monkey-island.service" /etc/systemd/system/monkey-island.service
systemctl daemon-reload
systemctl enable monkey-island >/dev/null

# open the game port on the machine's own firewall (cloud firewalls are set in the host's web panel)
if command -v ufw >/dev/null && ufw status | grep -q "Status: active"; then
  ufw allow "$PORT/udp" >/dev/null
fi
# Oracle Cloud's Ubuntu images block everything but ssh with iptables rules, so allow the port there too
if command -v iptables >/dev/null && ! iptables -C INPUT -p udp --dport "$PORT" -j ACCEPT 2>/dev/null; then
  iptables -I INPUT -p udp --dport "$PORT" -j ACCEPT
  if command -v netfilter-persistent >/dev/null; then netfilter-persistent save >/dev/null 2>&1 || true; fi
fi
echo "Setup done."
