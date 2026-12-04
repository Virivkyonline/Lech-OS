#!/usr/bin/env bash
# Headless server (no monitor, only phone): tmux, user services start at boot without a screen login
# (linger), and the machine never sleeps / suspends / hibernates.
# Run: sudo bash ~/Lech-OS/tools/server/08-bez-monitora.sh
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Spusti cez sudo." >&2; exit 1; }
USR="${SUDO_USER:-}"
[ -n "$USR" ] && [ "$USR" != "root" ] || { echo "Spusti cez sudo z beznych pouzivatelskych uctov." >&2; exit 1; }

apt-get install -y tmux

# User services (Claude in tmux) start at boot even when nobody logs in on the screen.
loginctl enable-linger "$USR"

# Never sleep: also covers the login screen (GDM suspends after 20 min of idle on its own).
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
mkdir -p /etc/systemd/logind.conf.d
cat > /etc/systemd/logind.conf.d/10-lech-nespi.conf <<'CONF'
[Login]
HandleSuspendKey=ignore
HandleHibernateKey=ignore
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
IdleAction=ignore
CONF
systemctl reload systemd-logind 2>/dev/null || true

echo
loginctl show-user "$USR" -p Linger
systemctl is-enabled sleep.target suspend.target hibernate.target 2>&1 | paste -sd' '
echo "BEZ-MONITORA-OK"
