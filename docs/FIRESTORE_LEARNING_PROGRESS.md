# Firestore learning progress adapter

## Behavior

- Reads and writes only `/users/{authenticatedUid}/progress/{courseId}`.
- The repository obtains the UID from the current Firebase Auth session; a caller-supplied UID must match it exactly.
- Saves run in a Firestore transaction and merge the incoming snapshot with the stored snapshot, preserving completed lesson IDs and the earliest recorded completion timestamp.
- The provider-neutral `LearningProgressRecord` remains the serialization and validation contract.

## Security boundary

The client-side UID check is defense in depth, not authorization. Deploy and test the repository's Firestore Rules before enabling this adapter. Rules must continue to bind the path UID to `request.auth.uid`, validate the schema, and reject deletion or cross-user access. Never trust a UID supplied by a UI form or remote payload.

## Initialization and rollout

The host app must initialize Firebase with owner-generated FlutterFire options before constructing this repository. No Firebase project ID or app configuration is embedded here. The current app entry point still uses device-local `LocalLearningProgressStore`; this adapter is not wired into the dashboard or lesson screens and does not yet provide automatic background synchronization.

## Verification

Flutter CI validates dependency resolution, compilation, static analysis, and existing tests. Firebase Emulator tests validate the owner-scoped progress rules. A live cross-device sync claim requires a configured Firebase project, emulator/integration coverage for this adapter, migration behavior, and real-device testing.
