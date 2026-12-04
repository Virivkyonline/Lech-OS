#!/usr/bin/env bash
# Creates the RELEASE signing keys of LECH OS (owner's decision 4. 12. 2026: keys only on an encrypted USB stick,
# never on the server). Run by the owner in a terminal (Termius over SSH), with the USB stick plugged in:
#   tools/server/kluce/vytvor-ostre.sh /media/stanislav/<USB>
# Keys are generated in RAM (/dev/shm), each private key is encrypted with the passphrase (PKCS#8 + scrypt, as
# GrapheneOS script/encrypt-keys) and written to <USB>/lech-os-ostre-kluce/. Only the public parts (certificates,
# avb_pkmd.bin) stay on the server in ~/lech-keys/ostre-verejne. The RAM copy is deleted at the end.
# Key names follow sign_target_files_apks -d (releasekey = default key) and GrapheneOS script/common.sh.
set -euo pipefail
GOS=${GOS_DIR:-$HOME/gos}
USB=${1:?Použitie: vytvor-ostre.sh <cesta k USB kľúču, napr. /media/$USER/NAZOV>}
DEST="$USB/lech-os-ostre-kluce"
PUB="$HOME/lech-keys/ostre-verejne"
KEYS=(releasekey platform shared media networkstack sdk_sandbox bluetooth gmscompat_lib nfc)
die() { echo "CHYBA: $1" >&2; exit 1; }
[ -d "$USB" ] && [ -w "$USB" ] || die "$USB nie je zapisovateľný priečinok (je USB kľúč pripojený?)."
mountpoint -q "$USB" || findmnt -T "$USB" | grep -q /media || die "$USB nie je pripojený USB kľúč."
[ ! -e "$DEST" ] || die "$DEST už existuje – ostré kľúče sa nikdy neprepisujú."
[ ! -e "$PUB" ] || die "$PUB už existuje – ostré kľúče už boli vytvorené."
[ -x "$GOS/development/tools/make_key" ] || die "Chýba $GOS/development/tools/make_key."

echo "Heslo ostrých kľúčov: aspoň 5 náhodných slov alebo 20 znakov. Zapíšte ho na papier, mimo USB."
read -rsp "Heslo: " pw; echo
read -rsp "Heslo znova: " pw2; echo
[ "$pw" = "$pw2" ] || die "Heslá sa nezhodujú."
[ ${#pw} -ge 16 ] || die "Heslo je príliš krátke (aspoň 16 znakov)."
unset pw2

tmp=$(mktemp -d /dev/shm/lech-ostre.XXXXXXXX); chmod 700 "$tmp"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
CN="LECH OS"
for k in "${KEYS[@]}"; do
  # make_key asks for a password; empty = unencrypted (encrypted below with scrypt).
  # (make_key always exits 1 through its EXIT trap: check the files instead)
  printf '\n\n' | "$GOS/development/tools/make_key" "$k" "/C=SK/O=Lechstav s. r. o./CN=$CN/" >/dev/null 2>&1 || true
  [ -s "$k.pk8" ] && [ -s "$k.x509.pem" ] || die "Kľúč $k sa nepodarilo vytvoriť."
done
openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -nocrypt -out avb.pem
python3 "$GOS/external/avb/avbtool.py" extract_public_key --key avb.pem --output avb_pkmd.bin

export pw
mkdir enc
for k in "${KEYS[@]}"; do
  openssl pkcs8 -topk8 -inform DER -in "$k.pk8" -outform DER -out "enc/$k.pk8" -passout env:pw -scrypt
  cp "$k.x509.pem" enc/
done
openssl pkcs8 -topk8 -in avb.pem -out enc/avb.pem -passout env:pw -scrypt
cp avb_pkmd.bin enc/
unset pw
# Check: every encrypted key opens again only with the passphrase (done by decrypt in ostre-vydanie).
for k in "${KEYS[@]}"; do openssl pkcs8 -inform DER -in "enc/$k.pk8" -passin pass: -nocrypt >/dev/null 2>&1 \
  && die "Kľúč $k nie je zašifrovaný."; done

mkdir -p "$DEST" && cp enc/* "$DEST/" && sync
(cd "$DEST" && sha256sum * > SHA256SUMS) && sync
mkdir -p "$PUB" && chmod 700 "$HOME/lech-keys" && cp enc/*.x509.pem enc/avb_pkmd.bin "$PUB/"
echo
echo "OK: ostré kľúče LECH OS sú zašifrované na $DEST ($(ls "$DEST" | wc -l) súborov)."
echo "Verejné časti: $PUB. Odtlačok kľúča AVB: $(sha256sum "$PUB/avb_pkmd.bin" | cut -c1-16)…"
echo "Ďalej: skopírujte priečinok lech-os-ostre-kluce aj na druhý USB kľúč (záloha) – bez kľúčov sa telefóny"
echo "s ostrou verziou už nikdy nedajú aktualizovať."
