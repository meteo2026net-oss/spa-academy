/// Catalogue of curriculum choices supported by SPA Academy's content model.
///
/// Entries are selectable metadata only. They do not include, reproduce, or
/// imply a licence to any publisher's books or course materials.
enum CurriculumReadiness {
  notConfigured,
  rightsReviewRequired,
  contentReady,
}

class CurriculumOption {
  const CurriculumOption({
    required this.id,
    required this.languageTag,
    required this.title,
    required this.publisherOrSource,
    required this.readiness,
    required this.description,
  });

  final String id;
  final String languageTag;
  final String title;
  final String publisherOrSource;
  final CurriculumReadiness readiness;
  final String description;
}

class CurriculumCatalog {
  CurriculumCatalog._();

  /// BCP 47 language tags are used so regional variants can be added later.
  static const List<CurriculumOption> options = [
    CurriculumOption(
      id: 'en-outcomes',
      languageTag: 'en',
      title: 'Outcomes',
      publisherOrSource: 'National Geographic Learning',
      readiness: CurriculumReadiness.rightsReviewRequired,
      description: 'خيار لمنهج اللغة الإنجليزية؛ يلزم تحديد الطبعة والتحقق من حقوق الاستخدام.',
    ),
    CurriculumOption(
      id: 'en-oxford',
      languageTag: 'en',
      title: 'Oxford',
      publisherOrSource: 'Oxford University Press',
      readiness: CurriculumReadiness.rightsReviewRequired,
      description: 'خيار لمنهج اللغة الإنجليزية؛ تُحدد السلسلة والطبعة لاحقاً.',
    ),
    CurriculumOption(
      id: 'en-custom',
      languageTag: 'en',
      title: 'منهج إنجليزي مخصص',
      publisherOrSource: 'منهج يرفعه مالك الأكاديمية',
      readiness: CurriculumReadiness.notConfigured,
      description: 'يمكن استيراد منهج مرخّص بصيغة PDF أو DOCX بعد مراجعته.',
    ),
    CurriculumOption(
      id: 'tr-istanbul',
      languageTag: 'tr',
      title: 'İstanbul',
      publisherOrSource: 'منهج İstanbul',
      readiness: CurriculumReadiness.rightsReviewRequired,
      description: 'خيار لمنهج اللغة التركية؛ يلزم تحديد المستوى والطبعة والتحقق من حقوق الاستخدام.',
    ),
    CurriculumOption(
      id: 'tr-custom',
      languageTag: 'tr',
      title: 'منهج تركي مخصص',
      publisherOrSource: 'منهج يرفعه مالك الأكاديمية',
      readiness: CurriculumReadiness.notConfigured,
      description: 'يمكن إضافة منهج تركي آخر عند اختياره وتوفير ملفاته المصرح باستخدامها.',
    ),
  ];

  static List<CurriculumOption> forLanguage(String languageTag) {
    final normalized = languageTag.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    final primaryLanguage = normalized.split('-').first;
    return List.unmodifiable(
      options.where((option) => option.languageTag == primaryLanguage),
    );
  }

  static CurriculumOption? byId(String id) {
    for (final option in options) {
      if (option.id == id) return option;
    }
    return null;
  }
}
