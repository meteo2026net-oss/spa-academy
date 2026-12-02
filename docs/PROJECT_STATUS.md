# SPA Academy — project status

## Repository structure

The repository currently contains two independent mobile clients:

1. **Native Android:** Kotlin + Jetpack Compose under `app/`, with Gradle configuration at the root.
2. **Flutter UI client:** Dart under `lib/`, package configuration in `pubspec.yaml`, and widget tests under `test/`.

These are separate implementations. They do not yet share a backend or a common data layer.

## Native Android implementation

Committed screen flows:
- Welcome and login/signup UI.
- Student home and course detail.
- Vocabulary library and pronunciation coach.
- Gemini-powered AI chat and generated voice guidance.
- Instructor dashboard.
- Branch manager dashboard.
- General admin dashboard.
- Content manager dashboard.

Supporting implementation:
- Role, course, lesson, vocabulary, attendance, subscription, and notification models.
- `SpaViewModel` with sample user/course state and screen navigation.
- Text-to-speech helper.
- Firebase App Check initialization for debug and reCAPTCHA provider paths.
- Compose theme and launcher icon resources.

Important limitations:
- User, course, vocabulary, and related records are sample/in-memory data.
- Login/signup is not backed by configured production authentication.
- The native login screen is explicitly labelled as a **demo preview**. Its role selector only switches prototype screens; it does not authenticate users or grant real permissions.
- Gemini calls require valid runtime configuration and network access; no API key should be committed.
- Firebase project configuration and production App Check provider setup need verification.
- Role-based screens are not a substitute for server-side authorization.

## Flutter implementation

Committed screens/features:
- Arabic RTL dashboard, progress cards, weekly activity, and search.
- Bottom navigation for home, courses, explore, and profile.
- Course list and sample course-detail sheet.
- Explore categories and profile/achievement/settings views.
- Widget tests for dashboard rendering and navigation.

The Flutter app is an independent UI client and currently uses sample data.

## CI and build outputs

- `.github/workflows/flutter-checks.yml`: Flutter dependency resolution, analysis, widget tests, Android debug APK build, and artifact upload (`spa-academy-debug-apk`).
- `.github/workflows/android-native-checks.yml`: native Android unit tests, Gradle debug APK build, and artifact upload (`spa-academy-native-debug-apk`).

**Verified successful run on 2026-12-02, commit `40714484d63cd8f84be53160aa0f8aa194acff60`:**
- Native Android run: [46934824755](https://github.com/meteo2026net-oss/spa-academy/actions/runs/46934824755) — unit tests, debug APK build, and artifact upload succeeded.
- Flutter run: [46934824765](https://github.com/meteo2026net-oss/spa-academy/actions/runs/46934824765) — dependency resolution, analyze, widget tests, debug APK build, and artifact upload succeeded.
- Native artifact: `spa-academy-native-debug-apk`, 22,458,795 bytes, SHA-256 `de280f81b339d90f82348c66f294d1b011aba623647f01ab4b25ba8b813379b1`.
- Flutter artifact: `spa-academy-debug-apk`, 69,850,563 bytes, SHA-256 `5f55b74453d8638a15fb08da8ec3e8a79dca325dbfc55196a8880b4bd551222e`.
- Both artifacts expire on 2027-03-02. Download them from the Artifacts section of the linked workflow runs.

The native Android workflow uses JDK 17 and Gradle 9.3.1. It is triggered when native Android or Gradle files change.

## Next implementation milestones

1. **Choose the canonical mobile client:** decide whether Kotlin Android remains the primary Android app and whether Flutter is retained as a separate experiment or developed as the cross-platform client.
2. **Backend and identity:** design a secure backend, authentication, account recovery, server-side role authorization, and audit logging.
3. **Persistent learning data:** courses, levels, units, lessons, media references, enrollments, subscriptions, quizzes, attendance, and progress.
4. **Content delivery:** approved curriculum import, audio/video/reading materials, downloads, and offline behavior.
5. **AI features:** secure Gemini integration through server-side or approved runtime secret handling, usage limits, safety controls, and graceful fallback.
6. **Quality:** unit, UI, integration, accessibility, localization, and real-device tests.
7. **Release readiness:** final branding, privacy policy, data safety review, release signing, store metadata, and staged distribution.

## Release gate

Do not describe this project as production-ready until backend persistence, authentication, authorization, content delivery, secrets/configuration, real-device validation, and release signing have been implemented and verified. A successful debug build proves compilation only; it does not prove those product capabilities.
