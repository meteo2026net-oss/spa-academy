import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_academy/core/academies/academy_hub_screen.dart';
import 'package:spa_academy/core/ai/ai_academy_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AI academy checks an answer and persists lesson completion', (tester) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AiAcademyScreen()));
    await tester.pumpAndSettle();

    expect(find.text('اكتشف أساسيات الذكاء الاصطناعي'), findsOneWidget);
    expect(find.text('0 من 6 دروس مكتملة'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ai-lesson-ai-introduction')));
    await tester.pumpAndSettle();
    expect(find.text('ما الذكاء الاصطناعي؟'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ai-option-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('check-ai-answer')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-feedback')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('complete-ai-lesson')));
    await tester.pumpAndSettle();
    expect(find.text('1 من 6 دروس مكتملة'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('spa_academy_ai_completed'), ['ai-introduction']);
  });

  testWidgets('ignores unknown saved lesson IDs when restoring progress', (tester) async {
    SharedPreferences.setMockInitialValues({
      'spa_academy_ai_completed': ['ai-introduction', 'unknown-lesson'],
    });

    await tester.pumpWidget(const MaterialApp(home: AiAcademyScreen()));
    await tester.pumpAndSettle();

    expect(find.text('1 من 6 دروس مكتملة'), findsOneWidget);
  });

  testWidgets('academy hub opens the AI learning path', (tester) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AcademyHubScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-academy-artificial-intelligence')));
    await tester.pumpAndSettle();

    expect(find.text('أكاديمية الذكاء الاصطناعي'), findsOneWidget);
    expect(find.text('اكتشف أساسيات الذكاء الاصطناعي'), findsOneWidget);
  });
}
