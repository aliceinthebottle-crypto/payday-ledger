#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sdk="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}"
test -n "$sdk" || { echo "Android SDK required"; exit 1; }
api="$sdk/platforms/android-35/android.jar"
if [[ ! -f "$api" ]]; then echo "Android SDK Platform 35 missing"; exit 1; fi
buildtools="$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d | sort -V | tail -n 1)"
for bin in aapt2 d8 zipalign apksigner; do test -x "$buildtools/$bin" || exit 1; done
[[ -n "${APK_SIGNING_BUNDLE:-}" ]] || { echo "Repository Actions secret APK_SIGNING_BUNDLE is required; no temporary keys will be generated."; exit 1; }
build_number="${GITHUB_RUN_NUMBER:-5}"
[[ "$build_number" =~ ^[0-9]+$ ]] && (( build_number >= 5 )) || { echo "Invalid version code"; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/res/drawable" "$tmp/classes" "$tmp/dex" apk-output
cp icon-512.png "$tmp/res/drawable/ledger_icon.png"
"$buildtools/aapt2" compile --dir "$tmp/res" -o "$tmp/res.zip"
"$buildtools/aapt2" link -I "$api" --manifest android/AndroidManifest.xml --min-sdk-version 23 --target-sdk-version 35 --version-code "$build_number" --version-name "1.0.$build_number" -o "$tmp/unsigned.apk" "$tmp/res.zip"
javac --release 8 -classpath "$api" -d "$tmp/classes" android/MainActivity.java
"$buildtools/d8" --lib "$api" --min-api 23 --output "$tmp/dex" "$tmp/classes/com/aliceinthebottle/paydayledger/MainActivity.class"
(cd "$tmp/dex" && zip -q "$tmp/unsigned.apk" classes.dex)
"$buildtools/zipalign" -f -p 4 "$tmp/unsigned.apk" "$tmp/aligned.apk"
# The complete private signing bundle is stored only in the repository's
# encrypted Actions secret. Never print it, add it to source, or publish it.
export APK_KEY_PASSWORD="${APK_SIGNING_BUNDLE%%:*}"
key_b64="${APK_SIGNING_BUNDLE#*:}"
[[ "$APK_KEY_PASSWORD" != "$key_b64" && -n "$APK_KEY_PASSWORD" && -n "$key_b64" ]] || { echo "Invalid signing bundle format"; exit 1; }
if [[ "${GITHUB_ACTIONS:-}" == "true" ]]; then
  printf '::add-mask::%s\n' "$APK_KEY_PASSWORD"
  printf '::add-mask::%s\n' "$key_b64"
fi
printf '%s' "$key_b64" | base64 --decode > "$tmp/key.p12"
chmod 600 "$tmp/key.p12"
unset key_b64 APK_SIGNING_BUNDLE
expected_cert="$(cat android/signing-cert-sha256.txt)"
actual_cert="$(keytool -exportcert -keystore "$tmp/key.p12" -alias payday -storepass:env APK_KEY_PASSWORD | openssl dgst -sha256 | awk '{print $NF}')"
[[ "$actual_cert" == "$expected_cert" ]] || { echo "Signing certificate mismatch; refusing to publish a different signer."; exit 1; }
"$buildtools/apksigner" sign --ks "$tmp/key.p12" --ks-key-alias payday --ks-pass env:APK_KEY_PASSWORD --key-pass env:APK_KEY_PASSWORD --out apk-output/payday-ledger.apk "$tmp/aligned.apk"
"$buildtools/apksigner" verify --verbose --print-certs apk-output/payday-ledger.apk
"$buildtools/aapt2" dump badging apk-output/payday-ledger.apk
sha256sum apk-output/payday-ledger.apk
