#!/usr/bin/env bash
# Install Docker Engine + Compose plugin from Docker's official apt repository (Ubuntu 24.04 "noble").
# Published container ports bind to 127.0.0.1 by default: Docker writes its own iptables rules and would
# otherwise bypass UFW, exposing every "-p 8080:80" to the network. Expose a port on purpose with
# "-p 0.0.0.0:8080:80" (or later through Nginx Proxy Manager / Tailscale).
# Run: sudo bash ~/Lech-OS/tools/server/03-docker.sh
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Spusti cez sudo." >&2; exit 1; }
. /etc/os-release
[ "${VERSION_CODENAME:-}" = "noble" ] || { echo "Ocakavane Ubuntu 24.04 (noble), je: ${VERSION_CODENAME:-?}" >&2; exit 1; }

# Docker's published repository signing key fingerprint (docs.docker.com/engine/install/ubuntu).
EXPECTED_FPR="9DC858229FC7DD38854AE2D88D81803C0EBFCD88"

apt-get update
apt-get install -y ca-certificates curl gnupg

install -m 0755 -d /etc/apt/keyrings
tmp=$(mktemp)
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o "$tmp"
fpr=$(gpg --show-keys --with-colons "$tmp" | awk -F: '/^fpr:/ {print $10; exit}')
if [ "$fpr" != "$EXPECTED_FPR" ]; then
  echo "CHYBA: odtlacok kluca Docker nesedi ($fpr)" >&2; rm -f "$tmp"; exit 1
fi
install -m 0644 "$tmp" /etc/apt/keyrings/docker.asc
rm -f "$tmp"
echo "Kluc Docker overeny: $fpr"

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable" \
  > /etc/apt/sources.list.d/docker.list

# Remove distro packages that conflict with Docker CE (ignore if absent).
apt-get remove -y docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc 2>/dev/null || true

apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

mkdir -p /etc/docker
if [ -f /etc/docker/daemon.json ]; then
  echo "POZOR: /etc/docker/daemon.json uz existuje, nemenim ho:"; cat /etc/docker/daemon.json
else
  cat > /etc/docker/daemon.json <<'EOF'
{
  "ip": "127.0.0.1",
  "log-driver": "local",
  "log-opts": { "max-size": "20m", "max-file": "5" }
}
EOF
fi

systemctl enable --now docker
systemctl restart docker

docker run --rm hello-world | grep -q "Hello from Docker" && echo "DOCKER-OK"
docker --version
docker compose version
