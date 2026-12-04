import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/auth/auth_failure.dart';
import 'package:spa_academy/core/auth/firebase_auth_repository.dart';

void main() {
  group('FirebaseAuthRepository.failureCodeFor', () {
    test('maps invalid credential variants to one safe category', () {
      for (final code in [
        'invalid-credential',
        'invalid-email',
        'user-disabled',
        'user-not-found',
        'wrong-password',
      ]) {
        expect(
          FirebaseAuthRepository.failureCodeFor(code),
          AuthFailureCode.invalidCredentials,
        );
      }
    });

    test('maps account and password policy errors', () {
      expect(
        FirebaseAuthRepository.failureCodeFor('email-already-in-use'),
        AuthFailureCode.emailAlreadyInUse,
      );
      expect(
        FirebaseAuthRepository.failureCodeFor('weak-password'),
        AuthFailureCode.weakPassword,
      );
      expect(
        FirebaseAuthRepository.failureCodeFor('operation-not-allowed'),
        AuthFailureCode.operationNotAllowed,
      );
    });

    test('maps transient and security-sensitive provider errors', () {
      expect(
        FirebaseAuthRepository.failureCodeFor('network-request-failed'),
        AuthFailureCode.network,
      );
      expect(
        FirebaseAuthRepository.failureCodeFor('too-many-requests'),
        AuthFailureCode.tooManyRequests,
      );
      expect(
        FirebaseAuthRepository.failureCodeFor('requires-recent-login'),
        AuthFailureCode.requiresRecentLogin,
      );
    });

    test('does not expose unknown provider error text', () {
      expect(
        FirebaseAuthRepository.failureCodeFor('some-private-provider-detail'),
        AuthFailureCode.unknown,
      );
    });
  });
}
