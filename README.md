# SPA Academy — Mobile App

SPA Academy is being developed as a **Flutter mobile application** for Android and iOS. The repository now contains the Flutter package configuration and the first Arabic, right-to-left mobile dashboard.

## Mobile app source

- `pubspec.yaml` — Flutter package and dependencies
- `lib/main.dart` — mobile UI, dashboard, course cards, progress display, and bottom navigation

## Run with Flutter

1. Install the Flutter SDK and Android Studio (Android) or Xcode (iOS).
2. From the repository root, run:

   ```sh
   flutter pub get
   flutter run
   ```

To generate platform runner folders if they are not present yet:

```sh
flutter create . --platforms=android,ios
```

## Current stage

This is the initial mobile UI foundation, not a finished learning platform. The displayed courses, progress, and weekly activity are sample data. Navigation screens and real course content, accounts, backend services, and persistence still need implementation. The Flutter app has not yet been built or tested on a device in this environment.
