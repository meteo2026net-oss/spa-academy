import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_academy/core/accounting/accounting_academy_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('accounting path checks an answer and persists lesson completion', (tester) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AccountingAcademyScreen()));
    await tester.pumpAndSettle();

    expect(find.text('أساسيات المحاسبة المالية'), findsOneWidget);
    expect(find.text('0 من 5 دروس مكتملة'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('accounting-lesson-accounting-purpose')));
    await tester.pumpAndSettle();
    expect(find.text('ما المحاسبة؟'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('accounting-option-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('check-accounting-answer')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('accounting-feedback')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('complete-accounting-lesson')));
    await tester.pumpAndSettle();
    expect(find.text('1 من 5 دروس مكتملة'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('spa_academy_accounting_completed'), ['accounting-purpose']);
  });
}
