# CI build troubleshooting

## Flutter Android debug build

The Flutter workflow runs package resolution, static analysis, widget tests, an Android debug APK build, and artifact upload.

The Android build can fail even after analysis and tests pass if an external Maven repository temporarily throttles dependency downloads. A representative failure is HTTP `429 Too Many Requests` from Maven Central while Gradle downloads Kotlin/Android build dependencies. This is an infrastructure/network failure, not evidence that the Dart source or widget tests failed.

The Flutter workflow mitigates this by:

- Limiting Gradle workers and disabling parallel Gradle execution to reduce simultaneous artifact requests.
- Retrying the Android debug build up to three times, with increasing waits between attempts.
- Keeping the artifact upload conditional on a successful build; a failed build must never be presented as a downloadable APK.

## Interpreting CI results

- **Analyze passed:** Dart static analysis completed successfully.
- **Widget tests passed:** the Flutter widget test suite completed successfully.
- **Build passed:** Gradle produced `build/app/outputs/flutter-apk/app-debug.apk`.
- **Artifact uploaded:** the APK is available in the workflow run's Artifacts section.

A successful debug APK build is a development verification, not a signed production release. Do not distribute it as a store-ready release build.
