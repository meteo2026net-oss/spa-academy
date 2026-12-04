import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/auth/auth_session.dart';

void main() {
  group('AuthSession', () {
    test('accepts verified identity metadata without credential fields', () {
      final session = AuthSession(
        uid: 'uid-123',
        email: 'learner@example.com',
        emailVerified: true,
        displayName: 'Learner',
      );

      expect(session.uid, 'uid-123');
      expect(session.emailVerified, isTrue);
      expect(session.displayName, 'Learner');
    });

    test('allows a missing optional display name', () {
      final session = AuthSession(
        uid: 'uid-123',
        email: 'learner@example.com',
        emailVerified: false,
      );

      expect(session.displayName, isNull);
    });

    test('rejects an empty UID', () {
      expect(
        () => AuthSession(
          uid: ' ',
          email: 'learner@example.com',
          emailVerified: false,
        ),
        throwsArgumentError,
      );
    });

    test('rejects malformed email addresses', () {
      expect(
        () => AuthSession(
          uid: 'uid-123',
          email: 'not-an-email',
          emailVerified: false,
        ),
        throwsArgumentError,
      );
    });

    test('rejects an empty supplied display name', () {
      expect(
        () => AuthSession(
          uid: 'uid-123',
          email: 'learner@example.com',
          emailVerified: false,
          displayName: ' ',
        ),
        throwsArgumentError,
      );
    });

    test('supports value equality', () {
      final first = AuthSession(
        uid: 'uid-123',
        email: 'learner@example.com',
        emailVerified: true,
        displayName: 'Learner',
      );
      final second = AuthSession(
        uid: 'uid-123',
        email: 'learner@example.com',
        emailVerified: true,
        displayName: 'Learner',
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });
  });
}
