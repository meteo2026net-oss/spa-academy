# Curriculum document import workflow

## Purpose

The Flutter domain model in `lib/core/content_import/curriculum_import_job.dart` defines the lifecycle for a curriculum source file (PDF or DOCX metadata) before it can become learner-facing content.

## Lifecycle

`uploaded → queuedForExtraction → extracting → awaitingReview → approved → published`

- Extraction failures may be retried through `failed → queuedForExtraction`.
- Uploads and queued jobs may be cancelled.
- Human rejection is terminal and requires a reviewer identity and a non-empty reason.
- Publication is impossible until an explicit approval transition has been recorded.
- The model rejects backward timestamps and requires a positive extracted page count before human review.

## Security and publication boundaries

This is a pure Dart domain model and serialization contract. It does not upload or read files, run OCR, call Gemini, verify publisher rights, authenticate staff, or publish documents. Those operations must be implemented in trusted Firebase services. The server must independently enforce staff authorization, source ownership, rights evidence, immutable audit events, file limits, and review decisions; client-side state is never an authorization boundary.

Generated summaries, translations, quizzes, vocabulary, and audio scripts remain drafts until a qualified human reviewer approves them. A source file or an extraction result must never become public automatically.
