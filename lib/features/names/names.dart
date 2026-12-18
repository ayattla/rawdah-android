import 'dart:math';

import 'package:flutter/material.dart';

import 'package:rawdah/core/content/content.dart';
import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/quizzes/presentation/quizzes_screen.dart';

/// أسماء الله الحسنى الواردة في القرآن مع معنى مختصر. بانتظار اعتماد اللجنة الشرعية.
const kNameLevels = <List<(String, String)>>[
  [
    ('الرحمن', 'ذو الرحمة الواسعة التي وسعت كل الخلق'),
    ('الرحيم', 'الذي يرحم عباده المؤمنين'),
    ('الملك', 'المالك لكل شيء المتصرف فيه'),
    ('القدوس', 'المنزه عن كل نقص وعيب'),
    ('السلام', 'السالم من كل عيب، ومنه تطلب السلامة'),
    ('العزيز', 'القوي الغالب الذي لا يغلبه أحد'),
    ('الخالق', 'الذي أوجد كل شيء من العدم'),
    ('الغفار', 'الذي يغفر الذنوب مهما كثرت'),
    ('الوهاب', 'كثير العطاء بلا مقابل'),
    ('الرزاق', 'الذي يرزق جميع الخلق'),
  ],
  [
    ('العليم', 'الذي يعلم كل شيء ظاهره وباطنه'),
    ('السميع', 'الذي يسمع كل الأصوات مهما خفيت'),
    ('البصير', 'الذي يرى كل شيء مهما صغر'),
    ('الحكيم', 'الذي يضع كل شيء في موضعه الصحيح'),
    ('اللطيف', 'الذي يوصل الخير لعباده من حيث لا يشعرون'),
    ('الخبير', 'الذي يعلم خفايا الأمور وبواطنها'),
    ('الحليم', 'الذي لا يعجل بالعقوبة على من عصاه'),
    ('الشكور', 'الذي يثيب على العمل القليل بالأجر الكثير'),
    ('الحفيظ', 'الذي يحفظ خلقه ويحفظ عليهم أعمالهم'),
    ('الكريم', 'كثير الخير والإحسان'),
  ],
  [
    ('الرقيب', 'المطلع على كل شيء فلا يغيب عنه شيء'),
    ('المجيب', 'الذي يجيب دعاء من دعاه'),
    ('الودود', 'الذي يحب عباده الصالحين ويحبونه'),
    ('القوي', 'كامل القوة الذي لا يعجزه شيء'),
    ('الحي', 'الذي له الحياة الكاملة فلا يموت'),
    ('القيوم', 'القائم بنفسه المقيم لكل خلقه'),
    ('الأحد', 'المنفرد الذي لا شريك له ولا مثيل'),
    ('التواب', 'الذي يقبل توبة عباده إذا رجعوا إليه'),
    ('العفو', 'الذي يمحو الذنوب ويتجاوز عنها'),
    ('الغني', 'الذي لا يحتاج إلى أحد وكل الخلق محتاجون إليه'),
  ],
];

String nameLevelId(int l) => 'names_$l';

List<Question> nameQuiz(int level) {
  final ns = kNameLevels[level];
  return [
    for (var i = 0; i < ns.length; i++)
      () {
        final r = Random(level * 70 + i);
        final others = [for (var k = 0; k < ns.length; k++) if (k != i) ns[k].$1]..shuffle(r);
        final opts = [ns[i].$1, others[0], others[1]]..shuffle(r);
        return Question('nm_${level}_$i', 1, 'أي اسم من أسماء الله معناه: ${ns[i].$2}؟', opts, opts.indexOf(ns[i].$1), '${ns[i].$1}: ${ns[i].$2}.');
      }(),
  ];
}

class NamesScreen extends StatelessWidget {
  const NamesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).current!;
    const colors = [Color(0xFF0D9488), Color(0xFF0EA5E9), Color(0xFF8B5CF6)];
    bool open(int l) => l == 0 || c.completed.contains(nameLevelId(l - 1));
    return ChildShell(
      theme: SceneTheme.islamic,
      child: Column(children: [
        const KidBar(title: 'أسماء الله الحسنى'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('قال الله تعالى: ولله الأسماء الحسنى فادعوه بها، سورة الأعراف', textAlign: TextAlign.center, style: RT.display(16, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 12),
            for (var l = 0; l < kNameLevels.length; l++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BigTile(
                  title: 'المجموعة ${l + 1}',
                  subtitle: open(l) ? '${kNameLevels[l].take(4).map((e) => e.$1).join('، ')}...' : 'تفتح بعد اجتياز المجموعة السابقة',
                  icon: open(l) ? Icons.auto_awesome_rounded : Icons.lock_rounded,
                  color: open(l) ? colors[l] : const Color(0xFF475569),
                  done: c.completed.contains(nameLevelId(l)),
                  onTap: () {
                    if (!open(l)) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اجتز المجموعة السابقة أولا')));
                      return;
                    }
                    Navigator.of(context).push(ChannelRoute<void>(builder: (_) => NameCardsScreen(level: l)));
                  },
                ),
              ),
            Text('المعاني مختصرة، والمحتوى بانتظار اعتماد اللجنة الشرعية', textAlign: TextAlign.center, style: RT.body(13, color: RC.onDarkSoft)),
          ]),
        ),
      ]),
    );
  }
}

class NameCardsScreen extends StatefulWidget {
  final int level;
  const NameCardsScreen({super.key, required this.level});
  @override
  State<NameCardsScreen> createState() => _NameCardsScreenState();
}

class _NameCardsScreenState extends State<NameCardsScreen> {
  int _i = 0;

  Future<void> _quiz() async {
    final l = widget.level;
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (ctx) => QuizRunner(
        title: 'اختبار المجموعة ${l + 1}',
        questions: nameQuiz(l),
        onFinish: (right) async {
          final st = AppScope.read(ctx);
          final n = kNameLevels[l].length;
          if (right >= (n * 0.75).ceil()) {
            final first = st.complete(nameLevelId(l), stars: 6);
            st.bump('learn');
            await showReward(ctx, stars: first ? 6 : 0, title: 'أحسنت، $right من $n');
          } else {
            await showReward(ctx, stars: 0, title: '$right من $n، راجع البطاقات وحاول مرة ثانية');
          }
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ns = kNameLevels[widget.level];
    final n = ns[_i];
    final last = _i + 1 == ns.length;
    return ChildShell(
      theme: SceneTheme.islamic,
      child: Column(children: [
        KidBar(title: 'المجموعة ${widget.level + 1}'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            CandyProgress(value: (_i + 1) / ns.length, color: const Color(0xFF0D9488)),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: TvFrame(
                key: ValueKey(_i),
                body: const Color(0xFF0D9488),
                screen: const Color(0xFF062E24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 210),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(n.$1, style: RT.display(44, color: const Color(0xFFFFE48A))),
                    const SizedBox(height: 12),
                    Text(n.$2, textAlign: TextAlign.center, style: RT.display(19, color: Colors.white, weight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
            TextButton.icon(onPressed: () => Voice.instance.say('${n.$1}. ${n.$2}'), icon: const Icon(Icons.volume_up_rounded), label: const Text('اسمعه')),
            Row(children: [
              Expanded(child: PrimaryButton(label: 'السابق', color: const Color(0xFF6366F1), onTap: _i == 0 ? null : () => setState(() => _i--))),
              const SizedBox(width: 10),
              Expanded(child: PrimaryButton(label: last ? 'ابدأ الاختبار' : 'التالي', color: const Color(0xFF0D9488), onTap: last ? _quiz : () => setState(() => _i++))),
            ]),
          ]),
        ),
      ]),
    );
  }
}
