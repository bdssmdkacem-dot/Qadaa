# Android privacy and production signing

## Local prayer data

Qadaa stores prayer history and planning data in app-private local preferences. The Android host disables Android Auto Backup (`android:allowBackup="false"`) so this sensitive local data is not silently copied by the standard cloud-backup path. Users can still create an explicit portable backup from Settings and keep it wherever they choose.

Do not add analytics, advertising, network access, or cloud synchronization without a separate privacy review and an accurate privacy-policy update. Recheck device-to-device transfer behavior on supported Android versions and OEMs before release; `allowBackup=false` behavior can vary by manufacturer.

## Signing keys

Never commit a keystore, passwords, or signing secrets to Git. Create and retain the upload keystore outside the repository, with a secure offline backup. Restrict access to the keystore and rotate/recover it according to the Google Play App Signing process.

Set these environment variables in the release environment:

- `QADAA_UPLOAD_STORE_FILE`: absolute path to the upload keystore
- `QADAA_UPLOAD_STORE_PASSWORD`: keystore password
- `QADAA_UPLOAD_KEY_ALIAS`: upload key alias
- `QADAA_UPLOAD_KEY_PASSWORD`: upload key password

The Gradle release configuration uses the upload key when all four values are present. To prevent accidental debug signing in a production release, pass `-PqadaaProductionSigning=true`; Gradle fails immediately if any required variable is missing.

Example production build after `flutter pub get` and Android project setup:

```bash
cd android
./gradlew bundleRelease -PqadaaProductionSigning=true
```

CI's ordinary release APK build intentionally falls back to the debug key when production secrets are absent. That artifact is for technical validation only and must never be uploaded to Google Play. A store release should be an AAB, built with the production flag, and verified with `apksigner` before upload.

## Release checklist

- [ ] Confirm the package ID `com.qadaa.qadaa` is the final Play application ID.
- [ ] Confirm the public app label and launcher artwork.
- [ ] Store the upload keystore and passwords securely; never add them to Git.
- [ ] Configure GitHub Actions secrets or a protected release environment.
- [ ] Build an AAB with `qadaaProductionSigning=true`.
- [ ] Verify the APK/AAB signer certificate fingerprint with Android build tools.
- [ ] Verify `versionName` and monotonically increasing `versionCode`.
- [ ] Review Android backup/transfer behavior on the target Android versions.
- [ ] Complete the privacy policy, Data safety form, and Play Console declarations.
- [ ] Keep ads disabled until the separate monetization/privacy gate is approved.