import 'dart:math';

import 'package:flutter/material.dart';

import 'package:rawdah/core/content/content.dart';
import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/quizzes/presentation/quizzes_screen.dart';

/// كلمة قرآنية ومعناها مختصرا من التفسير الميسر، مع اسم السورة.
typedef QWord = (String, String, String);

/// كنوز الكلمات: ثلاث مستويات من قصار السور. بانتظار اعتماد اللجنة الشرعية.
const kWordLevels = <(String, List<QWord>)>[
  ('المستوى الأول', [
    ('الصمد', 'السيد الذي يقصده الخلق في حاجاتهم', 'الإخلاص'),
    ('كفوا', 'مثيلا ومساويا', 'الإخلاص'),
    ('الفلق', 'الصبح', 'الفلق'),
    ('غاسق إذا وقب', 'الليل إذا أظلم ودخل', 'الفلق'),
    ('الوسواس الخناس', 'الشيطان يوسوس ويختفي عند ذكر الله', 'الناس'),
    ('الكوثر', 'نهر في الجنة أعطاه الله نبيه ﷺ', 'الكوثر'),
    ('شانئك', 'مبغضك', 'الكوثر'),
    ('الأبتر', 'المقطوع من كل خير', 'الكوثر'),
    ('الماعون', 'ما يتعاون به الناس من أدوات', 'الماعون'),
    ('يدع اليتيم', 'يدفع اليتيم بعنف وقسوة', 'الماعون'),
    ('إيلاف', 'إلف واعتياد', 'قريش'),
    ('أبابيل', 'جماعات متتابعة', 'الفيل'),
  ]),
  ('المستوى الثاني', [
    ('سجيل', 'طين متحجر', 'الفيل'),
    ('كعصف مأكول', 'كورق الزرع الذي أكلته الدواب', 'الفيل'),
    ('همزة لمزة', 'كثير العيب للناس والطعن فيهم', 'الهمزة'),
    ('الحطمة', 'النار التي تحطم ما يلقى فيها', 'الهمزة'),
    ('العاديات', 'الخيل تجري في سبيل الله', 'العاديات'),
    ('ضبحا', 'صوت أنفاسها إذا جرت', 'العاديات'),
    ('القارعة', 'يوم القيامة تقرع القلوب بأهوالها', 'القارعة'),
    ('الفراش المبثوث', 'الفراش المتفرق المنتشر', 'القارعة'),
    ('العهن المنفوش', 'الصوف المنفوش', 'القارعة'),
    ('هاوية', 'من أسماء النار', 'القارعة'),
    ('التكاثر', 'التفاخر بكثرة الأموال والأولاد', 'التكاثر'),
    ('أثقالها', 'ما في بطن الأرض من الموتى والكنوز', 'الزلزلة'),
  ]),
  ('المستوى الثالث', [
    ('البينة', 'الحجة الواضحة، وهو الرسول ﷺ', 'البينة'),
    ('القيمة', 'المستقيمة', 'البينة'),
    ('مطلع الفجر', 'طلوع الفجر', 'القدر'),
    ('علق', 'الدم الجامد', 'العلق'),
    ('ناديه', 'أهل مجلسه', 'العلق'),
    ('الزبانية', 'ملائكة العذاب', 'العلق'),
    ('وزرك', 'ذنبك وحملك الثقيل', 'الشرح'),
    ('الضحى', 'وقت ارتفاع الشمس أول النهار', 'الضحى'),
    ('سجى', 'سكن وأظلم', 'الضحى'),
    ('قلى', 'أبغض', 'الضحى'),
    ('عائلا', 'فقيرا', 'الضحى'),
    ('فانصب', 'اجتهد في العبادة', 'الشرح'),
  ]),
];

String wordLevelId(int l) => 'words_lvl_$l';

/// أسئلة مستوى: لكل كلمة معناها الصحيح ومعنيان من كلمات المستوى نفسه، بترتيب ثابت لكل كلمة.
List<Question> wordQuiz(int level) {
  final ws = kWordLevels[level].$2;
  return [
    for (var i = 0; i < ws.length; i++)
      () {
        final r = Random(level * 100 + i);
        final others = [for (var k = 0; k < ws.length; k++) if (k != i) ws[k].$2]..shuffle(r);
        final opts = [ws[i].$2, others[0], others[1]]..shuffle(r);
        return Question('kw_${level}_$i', 2, 'ما معنى «${ws[i].$1}» في سورة ${ws[i].$3}؟', opts, opts.indexOf(ws[i].$2), '«${ws[i].$1}»: ${ws[i].$2}.');
      }(),
  ];
}

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).current!;
    const colors = [Color(0xFF10B981), Color(0xFF0EA5E9), Color(0xFF8B5CF6)];
    return ChildShell(
      theme: SceneTheme.quran,
      child: Column(children: [
        const KidBar(title: 'كنوز الكلمات'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('اعرف معاني كلمات قصار السور، ثم اختبر نفسك', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 12),
            for (var l = 0; l < kWordLevels.length; l++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BigTile(
                  title: kWordLevels[l].$1,
                  subtitle: (l == 0 || c.completed.contains(wordLevelId(l - 1))) ? '${kWordLevels[l].$2.length} كلمة من ${{for (final w in kWordLevels[l].$2) w.$3}.join('، ')}' : 'يفتح بعد اجتياز المستوى السابق',
                  icon: (l == 0 || c.completed.contains(wordLevelId(l - 1))) ? Icons.diamond_rounded : Icons.lock_rounded,
                  color: (l == 0 || c.completed.contains(wordLevelId(l - 1))) ? colors[l] : const Color(0xFF475569),
                  done: c.completed.contains(wordLevelId(l)),
                  onTap: () {
                    if (!(l == 0 || c.completed.contains(wordLevelId(l - 1)))) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اجتز المستوى السابق أولا')));
                      return;
                    }
                    Navigator.of(context).push(ChannelRoute<void>(builder: (_) => WordCardsScreen(level: l)));
                  },
                ),
              ),
            Text('المعاني مختصرة من التفسير الميسر، والمحتوى بانتظار اعتماد اللجنة الشرعية', textAlign: TextAlign.center, style: RT.body(13, color: RC.onDarkSoft)),
          ]),
        ),
      ]),
    );
  }
}

/// بطاقات تقلب: الكلمة في الوجه، ومعناها في الظهر.
class WordCardsScreen extends StatefulWidget {
  final int level;
  const WordCardsScreen({super.key, required this.level});
  @override
  State<WordCardsScreen> createState() => _WordCardsScreenState();
}

class _WordCardsScreenState extends State<WordCardsScreen> {
  int _i = 0;
  bool _back = false;

  Future<void> _quiz() async {
    final l = widget.level;
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (ctx) => QuizRunner(
        title: 'اختبار ${kWordLevels[l].$1}',
        questions: wordQuiz(l),
        onFinish: (right) async {
          final st = AppScope.read(ctx);
          final n = kWordLevels[l].$2.length;
          if (right >= (n * 0.75).ceil()) {
            final first = st.complete(wordLevelId(l), stars: 6);
            st.bump('learn');
            await showReward(ctx, stars: first ? 6 : 0, title: 'اجتزت ${kWordLevels[l].$1}: $right من $n');
          } else {
            await showReward(ctx, stars: 0, title: '$right من $n، راجع البطاقات وحاول مرة ثانية');
          }
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ws = kWordLevels[widget.level].$2;
    final w = ws[_i];
    final last = _i + 1 == ws.length;
    return ChildShell(
      theme: SceneTheme.quran,
      child: Column(children: [
        KidBar(title: kWordLevels[widget.level].$1),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            CandyProgress(value: (_i + 1) / ws.length, color: const Color(0xFF10B981)),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                Haptics.tap();
                setState(() => _back = !_back);
                if (_back) Voice.instance.say(w.$2);
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, a) => ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(a), child: FadeTransition(opacity: a, child: child)),
                child: TvFrame(
                  key: ValueKey('$_i$_back'),
                  body: _back ? const Color(0xFF0EA5E9) : const Color(0xFF10B981),
                  child: SizedBox(
                    height: 200,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('سورة ${w.$3}', style: RT.display(15, color: const Color(0xFFFFE48A))),
                      const SizedBox(height: 10),
                      Text(_back ? w.$2 : w.$1, textAlign: TextAlign.center, style: RT.display(_back ? 22 : 34, color: Colors.white)),
                      const SizedBox(height: 10),
                      Text(_back ? 'المعنى' : 'اضغط لترى المعنى', style: RT.body(13, color: RC.onDarkSoft)),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PrimaryButton(label: 'السابقة', color: const Color(0xFF6366F1), onTap: _i == 0 ? null : () => setState(() { _i--; _back = false; }))),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: last ? 'ابدأ الاختبار' : 'التالية',
                  color: const Color(0xFF10B981),
                  onTap: last ? _quiz : () => setState(() { _i++; _back = false; }),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
