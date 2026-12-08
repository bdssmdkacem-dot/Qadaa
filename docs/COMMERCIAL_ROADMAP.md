# Qadaa — Commercial Product Roadmap

## Toolchain baseline
- Flutter 3.50+ and Dart 3.13+ are required. Material widgets use the official standalone `material_ui` package to avoid the deprecated SDK-bundled Material library.

## Product principle
Stabilize the core prayer-tracking experience and its data before monetization. Advertising must never block prayer logging, obscure navigation, or imply religious authority. All prayer estimates are personal planning estimates, not a fatwa.

## Phase 1 — Stabilize home and real data (current priority)
- Replace count-only logging with individual, timestamped qadaa prayer records (Fajr, Dhuhr, Asr, Maghrib, Isha).
- Persist records and planning metadata in transactional SQLite, load them after database reopen, and migrate both the versioned preference envelope and older completed-count keys without deleting the source data.
- Derive completed and remaining totals from the estimate and stored records; clamp totals safely when an estimate is changed.
- Make estimate, plan, statistics, and settings screens genuinely useful; keep all five languages (Arabic, Spanish, English, French, German) and correct RTL/LTR direction.
- Add regression tests for record persistence, legacy migration, calculations, and the five-language onboarding.
- Verify the approved mosque/mountain reference and launcher artwork are present before claiming visual-reference completion.

Acceptance gate: analyze and tests pass; release APK builds; manual install/reopen and UI checks on a physical Android phone are still required before commercial readiness.

## Phase 2 — Complete planning and progress
- Add daily and weekly summaries based on actual records.
- Provide a data-driven encouragement screen with a meaningful empty state, daily-goal progress, current consecutive-day streak, active days, weekly activity, and latest recorded prayer in all five supported languages.
- Add an editable per-day target and a practical backlog plan.
- Implement daily local reminders with permission requested only after opt-in, IANA timezone-aware scheduling, stable IDs, cancellation/rescheduling, and Android reboot receiver.
- Add versioned JSON export/restore for the estimate, daily target, legacy baseline, and timestamped prayer records; validate the complete backup before replacing local data.
- Provide clear local-storage disclosure and explicit confirmation before a restore overwrites existing progress.
- Validate reminders on physical devices, including Android 13+ permission denial/grant, reboot, timezone changes, daylight-saving transitions, OEM battery restrictions, and schedule replacement.

## Phase 3 — Google Mobile Ads and revenue
Use the supplied AdMob IDs only after confirming they belong to the Qadaa app and banner unit:
- App ID: `ca-app-pub-1377346158677931~1657702105`
- Banner unit ID: `ca-app-pub-1377346158677931/7219139649`

Monetization rollout:
1. Integrate the official Google Mobile Ads Flutter SDK and configure the Android manifest App ID.
2. Build a reusable `QadaaBanner` widget; start with Google test ad units during development.
3. Add an adaptive banner at the bottom of eligible content, separated from the primary action and bottom navigation. Never put ads on first-run language selection or over prayer controls.
4. After banner stability, consider (a) native ads in clearly separated content lists, (b) an optional rewarded ad only for a non-essential benefit, and (c) a paid ad-free upgrade. Do not add interstitials during prayer logging, on launch, or during routine navigation.
5. Treat any ad format as optional and remote-configurable; failure to load ads must not affect core app use.
6. Implement consent/privacy handling appropriate to served regions and the current Google Play / AdMob policies; provide an accurate privacy policy and required store disclosures. Check `app-ads.txt` requirements where applicable.

Acceptance gate: test ad IDs in development; verify loading, no-fill, offline, disposal, and layout behavior; only then test the production unit and review policy readiness. Never click live ads during testing.

## Phase 4 — Privacy, reliability, and accessibility
- Minimize data collection; explain local storage and any advertising/analytics SDK behavior. The SQLite database is currently app-private but not application-level encrypted; evaluate threat model and disclose accurately.
- Check large text, screen readers, contrast, tap targets, Arabic shaping, and small-screen overflow.
- Add crash diagnostics only with an explicit privacy review and necessary disclosure.
- Test clean install, upgrade, data retention, offline use, and low-memory behavior.

## Phase 5 — Release readiness
- Run `flutter analyze`, unit/widget tests, release APK build, `apksigner verify --verbose --print-certs`, and merged-manifest/package/permission inspection in CI.
- Build a signed AAB with the production upload key; CI debug-signed APKs are explicitly non-publishable.
- Install and test on a real Android phone; capture screenshots for the onboarding, home, plan, stats, settings, and ad states.
- Verify app signing, versioning, privacy policy, Play Console declarations, and store listing.
- Keep work on the feature branch until all gates are evidenced; do not merge to `main` based only on a green CI build.

## Additional revenue options — staged, not all at once
1. Adaptive banner: lowest implementation complexity; monitor retention and user experience.
2. Native ads: only in non-critical feed/content areas and clearly labelled as ads.
3. Rewarded ads: optional and never required to log prayers, access core progress, or protect existing data.
4. Paid ad-free option: a clear one-time purchase or subscription only if ongoing premium value exists; restore purchases and billing compliance must be implemented.
5. Avoid launching banner + native + interstitial + rewarded ads together. Start with one format, measure retention/crashes and policy compliance, then decide using evidence.

## Current status

- The integrated replacement is draft PR #12, stacked on the persisted Android host branch. It consolidates the Android host, transactional data store, reminder implementation, privacy settings, release signing guard, tests, and documentation. It has not been merged.
- The Android host includes `gradlew`, `gradlew.bat`, `gradle-wrapper.jar`, and wrapper properties. The CI workflow checks out the PR head, verifies the APK signature with `apksigner`, and checks the merged package ID and required notification/reboot permissions.
- Prayer history and planning metadata are stored in SQLite and committed in one transaction. Migration supports both the previous `qadaa.store.v1` envelope and older preference keys; the source keys are retained. Regression tests cover migration, database close/reopen, invalid replacement preservation, and rollback after a forced SQL insert failure.
- The restore flow validates the complete backup, saves the candidate snapshot first, and only updates visible state after the database commit succeeds.
- Backup format v1 validates version, planning bounds, record types, timestamps, payload size (1 MiB), record count (10,000), and duplicates. The current export path still copies plaintext JSON to the clipboard. Encrypted file export/import, passphrase recovery, and interrupted restore tests remain release blockers.
- The SQLite database is app-private but not application-level encrypted. Android Auto Backup is disabled; device-to-device transfer behavior still needs review across supported Android versions and OEMs. Privacy policy and Play Data safety declarations are not complete.
- Reminders are opt-in and inexact. Android 13+ notification permission is requested only when enabled; the app checks permission again on resume and disables the saved reminder if the user revoked it in system settings. IANA timezone data and unit tests cover zone changes and a DST transition. A native receiver now reschedules stored alarms on `TIME_SET` and `TIMEZONE_CHANGED` using the pinned `flutter_local_notifications` 23.0.4 internal rescheduling method; real reboot/time-change delivery, permission revocation, OEM battery restrictions, and notification delivery remain unverified on devices.
- All 75 translation keys are present in each of the five locales (Arabic, Spanish, English, French, German). Widget coverage includes narrow screens and enlarged text; Arabic onboarding and the home screen now apply RTL direction. Screen-reader semantics, contrast, font shaping, and touch-target review remain open.
- CI debug APKs require the explicit `-PqadaaAllowDebugSigning=true` override and are non-publishable. Production builds fail without a complete upload keystore. No production keystore is stored in Git, and no production-signed AAB has been built or verified.
- The app still uses vector fallback artwork until the final visual assets are supplied. The estimate remains a simplified `years × 365 × 5` planning approximation, not a personalized religious calculation or fatwa.
- Ads remain disabled. No merge to `main` and no phone testing have been performed.
- Do not claim commercial readiness until the exact integrated head passes all CI checks, encrypted backup/restore is implemented, reminder lifecycle and accessibility are verified, privacy/store disclosures are complete, and a production AAB signature is proven.
