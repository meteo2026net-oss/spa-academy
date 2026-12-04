import 'package:firebase_auth/firebase_auth.dart';

import 'auth_failure.dart';
import 'auth_repository.dart';
import 'auth_session.dart';

/// Firebase Authentication adapter for the provider-neutral auth boundary.
///
/// The host app must initialize Firebase with its own FlutterFire-generated
/// options before constructing this adapter. No project configuration or
/// credentials are embedded in this library.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({required FirebaseAuth firebaseAuth})
      : _auth = firebaseAuth;

  final FirebaseAuth _auth;

  @override
  Stream<AuthSession?> get authStateChanges =>
      _auth.authStateChanges().map((user) => user == null ? null : _toSession(user));

  @override
  Future<AuthSession> createAccount({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw const AuthFailure(AuthFailureCode.unknown);
      await user.updateDisplayName(displayName.trim());
      await user.sendEmailVerification();
      await user.reload();
      return _toSession(_auth.currentUser ?? user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(failureCodeFor(error.code));
    }
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw const AuthFailure(AuthFailureCode.unknown);
      return _toSession(user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(failureCodeFor(error.code));
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(failureCodeFor(error.code));
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(AuthFailureCode.invalidCredentials);
    }
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(failureCodeFor(error.code));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(failureCodeFor(error.code));
    }
  }

  AuthSession _toSession(User user) {
    final email = user.email;
    if (email == null || email.trim().isEmpty) {
      throw const AuthFailure(AuthFailureCode.unknown);
    }
    return AuthSession(
      uid: user.uid,
      email: email,
      emailVerified: user.emailVerified,
      displayName: user.displayName,
    );
  }

  /// Maps provider error codes to stable, localizable application failures.
  static AuthFailureCode failureCodeFor(String code) {
    return switch (code) {
      'invalid-credential' ||
      'invalid-email' ||
      'user-disabled' ||
      'user-not-found' ||
      'wrong-password' => AuthFailureCode.invalidCredentials,
      'email-already-in-use' => AuthFailureCode.emailAlreadyInUse,
      'weak-password' => AuthFailureCode.weakPassword,
      'network-request-failed' => AuthFailureCode.network,
      'too-many-requests' => AuthFailureCode.tooManyRequests,
      'requires-recent-login' => AuthFailureCode.requiresRecentLogin,
      'operation-not-allowed' => AuthFailureCode.operationNotAllowed,
      _ => AuthFailureCode.unknown,
    };
  }
}
