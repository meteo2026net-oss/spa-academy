# Device-local learning progress repository

## Purpose

`LocalLearningProgressStore` isolates SharedPreferences persistence from Flutter
screens. It provides course-scoped completion IDs and completion timestamps,
preserving the first completion time when a learner repeats a lesson.

## API

- `loadCompletedLessonIds(courseId)`: returns the set of completed lesson IDs.
- `loadCompletionTimestamps(courseId, lessonIds)`: returns valid timestamps
  for the requested lessons.
- `completeLesson(courseId, lessonId, completedAt)`: records completion and
  writes a timestamp only if one does not already exist.

## Scope and limitations

This is device-local storage. It is not a login system, learner identity store,
cloud repository, or cross-device synchronization mechanism. Clearing app data
may remove the saved progress. The future Firebase adapter must be a separate
implementation behind a repository boundary and must use the authenticated UID
rather than a client-provided identity.
