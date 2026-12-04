import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spa_academy/core/curriculum/curriculum_selection_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows English curriculum choices and saves Oxford selection', (tester) async {
    await tester.view.setPhysicalSize(const Size(800, 1000));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: CurriculumSelectionScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Outcomes'), findsOneWidget);
    expect(find.text('Oxford'), findsOneWidget);

    final chooseOxford = find.byKey(const ValueKey('select-curriculum-en-oxford'));
    await tester.ensureVisible(chooseOxford);
    await tester.pumpAndSettle();
    await tester.tap(chooseOxford);
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('spa_academy_curriculum_selection'), 'en-oxford');
  });

  testWidgets('switches to Turkish and shows Istanbul choice', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CurriculumSelectionScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('curriculum-language-tr')));
    await tester.pumpAndSettle();

    expect(find.text('İstanbul'), findsOneWidget);
    expect(find.text('منهج تركي مخصص'), findsOneWidget);
    expect(find.text('Outcomes'), findsNothing);
  });

  testWidgets('restores a saved Turkish curriculum selection', (tester) async {
    SharedPreferences.setMockInitialValues({
      'spa_academy_curriculum_selection': 'tr-istanbul',
    });

    await tester.pumpWidget(const MaterialApp(home: CurriculumSelectionScreen()));
    await tester.pumpAndSettle();

    expect(find.text('İstanbul'), findsOneWidget);
    expect(find.text('المنهج المختار'), findsOneWidget);
  });
}
