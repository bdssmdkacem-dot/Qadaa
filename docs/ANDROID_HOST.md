# Android host project

The Android Flutter host project is committed under `android/`, including the Gradle wrapper scripts, wrapper JAR, wrapper properties, Gradle settings, app module, manifest, notification receivers, and launcher resources.

## Local validation

From the repository root:

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test --reporter expanded
flutter build apk --release -PqadaaAllowDebugSigning=true
```

The debug-signing property is for non-publishable technical validation only. Do not upload that APK to Google Play. A production release must use the protected upload-key environment variables and `-PqadaaProductionSigning=true`, then produce and verify an AAB.

## Clean checkout

A clean checkout should not need `flutter create` to regenerate the Android host. Install the Flutter SDK version required by `pubspec.yaml`, run `flutter pub get`, and build with the commands above. The workflow still checks for missing Android scaffold files so it can fail early if repository content regresses.

## Notification integration

The app manifest includes the local-notification delivery receiver and reboot receiver, plus `RECEIVE_BOOT_COMPLETED`. Android 13+ notification permission is requested by the app only after the user enables reminders. Real-device reboot, time-zone change, OEM battery policy, and notification delivery checks remain separate acceptance gates.
