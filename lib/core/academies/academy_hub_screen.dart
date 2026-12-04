import 'package:material_ui/material_ui.dart';

import '../accounting/accounting_academy_screen.dart';
import '../ai/ai_academy_screen.dart';
import '../curriculum/curriculum_selection_screen.dart';
import '../programming/programming_academy_screen.dart';
import 'academy_catalog.dart';

const _academyNavy = Color(0xFF17385F);
const _academyBlue = Color(0xFF3978F6);

class AcademyHubScreen extends StatelessWidget {
  const AcademyHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          title: const Text('الأكاديميات'),
          backgroundColor: Colors.white,
          foregroundColor: _academyNavy,
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_academyNavy, Color(0xFF2B619D)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تعلّم في المجال الذي تختاره',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'ابدأ باللغات أو البرمجة أو المحاسبة أو أساسيات الذكاء الاصطناعي. وستتوسع المسارات تدريجياً.',
                    style: TextStyle(color: Color(0xFFD9E9FF), height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (final academy in AcademyCatalog.options)
              _AcademyCard(academy: academy),
          ],
        ),
      ),
    );
  }
}

class _AcademyCard extends StatelessWidget {
  const _AcademyCard({required this.academy});

  final AcademyOption academy;

  @override
  Widget build(BuildContext context) {
    final available =
        academy.availability == AcademyAvailability.previewAvailable;
    final icon = switch (academy.id) {
      'languages' => Icons.translate_rounded,
      'programming' => Icons.code_rounded,
      'accounting' => Icons.calculate_outlined,
      _ => Icons.auto_awesome_rounded,
    };

    return Container(
      key: ValueKey('academy-card-${academy.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE9EDF4)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: _academyBlue, size: 25),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  academy.title,
                  style: const TextStyle(
                    color: _academyNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  academy.subtitle,
                  style: const TextStyle(
                    color: Color(0xFF8792A5),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  available ? 'معاينة متاحة' : 'قيد التجهيز',
                  style: TextStyle(
                    color: available
                        ? const Color(0xFF16866B)
                        : const Color(0xFF8B672E),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (available)
            IconButton(
              key: ValueKey('open-academy-${academy.id}'),
              tooltip: 'فتح الأكاديمية',
              onPressed: () {
                final screen = switch (academy.id) {
                  'programming' => const ProgrammingAcademyScreen(),
                  'accounting' => const AccountingAcademyScreen(),
                  'artificial-intelligence' => const AiAcademyScreen(),
                  _ => const CurriculumSelectionScreen(),
                };
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => screen),
                );
              },
              icon: const Icon(Icons.chevron_left_rounded),
              color: _academyBlue,
            ),
        ],
      ),
    );
  }
}
