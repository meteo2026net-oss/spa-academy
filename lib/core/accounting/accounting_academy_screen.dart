import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _accountingProgressKey = 'spa_academy_accounting_completed';
const _accountingNavy = Color(0xFF17385F);
const _accountingBlue = Color(0xFF3978F6);

class AccountingLesson {
  const AccountingLesson({
    required this.id,
    required this.title,
    required this.duration,
    required this.goal,
    required this.explanation,
    required this.example,
    required this.question,
    required this.options,
    required this.answerIndex,
  });

  final String id;
  final String title;
  final String duration;
  final String goal;
  final String explanation;
  final String example;
  final String question;
  final List<String> options;
  final int answerIndex;
}

const accountingLessons = <AccountingLesson>[
  AccountingLesson(
    id: 'accounting-purpose',
    title: 'ما المحاسبة؟',
    duration: '7 دقائق',
    goal: 'فهم دور المحاسبة في تسجيل المعلومات المالية وتنظيمها.',
    explanation: 'المحاسبة نظام لتحديد العمليات المالية وقياسها وتسجيلها وتلخيصها، ثم تقديم معلومات تساعد أصحاب القرار. وهي لا تقتصر على جمع الأرقام؛ بل تتطلب مستندات واضحة وتصنيفاً ومراجعة.',
    example: 'مثال: عند شراء متجر مستلزمات نقداً، يحتفظ بالفاتورة ويسجل العملية في حساب مناسب مع تاريخها وقيمتها.',
    question: 'ما الهدف الأساسي من المحاسبة؟',
    options: ['تسجيل وتلخيص المعلومات المالية', 'توقع الطقس', 'تصميم الشعارات'],
    answerIndex: 0,
  ),
  AccountingLesson(
    id: 'accounting-equation',
    title: 'المعادلة المحاسبية',
    duration: '9 دقائق',
    goal: 'التعرف على العلاقة بين الأصول والالتزامات وحقوق الملكية.',
    explanation: 'تقوم المعادلة المحاسبية الأساسية على أن الأصول تساوي الالتزامات مضافاً إليها حقوق الملكية. يجب أن تبقى المعادلة متوازنة بعد تسجيل كل عملية مالية.',
    example: 'إذا كانت الأصول 10,000 والالتزامات 4,000، فإن حقوق الملكية تساوي 6,000.',
    question: 'إذا كانت الأصول 12,000 والالتزامات 5,000، فما حقوق الملكية؟',
    options: ['17,000', '7,000', '5,000'],
    answerIndex: 1,
  ),
  AccountingLesson(
    id: 'double-entry',
    title: 'مبدأ القيد المزدوج',
    duration: '10 دقائق',
    goal: 'فهم تسجيل أثر العملية في طرفين على الأقل.',
    explanation: 'في نظام القيد المزدوج، لكل عملية مالية طرف مدين وطرف دائن، ويجب أن يتساوى مجموع المبالغ المدينة مع مجموع المبالغ الدائنة. تحديد الحسابات واتجاه الأثر يعتمد على طبيعة العملية.',
    example: 'عند إيداع المالك رأس مال نقدي في المنشأة، يزيد حساب النقدية ويزيد حساب رأس المال بالقيمة نفسها.',
    question: 'ما الشرط الأساسي لتوازن القيد؟',
    options: ['المدين أكبر دائماً', 'الدائن أكبر دائماً', 'مجموع المدين يساوي مجموع الدائن'],
    answerIndex: 2,
  ),
  AccountingLesson(
    id: 'journal-ledger',
    title: 'دفتر اليومية والأستاذ',
    duration: '10 دقائق',
    goal: 'التمييز بين تسجيل العمليات وترحيلها إلى الحسابات.',
    explanation: 'يسجل دفتر اليومية العمليات بترتيبها الزمني مع شرح مختصر وأطراف القيد. ثم تُرحّل المبالغ إلى دفتر الأستاذ لتجميع حركة كل حساب ومعرفة رصيده.',
    example: 'فاتورة شراء مؤرخة تسجل أولاً في اليومية، ثم ترحل حركة الحسابات ذات الصلة إلى الأستاذ.',
    question: 'أي دفتر يجمع حركة كل حساب على حدة؟',
    options: ['دفتر الأستاذ', 'دفتر الحضور', 'سجل المراسلات'],
    answerIndex: 0,
  ),
  AccountingLesson(
    id: 'financial-statements',
    title: 'القوائم المالية الأساسية',
    duration: '11 دقيقة',
    goal: 'التعرف على وظيفة قائمة المركز المالي وقائمة الدخل.',
    explanation: 'تعرض قائمة المركز المالي الأصول والالتزامات وحقوق الملكية في تاريخ محدد. وتعرض قائمة الدخل الإيرادات والمصروفات ونتيجة النشاط خلال فترة. توجد قوائم أخرى مثل التدفقات النقدية والتغيرات في حقوق الملكية.',
    example: 'إذا تجاوزت الإيرادات المصروفات خلال فترة، تكون نتيجة النشاط ربحاً وفق البيانات المسجلة.',
    question: 'أي قائمة تعرض الأصول والالتزامات في تاريخ محدد؟',
    options: ['قائمة الدخل', 'قائمة المركز المالي', 'قائمة المواعيد'],
    answerIndex: 1,
  ),
];

class AccountingAcademyScreen extends StatefulWidget {
  const AccountingAcademyScreen({super.key});

  @override
  State<AccountingAcademyScreen> createState() => _AccountingAcademyScreenState();
}

class _AccountingAcademyScreenState extends State<AccountingAcademyScreen> {
  final Set<String> _completed = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _completed.addAll(prefs.getStringList(_accountingProgressKey) ?? const []);
    } catch (_) {
      // Keep the learning path available when local storage is unavailable.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openLesson(AccountingLesson lesson) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AccountingLessonScreen(lesson: lesson)),
    );
    if (completed != true || !mounted) return;
    setState(() => _completed.add(lesson.id));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_accountingProgressKey, _completed.toList());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتمل الدرس، لكن تعذر حفظ التقدم على الجهاز.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / accountingLessons.length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          title: const Text('أكاديمية المحاسبة'),
          backgroundColor: Colors.white,
          foregroundColor: _accountingNavy,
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
                      gradient: const LinearGradient(colors: [_accountingNavy, Color(0xFF2B619D)]),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('أساسيات المحاسبة المالية', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 7),
                        const Text('تعرف إلى المفاهيم الأساسية من تسجيل العملية حتى فهم القوائم المالية.', style: TextStyle(color: Color(0xFFD9E9FF), height: 1.5)),
                        const SizedBox(height: 14),
                        Text('${_completed.length} من ${accountingLessons.length} دروس مكتملة', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(value: progress, minHeight: 7, backgroundColor: Colors.white24, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 17),
                  const Text('المسار التأسيسي', style: TextStyle(color: _accountingNavy, fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 9),
                  for (var i = 0; i < accountingLessons.length; i++)
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 9),
                      child: ListTile(
                        key: ValueKey('accounting-lesson-${accountingLessons[i].id}'),
                        leading: CircleAvatar(
                          backgroundColor: _completed.contains(accountingLessons[i].id) ? const Color(0xFFE5F8F2) : const Color(0xFFEAF1FF),
                          child: Icon(_completed.contains(accountingLessons[i].id) ? Icons.check_rounded : Icons.calculate_outlined, color: _completed.contains(accountingLessons[i].id) ? const Color(0xFF16866B) : _accountingBlue),
                        ),
                        title: Text('${i + 1}. ${accountingLessons[i].title}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        subtitle: Text(accountingLessons[i].duration, style: const TextStyle(fontSize: 11)),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => _openLesson(accountingLessons[i]),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text('هذا محتوى تأسيسي تعليمي وليس بديلاً عن المعايير المحاسبية أو الاستشارة المهنية. ستضاف لاحقاً تمارين قيود وميزان مراجعة ومشاريع تطبيقية.', style: TextStyle(color: Color(0xFF6F7C90), height: 1.5, fontSize: 12)),
                ],
              ),
      ),
    );
  }
}

class AccountingLessonScreen extends StatefulWidget {
  const AccountingLessonScreen({super.key, required this.lesson});
  final AccountingLesson lesson;

  @override
  State<AccountingLessonScreen> createState() => _AccountingLessonScreenState();
}

class _AccountingLessonScreenState extends State<AccountingLessonScreen> {
  int? _selected;
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final correct = _selected == lesson.answerIndex;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(title: const Text('درس محاسبة'), backgroundColor: Colors.white, foregroundColor: _accountingNavy, elevation: 0),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(lesson.duration, style: const TextStyle(color: _accountingBlue, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text(lesson.title, style: const TextStyle(color: _accountingNavy, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 13),
            _contentCard('هدف الدرس', lesson.goal),
            const SizedBox(height: 10),
            _contentCard('الشرح', lesson.explanation),
            const SizedBox(height: 10),
            _contentCard('مثال تطبيقي', lesson.example),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تحقق من فهمك', style: TextStyle(color: _accountingNavy, fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(lesson.question, style: const TextStyle(height: 1.5, fontWeight: FontWeight.w700)),
                  Material(
                    color: Colors.transparent,
                    child: RadioGroup<int>(
                    groupValue: _selected,
                    onChanged: (value) {
                      if (!_checked) setState(() => _selected = value);
                    },
                    child: Column(
                      children: [
                        for (var i = 0; i < lesson.options.length; i++)
                          RadioListTile<int>(
                            key: ValueKey('accounting-option-$i'),
                            value: i,
                            contentPadding: EdgeInsets.zero,
                            title: Text(lesson.options[i], style: const TextStyle(fontSize: 13)),
                          ),
                      ],
                    ),
                    ),
                  ),
                  if (_checked)
                    Container(
                      key: const ValueKey('accounting-feedback'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: correct ? const Color(0xFFE5F8F2) : const Color(0xFFFFF2E4), borderRadius: BorderRadius.circular(12)),
                      child: Text(correct ? 'إجابة صحيحة، أحسنت.' : 'ليست الإجابة الصحيحة. راجع الشرح ثم أعد المحاولة.', style: const TextStyle(height: 1.5, fontSize: 12)),
                    ),
                  const SizedBox(height: 8),
                  if (!_checked)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('check-accounting-answer'),
                        onPressed: _selected == null ? null : () => setState(() => _checked = true),
                        child: const Text('تحقق من الإجابة'),
                      ),
                    )
                  else if (correct)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('complete-accounting-lesson'),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('إكمال الدرس'),
                      ),
                    )
                  else
                    OutlinedButton(
                      key: const ValueKey('retry-accounting-answer'),
                      onPressed: () => setState(() { _selected = null; _checked = false; }),
                      child: const Text('إعادة المحاولة'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contentCard(String title, String body) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: _accountingNavy, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(body, style: const TextStyle(height: 1.6, fontSize: 13)),
        ]),
      );
}
