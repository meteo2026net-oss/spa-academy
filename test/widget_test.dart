// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_academy/main.dart';
import 'package:spa_academy/features/vocabulary/vocabulary_review.dart';
import 'package:spa_academy/features/vocabulary/vocabulary_quiz.dart';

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
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-course-0')));
    await tester.pumpAndSettle();

    expect(find.text('محتوى الدورة'), findsOneWidget);
    expect(find.text('التحية والتعريف بالنفس'), findsOneWidget);

    await tester.tap(find.text('التحية والتعريف بالنفس'));
    await tester.pumpAndSettle();
    expect(find.text('ماذا ستتعلم؟'), findsOneWidget);
    expect(find.text('اختبر فهمك'), findsOneWidget);

    final wrongOption = find.byType(RadioListTile<int>).at(1);
    await tester.tap(wrongOption);
    await tester.pumpAndSettle();
    final checkAnswer = find.text('تحقق من الإجابة');
    await tester.tap(checkAnswer);
    await tester.pumpAndSettle();
    expect(find.textContaining('ليست الإجابة الصحيحة'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    final rightOption = find.text('My name is Sara.');
    await tester.tap(rightOption);
    await tester.pumpAndSettle();
    await tester.tap(checkAnswer);
    await tester.pumpAndSettle();
    expect(find.textContaining('إجابة صحيحة!'), findsOneWidget);

    final completeLesson = find.text('إكمال الدرس');
    await tester.tap(completeLesson);
    await tester.pumpAndSettle();
    expect(find.text('1 من 16 درس مكتمل'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(
      DateTime.tryParse(preferences.getString('spa_academy_completed_at_english_a1_0-0') ?? ''),
      isNotNull,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-course-0')));
    await tester.pumpAndSettle();
    expect(find.text('1 من 16 درس مكتمل'), findsOneWidget);
  });

  testWidgets('continue learning opens the first course with unfinished lessons', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('continue-learning')));
    await tester.pumpAndSettle();

    expect(find.text('محتوى الدورة'), findsOneWidget);
    expect(find.text('اللغة الإنجليزية'), findsOneWidget);
    expect(find.text('التحية والتعريف بالنفس'), findsOneWidget);
  });

  testWidgets('repeating a completed lesson preserves its first completion date', (tester) async {
    const firstCompletion = '2020-01-02T09:30:00.000';
    SharedPreferences.setMockInitialValues({
      'spa_academy_completed_english_a1': ['0-0'],
      'spa_academy_completed_at_english_a1_0-0': firstCompletion,
    });
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-course-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التحية والتعريف بالنفس'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My name is Sara.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تحقق من الإجابة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إكمال الدرس'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getString('spa_academy_completed_at_english_a1_0-0'),
      firstCompletion,
    );
  });

  testWidgets('weekly activity chart reflects saved lesson completion dates', (tester) async {
    final now = DateTime.now();
    final twoDaysAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 2));
    SharedPreferences.setMockInitialValues({
      'spa_academy_completed_english_a1': ['0-0', '0-1'],
      'spa_academy_completed_at_english_a1_0-0': twoDaysAgo.toIso8601String(),
      'spa_academy_completed_at_english_a1_0-1': twoDaysAgo.toIso8601String(),
    });
    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('نشاطك خلال آخر 7 أيام'), 300);
    expect(find.text('2 درس مكتمل'), findsOneWidget);
    expect(find.byTooltip('2 درس'), findsOneWidget);
  });

  testWidgets('dashboard reflects saved course progress', (tester) async {
    SharedPreferences.setMockInitialValues({
      'spa_academy_completed_english_a1': ['0-0'],
      'spa_academy_completed_grammar_basics': ['0-0', '1-0'],
    });
    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();

    expect(find.text('03'), findsNWidgets(2));
    expect(find.text('1 من 16 دروس'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('2 من 10 دروس'), 280);
    expect(find.text('2 من 10 دروس'), findsOneWidget);
    expect(find.text('9%'), findsOneWidget);
  });

  testWidgets('English A1 includes the extended family and home unit', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-course-0')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('الأسرة والمنزل والتسوّق'), 300);
    expect(find.text('الأسرة والمنزل والتسوّق'), findsOneWidget);
    expect(find.text('أفراد الأسرة'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('التسوّق والأسعار'), 260);
    expect(find.text('التسوّق والأسعار'), findsOneWidget);
  });

  testWidgets('English A1 includes daily routine, time, weather, and clothes lessons', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-course-0')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('الروتين والوقت والطقس'), 300);
    expect(find.text('الروتين اليومي'), findsOneWidget);
    expect(find.text('الساعة والمواعيد اليومية'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الملابس والألوان'), 260);
    expect(find.text('الطقس والفصول'), findsOneWidget);
    expect(find.text('الملابس والألوان'), findsOneWidget);
    expect(find.text('0 من 16 درس مكتمل'), findsOneWidget);
  });

  testWidgets('grammar course includes articles, future tense, and place prepositions', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-course-1')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('أدوات التنكير والتعريف a و an و the'), 260);
    expect(find.text('أدوات التنكير والتعريف a و an و the'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('المستقبل باستخدام will'), 260);
    expect(find.text('المستقبل باستخدام will'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('حروف الجر الأساسية للمكان'), 260);
    expect(find.text('حروف الجر الأساسية للمكان'), findsOneWidget);
    expect(find.text('0 من 10 درس مكتمل'), findsOneWidget);
  });

  testWidgets('conversation course includes phone, help, and meeting dialogues', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SpaAcademyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-course-2')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('التحدث عبر الهاتف'), 260);
    expect(find.text('التحدث عبر الهاتف'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('طلب المساعدة بأدب'), 260);
    expect(find.text('طلب المساعدة بأدب'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('اقتراح موعد وترتيب لقاء'), 260);
    expect(find.text('اقتراح موعد وترتيب لقاء'), findsOneWidget);
    expect(find.text('0 من 9 درس مكتمل'), findsOneWidget);
  });

  testWidgets('vocabulary review reveals meanings and persists mastered words', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: VocabularyReviewScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
    await tester.tap(find.text('إظهار المعنى'));
    await tester.pumpAndSettle();
    expect(find.text('مرحباً'), findsOneWidget);
    await tester.tap(find.text('أتقنت هذه الكلمة'));
    await tester.pumpAndSettle();

    expect(find.text('أتقنت 1 من 24 كلمة'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getStringList('spa_academy_mastered_vocabulary_v1'), ['hello']);
  });

  testWidgets('vocabulary review filters words by topic', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: VocabularyReviewScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
    await tester.tap(find.text('الدراسة'));
    await tester.pumpAndSettle();

    expect(find.text('School'), findsOneWidget);
    expect(find.text('Hello'), findsNothing);
  });

  testWidgets('vocabulary marked for review is saved and prioritized', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: VocabularyReviewScreen()));
    await tester.pumpAndSettle();

    final revealButton = find.byKey(const ValueKey('reveal-meaning'));
    await tester.ensureVisible(revealButton);
    await tester.tap(revealButton);
    await tester.pumpAndSettle();
    expect(find.text('مرحباً'), findsOneWidget);

    final reviewButton = find.byKey(const ValueKey('mark-for-review'));
    await tester.ensureVisible(reviewButton);
    await tester.tap(reviewButton);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getStringList('spa_academy_review_again_v1'), ['hello']);
    expect(find.text('1 كلمة بانتظار إعادة المراجعة'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MaterialApp(home: VocabularyReviewScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('expanded vocabulary includes beginner words across topics', (tester) async {
    expect(starterVocabulary, hasLength(24));
    expect(starterVocabulary.where((word) => word.category == 'التحية').map((word) => word.word),
        containsAll(['Hello', 'Goodbye', 'Please', 'Thank you']));
    expect(starterVocabulary.where((word) => word.category == 'العائلة').map((word) => word.word),
        containsAll(['Family', 'Friend', 'Mother', 'Father', 'Sister']));
  });

  testWidgets('vocabulary quiz scores answers and saves the final result', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: VocabularyQuizScreen()));
    await tester.pumpAndSettle();
    expect(find.text('السؤال 1 من 10'), findsOneWidget);

    for (var question = 0; question < 10; question++) {
      await tester.tap(find.byKey(const ValueKey('quiz-correct-answer')));
      await tester.pumpAndSettle();
      expect(find.text('إجابة صحيحة، أحسنت!'), findsOneWidget);
      final next = find.byKey(const ValueKey('quiz-next'));
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }

    expect(find.text('100%'), findsOneWidget);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getInt('spa_academy_vocabulary_quiz_last_v1'), 100);
    expect(preferences.getInt('spa_academy_vocabulary_quiz_best_v1'), 100);
    expect(preferences.getInt('spa_academy_vocabulary_quiz_attempts_v1'), 1);
  });

  testWidgets('vocabulary quiz varies correct answer position between questions', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: VocabularyQuizScreen()));
    await tester.pumpAndSettle();
    final firstPosition = tester.getTopLeft(find.byKey(const ValueKey('quiz-correct-answer'))).dy;
    await tester.tap(find.byKey(const ValueKey('quiz-correct-answer')));
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('quiz-next'));
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    final secondPosition = tester.getTopLeft(find.byKey(const ValueKey('quiz-correct-answer'))).dy;
    expect(secondPosition, isNot(firstPosition));
  });

  testWidgets('incorrect quiz answers are added to vocabulary review queue', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: VocabularyQuizScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quiz-option-welcome')));
    await tester.pumpAndSettle();
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getStringList('spa_academy_review_again_v1'), ['hello']);
    expect(find.textContaining('ليست الإجابة الصحيحة'), findsOneWidget);
  });

}
