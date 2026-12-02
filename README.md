# SPA Academy — Mobile Learning Platform

SPA Academy is an Arabic-first learning platform repository containing two mobile client implementations:

- **Native Android:** Kotlin + Jetpack Compose in `app/`.
- **Flutter client:** Dart UI in `lib/`, with widget tests in `test/`.

The repository currently preserves both implementations. They are separate clients, not a shared cross-platform codebase. The native Android app is the richer role-based prototype; the Flutter client is a separate UI foundation.

## Native Android app

The Kotlin/Compose application includes these screen flows:

- Welcome and login/signup UI.
- Student dashboard and course details.
- Vocabulary library and pronunciation coach.
- Gemini AI chat.
- Instructor dashboard.
- Branch manager dashboard.
- General administration dashboard.
- Content manager dashboard.

Supporting code includes role/course/lesson data models, a ViewModel, text-to-speech helper, Firebase App Check initialization, Compose theme, and launcher assets.

### Build and test

Requirements: JDK 17 and Gradle 9.3.1.

From the repository root:

```sh
gradle :app:testDebugUnitTest
gradle :app:assembleDebug
```

The native Android CI workflow runs the unit tests and creates a debug APK. Its artifact is named `spa-academy-native-debug-apk`.

## Flutter client

The Flutter client currently provides:

- Arabic RTL dashboard and learning summary.
- Courses list and sample course detail.
- Explore categories.
- Profile and achievements.
- Bottom navigation and widget tests.

### Run locally

Install Flutter SDK, then:

```sh
flutter pub get
flutter run
```

Build a debug APK:

```sh
flutter build apk --debug
```

GitHub Actions runs Flutter analysis, widget tests, and an Android debug build. Its artifact is named `spa-academy-debug-apk`.

## Configuration and security

- Do not commit API keys, Firebase service-account files, signing keys, or production secrets.
- `.env.example` documents the optional Gemini API key variable. Configure actual values through an approved secret-management mechanism.
- Firebase App Check initialization is present in the native app. Production Firebase configuration and provider setup must be completed and verified before release.
- The current native login/signup screen is UI flow only until a real authentication provider and backend are configured.

## Current product maturity

This repository contains working UI prototypes and CI build pipelines, not yet a production learning service. Course/user data is currently sample/local state. Real authentication, persistent database, curriculum/media delivery, enrollment/payment rules, role authorization, progress synchronization, accessibility review, release signing, and store release still require implementation and verification.

See [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) for the tracked status and next milestones. For Firebase, App Check, Gemini configuration, and secret handling, see [docs/CONFIGURATION_AND_SECRETS.md](docs/CONFIGURATION_AND_SECRETS.md).
