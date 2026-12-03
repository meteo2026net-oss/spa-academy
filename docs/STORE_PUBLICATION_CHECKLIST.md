# SPA Academy — Store publication checklist

This checklist separates a successful CI build from permission to publish a public learning service. Do not mark a gate complete until there is evidence.

## A. Android identity and release package

- [ ] Confirm the permanent Android application ID (package name) with the project owner before the first public release. It must not remain a generated example identifier, and it should be chosen before publication because changing it later creates a different Play Store app.
- [ ] Confirm the public app display name, launcher icon, adaptive icon, splash screen, and versioning policy.
- [ ] Create and back up the owner-controlled upload keystore; never commit it or send it in chat.
- [ ] Add the four signing secrets listed in docs/ANDROID_RELEASE_SIGNING.md.
- [ ] Run the Android signed release workflow and verify both the signed APK and signed Android App Bundle (AAB).
- [ ] Enable Google Play App Signing in Play Console and upload the AAB to an internal testing track first.

## B. Product and learning service

- [ ] Replace sample lessons and demo vocabulary with a complete, reviewed curriculum. The current 35 lessons and 24 vocabulary cards are starter content, not a complete or accredited English A1 course.
- [ ] Confirm rights and permissions for every text, image, audio, video, and external learning resource.
- [ ] Implement a production backend and database for accounts, courses, units, lessons, enrollments, quiz results, and progress.
- [ ] Implement real authentication, account recovery, and server-side authorization. UI role selectors are not access control.
- [ ] Implement cross-device progress synchronization, backup, and account deletion.
- [ ] Implement content administration and safe publishing/versioning of course materials.
- [ ] If AI features are enabled, keep provider credentials server-side, enforce usage limits, and provide safe fallback behavior.

## C. Privacy, safety, and compliance

- [ ] Publish a privacy policy that accurately describes the data actually collected, purposes, retention, sharing, and deletion.
- [ ] Complete the Play Console Data safety form based on the shipped build and all SDKs/services.
- [ ] Review age suitability, learning-content moderation, reporting/contact channels, and any applicable child/teen privacy requirements before making the app available to minors.
- [ ] If subscriptions, payments, analytics, or advertising are introduced, disclose them accurately and implement the applicable consent, billing, and platform-policy requirements.
- [ ] Verify that no API keys, service-account files, private signing keys, or passwords are included in the app or repository.

## D. Quality assurance and rollout

- [ ] Run unit, widget, integration, and accessibility checks.
- [ ] Test on real Android devices across supported screen sizes and Android versions.
- [ ] Test offline/poor-network behavior, app upgrades, data migration, account recovery, and error states.
- [ ] Verify app icon, screenshots, store description, support contact, category, and release notes.
- [ ] Publish to internal testing, collect feedback, fix blockers, then use a staged production rollout.
- [ ] Keep release artifacts, checksums, source commit, and test evidence for each version.

## Current verified state

- Flutter analysis, widget tests, Android debug APK build, and debug artifact upload passed on commit 05ab6554464b9fbe53cbbbe4724de6aabfd29698.
- A signed release workflow is present and is configured to produce both APK and AAB. It has not yet been run with owner-provided signing secrets.
- The Flutter app currently uses sample course content and local device storage. Production authentication, backend persistence, cross-device synchronization, reviewed curriculum, and store compliance remain open.
- This checklist is a release gate, not a claim that the app is already approved or ready for public distribution.
