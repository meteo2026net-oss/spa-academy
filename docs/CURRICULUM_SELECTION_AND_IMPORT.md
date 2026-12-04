# Curriculum selection and import model

## Owner decision

SPA Academy must not hard-code a single textbook or publisher as the permanent curriculum. The owner may choose a different curriculum for each language, level, cohort, or academic year.

Examples explicitly retained as future choices:
- English: Outcomes, an Oxford series selected later, or another approved course.
- Turkish: İstanbul or another selected Turkish curriculum.
- Other languages: custom or third-party curricula added through the same catalog model.

## Selection model

The Flutter foundation now has a typed curriculum catalog in `lib/core/curriculum/curriculum_catalog.dart`. It records:
- Stable curriculum ID.
- BCP 47 language tag.
- Display title and publisher/source.
- Readiness state.
- Setup and rights-review note.

Catalog entries are metadata, not included textbook content. Outcomes, Oxford, and İstanbul are marked as requiring rights review; they are not represented as licensed, imported, or ready-to-teach materials.

## Future Firestore representation

Recommended collections:
- `curriculumCatalog/{curriculumId}`: publisher/source, language tag, edition, status, rights evidence reference, metadata.
- `academies/{academyId}/courses/{courseId}`: course and level metadata.
- `curriculumVersions/{versionId}`: selected curriculum, edition, source-file references, extraction version, review status.
- `curriculumVersions/{versionId}/units/{unitId}/lessons/{lessonId}`: reviewed lesson content and source-page references.
- `academyAssignments/{assignmentId}`: which curriculum version is assigned to a learner, group, or cohort, with effective dates.

## Import and publication rules

1. Owner/support staff select a curriculum and confirm they have permission to upload and process the source.
2. PDF/DOCX is uploaded to a private storage location.
3. Extraction/OCR creates a draft with source page references; it does not publish automatically.
4. Gemini-generated summaries, vocabulary, translations, audio scripts, and quizzes remain drafts until reviewed.
5. Human review confirms accuracy, age suitability, and rights before publication.
6. Curriculum editions are versioned. Updating a source must not silently rewrite a learner's historical progress.
7. Keep the original file private and limit access to authorized content staff.

## Current status

The typed local catalog and unit tests are added. No publisher textbook files have been imported, no curriculum has been selected as the active course, and no Firestore persistence or selection UI is claimed yet. The owner can choose the exact series/edition later without changing the shared learning engine.


## Flutter selection UI implementation

The app now exposes the catalog through Explore > Languages and curricula. The student can switch between English and Turkish, select a listed curriculum, and the selected stable ID is saved locally with SharedPreferences. The selection is restored when the screen is reopened.

This is a first client-side selection workflow only. It is not yet account-scoped, synced to Firestore, connected to actual course content, or backed by publisher materials. The selection screen explicitly communicates that content and rights review are still required.


## Implementation status correction — 2026-12-04

The Flutter selection UI is now implemented at `lib/core/curriculum/curriculum_selection_screen.dart` and linked from Explore > Languages and curricula. It supports switching between English and Turkish, selecting a catalog entry, and saving/restoring the selected stable ID on the current device with SharedPreferences. Widget tests cover the selection flow.

This supersedes the earlier statement above that no selection UI existed. The remaining limitations still apply: selection is device-local, the catalog contains metadata placeholders, and no licensed textbook files, active Firestore curriculum assignment, extraction/OCR pipeline, or reviewed lesson publication has been implemented.
