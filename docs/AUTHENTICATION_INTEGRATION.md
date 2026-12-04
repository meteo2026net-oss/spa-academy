# Authentication integration boundary

## Current milestone

The app now has a provider-neutral authentication domain boundary:

- `AuthSession` represents the authenticated UID, email verification state,
  and optional display name.
- `AuthFailure` provides stable failure categories for localized UI messages.
- `AuthRepository` defines account creation, sign-in, password reset,
  verification email, sign-out, and auth-state observation.
- Unit tests validate session metadata and its input constraints.

## Security requirements for a Firebase adapter

1. Firebase Authentication must be the source of the UID; never accept a UID
   supplied by a form as the authenticated identity.
2. Do not store passwords, ID tokens, refresh tokens, or provider exceptions in
   SharedPreferences, Firestore profile documents, analytics, or logs.
3. Require email verification before allowing account activation. A newly
   registered profile remains `student`/`pending` until a trusted workflow
   changes its status.
4. Map Firebase provider error codes to `AuthFailureCode`; do not expose raw
   exceptions to learners.
5. On sign-out, clear user-scoped in-memory state and prevent the previous
   learner's cached progress from appearing in the next session.
6. Keep staff-role assignment and account activation server-controlled.
7. Cover account creation, sign-in, sign-out, verification, password reset,
   disabled accounts, network failures, and cross-user data isolation with
   emulator/integration tests.

## Not connected yet

This contract does not authenticate users by itself. No Firebase SDK adapter,
sign-in/register screens, password reset UI, live project configuration,
email delivery, or cross-device auth session is activated. The owner must
connect a Firebase project and generate FlutterFire's public app configuration
for the exact Android/iOS application identifiers before the provider adapter
can be initialized.

Never commit Firebase service-account JSON, private signing keys, passwords,
API secrets, or Telegram/Google Drive tokens. Server-side integration secrets
belong in a trusted secret manager.
