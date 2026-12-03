#!/usr/bin/env bash
# Ubuntu 24.04 blocks unprivileged user namespaces through AppArmor (kernel.apparmor_restrict_unprivileged_userns=1).
# The AOSP build sandbox (prebuilts/build-tools/linux-x86/bin/nsjail) then fails with "Build sandboxing disabled
# due to nsjail error", and adevtool aborts on that stderr line. Instead of lifting the restriction for the whole
# system, this allows user namespaces only for the nsjail binary of the GrapheneOS tree (the approach Ubuntu documents).
# Run: sudo bash ~/Lech-OS/tools/server/02-nsjail-apparmor.sh
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Spusti cez sudo: sudo bash $0"; exit 1; }
OWNER_HOME=$(getent passwd "${SUDO_USER:-stanislav}" | cut -d: -f6)
NSJAIL=$(readlink -f "$OWNER_HOME/gos/prebuilts/build-tools/linux-x86/bin/nsjail")
[[ -x $NSJAIL ]] || { echo "CHYBA: nsjail nenájdený ($NSJAIL)."; exit 1; }

PROFILE=/etc/apparmor.d/lech-aosp-nsjail
cat > "$PROFILE" <<EOF
# LECH OS build server: allow user namespaces for the AOSP build sandbox only (tools/server/02-nsjail-apparmor.sh).
abi <abi/4.0>,
include <tunables/global>

profile lech-aosp-nsjail $NSJAIL flags=(unconfined) {
  userns,
  include if exists <local/lech-aosp-nsjail>
}
EOF
apparmor_parser -r "$PROFILE"
echo "Profil $PROFILE načítaný pre $NSJAIL"

# Check: nsjail must now be able to create its namespaces (as the normal user).
if sudo -u "${SUDO_USER:-stanislav}" "$NSJAIL" -Mo -q --disable_clone_newnet -R / -- /bin/true; then
  echo "HOTOVO: nsjail funguje."
else
  echo "CHYBA: nsjail stále nefunguje – pošli tento výpis."
  exit 1
fi
