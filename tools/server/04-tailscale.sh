#!/usr/bin/env bash
# Install Tailscale from its official apt repository (Ubuntu 24.04 "noble") and connect the server.
# No Tailscale SSH (--ssh is not used) and UFW stays unchanged: incoming traffic on tailscale0 is still
# blocked by UFW's default deny, the server only becomes reachable once a port is allowed on purpose.
# Run: sudo bash ~/Lech-OS/tools/server/04-tailscale.sh
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Spusti cez sudo." >&2; exit 1; }
. /etc/os-release
[ "${VERSION_CODENAME:-}" = "noble" ] || { echo "Ocakavane Ubuntu 24.04 (noble), je: ${VERSION_CODENAME:-?}" >&2; exit 1; }

# Tailscale package repository signing key.
EXPECTED_FPR="2596A99EAAB33821893C0A79458CA832957F5868"

apt-get update
apt-get install -y ca-certificates curl gnupg

tmp=$(mktemp)
curl -fsSL https://pkgs.tailscale.com/stable/ubuntu/noble.noarmor.gpg -o "$tmp"
if ! gpg --show-keys --with-colons "$tmp" | awk -F: '/^fpr:/ {print $10}' | grep -qx "$EXPECTED_FPR"; then
  echo "CHYBA: kluc Tailscale nema ocakavany odtlacok" >&2; rm -f "$tmp"; exit 1
fi
install -m 0644 "$tmp" /usr/share/keyrings/tailscale-archive-keyring.gpg
rm -f "$tmp"
echo "Kluc Tailscale overeny: $EXPECTED_FPR"

echo "deb [signed-by=/usr/share/keyrings/tailscale-archive-keyring.gpg] https://pkgs.tailscale.com/stable/ubuntu noble main" \
  > /etc/apt/sources.list.d/tailscale.list

apt-get update
apt-get install -y tailscale
systemctl enable --now tailscaled

echo
echo "=== Teraz sa vypise odkaz https://login.tailscale.com/... – otvor ho vo Firefoxe ==="
tailscale up --hostname=lech-server --ssh=false
echo
tailscale status
echo "TAILSCALE-OK  IP: $(tailscale ip -4)"
