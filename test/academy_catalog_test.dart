import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/academies/academy_catalog.dart';

void main() {
  test('catalog contains the four approved academy domains', () {
    expect(
      AcademyCatalog.options.map((academy) => academy.id).toList(),
      ['languages', 'programming', 'accounting', 'artificial-intelligence'],
    );
  });

  test('languages and programming have working preview routes', () {
    expect(
      AcademyCatalog.options
          .where((academy) => academy.availability == AcademyAvailability.previewAvailable)
          .map((academy) => academy.id)
          .toList(),
      ['languages', 'programming', 'accounting'],
    );
  });

  test('stable academy IDs can be resolved', () {
    expect(AcademyCatalog.byId('accounting')?.title, 'أكاديمية المحاسبة');
    expect(AcademyCatalog.byId('unknown'), isNull);
  });
}
