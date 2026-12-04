#!/bin/bash
# Set up NUT for the CyberPower UPS on USB (0764:0501): the server shuts down
# cleanly when the UPS reports low battery. Run with sudo.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Spusti so sudo: sudo $0"; exit 1; }

apt-get install -y nut

# Local-only password for upsmon, generated here, never stored in the repo.
heslo=$(head -c 18 /dev/urandom | base64 | tr -dc 'A-Za-z0-9')

echo "MODE=standalone" > /etc/nut/nut.conf

cat > /etc/nut/ups.conf <<CONF
[ups]
  driver = usbhid-ups
  port = auto
  vendorid = 0764
  desc = "CyberPower UPS"
CONF

cat > /etc/nut/upsd.conf <<CONF
LISTEN 127.0.0.1 3493
CONF

cat > /etc/nut/upsd.users <<CONF
[upsmon]
  password = $heslo
  upsmon primary
CONF

cat > /etc/nut/upsmon.conf <<CONF
MONITOR ups@localhost 1 upsmon $heslo primary
MINSUPPLIES 1
SHUTDOWNCMD "/sbin/shutdown -h +0"
POLLFREQ 5
POLLFREQALERT 5
DEADTIME 15
FINALDELAY 5
CONF

chown root:nut /etc/nut/*.conf /etc/nut/upsd.users
chmod 640 /etc/nut/*.conf /etc/nut/upsd.users

# Let the driver access the USB device without replugging.
udevadm control --reload-rules
udevadm trigger --subsystem-match=usb --attr-match=idVendor=0764

systemctl enable --now nut-driver-enumerator.service 2>/dev/null || true
systemctl restart nut-driver.target nut-server.service nut-monitor.service
systemctl enable nut-server.service nut-monitor.service
sleep 3
upsc ups@localhost | grep -E 'device.model|ups.status|battery.charge|battery.runtime|ups.load' || {
  echo "UPS neodpovedá – pošli výpis: journalctl -u 'nut-*' -n 40"; exit 1; }
echo "OK: UPS sledovaná, pri slabej batérii sa server vypne."
