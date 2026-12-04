#!/usr/bin/env bash
# Builds LECH OS for the Pixel 9 (tokay) – the full build with own vendor, boot and vbmeta images (task E2-11b) –
# and packs the images for flashing with 11-pixel.sh nahrat-uplne (in WSL to C:\lech\pixel-uplne).
# Prerequisite: tools/etapa2/12-priprav-pixel.sh (GrapheneOS device support, vendor/google_devices/tokay).
# The target is lech_tokay-cp2a-userdebug (kept in ~/lech-work/lunch-target-pixel): the release configuration of
# Android 17 with the vendor API level 202604 of the stock vendor files – trunk_staging is already at 202704 and its
# vendor SELinux policy cannot use the rules of the stock vendor (they name the platform types of 202604).
# The development build uses the generic ARMv8-A target of the LECH OS GSI (LECH_PIXEL_GENERIC_CPU).
# Steps: 1. the platform SELinux policy of this release (plat_sepolicy.cil); when it differs from the one the vendor
# module was generated against, the module is generated again (12-priprav-pixel.sh --len-generovat),
# 2. the whole product, 3. the image package.
# With --ota also the full A/B update package (OTA) signed with the LECH OS keys, for a phone with the locked
# bootloader (E2-12): ~/lech-work/pixel-ota/lech-tokay-ota-<version>.zip, installed by 11-pixel.sh aktualizovat.
#
# Usage: tools/etapa2/12-zostav-pixel.sh [--ulohy N] [--ota --verzia V [--chybna]]
#   --ota        also build the update package (m otapackage)
#   --verzia V   LECH OS version of this build (default vendor/lech/config/version.mk); an update must differ
#   --chybna     gate 1 test: an update that never finishes booting (restart in late-fs, init.lech-test-chybna.rc),
#                to check the automatic return to the previous slot; the version gets "-chybna", the image package
#                for fastboot is left as it was
# Environment: AOSP_DIR (default ~/aosp), LECH_WORK (default ~/lech-work), LECH_PIXEL_FULL_DIR (where the image
#   package goes; default /mnt/c/lech/pixel-uplne in WSL, ~/lech-work/pixel-uplne otherwise),
#   LECH_PIXEL_RELEASE (release configuration, default cp2a)

set -uo pipefail

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
. "$SCRIPT_DIR/lib-cuttlefish.sh"
REPO_DIR=$(cd "$SCRIPT_DIR/../.." && pwd)
AOSP_DIR=${AOSP_DIR:-$HOME/aosp}
WORKDIR=${LECH_WORK:-$HOME/lech-work}
PRODUCT=lech_tokay
DEVICE=tokay
PRODUCT_OUT="$AOSP_DIR/out/target/product/$DEVICE"
if lech_in_wsl && [ -d /mnt/c ]; then OUT_DIR_IMG=${LECH_PIXEL_FULL_DIR:-/mnt/c/lech/pixel-uplne}; else OUT_DIR_IMG=${LECH_PIXEL_FULL_DIR:-$WORKDIR/pixel-uplne}; fi
GOS=0; [ "${LECH_BASE:-}" = gos ] && GOS=1   # tree of GrapheneOS (ADR-0012)
if [ "$GOS" -eq 1 ]; then RELEASE=${LECH_PIXEL_RELEASE:-cur}; else RELEASE=${LECH_PIXEL_RELEASE:-cp2a}; fi
VENDOR_API_LEVEL=202604   # of the stock vendor files (Android 17, CP3A.261005.005)
MIN_FREE_FIRST_GB=60   # estimate: Pixel modules and images next to the GSI build (same ARMv8-A target)
MIN_FREE_GB=30
# Partitions of the Pixel 9 that the build makes (BoardConfig of the vendor module); super_empty for fastboot update.
IMAGES=(boot init_boot vendor_boot vendor_kernel_boot dtbo pvmfw vbmeta vbmeta_system vbmeta_vendor
        system system_ext product vendor system_dlkm vendor_dlkm super_empty)
ORIG_ARGS=("$@")

die() { printf '\nCHYBA: %s\n' "$1" >&2; exit 1; }

BUILD_ARGS=()
MAKE_OTA=0
while [ $# -gt 0 ]; do
  case "$1" in
    --ulohy) BUILD_ARGS+=(--ulohy "${2:?chýba počet úloh}"); shift 2 ;;
    --ota) MAKE_OTA=1; shift ;;
    --verzia) export LECH_VERSION=${2:?chýba verzia}; shift 2 ;;
    --chybna) export LECH_TEST_BROKEN_UPDATE=true; shift ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
    *) die "Neznámy parameter: $1 (pomoc: --help)" ;;
  esac
done

case "${LECH_VERSION-0}" in ""|*[!A-Za-z0-9._-]*) die "Verzia smie obsahovať len písmená, číslice, bodku, - a _." ;; esac
if [ "${LECH_TEST_BROKEN_UPDATE:-}" = true ]; then
  [ "$MAKE_OTA" -eq 1 ] && [ -n "${LECH_VERSION:-}" ] || die "--chybna patrí k --ota --verzia V (skúšobná aktualizácia)."
  case "$LECH_VERSION" in *chybna*) ;; *) export LECH_VERSION="$LECH_VERSION-chybna" ;; esac
else
  unset LECH_TEST_BROKEN_UPDATE
fi
TEST_RC=product/etc/init/init.lech-test-chybna.rc
[ -f "$AOSP_DIR/build/envsetup.sh" ] || die "V $AOSP_DIR nie sú zdrojové kódy AOSP – najprv tools/etapa2/04-stiahni-aosp.sh."
[ -f "$AOSP_DIR/vendor/google_devices/$DEVICE/$DEVICE.mk" ] || \
  die "Chýba vendor/google_devices/$DEVICE – najprv pripravte podporu Pixelu: tools/etapa2/12-priprav-pixel.sh"
[ -f "$AOSP_DIR/build/release/release_configs/$RELEASE.textproto" ] || \
  die "V build/release chýba konfigurácia vydania $RELEASE (sú: $(ls "$AOSP_DIR/build/release/release_configs" 2>/dev/null | sed 's/\.textproto$//' | tr '\n' ' '))."
api=$(sed -n 's/.*string_value: *"\([0-9]*\)".*/\1/p' "$AOSP_DIR/build/release/flag_values/$RELEASE/RELEASE_BOARD_API_LEVEL.textproto" 2>/dev/null)
[ "$GOS" -eq 1 ] || [ -z "$api" ] || [ "$api" = "$VENDOR_API_LEVEL" ] || \
  die "Konfigurácia vydania $RELEASE má úroveň API vendora $api, súbory vendora Pixelu majú $VENDOR_API_LEVEL."

if [ -z "${LECH_BUILD_LOCK_HELD:-}" ]; then
  lech_with_build_lock "$0" ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
  status=$?
  if [ "$status" -eq 75 ]; then
    echo
    lech_build_lock_report
    die "Zostavenie sa nespustilo – v strome AOSP práve beží iné zostavenie."
  fi
  exit "$status"
fi

if [ -d "$PRODUCT_OUT" ]; then need=$MIN_FREE_GB; else need=$MIN_FREE_FIRST_GB; fi
free_gb=$(lech_free_gb "$AOSP_DIR")
[ "${free_gb:-0}" -ge "$need" ] || \
  die "Na zostavenie LECH OS pre Pixel 9 treba aspoň ${need} GB voľného miesta, voľných je ${free_gb:-0} GB ($(lech_free_detail "$AOSP_DIR"))."

# vendor/lech, keys and patches (also those for vendor/adevtool): the same preparation as for Cuttlefish.
"$SCRIPT_DIR/06-zostav-lech.sh" --len-skopirovat || exit 1

# LECH OS icons of the system apps (branding/ikony): overlays generated from the apps of the last build (aapt2 reads
# which resources are their launcher icons); vendor/lech/config/common.mk includes the generated ikony.mk.
echo "Ikony LECH OS (branding/ikony) pre systémové aplikácie:"
if [ -x "$AOSP_DIR/out/host/linux-x86/bin/aapt2" ]; then
  python3 -I "$SCRIPT_DIR/ikony_prekrytia.py" --aapt2 "$AOSP_DIR/out/host/linux-x86/bin/aapt2" \
    --product-out "$PRODUCT_OUT" --icons "$REPO_DIR/branding/ikony/android-res" \
    --apk "TrichromeChrome=$AOSP_DIR/external/vanadium/prebuilt/arm64/VanadiumBrowser.apk" \
    --out "$AOSP_DIR/vendor/lech/overlay/ikony" || die "Prekrytia ikon sa nepodarilo vytvoriť."
else
  echo "  (zatiaľ bez ikon – aapt2 ešte nie je zostavený; ikony prídu s ďalšou zostavou)"
fi

# Third-party apps in the system (F-Droid): downloaded from the publisher, package and signing certificate verified
# (tools/etapa2/tretie_aplikacie.py); vendor/lech/products/lech_tokay.mk includes the generated tretie.mk.
echo "Aplikácie tretích strán (overený podpis vydavateľa):"
host_bin="$AOSP_DIR/out/host/linux-x86/bin"
if [ -x "$host_bin/aapt2" ] && [ -x "$host_bin/apksigner" ] && [ -x "$host_bin/zipalign" ]; then
  # apksigner is a Java program: the JDK of the AOSP tree (java is not on PATH outside the build environment).
  jdk=$(ls -d "$AOSP_DIR"/prebuilts/jdk/jdk*/linux-x86 2>/dev/null | sort -V | tail -n 1)
  python3 -I "$SCRIPT_DIR/tretie_aplikacie.py" --aapt2 "$host_bin/aapt2" --apksigner "$host_bin/apksigner" \
    --zipalign "$host_bin/zipalign" ${jdk:+--java-home "$jdk"} --cache "$WORKDIR/tretie" --out "$AOSP_DIR/vendor/lech/tretie" \
    || die "Aplikácie tretích strán sa nepodarilo pripraviť."
else
  echo "  (zatiaľ bez nich – aapt2, apksigner a zipalign ešte nie sú zostavené)"
fi

# LECH OS logo for the setup wizard of the GrapheneOS base: patches-gos/packages/apps/SetupWizard2 0001 removes the
# vector icon of the base (welcome and final screen) and this PNG takes its resource name (a binary file cannot be
# part of the patch).
if [ "$GOS" -eq 1 ] && [ -d "$AOSP_DIR/packages/apps/SetupWizard2/res" ]; then
  mkdir -p "$AOSP_DIR/packages/apps/SetupWizard2/res/drawable-nodpi"
  rm -f "$AOSP_DIR/packages/apps/SetupWizard2/res/drawable-nodpi/lech_logo.png"
  cp "$REPO_DIR/vendor/lech/aplikacie/LechUi/res/drawable-nodpi/lech_logo.png" \
    "$AOSP_DIR/packages/apps/SetupWizard2/res/drawable-nodpi/grapheneos_icon.png" || die "Logo pre sprievodcu sa nepodarilo skopírovať."
fi

# Keyboard dictionaries LatinIME lacks (it ships de, en, es, fr, it, pt_br, ru; owner, 13. 11. 2026: word
# suggestions without any setup). main_<language>.dict of the AOSP dictionaries that HeliBoard's README points to;
# each accepted only with the SHA-256 recorded here (sk 13. 11. 2026, cs/pl/hu 4. 12. 2026; all start with magic
# 9bc13afe of the AOSP binary dictionary). LatinIME looks up raw/main_<language>.
echo "Slovníky klávesnice:"
mkdir -p "$WORKDIR/slovnik"
while read -r dict_lang dict_sha; do
  dict_url="https://codeberg.org/Helium314/aosp-dictionaries/raw/branch/main/dictionaries/main_$dict_lang.dict"
  dict_cache="$WORKDIR/slovnik/main_$dict_lang.dict"
  dict_dest="$AOSP_DIR/packages/inputmethods/LatinIME/java/res/raw/main_$dict_lang.dict"
  if ! echo "$dict_sha  $dict_cache" | sha256sum -c --status 2>/dev/null; then
    curl -fsSL -o "$dict_cache.part" "$dict_url" && mv "$dict_cache.part" "$dict_cache" || rm -f "$dict_cache.part"
  fi
  if echo "$dict_sha  $dict_cache" | sha256sum -c --status 2>/dev/null; then
    cp "$dict_cache" "$dict_dest" && echo "  v zostave (main_$dict_lang.dict, odtlačok overený)"
  else
    rm -f "$dict_dest"
    echo "  main_$dict_lang.dict NIE JE v zostave (nepodarilo sa stiahnuť alebo má iný odtlačok – neoverený súbor sa nepoužije)"
  fi
done <<'DICTS'
sk a955a81ecf7cc1267484cdecc53e5f9092c080d36a16d7d335434bf59d976627
cs d2317360a5af36b9db484892cbb2975d53cd40c01b9e8a2a1f23251be80cfa86
pl 5b2d08c14128bcfb9d62db3cd5df8f0af8f7c2e653d9913f72f9f87d64648864
hu 9937ec9a8929536ba6dea19f92e984b8a4aaea82d385dcbe239f9586bca415d8
DICTS

# The vendor module records the adevtool revision it was generated with (only a warning in the build, --noVerify).
# A different revision means the LECH patches of adevtool changed: generate the module again first.
gen_rev=$(sed -n 's/^ifneq (\$(shell git -C [^ ]* rev-parse HEAD),\([0-9a-f]\{40\}\))$/\1/p' \
  "$AOSP_DIR/vendor/google_devices/$DEVICE/adevtool-version-check.mk" 2>/dev/null)
cur_rev=$(git -C "$AOSP_DIR/vendor/adevtool" rev-parse HEAD 2>/dev/null)
if [ -n "$gen_rev" ] && [ "$gen_rev" != "$cur_rev" ]; then
  die "Podporu Pixelu (vendor/google_devices/$DEVICE) vytvorila iná verzia adevtool, než je teraz (zmenili sa úpravy LECH OS). Najprv: tools/etapa2/12-priprav-pixel.sh --len-generovat"
fi

if lech_phone_running; then
  echo "Vypínam virtuálny telefón, aby mala analýza zostavy viac pamäte."
  lech_reset_phones
fi
mem_gb=$(lech_free_mem_gb)
if [ "${mem_gb:-0}" -lt 25 ]; then
  echo "UPOZORNENIE: voľnej pamäte je len ${mem_gb} GB (RAM + swap); analýza zostavy potrebuje približne 25 GB."
fi

# Also in the environment: the board configuration reads it (patches/vendor/adevtool/0002).
[ "$GOS" -eq 1 ] || export LECH_PIXEL_GENERIC_CPU=true
export LECH_PRODUCT=$PRODUCT LECH_RELEASE=$RELEASE LECH_RELEASE_ONLY=1 LECH_TARGET_SAVE="$WORKDIR/lunch-target-pixel" \
  LECH_RERUN=tools/etapa2/12-zostav-pixel.sh

# Type and attribute declarations of a platform policy (what the generated Pixel policy depends on).
cil_names() { grep -oE '^\((type|typeattribute) [^ )]+\)' "$1" 2>/dev/null | LC_ALL=C sort; }

# In the GrapheneOS tree the Pixel policy is generated against the policy of GrapheneOS (vendor/state): no step 1.
if [ "$GOS" -eq 0 ]; then
echo
echo "1/2 Platformová politika SELinux vydania $RELEASE (plat_sepolicy.cil) – prvýkrát s analýzou zostavy…"
LECH_M_TARGETS=plat_sepolicy.cil "$SCRIPT_DIR/05-zostav-aosp.sh" ${BUILD_ARGS[@]+"${BUILD_ARGS[@]}"} || exit $?
plat_cil="$PRODUCT_OUT/system/etc/selinux/plat_sepolicy.cil"
[ -f "$plat_cil" ] || die "Po zostavení chýba $plat_cil."
if [ -z "$(cil_names "$plat_cil")" ] || ! cmp -s <(cil_names "$plat_cil") <(cil_names "$WORKDIR/pixel-plat_sepolicy.cil"); then
  echo "Podpora Pixelu bola vytvorená s inou platformovou politikou SELinux – vytváram ju znova pre vydanie $RELEASE…"
  LECH_PLAT_CIL="$plat_cil" "$SCRIPT_DIR/12-priprav-pixel.sh" --len-generovat || exit 1
fi

fi

echo
echo "2/2 Zostavujem LECH OS pre Pixel 9 ($PRODUCT-$RELEASE): systém, vendor, boot a vbmeta. Prvé zostavenie:"
echo "nová analýza zostavy, moduly Pixelu a systém s nastaveniami vydania $RELEASE (niekoľko hodín)."
stamp="$WORKDIR/.zostava-pixel-zaciatok"; touch "$stamp"
# The broken test build must not leave its restart in a normal build (out/ keeps installed files).
[ "${LECH_TEST_BROKEN_UPDATE:-}" = true ] || rm -f "$PRODUCT_OUT/$TEST_RC"
if [ "$MAKE_OTA" -eq 1 ]; then
  echo "Aj balík aktualizácie OTA (m otapackage), verzia ${LECH_VERSION:-zo súboru version.mk}."
  LECH_M_TARGETS="droid otapackage ${LECH_EXTRA_M_TARGETS:-}" "$SCRIPT_DIR/05-zostav-aosp.sh" ${BUILD_ARGS[@]+"${BUILD_ARGS[@]}"}
else
  "$SCRIPT_DIR/05-zostav-aosp.sh" ${BUILD_ARGS[@]+"${BUILD_ARGS[@]}"}
fi
status=$?
[ "$status" -eq 0 ] || exit "$status"

[ -f "$PRODUCT_OUT/android-info.txt" ] || die "Zostavenie skončilo, ale chýba $PRODUCT_OUT/android-info.txt."
if [ "${LECH_TEST_BROKEN_UPDATE:-}" = true ]; then
  [ -f "$PRODUCT_OUT/$TEST_RC" ] || die "Skúšobná chybná zostava nemá $TEST_RC – nevznikla by chybná aktualizácia."
elif [ -f "$PRODUCT_OUT/$TEST_RC" ]; then
  die "V bežnej zostave je $TEST_RC zo skúšobnej chybnej zostavy – telefón by nenaštartoval. Zostavte znova."
fi
present=()
for img in "${IMAGES[@]}"; do
  if [ -f "$PRODUCT_OUT/$img.img" ]; then present+=("$img.img"); else echo "  (obraz $img.img zostava nemá)"; fi
done
for img in boot.img vendor_boot.img system.img vendor.img vbmeta.img super_empty.img; do
  [ -f "$PRODUCT_OUT/$img" ] || die "Zostavenie skončilo, ale chýba $PRODUCT_OUT/$img."
done

# Verified boot (E2-12): vbmeta must carry the LECH OS AVB key and match every image (verify_image checks the key and
# all hashes and hash trees) - a phone locked with the key starts nothing else.
avbtool="$AOSP_DIR/out/host/linux-x86/bin/avbtool"
echo "Overujem podpis overeného štartu (vbmeta, kľúč AVB LECH OS, všetky obrazy)…"
if ! avb_out=$("$avbtool" verify_image --image "$PRODUCT_OUT/vbmeta.img" --key "$AOSP_DIR/vendor/lech-keys/test/avb.pem" 2>&1); then
  printf '%s\n' "$avb_out" | tail -n 5
  die "vbmeta nie je podpísaná kľúčom AVB LECH OS alebo nesedí s obrazmi – telefón so zamknutým bootloaderom by ju nespustil."
fi
avb_sha1=$("$avbtool" info_image --image "$PRODUCT_OUT/vbmeta.img" 2>/dev/null | sed -n 's/^Public key (sha1): *//p')

version=${LECH_VERSION:-$(sed -n 's/^LECH_VERSION *[:?]= *//p' "$REPO_DIR/vendor/lech/config/version.mk")}
echo
if [ "${LECH_TEST_BROKEN_UPDATE:-}" = true ]; then
  echo "Skúšobná chybná zostava – obrazy pre fastboot v $OUT_DIR_IMG ostávajú z predchádzajúcej zostavy."
else
echo "Balím obrazy pre fastboot do $OUT_DIR_IMG/lech-tokay-img.zip…"
mkdir -p "$OUT_DIR_IMG" || die "Priečinok $OUT_DIR_IMG sa nedá vytvoriť."
python3 -c '
import sys, zipfile, os
out, src, files = sys.argv[1], sys.argv[2], sys.argv[3:]
with zipfile.ZipFile(out + ".tmp", "w", zipfile.ZIP_STORED, allowZip64=True) as z:
    for f in ["android-info.txt"] + files:
        z.write(os.path.join(src, f), f)
os.replace(out + ".tmp", out)
' "$OUT_DIR_IMG/lech-tokay-img.zip" "$PRODUCT_OUT" "${present[@]}" || die "Balenie obrazov zlyhalo."
{
  echo "LECH OS $version - Pixel 9 ($PRODUCT-$RELEASE-${LECH_VARIANT:-userdebug}, úplná zostava)"
  echo "zostavené: $(date '+%d. %m. %Y %H:%M'), commit $(git -C "$REPO_DIR" rev-parse --short HEAD 2>/dev/null || echo '?')"
  echo "zostava: $(sed -n 's/^ro.system.build.fingerprint=//p' "$PRODUCT_OUT/system/build.prop" 2>/dev/null)"
  echo "vendor: $(sed -n 's/^ro.vendor.build.fingerprint=//p' "$PRODUCT_OUT/vendor/build.prop" 2>/dev/null)"
  echo "obrazy: ${present[*]}"
  echo "overený štart: vbmeta podpísaná kľúčom AVB LECH OS (verejný kľúč sha1 $avb_sha1)"
  (cd "$OUT_DIR_IMG" && sha256sum lech-tokay-img.zip)
} > "$OUT_DIR_IMG/info.txt"
ls -lh "$OUT_DIR_IMG" | sed 1d
fi

if [ "$MAKE_OTA" -eq 1 ]; then
  # Make products: $PRODUCT_OUT/<product>-ota.zip; Soong-built devices: an ota.zip in the intermediates.
  ota=$( { find "$PRODUCT_OUT" -maxdepth 1 -name '*-ota*.zip' -newer "$stamp" -printf '%T@ %p\n'
           find "$AOSP_DIR/out/soong/.intermediates" -name ota.zip -path "*${PRODUCT}*" -newer "$stamp" -printf '%T@ %p\n'
         } 2>/dev/null | sort -rn | head -n 1 | cut -d' ' -f2-)
  [ -n "$ota" ] || die "Balík aktualizácie sa po m otapackage nenašiel (v $PRODUCT_OUT ani v out/soong)."
  OTA_DIR="$WORKDIR/pixel-ota"
  mkdir -p "$OTA_DIR" || die "Priečinok $OTA_DIR sa nedá vytvoriť."
  ota_out="$OTA_DIR/lech-tokay-ota-$version.zip"
  cp "$ota" "$ota_out" || die "Balík aktualizácie sa nedá skopírovať do $OTA_DIR."
  # The payload must be stored and start with its magic; the package carries the signed vbmeta of this build.
  python3 -B "$SCRIPT_DIR/ota_server.py" info "$ota_out" > "$ota_out.json" || die "Balík $ota_out je neplatný."
  echo
  echo "Balík aktualizácie: $ota_out ($(( $(stat -c %s "$ota_out") / 1024 / 1024 )) MB, LECH OS $version)"
  echo "Inštalácia do telefónu: tools/etapa2/11-pixel.sh aktualizovat"
else
  echo
  echo "Hotovo. Nahratie do Pixelu: tools/etapa2/11-pixel.sh nahrat-uplne (postup: docs/11, časť 4i)."
fi
