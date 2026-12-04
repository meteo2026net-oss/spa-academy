# SPA Academy — project status

## Repository structure

The project decision is now explicit: **Flutter is the canonical SPA Academy application and the only active product-development client.** It lives under `lib/`, uses `pubspec.yaml`, and has widget tests under `test/`.

The Kotlin + Jetpack Compose implementation under `app/` is retained as a legacy Android prototype/reference. It is not a second active product client. The two codebases do not share a backend or data layer.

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
- Arabic RTL dashboard, progress cards, weekly activity, and searchable course lists (including clear-search and empty-result states). Dashboard course cards and overall completion statistics now derive from locally persisted lesson completions.
- Three sample course tracks with a structured lesson catalogue: English A1 (16 lessons), grammar basics (10 lessons), and conversation (9 lessons), for 35 sample lessons total.
- Unit/lesson navigation, learning objectives, key points, worked examples, multiple-choice quizzes, answer feedback/retry, and lesson completion persisted locally on the current device (scoped by course).
- Bottom navigation for home, courses, explore, and profile.
- Explore categories and profile/achievement/settings views.
- Widget tests for dashboard rendering, navigation, search, lesson content, quiz retry, and lesson completion.

The primary Flutter app currently uses sample data and local UI state. Lesson completion is saved with local device preferences, restored when a course is reopened, and reflected in dashboard course cards/statistics; it is not account-backed or synchronized between devices. It is the only client to receive new product features going forward.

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

1. **Flutter product foundation:** continue separating screens, models, and repositories into maintainable modules; add navigation, loading/error/empty states, and accessibility coverage. Local lesson progress persistence is implemented; cross-device synchronization remains pending.
2. **Backend and identity:** design a secure backend, authentication, account recovery, server-side role authorization, and audit logging.
3. **Persistent learning data:** courses, levels, units, lessons, media references, enrollments, subscriptions, quizzes, attendance, and progress.
4. **Content delivery:** approved curriculum import, audio/video/reading materials, downloads, and offline behavior.
5. **AI features:** secure Gemini integration through server-side or approved runtime secret handling, usage limits, safety controls, and graceful fallback.
6. **Quality:** unit, UI, integration, accessibility, localization, and real-device tests.
7. **Release readiness:** final branding, privacy policy, data safety review, release signing, store metadata, and staged distribution.

## Release gate

Do not describe this project as production-ready until backend persistence, authentication, authorization, content delivery, secrets/configuration, real-device validation, and release signing have been implemented and verified. A successful debug build proves compilation only; it does not prove those product capabilities.

## Follow-up update — 2026-12-03

- Fixed the dashboard progress widget test so it scrolls the lazily built course list to the grammar course before asserting its saved completion count. The previous failure was a test visibility issue; Flutter analysis had already passed.
- Clarified the lesson-content documentation: completed lesson IDs are stored locally with SharedPreferences, restored when a course is reopened, and reflected in the dashboard. This is device-local persistence, not account synchronization.
- CI was triggered for the code and documentation commits. Check the latest [Flutter checks workflow](https://github.com/meteo2026net-oss/spa-academy/actions) for the final analysis, widget-test, APK-build, and artifact-upload result.
- CI reliability: added Gradle dependency caching and a workflow concurrency group so repeated pushes do not run multiple expensive Android builds at the same time. The first APK retry was blocked by Maven Central HTTP 429 rate limiting; this infrastructure mitigation is now committed and its fresh run must be checked before calling the APK build successful.

## Follow-up update — 2026-12-03 (continue-learning flow)

- Replaced the dashboard's placeholder “تابع التعلّم” notification with a real navigation action. It scans the three course tracks in catalogue order and opens the first course whose saved completion count is below its lesson total.
- When all currently available lessons are complete, the action displays a completion message instead of opening an already-finished course.
- Added a widget test that taps the dashboard action and verifies that it opens the English A1 course and its lesson catalogue.
- This remains a local-progress workflow: it does not yet identify a signed-in learner or synchronize across devices.

## Follow-up update — 2026-12-03 (weekly learning activity)

- Each newly completed lesson now stores a local ISO-8601 completion timestamp alongside the existing course completion list.
- The Flutter dashboard derives its last-seven-calendar-days activity chart from those timestamps across the three sample courses. Empty days display no activity; the total reflects only completions with recorded timestamps.
- Added a widget test that seeds two completions from two days ago and verifies the weekly total and chart tooltip.
- Previously completed lessons do not have historical timestamps, so they remain included in overall course progress but are not retroactively counted in the weekly chart. Activity is device-local and is not synchronized across devices.

## Follow-up update — 2026-12-03 (completion history integrity)

- Lesson completion timestamps are now written only on the first completion. Repeating a completed lesson no longer changes its original activity date or artificially moves it into the current week.
- Extended the lesson-completion widget test to verify that a valid timestamp is persisted with the completed lesson.
- Updated the README to document the timestamp-retention behavior.
- Added a regression test proving that completing a previously completed lesson again preserves its original timestamp.


## Follow-up update — 2026-12-03 (English A1 content expansion)

- Expanded the Flutter English A1 sample course from 8 to 12 lessons across 4 units.
- Added original beginner-level lessons on family members, rooms and the home, food and drink, and shopping/prices. Each lesson includes a learning objective, key points, an example, and a multiple-choice check with feedback.
- Updated the dashboard course catalogue total and overall progress denominator so progress remains consistent with the actual lesson catalogue (25 sample lessons across all three tracks).
- Added a widget test that opens English A1 and verifies the new unit and shopping lesson are reachable.
- This is an incremental sample-content expansion, not a complete accredited A1 syllabus. Audio, video, teacher-reviewed curriculum, and backend content management remain future work.


## Follow-up update — 2026-12-03 (English A1 everyday-life expansion)

- Expanded the Flutter English A1 sample catalogue from 12 to 16 lessons, adding a fifth unit on daily routines, telling the time, weather/seasons, and clothes/colours.
- Updated the dashboard's A1 lesson total and overall progress denominator to 29 lessons across the three sample tracks.
- Corrected the dashboard progress widget test, which still expected the old 8-lesson A1 total and 12% aggregate progress. With 3 saved completions across 29 lessons, the correct rounded aggregate is 10%.
- Added a widget test covering the four new lessons and the updated A1 course total.
- Previous CI run 47048937761 completed analysis successfully but its widget tests failed on the stale A1 count assertion; APK build and artifact upload were skipped. The corrected commit triggers a fresh CI run.
- Content remains original sample material and is not a complete or accredited A1 syllabus. Audio, video, backend delivery, and cross-device progress sync remain outstanding.


## Follow-up update — 2026-12-03 (grammar foundations expansion)

- Expanded the grammar basics sample course from 7 to 10 lessons.
- Added practical lessons on a/an/the, future statements with will, and basic place prepositions.
- Updated the Flutter dashboard lesson denominator and progress expectations to 32 sample lessons across all three tracks.
- Added widget coverage for the three new grammar lessons and corrected the saved-progress test to use the updated 10-lesson grammar total and 9% aggregate progress.
- These additions remain sample learning content; they do not constitute a complete grammar syllabus or a certified course.


## Follow-up update — 2026-12-03 (conversation practice expansion and CI regression fix)

- Expanded the conversation sample track from 6 to 9 lessons with phone calls, polite requests for help, and arranging a meeting.
- Updated the Flutter course total to 35 sample lessons across English A1 (16), grammar basics (10), and conversation (9).
- Added widget coverage for all three new conversation lessons.
- Fixed a stale test scroll target in the dashboard progress test: it searched for the old grammar total (7 lessons) after the displayed total had already been updated to 10. The assertion and scroll target now use the same current value.
- The preceding CI run passed Flutter analysis and 10 widget tests; one dashboard progress test failed because its scroll finder still targeted the removed old text. The APK step was skipped by the workflow after the test failure. A fresh CI run is required to verify this correction and the expanded conversation catalogue.


## CI follow-up — 2026-12-03

- The latest Flutter workflow on the 35-lesson update failed during `flutter analyze` because a comma was missing between two conversation lessons in `lib/features/lessons/lesson_experience.dart`.
- Fixed the lesson catalog separator in commit `22db9630f8c45ff888bd64dce4cd850c4aad6c5b`.
- A fresh workflow run must confirm analysis, widget tests, and Android APK build; no APK is considered available until the workflow artifact is verified.


## Follow-up update — 2026-12-03 (vocabulary review)

- Added a Flutter vocabulary review screen with 12 original beginner-level English words, Arabic meanings, and contextual example sentences.
- Connected the Explore screen to the new review experience.
- Added a reveal step and two learning actions: mark a word as mastered or keep it in the review queue.
- Mastered-word IDs are persisted locally with SharedPreferences and reflected in the review progress indicator.
- Added widget coverage for revealing a meaning and saving mastery progress.
- This is a starter vocabulary set, not a complete curriculum; progress remains device-local until account and backend synchronization are implemented.


## Follow-up update — vocabulary topic filters

- Grouped the 12 starter words into greetings, family, study, and daily-life topics.
- Added topic chips to filter the review queue; the all-topics view remains available.
- Added a widget test confirming topic filtering displays matching words and hides words from other topics.
- The mastered count remains global across topics; mastery remains local to the device.


## Follow-up update — saved review-again queue

- Added a separate local list for words marked as needing another review.
- Review-again words are prioritized at the front of the remaining practice queue.
- The next card is preserved correctly when the queue is reordered.
- Marking a word as mastered clears its review-again status.
- Added widget coverage for persistence and priority after reopening the review screen.
- These learning states remain local to the device; cross-device synchronization is not implemented.


## Follow-up update — expanded beginner vocabulary

- Expanded the review bank from 12 to 24 original beginner-level words.
- Added new words across greetings, family, study, and daily-life categories, each with an Arabic meaning and contextual example.
- Updated progress totals and widget coverage for the expanded content.
- The bank remains a starter resource, not a complete certified A1 syllabus.


## CI follow-up — Flutter 3.50 Material package migration

- The first retry after the vocabulary import correction reached analysis but still failed because Flutter 3.50 deprecates the SDK-bundled `package:flutter/material.dart` import.
- Migrated the Flutter app, lesson screen, vocabulary screen, and widget tests to the official standalone `material_ui` package.
- Added the official `material_ui` dependency (currently pinned by compatible caret range at `^1.12.0`).
- This is a compatibility migration; it does not change the app's user-facing learning flow.
- A new CI run must verify dependency resolution, analysis, widget tests, and Android debug APK upload before the migration is considered validated.


## CI follow-up — vocabulary widget test corrections (2026-12-03)

- Inspected the failed Flutter 3.50.1 CI run: analysis passed, while 14 widget tests passed and two vocabulary tests failed.
- The review-again test used a text finder for an action label that was not reliably discoverable after the reveal interaction. Added a stable widget key to the review-again action and updated the test to tap that key.
- The expanded-vocabulary test incorrectly expected a later word (such as “Goodbye”) to be displayed immediately after selecting a topic, even though the screen intentionally shows one flashcard at a time. Replaced that UI assumption with direct assertions against the 24-word vocabulary catalogue and its topic membership.
- A fresh CI run must pass all widget tests and complete the Android debug APK build before an APK can be offered.


## Approved architecture decisions — 2026-12-04

The project owner approved **Firebase as the primary backend** and a **world-language-ready architecture**. The implementation plan must not use Supabase as the primary backend.

- Flutter remains the only active product client; Kotlin/Compose remains a legacy prototype.
- Planned Firebase services: Authentication, Cloud Firestore, Cloud Storage, Cloud Functions, App Check, Cloud Messaging, and Remote Config. Select and configure each service when its milestone begins.
- Gemini is the selected AI family for tutoring and curriculum assistance. Use supported Firebase AI capabilities or trusted backend workflows; never expose privileged secrets in the mobile client.
- Language support means an extensible BCP 47-based localization/content model for languages worldwide, with staged rollout and per-language verification of translations, fonts, TTS, STT, and pronunciation feedback. It does not mean every language is already fully available.
- Roadmap now includes language, programming, accounting, and AI academies; Gemini-assisted voice/vocabulary practice; and a PDF/DOCX curriculum importer with OCR where needed, source-page traceability, human review, and versioned publishing.
- Google Drive/Telegram support-team uploads remain a planned integration; credentials must be stored securely in trusted backend configuration and access limited by role.
- No production Firebase connection is claimed yet. The Flutter app still needs owner-controlled Firebase project registration/configuration, authentication, Firestore rules, storage rules, trusted functions, App Check, data migration, and real-device/CI verification.
- Detailed architecture, security principles, data domains, phases, and release gates are recorded in [ARCHITECTURE_DECISIONS.md](ARCHITECTURE_DECISIONS.md).


## Follow-up update — 2026-12-04 (curriculum choice foundation)

- Added a typed Flutter curriculum catalog using stable IDs and BCP 47 language tags.
- Added selectable metadata entries for English Outcomes, Oxford (series/edition to be chosen later), and custom English curricula; Turkish İstanbul and custom Turkish curricula are also represented.
- Added unit tests for language filtering, case-insensitive tags, stable-ID lookup, and the rights-review state.
- Added `docs/CURRICULUM_SELECTION_AND_IMPORT.md` defining the future Firestore model, PDF/DOCX import flow, source-page traceability, human review, versioning, and rights checks.
- These entries are catalog choices only: no publisher content is bundled, no specific edition is selected, and no license is implied. The catalog is not yet connected to a selection UI or Firestore.
- Next: validate the new tests in CI, then build the curriculum selection UI and connect it after Firebase project configuration is available.


## Follow-up update — 2026-12-04 (Firebase Flutter onboarding and security baseline)

- Added `docs/FIREBASE_FLUTTER_SETUP.md` with the owner-controlled Firebase project registration and FlutterFire configuration sequence, plugin-by-milestone plan, security requirements, and explicit configuration blocker.
- Added `firestore.rules` and `storage.rules` with deny-by-default starter policies. These are safe baselines, not completed production authorization policies; collection-specific and upload policies must be implemented and emulator-tested before any client Firebase feature is enabled.
- The Flutter client is not yet connected to a real Firebase project. The owner must select/register the project and app platforms and generate `lib/firebase_options.dart` with FlutterFire CLI. No project identifiers or credentials have been fabricated.
- The curriculum catalog model and tests were committed, but the associated CI run (47234187764) was cancelled during rapid consecutive pushes. A successful test/build run has not yet been verified for this batch.


## Follow-up update — 2026-12-04 (curriculum selection UI)

- Added a Flutter curriculum selection screen accessible from Explore > Languages and curricula.
- Learners can switch between English and Turkish, view the available catalog entries (Outcomes, Oxford, custom English; İstanbul, custom Turkish), and select one.
- The selected curriculum ID is persisted locally with SharedPreferences and restored when the screen is reopened.
- Added widget tests for English selection persistence, Turkish catalog filtering, and restoring a saved Turkish selection.
- This selection is currently local to the device and is not synchronized through Firebase. The catalog entries remain metadata placeholders: no publisher textbook files, selected editions, licenses, or lesson content are bundled.
- The new UI/tests have been committed to main. CI status for this latest batch has not yet been returned/verified, so analysis, widget tests, and APK build remain unconfirmed.


## Follow-up update — 2026-12-04 (curriculum selection regression)

- Added an owner-selectable curriculum screen to the Flutter app for English (Outcomes, Oxford, custom) and Turkish (İstanbul, custom). The selected curriculum ID is saved locally and restored when the screen is reopened.
- Added BCP 47 language-tag normalization tests, including regional variants such as `en-GB` and `TR-tr`.
- Fixed a widget-test viewport issue: the Oxford selection action is below the initial test viewport, so the test now uses a larger viewport and scrolls the control into view before tapping.
- Commit `192c9c4c9c5701fa9c800e7b79a24283ac7089a0` contains the latest test correction. Flutter workflow run [47235582867](https://github.com/meteo2026net-oss/spa-academy/actions/runs/47235582867) is the active verification for analysis, widget tests, and Android debug APK build.
- The curriculum selector is still device-local metadata only. It does not yet import PDF/DOCX files, publish lessons, or synchronize selections through Firebase.
- Release status remains **not production-ready**: Firebase project/configuration, authenticated accounts and server-side authorization, approved learning content, media/import pipelines, Gemini integration, Drive/Telegram server integration, final application ID, owner-managed signing, and real-device/store checks remain outstanding.


## Follow-up update — 2026-12-04 (video delivery security design)

- Added `docs/VIDEO_DELIVERY_INTEGRATIONS.md` defining the secure staff workflow for private Firebase Storage uploads and delivery to Google Drive and Telegram.
- The design requires Firebase Authentication, server-side staff roles, owner-managed OAuth/bot credentials in secret management, private source storage, idempotent delivery jobs, audit events, bounded retries, and provider-specific size/quota checks.
- This is an implementation contract only. No Drive or Telegram integration is active until the owner connects Firebase and authorizes the provider destinations.
- Latest Flutter test setup correction is in commit `d2977e7da7dc2800101cdfcb4f271a58eb82e862`: the test now sets `tester.view.physicalSize` and `devicePixelRatio` without `await`. A fresh CI run for that commit has not yet been observed.


## Follow-up update — 2026-12-04 (verified Flutter CI and artifact)

- Verified Flutter checks workflow run [47236340477](https://github.com/meteo2026net-oss/spa-academy/actions/runs/47236340477) on commit `6c246d457cf8b3911e9d101a5236e2dc83fc5fb1`: dependency resolution, Flutter analysis, widget tests, Android debug APK build, and artifact upload all completed successfully.
- Confirmed artifact `spa-academy-debug-apk` (83,813,564 bytes; SHA-256 `c5647e568360b79356fb395762c3108666b1cb7d3ca609ff40b9289c838b6948`), available through the workflow run until 2027-03-04.
- The curriculum selection UI is implemented in `lib/core/curriculum/curriculum_selection_screen.dart` and is reachable from Explore. The earlier statement that the catalog had no selection UI is superseded by the later UI implementation entry above.
- Added `docs/CI_VERIFICATION_2026-12-04.md` as a concise verification record.
- The verified artifact is a debug build only. It is not signed for production distribution, and no Firebase connection, live Gemini service, approved publisher content, or live Drive/Telegram delivery is implied.
- The documentation-only commit that records this verification does not itself have a new Flutter workflow run; the verified run applies to the exact application commit listed above.


## Follow-up update — 2026-12-04 (modular academy hub)

- Added a typed academy catalogue with stable IDs for the four approved domains: languages, programming, accounting, and artificial intelligence.
- Added an Arabic RTL academy hub screen and connected it from Explore.
- The languages card opens the existing curriculum selection flow. Programming, accounting, and AI are explicitly marked as planned rather than presented as functional courses; their learning content and workflows remain to be built.
- Added unit tests for the four academy domains, the current preview availability, and stable-ID lookup.
- This is a navigation and domain-foundation milestone only. It does not claim that all four academies contain lessons or that Firebase/backend services are live.
- A fresh Flutter CI run is required to validate this batch after the academy-hub changes.


## Follow-up update — 2026-12-04 (AI academy learning preview)

- Added a functional Arabic RTL introductory AI academy with six original lessons: AI foundations, data and features, machine learning, generative AI, model evaluation, and responsible use/privacy.
- Each lesson includes a learning goal, explanation, example, and multiple-choice knowledge check. Correct completion is saved locally with SharedPreferences.
- Connected the AI academy to the academy hub and changed its catalogue state from planned to preview available.
- Added widget coverage for opening the AI academy, answering a lesson, and persisting completion; updated catalogue tests for all four available academy previews.
- This is an educational preview only. Gemini tutoring, live voice/pronunciation, remote progress sync, and AI-powered curriculum processing are not active until secure backend integration and owner configuration are completed.
- Flutter CI run 197 on commit b6e2459842309232804e97fff2d7dc081354c6ba completed successfully: analysis, widget tests, Android debug APK build, and artifact upload. Artifact spa-academy-debug-apk: 83,844,703 bytes; SHA-256 54588455b054fca5908f76ab1e8d9817f1c7beab63581899ba581392ff10506d; expires 2027-03-04. This is a debug artifact, not a signed store release.


## Follow-up update — 2026-12-04 (AI progress restoration validation)

- Hardened AI academy progress restoration: locally stored lesson IDs are now filtered against the current lesson catalogue before being counted. Unknown or stale IDs can no longer inflate the learner's completion percentage.
- Added a widget regression test that seeds one valid and one unknown lesson ID and verifies that only the valid lesson is counted.
- Added focused curriculum catalogue tests for regional BCP 47 tags, normalized input, unsupported languages, stable-ID lookup, immutable filtered results, and publisher-rights review status.
- These changes are on the review branch `work/curriculum-catalog-coverage`; they are not yet merged into `main`. The prior PR workflow run was cancelled by a subsequent branch update, so the latest head requires a fresh CI run before merge.


## Verification correction — 2026-12-04 (curriculum and AI progress PR merged)

- Pull Request #1 was merged successfully into `main` using squash merge. Merge commit: `942287900e3daa9c948f16d657e3b21d40d4b37b`.
- The merged changes include expanded curriculum catalogue tests and AI progress restoration validation. The AI academy now filters persisted completion IDs against the current lesson catalogue; unknown IDs are ignored.
- The exact PR-head workflow run [47370807066](https://github.com/meteo2026net-oss/spa-academy/actions/runs/47370807066) completed successfully: dependency resolution, Flutter analysis, widget tests, Android debug APK build, and artifact upload.
- Verified artifact `spa-academy-debug-apk`: 83,857,330 bytes; SHA-256 `46a64dd65d1239667661f23be4ec6e1c70fee08c63ac5029a593063d3c0e9b99`; expires 2027-03-04.
- This successful PR-head CI validates the merged source commit. It is a debug APK, not a signed production release.
- This entry supersedes the earlier note above that described the branch as unmerged and its latest CI as cancelled.


## Verification update — 2026-12-04 (account profile contract merged)

- Pull Request #3 was merged into main with squash merge. Merge commit: bc4e50b410512be8d6bf9e2d2b61aca3bab8ef84.
- The exact PR-head workflow run 47381365761 completed successfully: dependency resolution, Flutter analysis, widget tests, Android debug APK build, and artifact upload.
- The account profile contract separates profile metadata from authentication secrets and documents that client-stored roles never grant authorization.
- This verification covers the PR-head debug build, not a signed production release or a live Firebase connection.

## Follow-up update — 2026-12-04 (account capability contract)

- Added a typed client-side capability matrix for student, instructor, branch manager, content manager, and administrator roles.
- Inactive accounts receive no client capabilities. Content managers can prepare/review lesson drafts but cannot publish; publication and privileged administration remain restricted to the administrator capability set.
- Added unit tests for role boundaries, inactive account behavior, and immutable capability exposure.
- Added docs/AUTHORIZATION_MATRIX.md with the role matrix, server enforcement requirements, and release checklist.
- This contract controls client presentation only. It is not authorization; Firestore Rules and trusted Cloud Functions must enforce identity, role, account status, and resource scope independently.


## Follow-up update — 2026-12-04 (Firebase CLI and emulator foundation)

- Added a root `firebase.json` that explicitly points Firestore and Storage to the repository's deny-all starter rules and configures local Auth, Firestore, Storage, and Emulator UI ports.
- Added `docs/FIREBASE_EMULATOR_WORKFLOW.md` with the local startup sequence, policy implementation gates, and security boundaries.
- This prepares local rule validation but does not itself run the Firebase Emulator Suite or establish production rules. The current rules intentionally deny all client reads and writes.
- No real Firebase project is connected, no mobile Firebase configuration has been generated, and no client cloud feature is claimed as active.


## Follow-up update — 2026-12-04 (owner-scoped self-service profiles)

- Expanded Firestore rules to permit a learner to read only their own profile and create a profile only when the Firebase Auth email is verified and matches the profile email.
- New client-created profiles are fixed to role `student` and status `pending`; client updates may change only `displayName` and `updatedAt`. UID, email, role, status, schema version, and creation time are protected; profile deletion is denied.
- Added emulator tests for owner-only profile reads, verified-email registration, email mismatch/unverified rejection, staff-role and active-status self-promotion rejection, safe display-name updates, immutable identity/privilege fields, and deletion/cross-user denial.
- Firebase Storage remains deny-all. Staff role assignment and account activation must be implemented through trusted server administration, not client writes.
- This is a security-rules milestone only; it does not connect the Flutter client to a live Firebase project or implement Firebase Authentication UI.


## Follow-up update — 2026-12-04 (authentication domain boundary)

- Added a provider-neutral `AuthSession` model with validated UID, email verification state, optional display name, and value equality.
- Added stable `AuthFailureCode` categories and an `AuthRepository` interface for account creation, sign-in, password reset, verification email, sign-out, and auth-state observation.
- Added unit tests and documented Firebase adapter security requirements, credential-handling restrictions, and the current unconnected state.
- No Firebase Auth SDK adapter, authentication UI, live Firebase project, or email delivery is claimed by this contract.


## Follow-up update — 2026-12-04 (local learning progress repository)

- Extracted SharedPreferences progress persistence from lesson and dashboard widgets into `LocalLearningProgressStore`.
- Lesson completion and dashboard statistics now use the same storage boundary for course-scoped completed lesson IDs and completion timestamps.
- The repository preserves the first completion timestamp, ignores malformed timestamps when reading activity, and rejects blank course/lesson identifiers.
- Added unit tests for persistence, course isolation, timestamp retention, malformed dates, and identifier validation.
- This remains device-local storage. No account identity, Firebase adapter, or cross-device synchronization is implemented by this change.


## Follow-up update — 2026-12-04 (Firebase Auth adapter implementation)

- Added a Firebase Authentication adapter implementing the provider-neutral repository contract for email/password registration, sign-in, password reset, email verification, sign-out, and auth-state observation.
- Registration sends an email verification message; provider errors are mapped to stable app-level categories without displaying raw provider details.
- Added tests for provider error-code mapping and documented initialization, verified-email, and server-authorization requirements.
- Added `firebase_auth: ^7.1.0`, requiring Dart 3.12 or newer.
- The adapter is not yet initialized from the Flutter app entry point. A live Firebase project, FlutterFire-generated app options, connected authentication screens, and end-to-end authentication tests remain pending.


## Follow-up update — 2026-12-04 (published learning content access rules)

- Added read-only Firestore access to /courses/{courseId} and /courses/{courseId}/lessons/{lessonId} for authenticated users with a verified email and a matching profile in active status.
- Course documents must be published; lesson reads additionally require the parent course and lesson to be published. Course list queries must constrain status == published because Firestore rules are not filters.
- Client writes to course and lesson content remain denied. Profile activation and content publishing require a trusted administrative/backend workflow.
- Added Firebase Emulator tests for active, pending, and unverified learners; published and draft course/lesson records; constrained course listing; and client write denial.
- The PR-head emulator suite and Flutter analysis/widget tests/Android debug APK build passed. The original PR branch became stale after the Firebase Auth adapter merge, so these same changes are being rebased onto current main and require a fresh CI run before merge.
