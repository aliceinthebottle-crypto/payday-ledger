#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sdk="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}"
test -n "$sdk" || { echo "Android SDK required"; exit 1; }
api="$sdk/platforms/android-35/android.jar"
if [[ ! -f "$api" ]]; then echo "Android SDK Platform 35 missing"; exit 1; fi
buildtools="$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -n 1)"
for bin in aapt2 d8 zipalign apksigner; do test -x "$buildtools/$bin" || exit 1; done
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/res/drawable" "$tmp/classes" "$tmp/dex" apk-output
cp icon-512.png "$tmp/res/drawable/ledger_icon.png"
"$buildtools/aapt2" compile --dir "$tmp/res" -o "$tmp/res.zip"
"$buildtools/aapt2" link -I "$api" --manifest android/AndroidManifest.xml --min-sdk-version 23 --target-sdk-version 35 --version-code 2 --version-name 1.0.2 -o "$tmp/unsigned.apk" "$tmp/res.zip"
javac --release 8 -classpath "$api" -d "$tmp/classes" android/MainActivity.java
"$buildtools/d8" --lib "$api" --min-api 23 --output "$tmp/dex" "$tmp/classes/com/aliceinthebottle/paydayledger/MainActivity.class"
(cd "$tmp/dex" && zip -q "$tmp/unsigned.apk" classes.dex)
"$buildtools/zipalign" -f -p 4 "$tmp/unsigned.apk" "$tmp/aligned.apk"
export APK_KEY_PASSWORD="$(openssl rand -hex 24)"
keytool -genkeypair -noprompt -storetype PKCS12 -keystore "$tmp/key.p12" -alias payday -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Payday Ledger" -storepass:env APK_KEY_PASSWORD -keypass:env APK_KEY_PASSWORD
"$buildtools/apksigner" sign --ks "$tmp/key.p12" --ks-key-alias payday --ks-pass env:APK_KEY_PASSWORD --key-pass env:APK_KEY_PASSWORD --out apk-output/payday-ledger.apk "$tmp/aligned.apk"
"$buildtools/apksigner" verify --verbose --print-certs apk-output/payday-ledger.apk
"$buildtools/aapt2" dump badging apk-output/payday-ledger.apk
sha256sum apk-output/payday-ledger.apk
