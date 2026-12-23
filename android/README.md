# Android APK

The launcher opens the existing ledger in a browser-powered Custom Tab, where available, rather than an embedded WebView. Use the same browser/profile as before to retain ledger data and Google Drive configuration. The first load needs an internet connection; subsequent offline use depends on the site's existing cache.

## Release signing

Starting with the next permanent-signer release, APKs require the repository's encrypted Actions secret `APK_SIGNING_BUNDLE`. The signing secret must never appear in the Git repository, logs, artifacts, or other public files. Keep a private backup of the original signing bundle in a secure place. The public certificate SHA-256 is stored in `android/signing-cert-sha256.txt`; the build refuses to publish a differently signed APK. The Actions run number provides increasing version codes. Users migrating from earlier temporary-signed APKs must uninstall the old launcher once and install the permanent-signed APK; future releases with the same certificate and increasing version codes can be installed over it. Back up financial records first. Do not clear the browser data.

Build: run `bash android/build-apk.sh` with `APK_SIGNING_BUNDLE` securely configured on a host with Android SDK Platform 35, Build Tools, Java JDK and OpenSSL.
