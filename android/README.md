# Android APK

This Android launcher opens the existing hosted ledger in a browser-powered Custom Tab, where available. It deliberately does not use an embedded WebView or request Google credentials. The web site's records, Drive configuration, and OAuth continue to be managed by the browser; use the same browser/profile as before.

The launcher is not a native reproduction of the ledger, and needs a compatible installed browser. The first load needs internet; subsequent offline access depends on the existing service worker cache.

The build produces a signed installable APK using a one-time signing key kept only in the runner's temporary files. Website updates do not require reinstalling the APK. If a future launcher build must replace it, first back up data and uninstall/reinstall because the signing key changes. No ledger data is built into the APK.

Build: run `bash android/build-apk.sh` from the repository on a host with Android SDK Platform 35, Build Tools, Java JDK and OpenSSL.
