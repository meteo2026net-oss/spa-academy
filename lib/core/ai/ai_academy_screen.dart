import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _aiProgressKey = 'spa_academy_ai_completed';
const _aiNavy = Color(0xFF17385F);
const _aiBlue = Color(0xFF3978F6);

class AiAcademyLesson {
  const AiAcademyLesson({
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

const aiAcademyLessons = <AiAcademyLesson>[
  AiAcademyLesson(
    id: 'ai-introduction',
    title: 'ما الذكاء الاصطناعي؟',
    duration: '8 دقائق',
    goal: 'تمييز مفهوم الذكاء الاصطناعي عن البرامج التقليدية.',
    explanation: 'الذكاء الاصطناعي مجال يبني أنظمة تنفذ مهاماً ترتبط عادةً بقدرات بشرية مثل فهم اللغة أو التعرف على الأنماط أو تقديم التوصيات. تختلف الأنظمة في قدراتها وحدودها، ولا يعني وصف النظام بأنه ذكي أنه يفهم العالم مثل الإنسان.',
    example: 'قد يصنف تطبيق الصور صورةً على أنها تحتوي على قطة اعتماداً على أنماط تعلمها من أمثلة سابقة.',
    question: 'أي وصف يعبّر بدقة عن الذكاء الاصطناعي؟',
    options: ['أنظمة تنفذ مهاماً تتطلب عادةً قدرات ذكية', 'حاسوب لا يحتاج إلى بيانات أو تعليمات', 'برنامج لا يمكن أن يخطئ'],
    answerIndex: 0,
  ),
  AiAcademyLesson(
    id: 'data-and-features',
    title: 'البيانات والخصائص',
    duration: '9 دقائق',
    goal: 'فهم دور البيانات والخصائص في بناء النماذج.',
    explanation: 'تستخدم كثير من أنظمة التعلم الآلي أمثلةً تسمى بيانات التدريب. وقد تتضمن البيانات خصائص مثل الحجم أو اللون أو الكلمات. جودة البيانات وتمثيلها يؤثران في النتائج، لذلك نراجع الدقة والتحيز والخصوصية قبل الاستخدام.',
    example: 'للتنبؤ بزمن رحلة، قد تشمل البيانات المسافة ووقت الانطلاق وحالة المرور، مع تجنب جمع معلومات شخصية لا تلزم المهمة.',
    question: 'لماذا نراجع جودة بيانات التدريب؟',
    options: ['لأنها قد تؤثر في دقة النموذج وعدالته', 'لزيادة حجم الملف فقط', 'لإخفاء طريقة عمل النظام'],
    answerIndex: 0,
  ),
  AiAcademyLesson(
    id: 'machine-learning',
    title: 'مدخل إلى التعلم الآلي',
    duration: '10 دقائق',
    goal: 'التعرف على فكرة تعلم الأنماط من الأمثلة.',
    explanation: 'التعلم الآلي فرع من الذكاء الاصطناعي يتعلم فيه النموذج علاقات من بيانات بدلاً من كتابة كل قاعدة يدوياً. من أمثلته التصنيف والتنبؤ والتجميع. يجب اختبار النموذج على بيانات لم يستخدمها في التدريب.',
    example: 'يمكن تدريب نموذج على رسائل مصنفة مسبقاً ليتعلم التمييز بين الرسائل المرغوبة والرسائل المزعجة.',
    question: 'ما الغرض من بيانات الاختبار المنفصلة؟',
    options: ['قياس أداء النموذج على أمثلة جديدة', 'إعادة تسمية بيانات التدريب', 'ضمان عدم وجود أي خطأ'],
    answerIndex: 0,
  ),
  AiAcademyLesson(
    id: 'generative-ai',
    title: 'الذكاء الاصطناعي التوليدي',
    duration: '10 دقائق',
    goal: 'فهم ما تنتجه النماذج التوليدية وكيف نتحقق منه.',
    explanation: 'تنتج النماذج التوليدية محتوى جديداً مثل النصوص أو الصور أو الصوت استناداً إلى الأنماط التي تعلمتها. قد تقدم إجابات تبدو مقنعة لكنها غير دقيقة، لذا يجب التحقق من المعلومات المهمة ومصادرها.',
    example: 'يمكن لمساعد لغوي اقتراح مسودة رسالة، ثم يراجع المستخدم الأسماء والتواريخ والحقائق قبل إرسالها.',
    question: 'ما التصرف الصحيح عند استخدام إجابة توليدية لمعلومة مهمة؟',
    options: ['اعتمادها دون مراجعة', 'التحقق منها بمصادر موثوقة', 'افتراض أنها صحيحة دائماً'],
    answerIndex: 1,
  ),
  AiAcademyLesson(
    id: 'evaluation-and-limitations',
    title: 'تقييم النماذج وحدودها',
    duration: '9 دقائق',
    goal: 'معرفة أهمية الاختبار وقياس الأخطاء.',
    explanation: 'لا يكفي أن يعمل النموذج على مثال واحد. نختبره على حالات متنوعة ونقيس الأخطاء ونراجع أداءه عبر الفئات والظروف المختلفة. قد يتغير الأداء عند تغير البيانات أو البيئة التي يعمل فيها.',
    example: 'نختبر أداة تحويل الكلام إلى نص مع لهجات وضوضاء وسرعات كلام مختلفة، ثم نوثق الحالات التي تقل فيها الدقة.',
    question: 'ما الممارسة الأفضل قبل إطلاق نموذج؟',
    options: ['اختباره على أمثلة متنوعة وقياس الأخطاء', 'اختباره على المثال الأسهل فقط', 'إخفاء الحالات التي يفشل فيها'],
    answerIndex: 0,
  ),
  AiAcademyLesson(
    id: 'responsible-ai',
    title: 'الاستخدام المسؤول والخصوصية',
    duration: '9 دقائق',
    goal: 'تطبيق مبادئ الخصوصية والإنصاف والإشراف البشري.',
    explanation: 'يتطلب الاستخدام المسؤول تقليل البيانات الشخصية، واحترام الأذونات وحقوق المحتوى، ومراجعة التحيز، وشرح حدود النظام. ينبغي أن تبقى القرارات الحساسة تحت إشراف بشري مناسب، وألا تُعامل مخرجات النموذج كحقيقة مؤكدة.',
    example: 'قبل رفع مستند إلى خدمة ذكاء اصطناعي، تحقق من الإذن واحذف البيانات الشخصية غير الضرورية واستخدم خدمة معتمدة.',
    question: 'أي ممارسة تحمي الخصوصية بشكل أفضل؟',
    options: ['رفع كل البيانات دون مراجعة', 'تقليل البيانات والتحقق من الإذن', 'مشاركة كلمات المرور مع النموذج'],
    answerIndex: 1,
  ),
];

class AiAcademyScreen extends StatefulWidget {
  const AiAcademyScreen({super.key});

  @override
  State<AiAcademyScreen> createState() => _AiAcademyScreenState();
}

class _AiAcademyScreenState extends State<AiAcademyScreen> {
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
      final savedIds = prefs.getStringList(_aiProgressKey) ?? const <String>[];
      final validIds = aiAcademyLessons.map((lesson) => lesson.id).toSet();
      _completed.addAll(savedIds.where(validIds.contains));
    } catch (_) {
      // Lessons remain available if local storage is unavailable.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openLesson(AiAcademyLesson lesson) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AiAcademyLessonScreen(lesson: lesson)),
    );
    if (completed != true || !mounted) return;
    setState(() => _completed.add(lesson.id));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_aiProgressKey, _completed.toList());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتمل الدرس، لكن تعذر حفظ التقدم على الجهاز.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _completed.length / aiAcademyLessons.length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          title: const Text('أكاديمية الذكاء الاصطناعي'),
          backgroundColor: Colors.white,
          foregroundColor: _aiNavy,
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
                      gradient: const LinearGradient(colors: [_aiNavy, Color(0xFF2B619D)]),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('اكتشف أساسيات الذكاء الاصطناعي', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 7),
                        const Text('مسار تمهيدي يشرح المفاهيم والبيانات والتعلم الآلي والاستخدام المسؤول.', style: TextStyle(color: Color(0xFFD9E9FF), height: 1.5)),
                        const SizedBox(height: 14),
                        Text('${_completed.length} من ${aiAcademyLessons.length} دروس مكتملة', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(value: progress, minHeight: 7, backgroundColor: Colors.white24, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 17),
                  const Text('المسار التمهيدي', style: TextStyle(color: _aiNavy, fontSize: 17, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 9),
                  for (var i = 0; i < aiAcademyLessons.length; i++)
                    Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 9),
                      child: ListTile(
                        key: ValueKey('ai-lesson-${aiAcademyLessons[i].id}'),
                        leading: CircleAvatar(
                          backgroundColor: _completed.contains(aiAcademyLessons[i].id) ? const Color(0xFFE5F8F2) : const Color(0xFFEAF1FF),
                          child: Icon(_completed.contains(aiAcademyLessons[i].id) ? Icons.check_rounded : Icons.auto_awesome_rounded, color: _completed.contains(aiAcademyLessons[i].id) ? const Color(0xFF16866B) : _aiBlue),
                        ),
                        title: Text('${i + 1}. ${aiAcademyLessons[i].title}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        subtitle: Text(aiAcademyLessons[i].duration, style: const TextStyle(fontSize: 11)),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => _openLesson(aiAcademyLessons[i]),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text('هذا مسار تعليمي تمهيدي مستقل. لا يتضمن حالياً اتصالاً مباشراً بخدمة Gemini؛ ستضاف ميزات المساعد والتدريب بعد إعداد التكامل الآمن واختباره.', style: TextStyle(color: Color(0xFF6F7C90), height: 1.5, fontSize: 12)),
                ],
              ),
      ),
    );
  }
}

class AiAcademyLessonScreen extends StatefulWidget {
  const AiAcademyLessonScreen({super.key, required this.lesson});
  final AiAcademyLesson lesson;

  @override
  State<AiAcademyLessonScreen> createState() => _AiAcademyLessonScreenState();
}

class _AiAcademyLessonScreenState extends State<AiAcademyLessonScreen> {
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
        appBar: AppBar(title: const Text('درس الذكاء الاصطناعي'), backgroundColor: Colors.white, foregroundColor: _aiNavy, elevation: 0),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(lesson.duration, style: const TextStyle(color: _aiBlue, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text(lesson.title, style: const TextStyle(color: _aiNavy, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 13),
            _contentCard('هدف الدرس', lesson.goal),
            const SizedBox(height: 10),
            _contentCard('الشرح', lesson.explanation),
            const SizedBox(height: 10),
            _contentCard('مثال توضيحي', lesson.example),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تحقق من فهمك', style: TextStyle(color: _aiNavy, fontSize: 16, fontWeight: FontWeight.w900)),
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
                              key: ValueKey('ai-option-$i'),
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
                      key: const ValueKey('ai-feedback'),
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
                        key: const ValueKey('check-ai-answer'),
                        onPressed: _selected == null ? null : () => setState(() => _checked = true),
                        child: const Text('تحقق من الإجابة'),
                      ),
                    )
                  else if (correct)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('complete-ai-lesson'),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('إكمال الدرس'),
                      ),
                    )
                  else
                    OutlinedButton(
                      key: const ValueKey('retry-ai-answer'),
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
          Text(title, style: const TextStyle(color: _aiNavy, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(body, style: const TextStyle(height: 1.6, fontSize: 13)),
        ]),
      );
}
