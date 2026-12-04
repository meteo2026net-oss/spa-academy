# SPA Academy — approved architecture decisions

**Decision status:** Approved by the project owner on 2026-12-04  
**Canonical client:** Flutter mobile app in `lib/`  
**Backend:** Firebase  
**Language strategy:** World-language-ready architecture with phased content rollout

## 1. Approved decisions

1. Firebase is the selected backend platform. Do not introduce Supabase as the primary backend.
2. The application must be architected to support localization and learning content for languages worldwide. This is an extensible capability target, not a claim that every language already has translated courses, speech recognition, or high-quality text-to-speech.
3. Flutter remains the canonical mobile application. The Kotlin/Jetpack Compose code under `app/` remains a legacy prototype and is not the active product client.
4. Gemini is the selected AI family for learning assistance, curriculum analysis, and language-practice features, subject to provider availability, project configuration, safety controls, and usage budgets.

## 2. Firebase service map

| Capability | Planned Firebase service | Responsibility |
|---|---|---|
| Identity | Firebase Authentication | Student, instructor, content editor, support, and administrator sign-in |
| Learning data | Cloud Firestore | Courses, academies, units, lessons, enrollments, attempts, progress, vocabulary, and metadata |
| Files and media | Cloud Storage for Firebase | PDF/DOCX source files, approved lesson media, audio, and generated learning assets |
| Trusted backend | Cloud Functions for Firebase | Privileged workflows, document processing orchestration, role checks, provider integrations, and protected operations |
| Abuse protection | Firebase App Check | Verify app/device requests before enforcing access to supported Firebase resources |
| Notifications | Firebase Cloud Messaging | Learning reminders and operational notifications, subject to user preferences |
| Configuration | Firebase Remote Config | Safe feature flags and staged rollout controls |
| AI | Firebase AI Logic / Gemini, with trusted functions where privileged processing is required | Explanations, quiz generation, curriculum assistance, and supported speech/AI workflows |

Service selection and platform support must be rechecked against current Firebase documentation when each feature is implemented. Firebase project ownership, billing, quotas, and platform registrations remain owner-controlled.

## 3. Authorization and security principles

- Authentication identifies the account; it does not by itself grant a role.
- Define explicit roles and permissions for learner, instructor, content editor, support agent, branch manager, and administrator.
- Enforce authorization in Firestore Security Rules and trusted Cloud Functions. Never rely on hidden buttons or client-side role selectors.
- Use least-privilege access, validate ownership and academy/branch scope, and record sensitive administrative changes in an audit trail.
- Apply App Check to supported services after validating legitimate app traffic and CI/debug workflows.
- Never commit service-account files, private API keys, signing keys, access tokens, or debug App Check tokens.
- Keep Google Drive and Telegram credentials in a trusted secret store/Cloud Functions configuration, not in the Flutter application. Use narrowly scoped OAuth or bot permissions and explicit support-team authorization.
- Configure budgets, quotas, rate limits, retention, and upload-size/type limits before enabling production processing.

## 4. World-language architecture

- Store language identifiers using BCP 47 tags (for example, `en`, `ar`, `fr`, `zh-Hans`, `pt-BR`).
- Keep interface translations separate from course content, subtitles, vocabulary, pronunciation guides, and assessment translations.
- Support right-to-left and left-to-right layouts, locale-aware dates/numbers, pluralization, and language-specific fonts/scripts.
- Store each course/lesson content variant with its language tag, source language, review status, version, and provenance.
- Allow a language to be enabled for UI independently from availability of complete courses or speech features.
- Roll out languages in quality-controlled phases; do not auto-publish unreviewed machine translations as authoritative curriculum.
- Track speech capability per language and provider (TTS, speech recognition, pronunciation scoring), because coverage and quality vary by language and locale.

## 5. Academy and learning domains

The product roadmap expands from the current English-learning sample into these modular academies:

- Languages: courses, levels, grammar, vocabulary, conversation, listening, pronunciation, and review.
- Programming: programming fundamentals, languages, app/web development, databases, APIs, projects, and code exercises.
- Accounting: financial and management accounting, journals, ledgers, statements, spreadsheet practice, and case exercises.
- Artificial intelligence: AI fundamentals, responsible use, machine learning concepts, practical projects, and Gemini-assisted tutoring.

Each academy should use shared course/unit/lesson/assessment/progress primitives with domain-specific lesson types and validation.

## 6. AI voice and vocabulary practice

- Integrate Gemini through a supported Firebase AI path or trusted backend workflow; do not embed privileged secrets in the app.
- Separate speech playback (TTS), speech recognition (STT), and pronunciation feedback. A provider's support for one does not imply support for the others.
- Provide text fallback, playback controls, captions/transcripts where available, and accessible controls.
- Build word practice around meaning, context, listening, learner recording (only with permission), repeat scheduling, and mastery tracking.
- Apply age-appropriate content safeguards, privacy controls, retention limits, and clear consent for microphone use.

## 7. PDF and Word curriculum importer

Supported input targets:
- PDF, including scanned/image-based PDFs via OCR where available.
- DOCX (Word documents). Legacy DOC may require conversion and should be treated as a separate compatibility case.

Proposed workflow:
1. Upload the source to a private Cloud Storage location with size/type validation.
2. Create a processing job and preserve the original file and metadata.
3. Extract text, headings, tables, page references, and document structure; use OCR for scanned pages when available.
4. Propose a hierarchy of academy/course/level/unit/lesson, preserving source-page references.
5. Generate draft summaries, vocabulary, audio scripts, and quizzes using Gemini.
6. Present the generated curriculum for human review and correction before publication.
7. Publish versioned content and retain provenance back to the original file.

Do not claim perfect extraction: complex tables, diagrams, handwriting, low-quality scans, and mixed-language layouts require review. Respect copyright and the uploader's rights to process and distribute the material.

## 8. Delivery phases and release gates

1. Firebase project and FlutterFire foundation: project registration, environment configuration, Firebase initialization, and CI-safe configuration.
2. Identity and authorization: authentication, role model, Firestore rules, trusted functions, App Check, and audit trail.
3. Learning data migration: replace local-only progress and sample repositories with Firestore-backed repositories and offline-aware synchronization.
4. Language foundation: localization framework, language registry, content variants, RTL/LTR, and language capability metadata.
5. Academies: modular course structures and content-management workflows for languages, programming, accounting, and AI.
6. AI and voice: Gemini tutor, vocabulary training, TTS/STT, and per-language capability verification.
7. Curriculum importer: private file upload, PDF/DOCX extraction, OCR, review workflow, and versioned publishing.
8. Integrations and operations: authorized support-team workflows, Google Drive/Telegram delivery where configured, notifications, observability, and cost controls.
9. Release: real-device QA, privacy/data-safety review, security rules tests, owner-controlled signing, and staged store rollout.

A feature is not complete merely because its UI exists. Require implementation, automated tests, configuration verification, security review, and evidence from the target platform before marking it done.

## 9. Current constraints and owner-controlled setup

- No Firebase project ID, platform configuration, or production credentials have been supplied/verified for the Flutter client in this decision.
- The existing native prototype's App Check helper does not establish that the canonical Flutter client is connected to Firebase.
- The existing Flutter app still uses sample course data and local progress. Cross-device account synchronization is not implemented.
- Firebase project creation/selection, billing, Android/iOS app registration, Apple signing/push configuration, and production secrets must be completed by the project owner.
- Do not request passwords, private keys, service-account JSON, or bot tokens in chat. Use secure project settings/secret-management flows.

## 10. Official implementation references

- Flutter + Firebase overview: https://docs.flutter.dev/data-and-backend/firebase
- Firebase Flutter setup: https://firebase.google.com/docs/flutter/setup
- Firebase App Check: https://firebase.google.com/docs/app-check
- Cloud Functions: https://firebase.google.com/docs/functions
