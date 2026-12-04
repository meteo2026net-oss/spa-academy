import 'package:flutter_test/flutter_test.dart';
import 'package:spa_academy/core/curriculum/curriculum_catalog.dart';

void main() {
  group('CurriculumCatalog', () {
    test('returns English choices for the base language tag', () {
      final options = CurriculumCatalog.forLanguage('en');

      expect(options.map((option) => option.id), [
        'en-outcomes',
        'en-oxford',
        'en-custom',
      ]);
    });

    test('matches regional BCP 47 tags to their primary language', () {
      expect(
        CurriculumCatalog.forLanguage('en-GB').map((option) => option.id),
        ['en-outcomes', 'en-oxford', 'en-custom'],
      );
      expect(
        CurriculumCatalog.forLanguage('tr-TR').map((option) => option.id),
        ['tr-istanbul', 'tr-custom'],
      );
    });

    test('normalizes whitespace and case in language tags', () {
      expect(
        CurriculumCatalog.forLanguage(' EN-us ').map((option) => option.id),
        ['en-outcomes', 'en-oxford', 'en-custom'],
      );
    });

    test('returns no choices for empty or unsupported language tags', () {
      expect(CurriculumCatalog.forLanguage(''), isEmpty);
      expect(CurriculumCatalog.forLanguage('   '), isEmpty);
      expect(CurriculumCatalog.forLanguage('xx'), isEmpty);
    });

    test('returns null for unknown curriculum identifiers', () {
      expect(CurriculumCatalog.byId('unknown-curriculum'), isNull);
    });

    test('does not expose a mutable filtered catalogue', () {
      final options = CurriculumCatalog.forLanguage('en');

      expect(
        () => options.add(options.first),
        throwsUnsupportedError,
      );
    });

    test('keeps publisher curriculum choices pending rights review', () {
      for (final id in ['en-outcomes', 'en-oxford', 'tr-istanbul']) {
        expect(
          CurriculumCatalog.byId(id)!.readiness,
          CurriculumReadiness.rightsReviewRequired,
        );
      }
    });
  });
}
