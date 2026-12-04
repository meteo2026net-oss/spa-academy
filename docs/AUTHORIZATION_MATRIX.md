# SPA Academy — account authorization matrix

**Status:** Client capability contract implemented; server authorization remains a release gate.

## Roles and client capabilities

The table describes which controls the Flutter client may expose for an active account. It does **not** grant server access.

| Capability | Student | Instructor | Branch manager | Content manager | Administrator |
|---|:---:|:---:|:---:|:---:|:---:|
| View published learning content | ✓ | ✓ | ✓ | ✓ | ✓ |
| Manage own learning progress | ✓ | ✓ | ✓ | ✓ | ✓ |
| Edit own profile | ✓ | ✓ | ✓ | ✓ | ✓ |
| Create lesson drafts | — | ✓ | — | ✓ | ✓ |
| Review lesson drafts | — | — | — | ✓ | ✓ |
| Publish approved lessons | — | — | — | — | ✓ |
| Manage branch members | — | — | ✓ | — | ✓ |
| Manage accounts | — | — | — | — | ✓ |
| View security audit log | — | — | — | — | ✓ |
| Manage external integrations | — | — | — | — | ✓ |

Pending, suspended, and closed accounts receive no client capabilities, regardless of their stored role.

## Important enforcement rules

1. The role stored in a client-writable profile document is never trusted for authorization.
2. A trusted administrative workflow must assign privileged roles. Users cannot promote themselves by editing profile data.
3. Firestore rules and Cloud Functions must derive the caller identity from Firebase Authentication and verify trusted custom claims or a server-controlled role record.
4. Every branch-scoped operation must verify that the requested branch belongs to the caller's authorized scope.
5. Every learner-progress operation must bind the record UID to the authenticated UID.
6. Content review and publication must be separate operations. Only an authorized trusted workflow may transition approved content to published.
7. Audit events for role changes, reviews, publication, account suspension, and external delivery must be append-only from the client's perspective.
8. All rules and callable/HTTP functions require emulator tests, including cross-user and cross-branch denial cases.

## Implementation boundary

The file lib/core/account/account_capabilities.dart provides client-side visibility hints only. A modified client can bypass any UI condition. Do not connect these capabilities directly to security-sensitive data access until the matching server policy is implemented and tested.

The current repository's Firestore and Storage rules intentionally deny all client access. Keep that deny-all baseline until collection-specific policies and emulator coverage are ready.

## Release checklist

- [ ] Firebase Authentication is configured for the real project.
- [ ] Trusted role assignment and revocation are implemented.
- [ ] Firestore rules enforce UID ownership, role, account status, and branch/course scope.
- [ ] Storage rules enforce private paths, ownership, file size, and content type.
- [ ] Cloud Functions enforce privileged review, publishing, account, and integration workflows.
- [ ] Emulator tests cover allowed and denied cases for every role.
- [ ] Audit events are protected from client modification.
- [ ] App Check is configured and verified for supported platforms.
