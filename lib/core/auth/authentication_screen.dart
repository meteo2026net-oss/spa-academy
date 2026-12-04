import 'package:material_ui/material_ui.dart';

import 'auth_failure.dart';
import 'auth_repository.dart';
import 'auth_session.dart';

enum _AuthMode { signIn, register }

/// Arabic RTL sign-in and registration screen backed by an injected repository.
///
/// It can be tested with a fake repository and does not initialize Firebase.
/// A session is handed to the host only after its email is verified.
class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({
    required this.repository,
    required this.onAuthenticated,
    super.key,
  });

  final AuthRepository repository;
  final ValueChanged<AuthSession> onAuthenticated;

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;
  bool _busy = false;
  bool _verificationPending = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(value, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
      ));
  }

  Future<void> _submit() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final email = _emailController.text.trim();
      final session = _mode == _AuthMode.register
          ? await widget.repository.createAccount(
              email: email,
              password: _passwordController.text,
              displayName: _nameController.text.trim(),
            )
          : await widget.repository.signIn(
              email: email,
              password: _passwordController.text,
            );
      if (!mounted) return;
      if (!session.emailVerified) {
        setState(() => _verificationPending = true);
        _message('تم إنشاء الحساب. تحقق من بريدك الإلكتروني قبل متابعة التعلّم.');
      } else {
        widget.onAuthenticated(session);
      }
    } on AuthFailure catch (failure) {
      _message(_failureMessage(failure.code));
    } catch (_) {
      _message('تعذر إكمال العملية. حاول مجدداً لاحقاً.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendReset() async {
    final email = _emailController.text.trim();
    if (!_validEmail(email)) {
      _message('أدخل بريدك الإلكتروني أولاً.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.repository.sendPasswordReset(email: email);
      _message('إذا كان البريد مسجلاً، فستصلك تعليمات إعادة تعيين كلمة المرور.');
    } on AuthFailure catch (failure) {
      _message(_failureMessage(failure.code));
    } catch (_) {
      _message('تعذر إرسال الطلب. حاول مجدداً لاحقاً.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resendVerification() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.repository.sendEmailVerification();
      _message('تم إرسال رسالة تحقق جديدة إلى بريدك.');
    } on AuthFailure catch (failure) {
      _message(_failureMessage(failure.code));
    } catch (_) {
      _message('تعذر إرسال رسالة التحقق. حاول مجدداً لاحقاً.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static bool _validEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'أدخل البريد الإلكتروني';
    if (!_validEmail(value.trim())) return 'تحقق من صيغة البريد الإلكتروني';
    return null;
  }

  String _failureMessage(AuthFailureCode code) => switch (code) {
        AuthFailureCode.invalidCredentials => 'بيانات الدخول غير صحيحة.',
        AuthFailureCode.emailAlreadyInUse => 'هذا البريد مستخدم بالفعل.',
        AuthFailureCode.weakPassword => 'كلمة المرور لا تحقق متطلبات الأمان.',
        AuthFailureCode.emailNotVerified => 'يرجى التحقق من بريدك الإلكتروني.',
        AuthFailureCode.network => 'تحقق من اتصال الإنترنت وحاول مجدداً.',
        AuthFailureCode.tooManyRequests => 'محاولات كثيرة. انتظر قليلاً ثم أعد المحاولة.',
        AuthFailureCode.requiresRecentLogin => 'سجّل الدخول مجدداً ثم أعد المحاولة.',
        AuthFailureCode.operationNotAllowed => 'طريقة الدخول غير مفعّلة حالياً.',
        AuthFailureCode.unknown => 'حدث خطأ غير متوقع. حاول مجدداً.',
      };

  @override
  Widget build(BuildContext context) {
    final registering = _mode == _AuthMode.register;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حساب SPA Academy')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.school_rounded, size: 54, color: Color(0xFF3978F6)),
                      const SizedBox(height: 14),
                      Text(
                        registering ? 'أنشئ حسابك وابدأ التعلّم' : 'مرحباً بعودتك',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        registering ? 'أنشئ حساب طالب جديداً في الأكاديمية' : 'سجّل الدخول لمتابعة دوراتك',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 26),
                      if (registering) ...[
                        TextFormField(
                          key: const ValueKey('auth-name'),
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(labelText: 'الاسم الظاهر', border: OutlineInputBorder()),
                          validator: (value) => value == null || value.trim().isEmpty ? 'أدخل اسمك' : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        key: const ValueKey('auth-email'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: const InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
                        validator: _emailValidator,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const ValueKey('auth-password'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'كلمة المرور',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'أدخل كلمة المرور';
                          if (registering && value.length < 8) return 'استخدم 8 أحرف على الأقل';
                          return null;
                        },
                      ),
                      if (!registering)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _busy ? null : _sendReset,
                            child: const Text('نسيت كلمة المرور؟'),
                          ),
                        ),
                      const SizedBox(height: 12),
                      FilledButton(
                        key: const ValueKey('auth-submit'),
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(registering ? 'إنشاء الحساب' : 'تسجيل الدخول'),
                      ),
                      if (_verificationPending) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          key: const ValueKey('resend-verification'),
                          onPressed: _busy ? null : _resendVerification,
                          child: const Text('إعادة إرسال رسالة التحقق'),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                  _mode = registering ? _AuthMode.signIn : _AuthMode.register;
                                  _verificationPending = false;
                                }),
                        child: Text(registering ? 'لديك حساب؟ سجّل الدخول' : 'ليس لديك حساب؟ أنشئ حساباً'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
