# CI verification — 2026-12-04

## Verified Flutter build

- Repository: `meteo2026net-oss/spa-academy`
- Branch: `main`
- Commit: `6c246d457cf8b3911e9d101a5236e2dc83fc5fb1`
- Workflow run: [Flutter checks #180](https://github.com/meteo2026net-oss/spa-academy/actions/runs/47236340477)
- Job: `android-build-and-test`
- Result: **success**

The completed job confirms that these steps all passed:
1. Flutter SDK setup.
2. Android and iOS runner-file generation.
3. Dependency resolution (`flutter pub get`).
4. Static analysis (`flutter analyze`).
5. Widget tests (`flutter test`).
6. Android debug APK build.
7. Debug APK artifact upload.

## Artifact

- Name: `spa-academy-debug-apk`
- Artifact ID: `15787683850`
- Size: 83,813,564 bytes
- SHA-256: `c5647e568360b79356fb395762c3108666b1cb7d3ca609ff40b9289c838b6948`
- Created: 2026-12-04
- Expires: 2027-03-04
- [Open workflow run and download the artifact from its Artifacts section](https://github.com/meteo2026net-oss/spa-academy/actions/runs/47236340477)

## What this proves — and what it does not

This is a successful **debug** build and automated Flutter test run for the recorded commit. It is not a signed production APK/AAB, does not prove Firebase is connected, and does not replace installation and testing on physical Android/iOS devices.

## Remaining release gates

- Connect the owner's real Firebase project to the Flutter app and configure FlutterFire.
- Implement and test Firebase Authentication, account-scoped data, server-side role authorization, Firestore/Storage rules, and App Check.
- Replace sample lessons with reviewed, rights-cleared curriculum content and approved media.
- Implement the agreed document import/review pipeline and Gemini features with secure usage controls.
- Implement and test the private staff video-delivery workflow for Google Drive and Telegram; current design documentation is not a live integration.
- Confirm the permanent Android application ID before first public release.
- Create and safely back up the owner's upload keystore; configure the four Android signing secrets in GitHub Actions without sharing them in chat.
- Run the signed release workflow, inspect APK/AAB signatures, and complete real-device, privacy, accessibility, and store checks.

**Release status: not yet production-ready.** Do not use this debug artifact as the final store release.
