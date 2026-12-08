# Android privacy and production signing

## Local prayer data

Qadaa stores prayer history and planning data in an app-private SQLite database. The database is not application-level encrypted; document that accurately and keep the app's Android sandbox and device encryption in the threat model. The Android host disables Android Auto Backup (`android:allowBackup="false"`) to block the standard cloud-backup path. Device-to-device transfer behavior must still be checked on supported Android versions and OEMs. The current manual backup UI copies plaintext JSON to the clipboard; encrypted file export/import is a release gate, not a completed feature.

Do not add analytics, advertising, network access, or cloud synchronization without a separate privacy review and an accurate privacy-policy update. Recheck device-to-device transfer behavior on supported Android versions and OEMs before release; `allowBackup=false` behavior can vary by manufacturer.

## Signing keys

Never commit a keystore, passwords, or signing secrets to Git. Create and retain the upload keystore outside the repository, with a secure offline backup. Restrict access to the keystore and rotate/recover it according to the Google Play App Signing process.

Set these environment variables in the release environment:

- `QADAA_UPLOAD_STORE_FILE`: absolute path to the upload keystore
- `QADAA_UPLOAD_STORE_PASSWORD`: keystore password
- `QADAA_UPLOAD_KEY_ALIAS`: upload key alias
- `QADAA_UPLOAD_KEY_PASSWORD`: upload key password

The Gradle release configuration uses the upload key only when all four values are present. A partially configured upload key is always an error. With no upload key, release builds fail by default. The only exception is the explicit CI-only override `-PqadaaAllowDebugSigning=true`, which produces a non-publishable debug-signed artifact. Production builds must pass `-PqadaaProductionSigning=true`; Gradle fails immediately if any required variable is missing.

Example production build after `flutter pub get` and Android project setup:

```bash
cd android
./gradlew bundleRelease -PqadaaProductionSigning=true
```

CI's technical APK build explicitly passes `-PqadaaAllowDebugSigning=true` when production secrets are absent. That artifact is for technical validation only and must never be uploaded to Google Play. A store release should be an AAB, built with the production flag and all four secrets, then verified with Android build tools. Do not treat `jarsigner` output as proof of an APK v2/v3 signature; use `apksigner verify --verbose --print-certs` for APKs.

## Release checklist

- [ ] Confirm the package ID `com.qadaa.qadaa` is the final Play application ID.
- [ ] Confirm the public app label and launcher artwork.
- [ ] Store the upload keystore and passwords securely; never add them to Git.
- [ ] Configure GitHub Actions secrets or a protected release environment.
- [ ] Build an AAB with `qadaaProductionSigning=true`.
- [ ] Verify APK signatures with `apksigner verify --verbose --print-certs`; verify AAB signer with `jarsigner -verify -verbose -certs` and compare the expected upload certificate fingerprint.
- [ ] Verify `versionName` and monotonically increasing `versionCode`.
- [ ] Replace plaintext clipboard backup with encrypted file export/import and test failed/cancelled restore without changing the committed database.
- [ ] Review Android backup/transfer behavior on the target Android versions.
- [ ] Complete the privacy policy, Data safety form, and Play Console declarations.
- [ ] Keep ads disabled until the separate monetization/privacy gate is approved.