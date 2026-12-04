import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_academy/core/academies/academy_hub_screen.dart';
import 'package:spa_academy/core/programming/programming_academy_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('programming academy opens a lesson and records a correct answer', (tester) async {
    await tester.view.setPhysicalSize(const Size(1000, 1800));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ProgrammingAcademyScreen()));
    await tester.pumpAndSettle();

    expect(find.text('أساسيات البرمجة'), findsOneWidget);
    expect(find.text('0 من 6 دروس مكتملة'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('programming-lesson-what-is-programming')));
    await tester.pumpAndSettle();

    expect(find.text('ما البرمجة؟'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('programming-option-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('check-programming-answer')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('programming-feedback')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('complete-programming-lesson')));
    await tester.pumpAndSettle();
    expect(find.text('1 من 6 دروس مكتملة'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('spa_academy_programming_completed'), ['what-is-programming']);
  });

  testWidgets('academy hub opens the programming learning path', (tester) async {
    await tester.view.setPhysicalSize(const Size(1000, 1800));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AcademyHubScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-academy-programming')));
    await tester.pumpAndSettle();

    expect(find.text('أكاديمية البرمجة'), findsOneWidget);
    expect(find.text('أساسيات البرمجة'), findsOneWidget);
  });
}
