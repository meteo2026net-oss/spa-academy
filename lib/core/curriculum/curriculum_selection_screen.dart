import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'curriculum_catalog.dart';

const _curriculumNavy = Color(0xFF17385F);
const _curriculumBlue = Color(0xFF3978F6);

class CurriculumSelectionScreen extends StatefulWidget {
  const CurriculumSelectionScreen({super.key});

  @override
  State<CurriculumSelectionScreen> createState() => _CurriculumSelectionScreenState();
}

class _CurriculumSelectionScreenState extends State<CurriculumSelectionScreen> {
  String _language = 'en';
  String? _selectedId;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSelection();
  }

  Future<void> _loadSelection() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString('spa_academy_curriculum_selection');
      if (mounted) {
        setState(() {
          if (saved != null && CurriculumCatalog.byId(saved) != null) {
            _selectedId = saved;
            _language = CurriculumCatalog.byId(saved)!.languageTag;
          }
        });
      }
    } catch (_) {
      // Keep the catalog available if local preferences cannot be read.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _select(CurriculumOption option) async {
    if (_saving || _selectedId == option.id) return;
    setState(() => _saving = true);
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        'spa_academy_curriculum_selection',
        option.id,
      );
      if (!mounted) return;
      if (!saved) throw StateError('Curriculum selection was not persisted');
      setState(() => _selectedId = option.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ اختيار ' + option.title + ' على هذا الجهاز'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر حفظ الاختيار على هذا الجهاز')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = CurriculumCatalog.forLanguage(_language);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          title: const Text('اختيار المنهج'),
          backgroundColor: Colors.white,
          foregroundColor: _curriculumNavy,
          elevation: 0,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_curriculumNavy, Color(0xFF2B619D)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مناهج تختارها أنت',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'يمكن تغيير المنهج لاحقاً دون تغيير نظام الدروس أو فقدان سجل التعلّم.',
                          style: TextStyle(
                            color: Color(0xFFD9E9FF),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'لغة التعلّم',
                    style: TextStyle(
                      color: _curriculumNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _languageChip('en', 'الإنجليزية'),
                      _languageChip('tr', 'التركية'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _language == 'en' ? 'مناهج اللغة الإنجليزية' : 'مناهج اللغة التركية',
                    style: const TextStyle(
                      color: _curriculumNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final option in options) _curriculumCard(option),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF6E8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'تنبيه: هذه خيارات تعريفية فقط. لم تُرفق كتب Outcomes أو Oxford أو İstanbul، ولم يتم اعتماد طبعة أو ترخيص. سيصبح المنهج جاهزاً للدراسة بعد توفير المحتوى المصرّح به ومراجعته واستيراده.',
                      style: TextStyle(
                        color: Color(0xFF80551C),
                        height: 1.55,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _languageChip(String value, String label) {
    final selected = _language == value;
    return ChoiceChip(
      key: ValueKey('curriculum-language-' + value),
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _language = value),
      selectedColor: const Color(0xFFDDE9FF),
      labelStyle: TextStyle(
        color: selected ? _curriculumBlue : _curriculumNavy,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _curriculumCard(CurriculumOption option) {
    final selected = _selectedId == option.id;
    final status = switch (option.readiness) {
      CurriculumReadiness.contentReady => 'المحتوى جاهز',
      CurriculumReadiness.rightsReviewRequired => 'بانتظار المحتوى والتحقق من الحقوق',
      CurriculumReadiness.notConfigured => 'لم تتم إضافة المحتوى بعد',
    };
    return Container(
      key: ValueKey('curriculum-card-' + option.id),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? _curriculumBlue : const Color(0xFFE9EDF4),
          width: selected ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  option.title,
                  style: const TextStyle(
                    color: _curriculumNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: _curriculumBlue),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            option.publisherOrSource,
            style: const TextStyle(color: Color(0xFF6F7C90), fontSize: 12),
          ),
          const SizedBox(height: 7),
          Text(
            option.description,
            style: const TextStyle(
              color: Color(0xFF46546A),
              height: 1.45,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            status,
            style: const TextStyle(
              color: Color(0xFF8B672E),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: ValueKey('select-curriculum-' + option.id),
              onPressed: selected || _saving ? null : () => _select(option),
              child: Text(
                _saving && !selected
                    ? 'جارٍ الحفظ...'
                    : selected
                        ? 'المنهج المختار'
                        : 'اختيار هذا المنهج',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
