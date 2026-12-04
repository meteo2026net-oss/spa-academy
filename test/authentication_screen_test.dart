import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spa_academy/core/auth/auth_failure.dart';
import 'package:spa_academy/core/auth/auth_repository.dart';
import 'package:spa_academy/core/auth/auth_session.dart';
import 'package:spa_academy/core/auth/authentication_screen.dart';

class _FakeAuthRepository implements AuthRepository {
  AuthSession session = AuthSession(
    uid: 'student-1',
    email: 'student@example.com',
    emailVerified: true,
  );
  AuthFailureCode? failure;
  String? createdEmail;
  String? resetEmail;
  int verificationRequests = 0;

  @override
  Stream<AuthSession?> get authStateChanges => Stream.value(null);

  @override
  Future<AuthSession> createAccount({
    required String email,
    required String password,
    required String displayName,
  }) async {
    createdEmail = email;
    if (failure != null) throw AuthFailure(failure!);
    return session;
  }

  @override
  Future<AuthSession> signIn({required String email, required String password}) async {
    if (failure != null) throw AuthFailure(failure!);
    return session;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    resetEmail = email;
    if (failure != null) throw AuthFailure(failure!);
  }

  @override
  Future<void> sendEmailVerification() async {
    verificationRequests++;
    if (failure != null) throw AuthFailure(failure!);
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign-in validates fields and returns a verified session', (tester) async {
    final repository = _FakeAuthRepository();
    AuthSession? authenticated;
    await tester.pumpWidget(MaterialApp(
      home: AuthenticationScreen(
        repository: repository,
        onAuthenticated: (session) => authenticated = session,
      ),
    ));

    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('أدخل البريد الإلكتروني'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('auth-email')), 'student@example.com');
    await tester.enterText(find.byKey(const ValueKey('auth-password')), 'secret123');
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pumpAndSettle();
    expect(authenticated?.uid, 'student-1');
  });

  testWidgets('registration asks for email verification before continuing', (tester) async {
    final repository = _FakeAuthRepository()
      ..session = AuthSession(uid: 'new-student', email: 'new@example.com', emailVerified: false);
    AuthSession? authenticated;
    await tester.pumpWidget(MaterialApp(
      home: AuthenticationScreen(
        repository: repository,
        onAuthenticated: (session) => authenticated = session,
      ),
    ));

    await tester.tap(find.text('ليس لديك حساب؟ أنشئ حساباً'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('auth-name')), 'طالب جديد');
    await tester.enterText(find.byKey(const ValueKey('auth-email')), 'new@example.com');
    await tester.enterText(find.byKey(const ValueKey('auth-password')), 'strongPass123');
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pumpAndSettle();

    expect(repository.createdEmail, 'new@example.com');
    expect(authenticated, isNull);
    expect(find.byKey(const ValueKey('resend-verification')), findsOneWidget);
  });

  testWidgets('maps provider failures to localized safe messages', (tester) async {
    final repository = _FakeAuthRepository()..failure = AuthFailureCode.network;
    await tester.pumpWidget(MaterialApp(
      home: AuthenticationScreen(repository: repository, onAuthenticated: (_) {}),
    ));
    await tester.enterText(find.byKey(const ValueKey('auth-email')), 'student@example.com');
    await tester.enterText(find.byKey(const ValueKey('auth-password')), 'secret123');
    await tester.tap(find.byKey(const ValueKey('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('تحقق من اتصال الإنترنت وحاول مجدداً.'), findsOneWidget);
  });

  testWidgets('password reset uses the entered email', (tester) async {
    final repository = _FakeAuthRepository();
    await tester.pumpWidget(MaterialApp(
      home: AuthenticationScreen(repository: repository, onAuthenticated: (_) {}),
    ));
    await tester.enterText(find.byKey(const ValueKey('auth-email')), 'student@example.com');
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    expect(repository.resetEmail, 'student@example.com');
  });
}
