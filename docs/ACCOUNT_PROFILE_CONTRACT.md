# Account profile contract

The Flutter client now has a provider-neutral account profile model at
`lib/core/account/account_profile.dart`.

## Profile fields

- `uid`: stable identifier issued by the authentication provider.
- `displayName` and `email`: profile presentation/contact fields.
- `role`: student, instructor, branch manager, administrator, or content manager.
- `status`: pending, active, suspended, or closed.
- `createdAt` and `updatedAt`: UTC-compatible timestamps.
- `schemaVersion`: currently version 1.

The model validates required values, supported enum values, email shape, schema
version, and timestamp ordering. Serialization intentionally contains no
password, token, or other authentication secret.

## Security boundary — important

This is **not authentication and not authorization**. A client can modify
local data or forge a profile map. Never grant access to staff screens, student
records, billing, content publication, or administrative operations based only
on this model or a role string stored in Firestore.

When Firebase is connected:

1. Authentication must establish the UID through Firebase Auth.
2. The server must derive the caller UID from the verified Firebase token.
3. Staff roles must be assigned only by a trusted administrative workflow and
   protected custom claims or server-controlled records.
4. Firestore Rules and Cloud Functions must independently enforce ownership,
   role, account status, and operation-specific permissions.
5. Clients must not be allowed to promote their own role or reactivate a
   suspended account.
6. Rule tests must cover anonymous access, cross-user access, student access
   to staff operations, and suspended/closed accounts.

## Current implementation boundary

This is a tested data contract only. No Firebase Auth provider, account
creation flow, password reset, email verification, Firestore profile
repository, staff-role administration, or production authorization policy is
activated yet. Those require the actual owner Firebase project and emulator
verification. Do not place passwords, private keys, service-account files, or
provider tokens in this repository or in chat.
