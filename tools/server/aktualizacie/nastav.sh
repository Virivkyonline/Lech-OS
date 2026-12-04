#!/bin/bash
# One-time setup of the upload to the update server of LECH OS (Cloudflare R2 bucket behind
# https://aktualizacie.lechstav.sk/). Needs rclone (sudo apt install rclone). Asks for the R2 API token
# (Access Key ID, Secret Access Key, S3 endpoint) and stores it only in ~/.config/rclone/rclone.conf (mode 600),
# never in the repository.
set -euo pipefail
command -v rclone >/dev/null || { echo "Chýba rclone – v Ubuntu: sudo apt install rclone"; exit 1; }
read -rp "S3 API endpoint pre EU – musí obsahovať .eu. (https://<účet>.eu.r2.cloudflarestorage.com): " endpoint
read -rp "Access Key ID: " key_id
read -rsp "Secret Access Key (nezobrazuje sa): " secret; echo
rclone config create lech-r2 s3 provider=Cloudflare access_key_id="$key_id" secret_access_key="$secret" \
  endpoint="$endpoint" no_check_bucket=true >/dev/null
chmod 600 ~/.config/rclone/rclone.conf
if rclone lsf lech-r2:lech-os-aktualizacie >/dev/null; then
  echo "OK: prístup k úložisku lech-os-aktualizacie funguje."
else
  echo "CHYBA: úložisko lech-os-aktualizacie nie je dostupné (skontroluj endpoint, kľúč a názov úložiska)."; exit 1
fi
