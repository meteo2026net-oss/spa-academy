# Firebase Emulator workflow

This repository now has a Firebase CLI configuration that points only to the checked-in restrictive starter rules:

- Firestore: `firestore.rules`
- Cloud Storage: `storage.rules`
- Auth emulator: `localhost:9099`
- Firestore emulator: `localhost:8080`
- Storage emulator: `localhost:9199`
- Emulator UI: `localhost:4000`

## Prerequisites

Install the Firebase CLI and Java runtime supported by the current Firebase Emulator Suite. From the repository root:

```sh
firebase --version
firebase emulators:start --only auth,firestore,storage
```

The configured Firestore and Storage rules currently deny all client access. This is intentional. Starting the emulators verifies the CLI configuration and rule-file loading; it does not establish that the future product authorization policy is complete.

## Before enabling client data access

1. Define the exact Firestore collections and Storage object paths.
2. Implement least-privilege rules for each collection/path.
3. Use Firebase Authentication identity from `request.auth.uid`; never trust a user ID supplied only in request data.
4. Keep privileged role assignment and content publication in trusted server-side workflows.
5. Add automated Emulator Suite tests for each allowed and denied operation, including cross-user and cross-branch access.
6. Run the tests against the same rule files configured in `firebase.json`.
7. Review emulator output and rule coverage before deploying rules to the owner's real Firebase project.

## Safety

- Do not replace the deny-all rules with permissive development rules.
- Do not deploy rules to production until the collection/path policy and negative test cases are reviewed.
- Do not commit service-account keys, OAuth refresh tokens, Telegram bot tokens, or other private credentials.
- Use a non-production Firebase project for emulator-adjacent integration testing.
- This configuration does not create a Firebase project, register mobile apps, generate `lib/firebase_options.dart`, or connect the Flutter client to Firebase.
