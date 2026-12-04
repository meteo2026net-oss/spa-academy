import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/curriculum/curriculum_catalog.dart';

void main() {
  group('CurriculumCatalog', () {
    test('offers Outcomes and Oxford as English choices without claiming content is ready', () {
      final english = CurriculumCatalog.forLanguage('en');

      expect(english.map((item) => item.id), containsAll(['en-outcomes', 'en-oxford']));
      expect(
        english.where((item) => item.id == 'en-outcomes' || item.id == 'en-oxford')
            .every((item) => item.readiness == CurriculumReadiness.rightsReviewRequired),
        isTrue,
      );
    });

    test('offers Istanbul and a custom option for Turkish', () {
      final turkish = CurriculumCatalog.forLanguage('tr');

      expect(turkish.map((item) => item.id), containsAll(['tr-istanbul', 'tr-custom']));
    });

    test('language matching is case-insensitive and unknown languages are empty', () {
      expect(CurriculumCatalog.forLanguage('EN'), hasLength(3));
      expect(CurriculumCatalog.forLanguage('en-GB'), hasLength(3));
      expect(CurriculumCatalog.forLanguage('TR-tr'), hasLength(2));
      expect(CurriculumCatalog.forLanguage('  '), isEmpty);
      expect(CurriculumCatalog.forLanguage('xx'), isEmpty);
    });

    test('finds a curriculum by stable id', () {
      expect(CurriculumCatalog.byId('tr-istanbul')?.title, 'İstanbul');
      expect(CurriculumCatalog.byId('missing'), isNull);
    });
  });
}
