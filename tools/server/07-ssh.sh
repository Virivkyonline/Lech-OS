#!/usr/bin/env bash
# OpenSSH server reachable ONLY through Tailscale, key login only.
# - UFW: port 22 allowed only on interface tailscale0 (LAN and internet stay blocked).
# - No passwords, no root login, only the invoking user.
# Requires at least one public key in ~/.ssh/authorized_keys of the invoking user.
# Run: sudo bash ~/Lech-OS/tools/server/07-ssh.sh
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Spusti cez sudo." >&2; exit 1; }
USR="${SUDO_USER:-}"
[ -n "$USR" ] && [ "$USR" != "root" ] || { echo "Spusti cez sudo z beznych pouzivatelskych uctov." >&2; exit 1; }
HOME_DIR=$(getent passwd "$USR" | cut -d: -f6)
AK="$HOME_DIR/.ssh/authorized_keys"

if ! grep -qE '^(ssh-ed25519|ssh-rsa|ecdsa-sha2-|sk-ssh-ed25519)' "$AK" 2>/dev/null; then
  echo "CHYBA: v $AK nie je ziadny verejny kluc – najprv pridaj kluc notebooku/telefonu." >&2; exit 1
fi
chown -R "$USR:$USR" "$HOME_DIR/.ssh"
chmod 700 "$HOME_DIR/.ssh"; chmod 600 "$AK"

ip link show tailscale0 >/dev/null 2>&1 || { echo "CHYBA: rozhranie tailscale0 neexistuje (Tailscale nebezi?)" >&2; exit 1; }

apt-get update
apt-get install -y openssh-server

cat > /etc/ssh/sshd_config.d/10-lech.conf <<EOF
# LECH server: key-only SSH for $USR (reachable only via Tailscale, enforced by UFW)
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
AuthenticationMethods publickey
AllowUsers $USR
X11Forwarding no
MaxAuthTries 3
LoginGraceTime 30
EOF
# Ubuntu 24.04 starts sshd via ssh.socket, so /run/sshd may not exist yet; sshd -t needs it.
install -d -m 0755 /run/sshd
sshd -t

ufw allow in on tailscale0 to any port 22 proto tcp comment 'SSH only via Tailscale'
systemctl enable --now ssh
systemctl restart ssh

echo; ufw status verbose | sed -n '1,20p'
echo; sshd -T | grep -E '^(passwordauthentication|permitrootlogin|allowusers|authenticationmethods) '
echo "SSH-OK  pripojenie: ssh $USR@$(tailscale ip -4 2>/dev/null || echo lech-server)"
