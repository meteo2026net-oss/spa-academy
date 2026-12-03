// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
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
  testWidgets('course search filters results and can be cleared', (tester) async {
    await tester.pumpWidget(const SpaAcademyApp());
    await tester.tap(find.byKey(const ValueKey('open-search')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('course-search')), 'قواعد اللغة');
    await tester.pumpAndSettle();

    expect(find.text('قواعد اللغة'), findsWidgets);
    expect(find.text('اللغة الإنجليزية'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('clear-search')));
    await tester.pumpAndSettle();
    expect(find.text('اللغة الإنجليزية'), findsOneWidget);
  });

  testWidgets('course opens real lesson content and completes a lesson', (tester) async {
    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -320));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('open-course-0')));
    await tester.tap(find.byKey(const ValueKey('open-course-0')));
    await tester.pumpAndSettle();

    expect(find.text('محتوى الدورة'), findsOneWidget);
    expect(find.text('التحية والتعريف بالنفس'), findsOneWidget);

    await tester.tap(find.text('التحية والتعريف بالنفس'));
    await tester.pumpAndSettle();
    expect(find.text('ماذا ستتعلم؟'), findsOneWidget);
    expect(find.text('اختبر فهمك'), findsOneWidget);

    final lessonList = find.byType(ListView).last;
    final wrongOption = find.byType(RadioListTile<int>).at(1);
    await tester.dragUntilVisible(wrongOption, lessonList, const Offset(0, -260));
    await tester.tap(wrongOption);
    await tester.pumpAndSettle();
    final checkAnswer = find.text('تحقق من الإجابة');
    await tester.dragUntilVisible(checkAnswer, lessonList, const Offset(0, -260));
    await tester.tap(checkAnswer);
    await tester.pumpAndSettle();
    expect(find.textContaining('ليست الإجابة الصحيحة'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    final rightOption = find.text('My name is Sara.');
    await tester.dragUntilVisible(rightOption, lessonList, const Offset(0, -260));
    await tester.tap(rightOption);
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(checkAnswer, lessonList, const Offset(0, -260));
    await tester.tap(checkAnswer);
    await tester.pumpAndSettle();
    expect(find.textContaining('إجابة صحيحة!'), findsOneWidget);

    final completeLesson = find.text('إكمال الدرس');
    await tester.dragUntilVisible(completeLesson, lessonList, const Offset(0, -260));
    await tester.tap(completeLesson);
    await tester.pumpAndSettle();
    expect(find.text('1 من 8 درس مكتمل'), findsOneWidget);
  });

}
