# Local configuration and secret handling

This guide describes the current repository configuration. It does not contain or request private credentials.

## Firebase for the native Android client

The native app calls Firebase initialization and App Check from `app/src/main/java/com/example/utils/AppCheckHelper.kt`.

Before testing Firebase-backed features:

1. Create or select the Firebase project owned by the app publisher.
2. Register the Android application using the current `applicationId` from `app/build.gradle.kts`.
3. Download the matching `google-services.json` into the Android app module at `app/google-services.json`.
4. Keep that file out of public commits unless the project owner has explicitly reviewed the Firebase project's exposure model and repository policy. Never upload service-account JSON or private service credentials.
5. Enable the Firebase products actually used by the app and verify the Android app registration.

The Google Services Gradle plugin is configured to warn when Firebase configuration is missing. A successful compile without this file does not prove Firebase services are connected.

## Firebase App Check

The current helper selects:
- Debug provider for debug builds.
- reCAPTCHA provider for non-debug builds when a non-empty Android string resource named `recaptcha_site_key` is available.

For production:
1. Configure the matching Android app and App Check provider in the Firebase Console.
2. Add the public reCAPTCHA site key as a local Android string resource named `recaptcha_site_key`.
3. Do not put private keys, service-account credentials, or debug tokens in source control.
4. Validate App Check token exchange against the actual Firebase services before release.

The repository does not include a production site key. Release App Check is therefore not considered configured or verified.

## Gemini / Firebase AI

The native ViewModel uses the Firebase AI SDK through the configured Firebase app. Configure the relevant Firebase project and service access before testing live AI calls.

The root `.env.example` currently contains a commented placeholder for `GEMINI_API_KEY`. It is documentation only unless code explicitly reads and wires that variable into the build/runtime. Do not assume that adding a value to `.env` alone configures Firebase AI.

Never commit real API keys. Prefer provider-supported Firebase configuration or a server-side proxy with authentication, quotas, and abuse controls for production workloads.

## Android signing

The release signing block reads values from environment variables:
- `KEYSTORE_PATH`
- `STORE_PASSWORD`
- `KEY_PASSWORD`

The repository intentionally does not include a release keystore. Do not commit keystore files or passwords. Configure signing secrets only in a protected local environment or an appropriately protected CI secret store after the app owner has established the release process.

## Verification checklist

- [ ] Correct Firebase Android app registration and local `google-services.json`.
- [ ] Firebase product access enabled for the project.
- [ ] Production App Check provider and site key configured.
- [ ] Live AI call verified with approved configuration and usage limits.
- [ ] No private credentials or debug tokens committed.
- [ ] Release signing configured outside source control.
- [ ] Authentication, backend persistence, and server-side role authorization implemented and tested.

A debug APK build is not evidence that the above integrations are operational.
