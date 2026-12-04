# Learning progress synchronization contract

LearningProgressRecord is the provider-neutral data contract for moving course completion state between the current device and a future authenticated backend.

## Document shape

A record is scoped to one authenticated learner and one course:

| Field | Meaning |
|---|---|
| schemaVersion | Explicit contract version; currently 1 |
| userId | Owner identity; the backend must compare it with the authenticated UID |
| courseId | Stable course identifier |
| completedLessonIds | Unique completed lesson identifiers |
| completedAt | Optional ISO-8601 UTC timestamp per completed lesson |
| updatedAt | Latest snapshot update time |

The model intentionally has no Firebase SDK dependency. Its map representation can be adapted to Firestore without coupling domain tests to Firebase initialization.

## Offline merge behavior

- Completion is monotonic in this first version: merging snapshots unions completed lesson IDs.
- Existing completion dates are retained; if both snapshots contain a date, the earliest date wins.
- updatedAt becomes the later snapshot update time.
- Records for different users or courses cannot be merged.
- The model does not implement un-complete/reset semantics. If product requirements later include resets, they need an explicit versioned event/tombstone policy rather than silently deleting IDs.

## Security boundary

This is a serialization and merge contract, not a Firebase repository and not an authorization mechanism. The eventual Firestore adapter must use the authenticated UID, reject client attempts to write another user's path, validate course enrollment and allowed fields, and be covered by Firebase Emulator rules tests. Never trust a client-supplied userId merely because this model validates it.

## Current status

The Flutter app still stores progress locally with SharedPreferences. This contract is ready for unit testing and later adapter work, but no Firebase project is connected and no cross-device synchronization is active.
