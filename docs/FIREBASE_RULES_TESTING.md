# Firebase Security Rules Emulator Tests

## Purpose

The Emulator Suite verifies the repository's least-privilege Firestore and Storage policies.
A signed-in learner can read and update only their own course progress and profile.
Profile self-registration requires a verified Firebase Auth email and fixes the initial
role/status to `student`/`pending`. After creation, the learner can edit only
`displayName` and `updatedAt`; they cannot promote themselves, activate a pending
account, change their UID/email, or delete the profile.

## Learning progress policy

- Requests must be authenticated and the path UID must equal the verified Firebase UID.
- The document's `userId` and `courseId` must match the path.
- Only the documented schema-v1 fields are accepted.
- Completed lesson IDs are bounded and cannot contain an empty ID.
- Completion updates are monotonic: a client cannot remove previously completed lesson IDs.
- Learners cannot delete progress records.

## Profile policy

- A profile is readable only by its owner.
- Creation requires an authenticated, email-verified identity whose token email matches the profile email.
- Initial role is always `student`; initial status is always `pending`.
- Updates may change only `displayName` and `updatedAt`.
- Role, status, email, UID, schema version, and creation time are immutable to the client.
- Deletion is denied. Privileged role/status changes require trusted server administration.

## Still denied

Staff management, course enrollment, curriculum publishing, content/media access,
and all Firebase Storage reads/writes remain denied until their own least-privilege
policies and emulator tests are implemented. Client capability flags are not server authorization.

## Run locally

Requirements: Node.js 22, Java 17, and the Firebase CLI dependencies below.

```bash
npm install --no-save --no-audit --no-fund firebase@11.10.0 @firebase/rules-unit-testing@4.0.1 firebase-tools@14.12.0
npx firebase emulators:exec --project demo-spa-academy --only firestore,storage "node --test test/firebase-rules/*.test.mjs"
```

The emulator uses checked-in `firebase.json`, `firestore.rules`, and `storage.rules`.
Tests seed fixtures with rules disabled, then exercise authenticated and unauthenticated operations.

## CI

The `.github/workflows/firebase-rules-emulator.yml` workflow runs when Firebase
configuration, rules, or these tests change, and can also be started manually.


## Published learning content access

The canonical read-only client paths are:

- `/courses/{courseId}`
- `/courses/{courseId}/lessons/{lessonId}`

A client can read a course only when its status is `published` and the caller has a verified email plus an existing profile whose status is `active` and whose email matches the Auth token. A lesson additionally requires its parent course to be published and its own status to be `published`.

Course list queries must constrain `status == 'published'`; Firestore rules are not filters. Clients cannot create, update, or delete course or lesson content. Trusted server-side publishing is not implemented by these rules and remains a separate backend workflow. The profile's transition from `pending` to `active` must be performed through a trusted administrative process, never by the learner.
