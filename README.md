# SPA Academy — Flutter Mobile App

SPA Academy is a Flutter mobile learning application targeting Android and iOS. The repository contains the Dart application UI, package manifest, tests, and CI configuration.

## Source files

- `lib/main.dart` — Arabic RTL dashboard, courses, course-detail sheet, explore, profile, and bottom navigation.
- `pubspec.yaml` — Flutter package configuration.
- `test/widget_test.dart` — dashboard and navigation widget tests.
- `.github/workflows/flutter-checks.yml` — CI analysis, tests, and Android debug build.
- `docs/PROJECT_STATUS.md` — implemented scope and remaining work.

## Run locally

Install Flutter SDK and Android Studio, then from the repository root:

```sh
flutter create . --platforms=android,ios
flutter pub get
flutter run
```

For Android CI/build, the workflow generates the Android runner files before analysis and build. To build locally after platform generation:

```sh
flutter build apk --debug
```

## Current stage

This is an initial mobile UI foundation with dashboard, courses, explore, and profile views. Course names, progress, weekly activity, and lesson rows are sample data. Authentication, actual lesson content, backend/database, persistence, complete secondary screens, app branding assets, and release signing remain to be implemented. The project should be considered build-verified only after the GitHub Actions workflow passes.
