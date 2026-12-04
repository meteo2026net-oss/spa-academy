/// Provider-neutral authenticated session metadata.
///
/// This object deliberately excludes passwords, access tokens, refresh tokens,
/// and provider SDK objects. It describes identity state only; it does not
/// authorize access to protected resources.
class AuthSession {
  AuthSession({
    required this.uid,
    required this.email,
    required this.emailVerified,
    this.displayName,
  }) {
    if (uid.trim().isEmpty) {
      throw ArgumentError.value(uid, 'uid', 'An authenticated UID is required.');
    }
    if (email.trim().isEmpty || !_looksLikeEmail(email.trim())) {
      throw ArgumentError.value(email, 'email', 'A valid email address is required.');
    }
    if (displayName != null && displayName!.trim().isEmpty) {
      throw ArgumentError.value(displayName, 'displayName', 'Use null or a non-empty name.');
    }
  }

  final String uid;
  final String email;
  final bool emailVerified;
  final String? displayName;

  static bool _looksLikeEmail(String value) {
    final at = value.indexOf('@');
    return at > 0 &&
        at < value.length - 3 &&
        value.indexOf('.', at) > at + 1 &&
        !value.contains(' ');
  }

  @override
  bool operator ==(Object other) =>
      other is AuthSession &&
      other.uid == uid &&
      other.email == email &&
      other.emailVerified == emailVerified &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(uid, email, emailVerified, displayName);
}
