import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'vocabulary_review.dart';

const _quizInk = Color(0xFF17243A);
const _quizBlue = Color(0xFF3978F6);

class VocabularyQuizScreen extends StatefulWidget {
  const VocabularyQuizScreen({super.key});
  @override
  State<VocabularyQuizScreen> createState() => _VocabularyQuizScreenState();
}

class _VocabularyQuizScreenState extends State<VocabularyQuizScreen> {
  static const _bestKey = 'spa_academy_vocabulary_quiz_best_v1';
  static const _lastKey = 'spa_academy_vocabulary_quiz_last_v1';
  static const _attemptsKey = 'spa_academy_vocabulary_quiz_attempts_v1';
  static const _questionCount = 10;
  int _questionIndex = 0;
  int _correctAnswers = 0;
  int? _selectedOption;
  bool _finished = false;
  bool _saving = false;
  int _bestScore = 0;
  int _attempts = 0;

  List<VocabularyWord> get _questions => starterVocabulary.take(_questionCount).toList(growable: false);

  List<VocabularyWord> _optionsFor(VocabularyWord question) {
    final sourceIndex = starterVocabulary.indexOf(question);
    final options = [
      question,
      starterVocabulary[(sourceIndex + 3) % starterVocabulary.length],
      starterVocabulary[(sourceIndex + 7) % starterVocabulary.length],
      starterVocabulary[(sourceIndex + 11) % starterVocabulary.length],
    ];
    // Rotate and alternate direction so the correct answer is not always first.
    final shift = _questionIndex % options.length;
    final rotated = [...options.skip(shift), ...options.take(shift)];
    return _questionIndex.isOdd ? rotated.reversed.toList() : rotated;
  }

  int get _scorePercent => ((_correctAnswers / _questions.length) * 100).round();

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _bestScore = preferences.getInt(_bestKey) ?? 0;
      _attempts = preferences.getInt(_attemptsKey) ?? 0;
    });
  }

  Future<void> _selectAnswer(int optionIndex) async {
    if (_selectedOption != null || _finished) return;
    final question = _questions[_questionIndex];
    final options = _optionsFor(question);
    final isCorrect = options[optionIndex].id == question.id;
    setState(() {
      _selectedOption = optionIndex;
      if (isCorrect) _correctAnswers++;
    });
    if (!isCorrect) {
      // Reuse the review queue so missed quiz words appear first in vocabulary review.
      final preferences = await SharedPreferences.getInstance();
      final reviewIds = preferences.getStringList('spa_academy_review_again_v1') ?? <String>[];
      if (!reviewIds.contains(question.id)) {
        reviewIds.add(question.id);
        await preferences.setStringList('spa_academy_review_again_v1', reviewIds);
      }
    }
  }

  Future<void> _advance() async {
    if (_selectedOption == null) return;
    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
      });
      return;
    }
    setState(() => _saving = true);
    final preferences = await SharedPreferences.getInstance();
    final best = _scorePercent > _bestScore ? _scorePercent : _bestScore;
    final attempts = _attempts + 1;
    await preferences.setInt(_lastKey, _scorePercent);
    await preferences.setInt(_bestKey, best);
    await preferences.setInt(_attemptsKey, attempts);
    if (!mounted) return;
    setState(() {
      _bestScore = best;
      _attempts = attempts;
      _finished = true;
      _saving = false;
    });
  }

  void _restart() {
    setState(() {
      _questionIndex = 0;
      _correctAnswers = 0;
      _selectedOption = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_questionIndex];
    final options = _optionsFor(question);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: AppBar(
          title: const Text('اختبار المفردات'),
          backgroundColor: Colors.white,
          foregroundColor: _quizInk,
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF17385F),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('اختبر ما تعلّمته', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(_finished ? 'أنهيت المحاولة الحالية' : 'السؤال ${_questionIndex + 1} من ${_questions.length}', style: const TextStyle(color: Color(0xFFD9E9FF))),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _finished ? 1 : (_questionIndex + (_selectedOption == null ? 0 : 1)) / _questions.length,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_finished)
              _buildResult()
            else ...[
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  const Text('ما معنى هذه الكلمة؟', style: TextStyle(color: Color(0xFF8792A5), fontSize: 13)),
                  const SizedBox(height: 14),
                  Text(question.word, textDirection: TextDirection.ltr, style: const TextStyle(color: _quizInk, fontSize: 32, fontWeight: FontWeight.w900)),
                ]),
              ),
              const SizedBox(height: 14),
              ...List.generate(options.length, (index) {
                final option = options[index];
                final selected = _selectedOption == index;
                final isCorrect = option.id == question.id;
                final showFeedback = _selectedOption != null;
                final background = showFeedback && isCorrect
                    ? const Color(0xFFE5F8F2)
                    : showFeedback && selected ? const Color(0xFFFFECEC) : Colors.white;
                final border = showFeedback && isCorrect
                    ? const Color(0xFF22A887)
                    : showFeedback && selected ? const Color(0xFFD65B5B) : const Color(0xFFE8EDF5);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: OutlinedButton(
                    key: isCorrect ? const ValueKey('quiz-correct-answer') : ValueKey('quiz-option-${option.id}'),
                    onPressed: _selectedOption == null ? () => _selectAnswer(index) : null,
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerRight,
                      backgroundColor: background,
                      foregroundColor: _quizInk,
                      side: BorderSide(color: border),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Row(children: [
                      Expanded(child: Text(option.meaning)),
                      if (showFeedback && isCorrect) const Icon(Icons.check_circle, color: Color(0xFF22A887)),
                      if (showFeedback && selected && !isCorrect) const Icon(Icons.cancel, color: Color(0xFFD65B5B)),
                    ]),
                  ),
                );
              }),
              if (_selectedOption != null) ...[
                const SizedBox(height: 4),
                Text(
                  options[_selectedOption!].id == question.id
                      ? 'إجابة صحيحة، أحسنت!'
                      : 'ليست الإجابة الصحيحة. الإجابة هي: ${question.meaning}',
                  key: const ValueKey('quiz-answer-feedback'),
                  style: TextStyle(
                    color: options[_selectedOption!].id == question.id ? const Color(0xFF16866B) : const Color(0xFFC14F4F),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('quiz-next'),
                  onPressed: _saving ? null : _advance,
                  child: Text(_questionIndex == _questions.length - 1 ? 'إنهاء الاختبار' : 'السؤال التالي'),
                ),
              ],
            ],
            const SizedBox(height: 12),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('العودة إلى الاستكشاف')),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    final passed = _scorePercent >= 70;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        Icon(passed ? Icons.emoji_events_rounded : Icons.auto_stories_rounded, color: passed ? const Color(0xFFE99A36) : _quizBlue, size: 52),
        const SizedBox(height: 12),
        Text('$_scorePercent%', key: const ValueKey('quiz-final-score'), style: const TextStyle(color: _quizInk, fontSize: 36, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text('$_correctAnswers من ${_questions.length} إجابات صحيحة', style: const TextStyle(color: _quizInk, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(passed ? 'ممتاز! واصل التدرّب للمحافظة على مستواك.' : 'مراجعة الكلمات ثم إعادة الاختبار ستساعدك على التقدّم.', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF8792A5))),
        const SizedBox(height: 14),
        Text('أفضل نتيجة: $_bestScore%  ·  عدد المحاولات: $_attempts'),
        const SizedBox(height: 16),
        FilledButton.icon(key: const ValueKey('quiz-restart'), onPressed: _restart, icon: const Icon(Icons.refresh_rounded), label: const Text('إعادة الاختبار')),
      ]),
    );
  }
}
