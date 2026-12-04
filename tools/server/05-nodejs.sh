#!/usr/bin/env bash
# Install Node.js 26 LTS (+ npm) from the NodeSource apt repository.
# Run: sudo bash ~/Lech-OS/tools/server/05-nodejs.sh
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Spusti cez sudo." >&2; exit 1; }

NODE_MAJOR=26
# NodeSource repository signing key.
EXPECTED_FPR="6F71F525282841EEDAF851B42F59B5F99B1BE0B4"

apt-get update
apt-get install -y ca-certificates curl gnupg

install -m 0755 -d /etc/apt/keyrings
tmp=$(mktemp)
curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key -o "$tmp"
fpr=$(gpg --show-keys --with-colons "$tmp" | awk -F: '/^fpr:/ {print $10; exit}')
if [ "$fpr" != "$EXPECTED_FPR" ]; then
  echo "CHYBA: odtlacok kluca NodeSource nesedi ($fpr)" >&2; rm -f "$tmp"; exit 1
fi
gpg --dearmor < "$tmp" > /etc/apt/keyrings/nodesource.gpg
chmod 0644 /etc/apt/keyrings/nodesource.gpg
rm -f "$tmp"
echo "Kluc NodeSource overeny: $fpr"

echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" \
  > /etc/apt/sources.list.d/nodesource.list

apt-get update
apt-get install -y nodejs

echo "node $(node --version), npm $(npm --version)"
echo "NODE-OK"
