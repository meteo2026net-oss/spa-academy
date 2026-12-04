/// Stable, provider-neutral authentication failure categories.
///
/// UI code should map these codes to localized messages and must not display
/// raw provider exceptions, request payloads, or credential values.
enum AuthFailureCode {
  invalidCredentials,
  emailAlreadyInUse,
  weakPassword,
  emailNotVerified,
  network,
  tooManyRequests,
  requiresRecentLogin,
  operationNotAllowed,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final AuthFailureCode code;

  @override
  String toString() => 'AuthFailure(${code.name})';
}
