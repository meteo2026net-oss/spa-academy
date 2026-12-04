# Secure video delivery and support-team integrations

## Product goal

Authorized academy staff can upload a lesson video once and request delivery to one or more configured destinations:
- Private Firebase Storage as the canonical source.
- Google Drive, in an academy-owned Shared Drive or folder.
- Telegram, through an academy-owned bot to a configured private channel/group.

This is a design and implementation contract, not a claim that any provider is connected today.

## Identity and permissions

1. Staff sign in through Firebase Authentication.
2. A trusted administrator provisions staff access; clients cannot grant themselves roles.
3. Cloud Functions verify the Firebase ID token and enforce server-side custom claims / academy membership.
4. Suggested roles: `owner`, `content_manager`, `support_agent`, `instructor`, `student`.
5. Only `owner` and explicitly authorized `content_manager` accounts may configure destinations. `support_agent` may upload or retry a delivery only when granted the matching academy permission.
6. Record actor UID, academy ID, source object, destination, status, timestamps, and provider response identifiers in an append-only audit event stream. Never store access tokens in audit records.

## Upload and delivery flow

1. Flutter requests an upload session from an authenticated callable/HTTP Cloud Function.
2. The function validates role, academy membership, declared MIME type, file size, and quota; it creates a random object path under a private Storage prefix.
3. Flutter uploads directly to Firebase Storage using a short-lived, scoped upload authorization flow. Storage rules must independently enforce ownership, path, and size constraints.
4. A Storage finalize event creates a delivery job in Firestore/Cloud Tasks. The source remains private.
5. A worker streams or downloads the source in bounded chunks and sends it to the selected provider. It must not expose a public Storage URL.
6. Persist per-destination state: `queued`, `processing`, `succeeded`, `retryable_failure`, or `permanent_failure`. Use idempotency keys so retries do not create duplicate posts/files.
7. Show staff a job history with safe error messages and a retry action protected by the same server-side authorization.
8. Keep retention, deletion, and provider-side cleanup policies explicit. Deleting a source must not silently imply deletion from external destinations.

## Google Drive

- Prefer OAuth authorization by the academy owner for a dedicated Google Workspace account / Shared Drive.
- Request the narrowest Drive scope that supports the selected destination. Do not ask support agents to paste refresh tokens into the app.
- Store refresh tokens in Google Secret Manager or the platform's managed secret store; encrypt and restrict access to the delivery worker service account.
- Use resumable uploads for large videos, validate the destination folder/Shared Drive, and persist the Drive file ID plus webViewLink only if staff access policy allows it.
- Handle revoked consent, quota errors, rate limits, and insufficient Shared Drive permissions without retry loops.
- A service account may be used only where the destination is explicitly shared with it and Workspace policy permits it; do not assume it can access a user's personal Drive.

## Telegram

- Create an academy-owned bot and add it to a private channel/group with only the permissions required to post.
- Keep the bot token only in server-side secret management. Never place it in Flutter, Remote Config, Firestore client-readable documents, GitHub, logs, or chat.
- Configure an explicit destination chat/channel ID through an owner-only server action.
- Check Telegram's current Bot API size limits and hosting/runtime limits before selecting direct upload. For larger videos, use a documented alternative delivery path rather than silently failing.
- Store Telegram message identifiers and delivery state, not the bot token. Do not publish lesson videos to public channels by default.

## Safety, privacy, and operational controls

- Verify that the academy has rights to upload and distribute each video to each selected destination.
- Enforce file size, duration, MIME sniffing, malware scanning where available, quota, and rate limits.
- Do not trust filename extensions or client-supplied MIME values.
- Use least-privilege service identities, secret rotation, restricted logs, and an auditable staff permission workflow.
- Avoid logging signed URLs, OAuth tokens, bot tokens, or raw provider error payloads that may contain secrets.
- Add Emulator Suite tests for authorization and Storage rules, plus integration tests using non-production Drive and Telegram destinations.
- Provide cancellation, bounded retries with backoff, dead-letter handling, and operator-visible job status.

## Required implementation order

1. Connect the owner-selected Firebase project and configure FlutterFire.
2. Implement Firebase Authentication and trusted staff provisioning/custom claims.
3. Deploy and test Firestore/Storage rules and App Check.
4. Implement private upload sessions, delivery job schema, and audit events.
5. Connect Google Drive OAuth and verify Shared Drive permissions.
6. Connect Telegram bot secret and private destination.
7. Add the Flutter staff upload/delivery screen and end-to-end tests.
8. Validate quotas, privacy disclosures, retention, and production monitoring.

## Not yet implemented

At the current project stage, no Firebase project is connected to the Flutter app, no staff authentication or server-side role authorization is active, and no Drive OAuth or Telegram bot destination is configured. This document must not be interpreted as a working integration.
