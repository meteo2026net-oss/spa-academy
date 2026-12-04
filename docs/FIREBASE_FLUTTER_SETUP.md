# Firebase setup for the canonical Flutter app

This guide applies to the Flutter app in `lib/`. Firebase initialization in the old Kotlin prototype does not connect Flutter automatically.

## What the owner must do in the Firebase account

1. Create or select the Firebase project that will own SPA Academy.
2. Register the Android app using the final Android application ID. Do not change the application ID after the first public release.
3. Register the iOS app when an Apple build environment and signing account are available.
4. Enable Authentication providers selected for the first release (email/password is the simplest initial option).
5. Create the Firestore database and Cloud Storage bucket in an appropriate region.
6. Configure App Check for each supported platform. Use the debug provider only for local development and never distribute debug tokens.
7. Enable billing only after reviewing expected usage, quotas, and budget alerts. Gemini, document OCR, storage, and functions can incur usage charges.

## Configure FlutterFire locally

From the repository root, in an environment where Flutter, Dart, Firebase CLI, and the owner's Google account are configured:

```sh
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Select the owner's Firebase project and Android/iOS platforms that are actually registered. FlutterFire generates `lib/firebase_options.dart`. The generated file contains app configuration identifiers, not service-account credentials. Review repository visibility and the Firebase security configuration before committing it.

Then add only the plugins required by the next implementation milestone, re-run `flutterfire configure`, and initialize Firebase before `runApp()` in the Flutter entry point.

Official setup: https://firebase.google.com/docs/flutter/setup

## Initial plugins by milestone

- Foundation: `firebase_core`
- Identity: `firebase_auth`
- Learning records and synchronization: `cloud_firestore`
- Curriculum/media uploads: `firebase_storage`
- Trusted operations and Gemini proxy workflows: `cloud_functions`
- Abuse protection: `firebase_app_check`
- Optional AI SDK: `firebase_ai`, only after model availability, region, privacy, quota, and safety review.

Do not add every plugin blindly. Add the dependency when its milestone is implemented and tested.

## Security baseline

- The repository includes deny-all starter rules in `firestore.rules` and `storage.rules`. They are intentionally restrictive and are not a finished access policy.
- Do not deploy permissive rules such as `allow read, write: if true`.
- Before enabling any user-facing Firebase feature, implement and test least-privilege rules for account ownership, academy/course membership, staff roles, and upload constraints.
- Sensitive provider credentials (Gemini server credentials, Drive OAuth refresh tokens, Telegram bot tokens, service-account keys) must remain in server-side secret management. Never place them in Flutter assets, Remote Config, Firestore documents readable by clients, or Git history.
- Authentication does not imply authorization. Privileged actions must be enforced by Firestore rules or trusted Cloud Functions.
- Test rules with the Firebase Emulator Suite before deployment.

## Current blocker and verification boundary

No owner Firebase project has been connected to the Flutter client in this repository yet. The repository cannot safely generate the correct `firebase_options.dart` without the owner selecting/registering the actual project and platforms. Do not invent placeholder production identifiers or claim that the backend is live.

After the owner runs FlutterFire configuration, the generated configuration can be reviewed and the next implementation can wire Firebase initialization, authentication, and repositories. Never send passwords, private keys, service-account JSON, or API tokens in chat.
