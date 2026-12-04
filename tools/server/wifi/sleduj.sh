#!/bin/bash
# Watch the phone's Wi-Fi over adb and log every connect/disconnect with the reason.
# Output: ~/lech-work-gos/wifi-sledovanie/{stav.log,udalosti.log}
# Start:  systemd-run --user --unit=lech-wifi ~/Lech-OS/tools/server/wifi/sleduj.sh
# Stop:   systemctl --user stop lech-wifi
set -u
dir=~/lech-work-gos/wifi-sledovanie
mkdir -p "$dir"
stav="$dir/stav.log"; udalosti="$dir/udalosti.log"

# Event stream: disconnect reasons from wpa_supplicant and the Wi-Fi framework.
(
  while true; do
    adb wait-for-device
    adb logcat -v time -T 1 2>/dev/null | grep --line-buffered -iE \
      'CTRL-EVENT-(DISCONNECTED|CONNECTED|SSID-TEMP-DISABLED|BEACON-LOSS)|reason=|NETWORK_DISCONNECTION|WifiClientModeImpl.*(disconnect|L2Connected|Roam)|NetworkMonitor.*(PROBE|valid)' \
      >> "$udalosti"
    sleep 5
  done
) &

posledny=""
while true; do
  t=$(date '+%F %T')
  s=$(timeout 10 adb shell cmd wifi status 2>/dev/null | tr -d '\r')
  if [ -z "$s" ]; then nowy="TELEFON-NEPRIPOJENY"
  elif grep -q 'Wifi is disabled' <<<"$s"; then nowy="WIFI-VYPNUTE"
  elif grep -q 'Wifi is connected to' <<<"$s"; then
    ssid=$(grep -o 'Wifi is connected to "[^"]*"' <<<"$s" | cut -d'"' -f2)
    rssi=$(grep -o 'RSSI: -\?[0-9]*' <<<"$s" | head -1 | awk '{print $2}')
    nowy="PRIPOJENE $ssid"; extra=" RSSI=$rssi"
  else nowy="ODPOJENE"
  fi
  # Log state changes always, and a heartbeat with signal every 10 minutes.
  if [ "$nowy" != "$posledny" ]; then
    echo "$t ZMENA: ${posledny:-start} -> $nowy${extra:-}" >> "$stav"; posledny="$nowy"
  elif [ $(( 10#$(date +%M) % 10 )) -eq 0 ] && [ $(( 10#$(date +%S) )) -lt 30 ]; then
    echo "$t ok: $nowy${extra:-}" >> "$stav"
  fi
  extra=""
  sleep 30
done
