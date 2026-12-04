# SPA Academy — Mobile Learning Platform

SPA Academy is an Arabic-first mobile learning platform. **Flutter is the canonical application and the only active product-development client**, located in `lib/` with widget tests in `test/`.

The former Kotlin + Jetpack Compose implementation remains under `app/` as a legacy Android prototype for reference. It is not the canonical client and must not be treated as a second active product implementation.

## Legacy native Android prototype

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

## Primary Flutter application

The app uses Flutter's standalone `material_ui` package for Material widgets, matching Flutter 3.50+ and avoiding deprecated SDK-bundled Material imports.

The primary Flutter application currently provides:

- Arabic RTL dashboard with live course completion cards and summary statistics calculated from locally saved lesson progress.
- Three sample course tracks with a structured lesson catalogue: English A1 (16 lessons), grammar basics (10 lessons), and conversation (9 lessons), for 35 sample lessons in total.
- Unit and lesson navigation, lesson explanations, key learning points, examples, and multiple-choice knowledge checks.
- Course cards and dashboard completion statistics refresh from saved local progress when returning from a course.
- The dashboard “Continue learning” action opens the first course that still has unfinished lessons, and shows a completion message when all current lessons are complete.
- The weekly activity chart is calculated from lesson-completion timestamps saved locally on the device; it shows completions from the most recent seven calendar days rather than sample bars. A lesson's first completion date is retained if the learner revisits and completes it again, preventing repeat attempts from rewriting the activity history.
- Quiz feedback, incorrect-answer retry, lesson completion, and locally persisted course progress on the device.
- Searchable course lists, explore categories, profile/achievements, and bottom navigation.
- A vocabulary review feature with 24 original beginner words across greetings, family, study, and daily life; it includes revealable Arabic meanings, contextual example sentences, topic filters, a saved review-again queue, and locally persisted mastery progress.
- Widget tests for dashboard, navigation, search, lesson navigation, quiz retry, and completion.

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

The Flutter application currently contains a working UI prototype and CI build pipeline, not yet a production learning service. Course/user data is currently sample/local state. Lesson completion is persisted locally on the current device, but is not synced across devices. Real authentication, persistent database, curriculum/media delivery, enrollment/payment rules, role authorization, progress synchronization, accessibility review, release signing, and store release still require implementation and verification.

See [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md) for the tracked status and next milestones. For Firebase, App Check, Gemini configuration, and secret handling, see [docs/CONFIGURATION_AND_SECRETS.md](docs/CONFIGURATION_AND_SECRETS.md).

- Vocabulary review is organized by topic: greetings, family, study, and daily life; learners can filter the remaining cards by topic.

- Vocabulary review now saves words marked for another review and prioritizes them in the remaining practice queue. The review-again list is stored locally on the device.

- The beginner vocabulary starter set now contains 24 words across greetings, family, study, and daily-life topics.


## Selectable curricula (foundation)

SPA Academy is designed to let the owner choose curricula independently by language rather than locking the product to one publisher. The current typed catalog includes metadata choices for English Outcomes, Oxford (exact series/edition to be selected later), and custom English curricula; Turkish İstanbul and custom Turkish curricula are also represented. These are selection placeholders only: textbook files are not included, no edition has been selected, and rights must be verified before importing or distributing any publisher material.

See [Curriculum selection and import](docs/CURRICULUM_SELECTION_AND_IMPORT.md). The catalog model is in `lib/core/curriculum/curriculum_catalog.dart`.


## Firebase setup and security baseline

The canonical Flutter client still requires owner-controlled Firebase project registration and FlutterFire configuration. Follow [docs/FIREBASE_FLUTTER_SETUP.md](docs/FIREBASE_FLUTTER_SETUP.md). The repository contains deny-by-default starter policies in `firestore.rules` and `storage.rules`; these are not production access rules and must be expanded and emulator-tested before Firebase features are enabled.
