#!/usr/bin/env bash
# Format and mount the two empty data disks of the build server (lech-server).
#   Samsung 990 PRO S7HPNJ0L202175M -> /mnt/praca   (build workspace)
#   Seagate IronWolf WWZD4HC5       -> /mnt/zalohy  (backups)
# Disks are addressed by serial (by-id), because nvme0n1/nvme1n1 names can swap between boots.
# Refuses to touch a disk that holds the root filesystem, is mounted, or has any partition/signature.
# Run: sudo bash ~/Lech-OS/tools/server/01-disky.sh
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Spusti cez sudo: sudo bash $0"; exit 1; }
OWNER="${SUDO_USER:-stanislav}"

declare -A DISKS=(
  [/dev/disk/by-id/nvme-Samsung_SSD_990_PRO_with_Heatsink_2TB_S7HPNJ0L202175M]="/mnt/praca praca"
  [/dev/disk/by-id/ata-ST8000VN004-3CP101_WWZD4HC5]="/mnt/zalohy zalohy"
)

root_disk=$(lsblk -no PKNAME "$(findmnt -no SOURCE /)")

# Check everything first; format nothing unless all disks pass.
for id in "${!DISKS[@]}"; do
  [[ -e $id ]] || { echo "CHYBA: disk $id nenájdený."; exit 1; }
  dev=$(readlink -f "$id"); name=$(basename "$dev")
  [[ $name != "$root_disk" ]] || { echo "CHYBA: $dev je systémový disk – koniec."; exit 1; }
  [[ -z $(lsblk -no MOUNTPOINTS "$dev" | tr -d '[:space:]') ]] || { echo "CHYBA: $dev je pripojený – koniec."; exit 1; }
  [[ $(lsblk -no NAME "$dev" | wc -l) -eq 1 ]] || { echo "CHYBA: $dev má oddiely – nie je prázdny, koniec."; exit 1; }
  [[ -z $(wipefs -n "$dev") ]] || { echo "CHYBA: na $dev sú údaje (podpis súborového systému) – koniec."; exit 1; }
  echo "OK: $dev ($id) je prázdny."
done

for id in "${!DISKS[@]}"; do
  read -r mnt label <<<"${DISKS[$id]}"
  dev=$(readlink -f "$id")
  echo "== $dev -> $mnt"
  parted -s "$dev" mklabel gpt mkpart "$label" ext4 0% 100%
  udevadm settle
  part="${id}-part1"
  for _ in {1..20}; do [[ -e $part ]] && break; sleep 0.5; done
  mkfs.ext4 -q -F -L "$label" -m 0 "$part"
  uuid=$(blkid -s UUID -o value "$part")
  mkdir -p "$mnt"
  grep -q "$uuid" /etc/fstab || echo "UUID=$uuid $mnt ext4 defaults,noatime,nofail 0 2" >> /etc/fstab
done

systemctl daemon-reload
mount -a
for id in "${!DISKS[@]}"; do
  read -r mnt _ <<<"${DISKS[$id]}"
  chown "$OWNER:$OWNER" "$mnt"
done
echo
df -h /mnt/praca /mnt/zalohy
echo "HOTOVO: disky sú pripojené a pripoja sa aj po reštarte."
