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

- PR #7 (Android host persistence), PR #8 (first storage/reminder hardening), PR #9 (Android privacy and release signing), and PR #10 (transactional SQLite replacement) are all drafts. They are now arranged as a dependency chain: PR #7 → PR #8 → PR #9; PR #10 is stacked on PR #8. None is merged.
- PR #10 replaces the intermediate SharedPreferences envelope with SQLite. Prayer records and planning metadata are updated in a single SQLite transaction; the schema constrains prayer types and duplicate prayer/timestamp pairs. The migration reads both `qadaa.store.v1` and the older preference keys, commits into SQLite transactionally, and retains all source keys for recovery. Tests cover migration, database close/reopen, invalid input preservation, and a forced SQL insert failure to prove rollback. This design is not accepted until the latest PR #10 head passes CI.
- PR #8's one-key SharedPreferences envelope is an intermediate improvement only. It reduces the old multi-key inconsistency window but is not a transactional database; PR #10 is the replacement path.
- Backup format v1 remains compatible and validates version, planning bounds, record types, timestamps, payload size (1 MiB), record count (10,000), and duplicate prayer/timestamp pairs. The current UI still copies plaintext JSON to the clipboard. Encrypted file export/import, passphrase handling, and restore recovery tests are open commercial-release gates.
- Prayer logging, estimate edits, plan edits, and backup restore persist the candidate state before changing visible widget state. Save failures are surfaced with localized messages; UI state remains unchanged on failed save.
- Reminder scheduling is opt-in and inexact. Android 13+ notification permission is requested only when the user enables reminders. The manifest declares delivery and reboot receivers; the app refreshes the schedule when resumed. Unit tests cover IANA time-zone changes and a daylight-saving transition. Actual reboot, time-zone/time-set broadcasts, notification permission revocation, OEM battery restrictions, and delivery timing are not yet verified on devices.
- PR #7's Android host tree currently contains the Gradle wrapper properties file, but not the wrapper launchers or wrapper JAR. The CI workflow persists generated host files and now has an APK verification stage; clean-clone Gradle wrapper reproducibility remains open until those wrapper artifacts are present and checked.
- A prior PR #8 CI run (47320852683) passed analysis, tests, APK build, and artifact upload on commit `9cdb2818`. Its APK artifact ZIP was downloaded and passed ZIP integrity checks; the APK contained two DEX files and native libraries for `arm64-v8a`, `armeabi-v7a`, and `x86_64`. This does not establish Android signature validity: the local audit environment lacked `apksigner`, and `jarsigner` cannot verify modern APK v2/v3 signatures. The updated CI now runs `apksigner` and checks the merged package ID plus notification and reboot permissions.
- PR #9 now places the Gradle `plugins` block first and requires either all four upload-signing variables or an explicit `-PqadaaAllowDebugSigning=true` for non-publishable CI builds. Partial signing configuration fails. No production keystore is stored in Git, and no production-signed AAB has yet been built or verified.
- Five-language onboarding and home translations, RTL/LTR layout, narrow-screen layouts, and enlarged text have widget coverage. Screen-reader semantics, contrast, real font shaping, and touch-target review remain open; tests are not a substitute for accessibility review on actual Android renderers.
- Ads remain disabled. The app has not been merged to `main`, and no phone test has been performed.
- The UI still uses vector fallback artwork until final visual assets are supplied. The estimate remains a simplified `years × 365 × 5` planning approximation, not a personalized religious calculation or fatwa.
- Do not claim commercial readiness until the latest integrated CI is green, APK signature and manifest inspection pass, encrypted backup/restore is accepted, reminder lifecycle and accessibility are verified, privacy/store disclosures are complete, and production AAB signing is proven.
