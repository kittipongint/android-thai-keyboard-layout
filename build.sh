#!/usr/bin/env bash
# Build + sign thai-keyboard-layout.apk (Linux/macOS/CI)
# env: ANDROID_HOME, KEYSTORE (default build/local.keystore), KEYSTORE_PASSWORD (default android),
#      KEY_ALIAS (default local), VERSION_NAME (default 1.0), VERSION_CODE (default 1)
set -euo pipefail
cd "$(dirname "$0")"
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
BT="$(ls -d "$SDK"/build-tools/* | grep -E "/[0-9.]+$" | sort -V | tail -1)"
PLAT="$(ls -d "$SDK"/platforms/android-* | grep -E "android-[0-9]+$" | sort -V | tail -1)"
KEYSTORE="${KEYSTORE:-build/local.keystore}"
echo "build-tools: $BT"; echo "platform: $PLAT"
mkdir -p build
"$BT/aapt2" compile --dir res -o build/res.zip
"$BT/aapt2" link -o build/unsigned.apk -I "$PLAT/android.jar" --manifest AndroidManifest.xml build/res.zip \
  --min-sdk-version 34 --target-sdk-version 34 \
  --version-code "${VERSION_CODE:-1}" --version-name "${VERSION_NAME:-1.0}"
"$BT/zipalign" -f 4 build/unsigned.apk build/aligned.apk
export KS_PASS="${KEYSTORE_PASSWORD:-android}"
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-key-alias "${KEY_ALIAS:-local}" \
  --ks-pass env:KS_PASS --key-pass env:KS_PASS --out thai-keyboard-layout.apk build/aligned.apk
"$BT/apksigner" verify --print-certs thai-keyboard-layout.apk | grep -i "SHA-256"
echo "OK: thai-keyboard-layout.apk"
