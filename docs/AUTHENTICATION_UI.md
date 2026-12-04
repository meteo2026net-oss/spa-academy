# Authentication UI

## Included

- Arabic RTL sign-in and student registration form.
- Email and password validation, with a minimum of eight characters on registration.
- Password visibility toggle and password reset request.
- Localized safe messages mapped from provider-neutral `AuthFailureCode`.
- Email-verification gate: unverified sessions are not passed to the host application's authenticated callback; a resend-verification action is offered.
- Repository injection so widget tests can use a fake provider.

## Integration boundary

The screen requires an `AuthRepository` instance from its host. It does not initialize Firebase or decide whether a user is authorized for protected data. The host must initialize Firebase, inject `FirebaseAuthRepository`, refresh verification state after the user returns from email, and enforce profile status/role checks with trusted backend rules.

No authentication screen is wired into the app's initial route until a Firebase project configuration is available and the end-to-end startup flow can be verified.
