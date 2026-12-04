# Firebase Security Rules Emulator Tests

## Purpose

The repository starts with deny-all Firestore and Storage rules. This test suite
locks that security baseline in place: authenticated learners must not gain
access merely because they are signed in, and unauthenticated clients must not
write data.

## Run locally

Requirements: Node.js 22, Java 17, and the Firebase CLI dependencies below.

```bash
npm install --no-save --no-audit --no-fund firebase@11.10.0 @firebase/rules-unit-testing@4.0.1 firebase-tools@14.12.0
npx firebase emulators:exec --project demo-spa-academy --only firestore,storage "node --test test/firebase-rules/*.test.mjs"
```

The emulator uses the checked-in `firebase.json`, `firestore.rules`, and
`storage.rules`. The tests seed fixture data with rules disabled, then verify
that normal authenticated and unauthenticated client operations are rejected.

## CI

The GitHub Actions workflow `.github/workflows/firebase-rules-emulator.yml`
runs when Firebase configuration, rules, or these tests change, and can also be
started manually.

## Security boundary

These tests validate the current deny-all baseline; they do not implement
learner, instructor, branch-manager, or administrator access. When collection-
specific access is introduced, add positive and negative tests for each role,
resource owner, account state, and operation before changing the rules. Never
treat client-side capability checks as server authorization.
