#!/bin/bash
# Publish a signed OTA package of LECH OS on the update server (Cloudflare R2, https://aktualizacie.lechstav.sk/),
# in the format the system updater (packages/apps/Updater, patches-gos 0001) reads:
#   <device>-ota_update-<incremental>.zip   the OTA package
#   <device>-stable                          "<incremental> <build date UTC> <device> stable"
# The package goes up first, the metadata last, so a phone never sees a release whose package is missing.
# Usage: tools/server/aktualizacie/zverejni.sh <version>   (e.g. 0.6.24-dev; setup: nastav.sh)
set -euo pipefail
VERSION=${1:?Použitie: zverejni.sh <verzia>, napr. 0.6.24-dev}
DEVICE=tokay; CHANNEL=stable; REMOTE=lech-r2:lech-os-aktualizacie
URL=https://aktualizacie.lechstav.sk
# Release package (tools/etapa2/17-ostre-vydanie.sh) when it exists, otherwise the development one.
zip=/mnt/zalohy/lech-ostre/$VERSION/lech-tokay-ota-$VERSION.zip
[ -f "$zip" ] || zip="${LECH_WORK:-$HOME/lech-work-gos}/pixel-ota/lech-tokay-ota-$VERSION.zip"
[ -f "$zip" ] || { echo "Chýba balík $zip"; exit 1; }
# Once the release keys exist, phones run the release build: only packages signed with the release key go out.
pub=$HOME/lech-keys/ostre-verejne/releasekey.x509.pem
if [ -f "$pub" ] && ! cmp -s <(unzip -p "$zip" META-INF/com/android/otacert) "$pub"; then
  echo "Balík $zip nie je podpísaný ostrým kľúčom – nezverejňujem (telefóny s ostrou verziou by ho odmietli)."; exit 1
fi
command -v rclone >/dev/null && rclone listremotes | grep -qx 'lech-r2:' || { echo "Najprv nastav.sh"; exit 1; }

meta=$(unzip -p "$zip" META-INF/com/android/metadata)
get() { sed -n "s/^$1=//p" <<<"$meta" | head -1; }
incremental=$(get post-build-incremental); timestamp=$(get post-timestamp); device=$(get pre-device)
[ "$incremental" = "lech.$VERSION" ] || { echo "Balík má verziu '$incremental', čakal som lech.$VERSION"; exit 1; }
[ "$device" = "$DEVICE" ] || { echo "Balík je pre '$device', nie $DEVICE"; exit 1; }
[[ "$timestamp" =~ ^[0-9]+$ ]] || { echo "Balík nemá post-timestamp"; exit 1; }
[ -z "$(get pre-build-incremental)" ] || { echo "Prírastkový balík – zatiaľ sa zverejňujú len úplné"; exit 1; }

# The metadata file must not be cached by Cloudflare, or phones would miss a new release.
nocache=(--header-upload "Cache-Control: no-cache, max-age=0")
target="$DEVICE-ota_update-$incremental.zip"
echo "Nahrávam $target ($(du -h "$zip" | cut -f1))…"
rclone copyto --s3-no-head --s3-chunk-size 64M --progress "$zip" "$REMOTE/$target"
tmp=$(mktemp); echo "$incremental $timestamp $DEVICE $CHANNEL" > "$tmp"
rclone copyto --s3-no-head "${nocache[@]}" "$tmp" "$REMOTE/$DEVICE-$CHANNEL"; rm -f "$tmp"

# Check from outside, as a phone sees it.
got=$(curl -fsS -H 'Cache-Control: no-cache' "$URL/$DEVICE-$CHANNEL" || true)
size=$(curl -fsSI "$URL/$target" | tr -d '\r' | sed -n 's/^[Cc]ontent-[Ll]ength: //p')
if [ "$got" = "$incremental $timestamp $DEVICE $CHANNEL" ] && [ "$size" = "$(stat -c%s "$zip")" ]; then
  echo "OK: LECH OS $VERSION je zverejnená na $URL (telefóny ju nájdu pri najbližšej kontrole)."
else
  echo "POZOR: zverejnené, ale kontrola zvonku nesedí (metadáta: '$got', veľkosť: '${size:-?}')."; exit 1
fi
