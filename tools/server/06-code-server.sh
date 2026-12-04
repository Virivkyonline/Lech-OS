#!/usr/bin/env bash
# Install code-server (VS Code in the browser) for the invoking user, bound to 127.0.0.1:8080 only.
# The .deb comes from the coder/code-server GitHub release and is checked against the SHA-256 that GitHub
# publishes for the release asset. It is NOT reachable from Tailscale or the LAN (it gives a full shell,
# like SSH): exposing it is a separate decision of the owner.
# Run: sudo bash ~/Lech-OS/tools/server/06-code-server.sh
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Spusti cez sudo." >&2; exit 1; }
USR="${SUDO_USER:-}"
[ -n "$USR" ] && [ "$USR" != "root" ] || { echo "Spusti cez sudo z beznych pouzivatelskych uctov." >&2; exit 1; }
HOME_DIR=$(getent passwd "$USR" | cut -d: -f6)

VERSION="4.146.0"
SHA256="e4825ae7afb441dfa63a4f579c121569de7c7958d2f35c3d18d803c8a3c7018f"
DEB="code-server_${VERSION}_amd64.deb"

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
curl -fL --retry 3 -o "$tmpdir/$DEB" "https://github.com/coder/code-server/releases/download/v${VERSION}/${DEB}"
echo "${SHA256}  $tmpdir/$DEB" | sha256sum -c -
apt-get install -y "$tmpdir/$DEB"

cfg_dir="$HOME_DIR/.config/code-server"
cfg="$cfg_dir/config.yaml"
install -d -m 0700 -o "$USR" -g "$USR" "$cfg_dir"
if [ -f "$cfg" ]; then
  echo "Konfiguracia $cfg uz existuje – nemenim ju."
else
  pw=$(head -c 24 /dev/urandom | base64 | tr -d '/+=' | head -c 24)
  umask 077
  cat > "$cfg" <<EOF
bind-addr: 127.0.0.1:8080
auth: password
password: $pw
cert: false
EOF
  chown "$USR:$USR" "$cfg"
  chmod 0600 "$cfg"
fi

systemctl enable --now "code-server@$USR"
sleep 3
systemctl is-active --quiet "code-server@$USR" && echo "CODE-SERVER-OK (http://localhost:8080)"
echo "Heslo je v subore: $cfg (riadok password:)"
