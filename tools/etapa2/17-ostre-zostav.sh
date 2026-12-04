#!/usr/bin/env bash
# Worker of 17-ostre-vydanie.sh (runs as a systemd user unit, keys decrypted in RAM in $2, deleted by the unit).
set -uo pipefail
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
VERSION=$1; K=$2
GOS=${GOS_DIR:-$HOME/gos}
HOST="$GOS/out/host/linux-x86"
OUT=/mnt/zalohy/lech-ostre/$VERSION
TF_DIR="$GOS/out/target/product/tokay/obj/PACKAGING/target_files_intermediates"
die() { echo "CHYBA: $1" >&2; exit 1; }
[ -s "$K/releasekey.pk8" ] || die "Kľúče v pamäti chýbajú ($K)."
mkdir -p "$OUT" || die "Priečinok $OUT sa nedá vytvoriť."
echo "== 1/3 Zostava LECH OS $VERSION (user, podpísaná skúšobnými kľúčmi, ostré prídu v kroku 2)"
if [ "${LECH_OSTRE_BEZ_ZOSTAVY:-}" = 1 ]; then
  echo "   (vynechaná – LECH_OSTRE_BEZ_ZOSTAVY=1, podpisuje sa posledná zostava)"
else
  LECH_VARIANT=user LECH_EXTRA_M_TARGETS=target-files-package \
    "$SCRIPT_DIR/gos.sh" 12-zostav-pixel.sh --ota --verzia "$VERSION" --ulohy 8 || die "Zostava zlyhala."
fi
# The test-signed by-products of this version must never be published or flashed.
rm -f "${LECH_WORK_GOS:-$HOME/lech-work-gos}/pixel-ota/lech-tokay-ota-$VERSION.zip"*
tf=$(ls -t "$TF_DIR"/lech_tokay-target_files*.zip 2>/dev/null | head -1)
[ -n "$tf" ] || die "Chýba target-files zostavy v $TF_DIR."
grep -q '^ro.build.type=user$' <(unzip -p "$tf" SYSTEM/build.prop) || die "Zostava nie je typu user."

echo "== 2/3 Podpis ostrými kľúčmi (sign_target_files_apks, ako GrapheneOS generate-release.sh)"
export PATH="$HOST/bin:$GOS/prebuilts/jdk/jdk21/linux-x86/bin:$GOS/prebuilts/build-tools/linux-x86/bin:$GOS/prebuilts/build-tools/path/linux-x86:$PATH"
KEY_DIR=$K
sign_target_files_apks -o -d "$KEY_DIR" --avb_vbmeta_key "$KEY_DIR/avb.pem" --avb_vbmeta_algorithm SHA256_RSA4096 \
    --extra_apks com.android.adbd.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.adbd.apex="$KEY_DIR/avb.pem" \
    --extra_apks AdServicesApk.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.adservices.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.adservices.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.apex.cts.shim.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.apex.cts.shim.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.appsearch.apk.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.appsearch.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.appsearch.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.art.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.art.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.art.debug.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.art.debug.apex="$KEY_DIR/avb.pem" \
    --extra_apks Bluetooth.apk="$KEY_DIR/bluetooth" \
    --extra_apks com.android.bt.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.bt.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.cellbroadcast.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.cellbroadcast.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.compos.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.compos.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.configinfrastructure.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.configinfrastructure.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.conscrypt.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.conscrypt.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.crashrecovery.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.crashrecovery.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.devicelock.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.devicelock.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.extservices.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.extservices.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.hardware.biometrics.face.virtual.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.hardware.biometrics.face.virtual.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.hardware.biometrics.fingerprint.virtual.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.hardware.biometrics.fingerprint.virtual.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.hardware.cas.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.hardware.cas.apex="$KEY_DIR/avb.pem" \
    --extra_apks HealthConnectBackupRestore.apk="$KEY_DIR/releasekey" \
    --extra_apks HealthConnectController.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.healthfitness.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.healthfitness.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.i18n.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.i18n.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.ipsec.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.ipsec.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.media.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.media.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.media.swcodec.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.media.swcodec.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.mediaprovider.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.mediaprovider.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.neuralnetworks.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.neuralnetworks.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.nfcservices.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.nfcservices.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.npumanager.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.npumanager.apex="$KEY_DIR/avb.pem" \
    --extra_apks FederatedCompute.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.ondevicepersonalization.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.ondevicepersonalization.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.os.statsd.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.os.statsd.apex="$KEY_DIR/avb.pem" \
    --extra_apks SafetyCenterResources.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.permission.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.permission.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.profiling.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.profiling.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.resolv.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.resolv.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.rkpd.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.rkpd.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.runtime.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.runtime.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.scheduling.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.scheduling.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.sdkext.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.sdkext.apex="$KEY_DIR/avb.pem" \
    --extra_apks TelecomServiceResources.apk="$KEY_DIR/releasekey" \
    --extra_apks TelecomUi.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.telephonycore.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.telephonycore.apex="$KEY_DIR/avb.pem" \
    --extra_apks ServiceConnectivityResources.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.tethering.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.tethering.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.tzdata.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.tzdata.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.uprobestats.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.uprobestats.apex="$KEY_DIR/avb.pem" \
    --extra_apks ServiceUwbResources.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.uwb.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.uwb.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.android.virt.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.virt.apex="$KEY_DIR/avb.pem" \
    --extra_apks WebAppService.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.webapp.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.webapp.apex="$KEY_DIR/avb.pem" \
    --extra_apks OsuLogin.apk="$KEY_DIR/releasekey" \
    --extra_apks ServiceWifiResources.apk="$KEY_DIR/releasekey" \
    --extra_apks WifiDialog.apk="$KEY_DIR/releasekey" \
    --extra_apks com.android.wifi.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.android.wifi.apex="$KEY_DIR/avb.pem" \
    --extra_apks com.google.pixel.camera.hal.apex="$KEY_DIR/releasekey" \
    --extra_apex_payload_key com.google.pixel.camera.hal.apex="$KEY_DIR/avb.pem" \
    "$tf" "$OUT/signed-target_files.zip" || die "Podpis zlyhal."

echo "== 3/3 Balík aktualizácie (OTA) a obrazy pre fastboot"
ota_from_target_files -k "$K/releasekey" "$OUT/signed-target_files.zip" "$OUT/lech-tokay-ota-$VERSION.zip" \
  || die "Balík OTA zlyhal."
img_from_target_files "$OUT/signed-target_files.zip" "$OUT/vsetky-obrazy.zip" || die "Obrazy zlyhali."
# For 11-pixel.sh nahrat-uplne only the partitions 12-zostav-pixel.sh packs (no bootloader/modem firmware, which
# img_from_target_files adds and fastboot-info.txt would flash).
python3 - "$OUT/vsetky-obrazy.zip" "$OUT/lech-tokay-img.zip" <<'PY' || die "Balenie obrazov zlyhalo."
import sys, zipfile
keep = {"android-info.txt"} | {p + ".img" for p in "boot init_boot vendor_boot vendor_kernel_boot dtbo pvmfw vbmeta "
        "vbmeta_system vbmeta_vendor system system_ext product vendor system_dlkm vendor_dlkm super_empty".split()}
with zipfile.ZipFile(sys.argv[1]) as src, zipfile.ZipFile(sys.argv[2] + ".tmp", "w", zipfile.ZIP_STORED, allowZip64=True) as dst:
    for n in src.namelist():
        if n in keep:
            with src.open(n) as f, dst.open(n, "w", force_zip64=True) as g:
                while chunk := f.read(1 << 24):
                    g.write(chunk)
import os; os.replace(sys.argv[2] + ".tmp", sys.argv[2])
PY
rm -f "$OUT/vsetky-obrazy.zip"
# Checks: vbmeta signed with the release AVB key, OTA signed with the release key.
unzip -o -q -d "$OUT/kontrola" "$OUT/lech-tokay-img.zip" vbmeta.img
[ "$(avbtool info_image --image "$OUT/kontrola/vbmeta.img" | sed -n 's/^Public key (sha1): *//p')" = \
  "$(sha1sum < "$K/avb_pkmd.bin" | cut -d' ' -f1)" ] || die "vbmeta nie je podpísaná ostrým kľúčom AVB."
rm -rf "$OUT/kontrola"
cmp -s <(unzip -p "$OUT/lech-tokay-ota-$VERSION.zip" META-INF/com/android/otacert) "$K/releasekey.x509.pem" \
  || die "OTA nie je podpísaná ostrým kľúčom."
(cd "$OUT" && sha256sum lech-tokay-ota-"$VERSION".zip lech-tokay-img.zip > SHA256SUMS)
echo "OK: ostré vydanie LECH OS $VERSION v $OUT"
ls -lh "$OUT" | sed 1d
