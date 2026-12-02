import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/main.dart';

void main() {
  testWidgets('renders SPA Academy mobile dashboard', (tester) async {
    await tester.pumpWidget(const SpaAcademyApp());
    expect(find.text('SPA Academy'), findsOneWidget);
    expect(find.text('أهلاً بعودتك 👋'), findsOneWidget);
    expect(find.text('تابع تعلّمك'), findsOneWidget);
    expect(find.text('اللغة الإنجليزية'), findsOneWidget);
  });

  testWidgets('bottom navigation opens explore and profile', (tester) async {
    await tester.pumpWidget(const SpaAcademyApp());
    await tester.tap(find.text('التعلّم').last);
    await tester.pumpAndSettle();
    expect(find.text('المهارات الشخصية'), findsOneWidget);
    await tester.tap(find.text('حسابي').last);
    await tester.pumpAndSettle();
    expect(find.text('إنجازاتي'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
