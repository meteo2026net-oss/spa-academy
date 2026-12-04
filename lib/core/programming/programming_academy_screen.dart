import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _programmingStorageKey = 'spa_academy_programming_completed';
const _programmingNavy = Color(0xFF17385F);
const _programmingBlue = Color(0xFF3978F6);

class ProgrammingLesson {
  const ProgrammingLesson({
    required this.id,
    required this.title,
    required this.duration,
    required this.goal,
    required this.explanation,
    required this.code,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.feedback,
  });

  final String id;
  final String title;
  final String duration;
  final String goal;
  final String explanation;
  final String code;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String feedback;
}

const programmingLessons = <ProgrammingLesson>[
  ProgrammingLesson(
    id: 'what-is-programming',
    title: 'ما البرمجة؟',
    duration: '8 دقائق',
    goal: 'فهم فكرة البرمجة وكيف تنفذ الأجهزة التعليمات.',
    explanation: 'البرمجة هي كتابة تعليمات واضحة ومنظمة ليعالجها الحاسوب. نبدأ بتحديد المشكلة، ثم نقسمها إلى خطوات صغيرة، ونختبر النتيجة ونحسنها.',
    code: 'المشكلة: حساب مجموع عددين\nالخطوات:\n1. اقرأ العدد الأول\n2. اقرأ العدد الثاني\n3. اجمع العددين\n4. اعرض الناتج',
    question: 'ما الخطوة الأولى الجيدة قبل كتابة البرنامج؟',
    options: ['اختيار لون الواجهة', 'فهم المشكلة وتقسيمها', 'نسخ برنامج عشوائي'],
    answerIndex: 1,
    feedback: 'ابدأ بفهم المشكلة وتقسيمها إلى خطوات يمكن اختبارها.',
  ),
  ProgrammingLesson(
    id: 'variables',
    title: 'المتغيرات وأنواع البيانات',
    duration: '10 دقائق',
    goal: 'التعرف على المتغيرات والنصوص والأعداد والقيم المنطقية.',
    explanation: 'المتغير اسم نستخدمه للاحتفاظ بقيمة أثناء تشغيل البرنامج. تختلف البيانات: عدد صحيح، عدد عشري، نص، أو قيمة منطقية مثل true و false.',
    code: 'String studentName = "Lina";\nint lessonsCompleted = 3;\ndouble score = 8.5;\nbool isActive = true;',
    question: 'أي نوع مناسب لتخزين اسم الطالب؟',
    options: ['bool', 'String', 'double'],
    answerIndex: 1,
    feedback: 'String مخصص لتخزين النصوص مثل أسماء الطلاب.',
  ),
  ProgrammingLesson(
    id: 'conditions',
    title: 'الشروط واتخاذ القرار',
    duration: '10 دقائق',
    goal: 'استخدام if و else لاختيار مسار التنفيذ.',
    explanation: 'يسمح الشرط للبرنامج باتخاذ قرار بناءً على قيمة منطقية. ينفذ if عند تحقق الشرط، ويمكن استخدام else للحالة الأخرى.',
    code: 'int score = 75;\nif (score >= 60) {\n  print("ناجح");\n} else {\n  print("حاول مجدداً");\n}',
    question: 'متى ينفذ البرنامج كتلة else؟',
    options: ['عندما يكون شرط if غير متحقق', 'في كل مرة قبل if', 'عند إغلاق التطبيق فقط'],
    answerIndex: 0,
    feedback: 'تعمل else عندما تكون نتيجة شرط if غير صحيحة.',
  ),
  ProgrammingLesson(
    id: 'loops',
    title: 'الحلقات التكرارية',
    duration: '11 دقيقة',
    goal: 'فهم التكرار واختيار حلقة مناسبة.',
    explanation: 'تكرر الحلقة مجموعة تعليمات. نستخدم for غالباً عندما نعرف عدد التكرارات، وwhile عندما يستمر التكرار ما دام الشرط صحيحاً.',
    code: 'for (int i = 1; i <= 3; i++) {\n  print(i);\n}\n// الناتج: 1 ثم 2 ثم 3',
    question: 'أي حلقة تناسب تكراراً نعرف عدد مرات حدوثه؟',
    options: ['for', 'if', 'switch'],
    answerIndex: 0,
    feedback: 'حلقة for مناسبة عندما يكون عدد التكرارات معروفاً.',
  ),
  ProgrammingLesson(
    id: 'functions',
    title: 'الدوال وتنظيم الكود',
    duration: '10 دقائق',
    goal: 'تقسيم البرنامج إلى دوال قابلة لإعادة الاستخدام.',
    explanation: 'الدالة مجموعة تعليمات لها اسم. يمكن أن تستقبل مدخلات وتعيد نتيجة. تساعد الدوال على تقليل التكرار وتسهيل اختبار أجزاء البرنامج.',
    code: 'int add(int a, int b) {\n  return a + b;\n}\n\nfinal total = add(4, 6);',
    question: 'ما فائدة الدوال الأساسية؟',
    options: ['زيادة تكرار الكود', 'تنظيم التعليمات وإعادة استخدامها', 'إيقاف جميع المتغيرات'],
    answerIndex: 1,
    feedback: 'الدوال تجعل الكود منظماً وأسهل لإعادة الاستخدام والاختبار.',
  ),
  ProgrammingLesson(
    id: 'debugging',
    title: 'اكتشاف الأخطاء والاختبار',
    duration: '9 دقائق',
    goal: 'التعرف على دورة الاختبار وتصحيح الأخطاء.',
    explanation: 'الخطأ البرمجي قد يكون في الصياغة أو المنطق أو وقت التشغيل. اقرأ رسالة الخطأ، أعد إنتاج المشكلة، افحص الجزء المعني، ثم اختبر الإصلاح دون تغيير سلوك آخر.',
    code: 'اختبار الدالة add:\nadd(2, 3) يجب أن تعيد 5\nadd(-1, 1) يجب أن تعيد 0\nadd(0, 0) يجب أن تعيد 0',
    question: 'ما أفضل خطوة بعد إصلاح خطأ برمجي؟',
    options: ['حذف الاختبارات', 'إعادة تشغيل الاختبارات ذات الصلة', 'افتراض أن كل شيء يعمل'],
    answerIndex: 1,
    feedback: 'أعد الاختبارات للتأكد من الإصلاح وعدم إدخال أخطاء جديدة.',
  ),
];

class ProgrammingAcademyScreen extends StatefulWidget {
  const ProgrammingAcademyScreen({super.key});

  @override
  State<ProgrammingAcademyScreen> createState() => _ProgrammingAcademyScreenState();
}

class _ProgrammingAcademyScreenState extends State<ProgrammingAcademyScreen> {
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
      _completed.addAll(prefs.getStringList(_programmingStorageKey) ?? const []);
    } catch (_) {
      // Keep lessons available if local storage cannot be read.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openLesson(ProgrammingLesson lesson) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProgrammingLessonScreen(lesson: lesson)),
    );
    if (completed != true || !mounted) return;
    setState(() => _completed.add(lesson.id));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_programmingStorageKey, _completed.toList());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتمل الدرس في هذه الجلسة، لكن تعذر حفظ التقدم على الجهاز.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / programmingLessons.length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          title: const Text('أكاديمية البرمجة'),
          backgroundColor: Colors.white,
          foregroundColor: _programmingNavy,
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
                      gradient: const LinearGradient(colors: [_programmingNavy, Color(0xFF2B619D)]),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('أساسيات البرمجة', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 7),
                        const Text('ابدأ من التفكير المنطقي ثم تعرّف إلى مفاهيم كتابة البرامج واختبارها.', style: TextStyle(color: Color(0xFFD9E9FF), height: 1.5)),
                        const SizedBox(height: 15),
                        Text('${_completed.length} من ${programmingLessons.length} دروس مكتملة', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        const SizedBox(height: 9),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(value: progress, minHeight: 7, backgroundColor: Colors.white24, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('مسار المبتدئين', style: TextStyle(color: _programmingNavy, fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 9),
                  for (var i = 0; i < programmingLessons.length; i++)
                    Card(
                      key: ValueKey('programming-lesson-${programmingLessons[i].id}'),
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 9),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _completed.contains(programmingLessons[i].id) ? const Color(0xFFE5F8F2) : const Color(0xFFEAF1FF),
                          child: Icon(_completed.contains(programmingLessons[i].id) ? Icons.check_rounded : Icons.code_rounded, color: _completed.contains(programmingLessons[i].id) ? const Color(0xFF16866B) : _programmingBlue),
                        ),
                        title: Text('${i + 1}. ${programmingLessons[i].title}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        subtitle: Text(programmingLessons[i].duration, style: const TextStyle(fontSize: 11)),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => _openLesson(programmingLessons[i]),
                      ),
                    ),
                  const SizedBox(height: 10),
                  const Text('هذا مسار تأسيسي أولي، وستضاف لاحقاً مسارات Dart وFlutter والويب وقواعد البيانات ومشاريع تطبيقية.', style: TextStyle(color: Color(0xFF6F7C90), height: 1.5, fontSize: 12)),
                ],
              ),
      ),
    );
  }
}

class ProgrammingLessonScreen extends StatefulWidget {
  const ProgrammingLessonScreen({super.key, required this.lesson});
  final ProgrammingLesson lesson;

  @override
  State<ProgrammingLessonScreen> createState() => _ProgrammingLessonScreenState();
}

class _ProgrammingLessonScreenState extends State<ProgrammingLessonScreen> {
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
        appBar: AppBar(title: const Text('درس برمجة'), backgroundColor: Colors.white, foregroundColor: _programmingNavy, elevation: 0),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(lesson.duration, style: const TextStyle(color: _programmingBlue, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text(lesson.title, style: const TextStyle(color: _programmingNavy, fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            _section('هدف الدرس', lesson.goal),
            const SizedBox(height: 10),
            _section('الشرح', lesson.explanation),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF10243B), borderRadius: BorderRadius.circular(16)),
              child: SelectableText(lesson.code, key: const ValueKey('programming-code-example'), style: const TextStyle(color: Color(0xFFE6F0FF), fontFamily: 'monospace', height: 1.6)),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تحقق من فهمك', style: TextStyle(color: _programmingNavy, fontSize: 16, fontWeight: FontWeight.w900)),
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
                            key: ValueKey('programming-option-$i'),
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
                      key: const ValueKey('programming-feedback'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: correct ? const Color(0xFFE5F8F2) : const Color(0xFFFFF2E4), borderRadius: BorderRadius.circular(12)),
                      child: Text(correct ? 'إجابة صحيحة. ${lesson.feedback}' : 'ليست الإجابة الصحيحة. حاول مرة أخرى.', style: const TextStyle(height: 1.5, fontSize: 12)),
                    ),
                  const SizedBox(height: 8),
                  if (!_checked)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('check-programming-answer'),
                        onPressed: _selected == null ? null : () => setState(() => _checked = true),
                        child: const Text('تحقق من الإجابة'),
                      ),
                    )
                  else if (correct)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('complete-programming-lesson'),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('إكمال الدرس'),
                      ),
                    )
                  else
                    OutlinedButton(
                      key: const ValueKey('retry-programming-answer'),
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

  Widget _section(String title, String body) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: _programmingNavy, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(body, style: const TextStyle(height: 1.6, fontSize: 13)),
        ]),
      );
}
