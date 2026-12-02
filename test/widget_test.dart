import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/main.dart';

void main() {
  testWidgets('renders SPA Academy mobile home', (tester) async {
    await tester.pumpWidget(const SpaAcademyApp());
    expect(find.text('SPA Academy'), findsOneWidget);
    expect(find.text('أهلاً بعودتك 👋'), findsOneWidget);
    expect(find.text('تابع تعلّمك'), findsOneWidget);
  });
}
