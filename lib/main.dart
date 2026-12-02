// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

void main() => runApp(const SpaAcademyApp());

const navy = Color(0xFF17385F);
const blue = Color(0xFF3978F6);
const ink = Color(0xFF17243A);
const bg = Color(0xFFF5F7FB);

class SpaAcademyApp extends StatelessWidget {
  const SpaAcademyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SPA Academy', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: bg, colorScheme: ColorScheme.fromSeed(seedColor: blue)),
    home: const AcademyHome(),
  );
}

class AcademyHome extends StatefulWidget {
  const AcademyHome({super.key});
  @override
  State<AcademyHome> createState() => _AcademyHomeState();
}

class _AcademyHomeState extends State<AcademyHome> {
  int selected = 0;
  String search = '';
  bool searching = false;

  List<List<String>> get filteredCourses => courseData
      .where((course) => course[0].toLowerCase().contains(search.trim().toLowerCase()))
      .toList();
  final courseData = const [
    ['اللغة الإنجليزية', 'المستوى A1 · 24 درساً', '68', '0.68'],
    ['قواعد اللغة', 'أساسيات وتطبيقات', '42', '0.42'],
    ['مهارات المحادثة', 'تحدث بثقة وطلاقة', '25', '0.25'],
  ];
  void notice(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text, textAlign: TextAlign.right), behavior: SnackBarBehavior.floating));

  @override
  Widget build(BuildContext context) {
    final names = ['الرئيسية', 'دوراتي', 'التعلّم', 'حسابي'];
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      body: SafeArea(child: CustomScrollView(physics: const BouncingScrollPhysics(), slivers: [
        SliverToBoxAdapter(child: _header()),
        if (selected == 0) ...[
          SliverToBoxAdapter(child: _hero()),
          SliverToBoxAdapter(child: _stats()),
          SliverToBoxAdapter(child: _section('تابع تعلّمك', 'عرض الكل', () => setState(() => selected = 1))),
          SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 18), sliver: SliverList.builder(
            itemCount: filteredCourses.isEmpty ? 1 : filteredCourses.length,
            itemBuilder: (context, i) {
              if (filteredCourses.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: Text('لا توجد دورات تطابق بحثك', style: TextStyle(color: Color(0xFF8792A5)))),
                );
              }
              return Padding(padding: const EdgeInsets.only(bottom: 12), child: _course(filteredCourses[i], courseData.indexOf(filteredCourses[i])));
            },
          )),
          SliverToBoxAdapter(child: _weekly()),
        ] else ...[
          SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 14), child: Text(names[selected], style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: ink)))),
          if (selected == 1) SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 18), sliver: SliverList.builder(
            itemCount: filteredCourses.isEmpty ? 1 : filteredCourses.length,
            itemBuilder: (context, i) {
              if (filteredCourses.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: Text('لا توجد دورات تطابق بحثك', style: TextStyle(color: Color(0xFF8792A5)))),
                );
              }
              return Padding(padding: const EdgeInsets.only(bottom: 12), child: _course(filteredCourses[i], courseData.indexOf(filteredCourses[i])));
            },
          ))
          else if (selected == 2) SliverToBoxAdapter(child: _explore())
          else SliverToBoxAdapter(child: _profile()),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ])),
      bottomNavigationBar: _bottomNav(names),
    ));
  }

  Widget _header() => Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 8), child: Row(children: [
    Container(width: 45, height: 45, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.school_rounded, color: blue, size: 25)),
    const SizedBox(width: 10),
    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('SPA Academy', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: ink)),
      Text('أكاديمية التعلّم الذكي', style: TextStyle(fontSize: 11, color: Color(0xFF8792A5))),
    ])),
    if (searching) ...[
      SizedBox(width: 118, child: TextField(key: const ValueKey('course-search'), autofocus: true, onChanged: (v) => setState(() => search = v), decoration: InputDecoration(hintText: 'ابحث عن دورة', isDense: true, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))),
      const SizedBox(width: 5),
      _action(Icons.close_rounded, () => setState(() { searching = false; search = ''; }), key: const ValueKey('clear-search')),
    ] else _action(Icons.search_rounded, () => setState(() => searching = true), key: const ValueKey('open-search')),
    const SizedBox(width: 7), _action(Icons.notifications_none_rounded, () => notice('لا توجد إشعارات جديدة')),
  ]));

  Widget _action(IconData icon, VoidCallback tap, {Key? key}) => Material(key: key, color: Colors.white, borderRadius: BorderRadius.circular(14), child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(14), child: SizedBox(width: 40, height: 40, child: Icon(icon, color: ink))));

  Widget _hero() => Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 18), child: Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF17385F), Color(0xFF2B619D)], begin: Alignment.topRight, end: Alignment.bottomLeft), borderRadius: BorderRadius.circular(25), boxShadow: const [BoxShadow(color: Color(0x222B619D), blurRadius: 18, offset: Offset(0, 8))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('أهلاً بعودتك 👋', style: TextStyle(color: Color(0xFFD9E9FF), fontSize: 13)),
      const SizedBox(height: 8),
      const Text('رحلتك نحو المعرفة\nتبدأ بخطوة اليوم', style: TextStyle(color: Colors.white, fontSize: 23, height: 1.4, fontWeight: FontWeight.w800)),
      const SizedBox(height: 17),
      ElevatedButton.icon(onPressed: () => notice('تم فتح مسار التعلّم'), icon: const Icon(Icons.arrow_back_rounded, size: 18), label: const Text('تابع التعلّم'), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: navy, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)))),
    ]),
  ));

  Widget _stats() => Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 22), child: Row(children: [
    _stat('الدورات', '03', Icons.library_books_rounded, const Color(0xFFEAF1FF), blue),
    const SizedBox(width: 9), _stat('ساعات التعلّم', '12.5', Icons.timer_rounded, const Color(0xFFE5F8F2), const Color(0xFF22A887)),
    const SizedBox(width: 9), _stat('الإنجاز', '68%', Icons.emoji_events_rounded, const Color(0xFFFFF2E4), const Color(0xFFE99A36)),
  ]));

  Widget _stat(String label, String value, IconData icon, Color tint, Color color) => Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(width: 32, height: 32, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 18)),
    const SizedBox(height: 10), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: ink)),
    const SizedBox(height: 3), Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, color: Color(0xFF8792A5))),
  ])));

  Widget _section(String title, String action, VoidCallback tap) => Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 12), child: Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: ink))),
    TextButton(onPressed: tap, child: Text(action, style: const TextStyle(color: blue, fontSize: 12, fontWeight: FontWeight.w700))),
  ]));

  Widget _course(List<String> c, int index) {
    final colors = [blue, const Color(0xFF8A62E8), const Color(0xFFEE9B42)];
    final icons = [Icons.language_rounded, Icons.menu_book_rounded, Icons.forum_rounded];
    final progress = double.parse(c[3]);
    return Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Row(children: [
      Container(width: 52, height: 52, decoration: BoxDecoration(color: colors[index].withValues(alpha: .11), borderRadius: BorderRadius.circular(16)), child: Icon(icons[index], color: colors[index], size: 26)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(c[0], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 3), Text(c[1], style: const TextStyle(fontSize: 10, color: Color(0xFF8792A5))),
        const SizedBox(height: 9), ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: progress, minHeight: 6, backgroundColor: const Color(0xFFEFF2F7), color: colors[index])),
        const SizedBox(height: 5), Text('${c[2]}% مكتمل', style: TextStyle(fontSize: 10, color: colors[index], fontWeight: FontWeight.w700)),
      ])),
      IconButton(onPressed: () => _openCourse(c, index), icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF9AA5B5))),
    ]));
  }

  void _openCourse(List<String> course, int index) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Directionality(textDirection: TextDirection.rtl, child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: const Color(0xFFE2E7EF), borderRadius: BorderRadius.circular(5)))),
          const SizedBox(height: 20),
          Text(course[0], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink)),
          const SizedBox(height: 5), Text(course[1], style: const TextStyle(color: Color(0xFF8792A5), fontSize: 12)),
          const SizedBox(height: 17),
          const Text('محتوى الدورة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 10),
          ...List.generate(5, (lesson) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Material(color: const Color(0xFFF6F8FC), borderRadius: BorderRadius.circular(14), child: ListTile(
            leading: CircleAvatar(radius: 17, backgroundColor: const Color(0xFFEAF1FF), child: Text('${lesson + 1}', style: const TextStyle(color: blue, fontWeight: FontWeight.w800, fontSize: 12))),
            title: Text(['مقدمة الدورة', 'المفردات الأساسية', 'التطبيق العملي', 'تمارين ومراجعة', 'اختبار قصير'][lesson], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink)),
            trailing: const Icon(Icons.play_circle_outline_rounded, color: blue),
            onTap: () { Navigator.pop(context); notice('المحتوى التعليمي الحقيقي سيُربط لاحقاً'); },
          )))),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () { Navigator.pop(context); notice('تم فتح الدورة'); }, child: const Text('متابعة الدورة'))),
        ])),
      )),
    );
  }

  Widget _weekly() => Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 0), child: Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(21)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('نشاطك هذا الأسبوع', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ink)),
    const SizedBox(height: 4), const Text('استمر، أنت تحقق تقدماً رائعاً', style: TextStyle(fontSize: 11, color: Color(0xFF8792A5))),
    const SizedBox(height: 17),
    SizedBox(height: 90, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(7, (i) {
      const bars = [25.0, 38.0, 30.0, 54.0, 42.0, 68.0, 48.0]; const days = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];
      return Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [Container(width: 17, height: bars[i], decoration: BoxDecoration(color: i == 5 ? blue : const Color(0xFFE7EEFC), borderRadius: BorderRadius.circular(8))), const SizedBox(height: 7), Text(days[i], style: const TextStyle(fontSize: 10, color: Color(0xFF8994A5)))]));
    }))),
  ])));

  Widget _explore() => Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Column(children: [
    _exploreTile('اللغات', 'طوّر مهاراتك في اللغات العالمية', Icons.translate_rounded, const Color(0xFFEAF1FF), blue, () => setState(() => selected = 1)),
    _exploreTile('المهارات الشخصية', 'تواصل، تفكير وإبداع', Icons.lightbulb_outline_rounded, const Color(0xFFFFF2E4), const Color(0xFFE99A36), () => notice('سيتم إضافة مسارات المهارات قريباً')),
    _exploreTile('التعلّم اليومي', 'خطوات قصيرة نحو هدفك', Icons.today_rounded, const Color(0xFFE5F8F2), const Color(0xFF22A887), () => notice('تم اختيار خطة التعلّم اليومي')),
    const SizedBox(height: 14),
    Container(width: double.infinity, padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFF17385F), borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ابدأ اليوم', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
      SizedBox(height: 5), Text('اختر موضوعاً جديداً وتعلّم شيئاً مفيداً كل يوم.', style: TextStyle(color: Color(0xFFD9E9FF), height: 1.5, fontSize: 12)),
    ])),
  ]));

  Widget _exploreTile(String title, String subtitle, IconData icon, Color tint, Color color, VoidCallback tap) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Material(color: Colors.white, borderRadius: BorderRadius.circular(19), child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(19), child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
    Container(width: 48, height: 48, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: color, size: 25)),
    const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: ink, fontSize: 14)),
      const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: Color(0xFF8792A5), fontSize: 11)),
    ])), const Icon(Icons.chevron_left_rounded, color: Color(0xFF9AA5B5)),
  ])))));

  Widget _profile() => Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Column(children: [
    Container(width: double.infinity, padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)), child: Column(children: [
      Container(width: 76, height: 76, decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(25)), child: const Icon(Icons.person_rounded, size: 42, color: blue)),
      const SizedBox(height: 12), const Text('متعلّم SPA Academy', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 4), const Text('رحلتك التعليمية مستمرة', style: TextStyle(fontSize: 11, color: Color(0xFF8792A5))),
    ])),
    const SizedBox(height: 14),
    _profileRow(Icons.workspace_premium_rounded, 'إنجازاتي', 'تابع الشارات والتقدم', () => notice('سيتم ربط الإنجازات بحسابك')),
    _profileRow(Icons.notifications_outlined, 'الإشعارات', 'تذكيرات التعلّم', () => notice('الإشعارات قيد الإعداد')),
    _profileRow(Icons.settings_outlined, 'الإعدادات', 'اللغة والمظهر', () => notice('الإعدادات قيد التطوير')),
    _profileRow(Icons.help_outline_rounded, 'المساعدة', 'الدعم والأسئلة الشائعة', () => notice('سيتم إضافة مركز المساعدة')),
  ]));

  Widget _profileRow(IconData icon, String title, String subtitle, VoidCallback tap) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Material(color: Colors.white, borderRadius: BorderRadius.circular(17), child: InkWell(onTap: tap, borderRadius: BorderRadius.circular(17), child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [
    Icon(icon, color: blue, size: 23), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: ink)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 10, color: Color(0xFF8792A5))),
    ])), const Icon(Icons.chevron_left_rounded, color: Color(0xFF9AA5B5)),
  ])))));

  Widget _bottomNav(List<String> labels) {
    const icons = [
      Icons.home_rounded,
      Icons.play_circle_outline_rounded,
      Icons.explore_outlined,
      Icons.person_outline_rounded,
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A17243A),
            blurRadius: 16,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            children: List.generate(
              4,
              (i) => Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => selected = i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icons[i],
                          size: 22,
                          color: selected == i ? blue : const Color(0xFF9AA5B5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: selected == i
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: selected == i
                                ? blue
                                : const Color(0xFF9AA5B5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
