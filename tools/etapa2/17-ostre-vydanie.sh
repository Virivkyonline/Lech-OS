#!/usr/bin/env bash
# RELEASE build of LECH OS for the Pixel 9: user variant, signed with the release keys from the encrypted USB stick.
# Run by the owner in Termius (SSH), USB stick plugged in:
#   tools/etapa2/17-ostre-vydanie.sh <version> [<USB path>]       e.g. 0.7.0  /media/stanislav/LECHKEYS
# The script asks for the key passphrase, decrypts the keys into RAM (/dev/shm, never on disk) and checks them
# against the public parts (~/lech-keys/ostre-verejne). The rest runs as the systemd user unit lech-ostre-<version>
# (the terminal may be closed): 12-zostav-pixel.sh with LECH_VARIANT=user (built with the test keys), then
# sign_target_files_apks with the release keys (as GrapheneOS script/generate-release.sh), the signed OTA and the
# images for fastboot, into /mnt/zalohy/lech-ostre/<version>/. The keys in RAM are deleted at the end in any case.
# Publishing: tools/server/aktualizacie/zverejni.sh <version> (takes the release package when it exists).
# Progress: journalctl --user -fu lech-ostre-<version>
set -euo pipefail
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_DIR=$(cd "$SCRIPT_DIR/../.." && pwd)
VERSION=${1:?Použitie: 17-ostre-vydanie.sh <verzia> [<cesta k USB>]}
USB=${2:-$(ls -d /media/"$USER"/*/lech-os-ostre-kluce 2>/dev/null | head -1 | xargs -r dirname)}
SRC="$USB/lech-os-ostre-kluce"
PUB="$HOME/lech-keys/ostre-verejne"
KEYS=(releasekey platform shared media networkstack sdk_sandbox bluetooth gmscompat_lib nfc)
die() { echo "CHYBA: $1" >&2; exit 1; }
[ -n "$USB" ] && [ -d "$SRC" ] || die "Nenašiel som USB kľúč s priečinkom lech-os-ostre-kluce (zasuňte ho do servera)."
[ -d "$PUB" ] || die "Chýba $PUB (verejné časti ostrých kľúčov z tools/server/kluce/vytvor-ostre.sh)."
(cd "$SRC" && sha256sum -c --quiet SHA256SUMS) || die "Súbory kľúčov na USB nesedia so SHA256SUMS."
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[a-z0-9]+)?$ ]] || die "Neplatná verzia: $VERSION"
unit="lech-ostre-${VERSION//./-}"
! systemctl --user is-active -q "$unit" || die "Vydanie $VERSION už beží ($unit)."

read -rsp "Heslo ostrých kľúčov: " password; echo
tmp=$(mktemp -d /dev/shm/lech-ostre-kluce.XXXXXXXX); chmod 700 "$tmp"
cleanup() { rm -rf "$tmp"; }
trap cleanup ERR INT TERM
export password
for k in "${KEYS[@]}"; do
  openssl pkcs8 -inform DER -in "$SRC/$k.pk8" -passin env:password 2>/dev/null |
    openssl pkcs8 -topk8 -outform DER -nocrypt -out "$tmp/$k.pk8" 2>/dev/null || { cleanup; die "Zlé heslo (kľúč $k)."; }
  cp "$SRC/$k.x509.pem" "$tmp/"
  # the private key must belong to the public certificate kept on the server
  [ "$(openssl pkey -inform DER -in "$tmp/$k.pk8" -pubout 2>/dev/null | sha256sum)" = \
    "$(openssl x509 -in "$PUB/$k.x509.pem" -pubkey -noout | sha256sum)" ] || { cleanup; die "Kľúč $k nesedí s $PUB."; }
done
openssl pkcs8 -in "$SRC/avb.pem" -passin env:password -nocrypt -topk8 -out "$tmp/avb.pem" 2>/dev/null \
  || { cleanup; die "Zlé heslo (kľúč AVB)."; }
unset password
cp "$SRC/avb_pkmd.bin" "$tmp/"
cmp -s "$tmp/avb_pkmd.bin" "$PUB/avb_pkmd.bin" || { cleanup; die "avb_pkmd.bin na USB nesedí s $PUB."; }
echo "Kľúče sú v pamäti RAM a sedia s verejnými časťami. USB kľúč môžete vybrať."

systemd-run --user --unit="$unit" --working-directory="$REPO_DIR" \
  -p ExecStopPost="/bin/rm -rf $tmp" \
  "$SCRIPT_DIR/17-ostre-zostav.sh" "$VERSION" "$tmp" >/dev/null
echo "Ostré vydanie $VERSION beží na pozadí (služba $unit, zostava ~1–2 h). Terminál môžete zavrieť."
echo "Priebeh: journalctl --user -fu $unit"
