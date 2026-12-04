# Firebase Security Rules Emulator Tests

## Purpose

The Emulator Suite verifies the repository's current least-privilege baseline.
Firestore allows a signed-in learner to read and update only their own course
progress under `users/{uid}/progress/{courseId}`. Profile documents, staff roles,
content, and all other Firestore collections remain closed. Firebase Storage
remains deny-all until upload ownership, file constraints, and staff workflows
are implemented and tested.

## Learning progress policy

- Requests must be authenticated and the path UID must equal the verified
  Firebase Authentication UID.
- The document's `userId` and `courseId` must match the path.
- Only the documented schema-v1 fields are accepted.
- Completed lesson IDs are bounded and cannot contain an empty ID.
- Completion updates are monotonic: a client cannot remove previously
  completed lesson IDs.
- Learners cannot delete progress records.
- This policy does not grant access to profiles, course content, staff actions,
  or media.

## Run locally

Requirements: Node.js 22, Java 17, and the Firebase CLI dependencies below.

```bash
npm install --no-save --no-audit --no-fund firebase@11.10.0 @firebase/rules-unit-testing@4.0.1 firebase-tools@14.12.0
npx firebase emulators:exec --project demo-spa-academy --only firestore,storage "node --test test/firebase-rules/*.test.mjs"
```

The emulator uses the checked-in `firebase.json`, `firestore.rules`, and
`storage.rules`. Tests seed fixtures with rules disabled, then exercise normal
authenticated and unauthenticated client operations.

## CI

The GitHub Actions workflow `.github/workflows/firebase-rules-emulator.yml`
runs when Firebase configuration, rules, or these tests change, and can also be
started manually.

## Security boundary

These rules are a narrowly scoped first policy, not complete production
authorization. Account creation, profile writes, course enrollment, staff
roles, curriculum publishing, storage uploads, and audit logging remain
closed. Add positive and negative tests for each role, resource owner, account
state, and operation before enabling each capability. Never treat client-side
capability checks as server authorization.
