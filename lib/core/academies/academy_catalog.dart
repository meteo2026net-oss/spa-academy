/// Shared catalogue for SPA Academy's modular learning domains.
enum AcademyAvailability { previewAvailable, planned }

class AcademyOption {
  const AcademyOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.availability,
  });

  final String id;
  final String title;
  final String subtitle;
  final AcademyAvailability availability;
}

class AcademyCatalog {
  AcademyCatalog._();

  static const List<AcademyOption> options = [
    AcademyOption(
      id: 'languages',
      title: 'أكاديمية اللغات',
      subtitle: 'الإنجليزية والتركية، مع قابلية إضافة لغات أخرى.',
      availability: AcademyAvailability.previewAvailable,
    ),
    AcademyOption(
      id: 'programming',
      title: 'أكاديمية البرمجة',
      subtitle: 'مسار تأسيسي تفاعلي في التفكير البرمجي والمفاهيم الأساسية.',
      availability: AcademyAvailability.previewAvailable,
    ),
    AcademyOption(
      id: 'accounting',
      title: 'أكاديمية المحاسبة',
      subtitle: 'المحاسبة المالية والإدارية والقيود والقوائم والتطبيقات.',
      availability: AcademyAvailability.previewAvailable,
    ),
    AcademyOption(
      id: 'artificial-intelligence',
      title: 'أكاديمية الذكاء الاصطناعي',
      subtitle: 'ستة دروس تمهيدية في المفاهيم والبيانات والتعلم الآلي والاستخدام المسؤول.',
      availability: AcademyAvailability.previewAvailable,
    ),
  ];

  static AcademyOption? byId(String id) {
    for (final option in options) {
      if (option.id == id) return option;
    }
    return null;
  }
}
