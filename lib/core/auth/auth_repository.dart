import 'auth_session.dart';

/// Boundary between the app and an authentication provider.
///
/// Implementations may use Firebase Auth or a test fake. Passwords are passed
/// only to the provider at call time and must never be persisted or logged.
abstract interface class AuthRepository {
  /// Emits the current signed-in session, or null when signed out.
  Stream<AuthSession?> get authStateChanges;

  Future<AuthSession> createAccount({
    required String email,
    required String password,
    required String displayName,
  });

  Future<AuthSession> signIn({
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset({required String email});

  Future<void> sendEmailVerification();

  Future<void> signOut();
}
