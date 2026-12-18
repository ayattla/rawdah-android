import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:rawdah/core/content/content.dart';
import 'package:rawdah/core/content/quran_data.dart';
import 'package:rawdah/features/encyclopedia/encyclopedia.dart';
import 'package:rawdah/features/learn/domain/letters.dart';
import 'package:rawdah/features/learn/presentation/letters_screens.dart';
import 'package:rawdah/features/stories/presentation/stories_screen.dart';
import 'package:rawdah/features/quizzes/presentation/quizzes_screen.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/atlas/atlas.dart';
import 'package:rawdah/features/grow/tracks.dart';
import 'package:rawdah/features/home/presentation/home_screen.dart';
import 'package:rawdah/features/lab/home_lab.dart';
import 'package:rawdah/features/names/names.dart';
import 'package:rawdah/features/words/words.dart';

/// خطوة في مراحل التعليم: العنوان، معرف الإنجاز، القسم الذي تنجز فيه.
typedef PathStep = (String, String, String);

/// ثلاث مراحل مرتبة تجمع أقسام التعلم في طريق واحد واضح.
final kLearningPath = <(String, String, Color, List<PathStep>)>[
  ('التأسيس', 'أول خطواتك في العلم', const Color(0xFF10B981), [
    ('كنوز الكلمات: المستوى الأول', wordLevelId(0), 'كنوز الكلمات'),
    ('أسماء الله الحسنى: المجموعة 1', nameLevelId(0), 'أسماء الله الحسنى'),
    ('أطلس المعالم: الحرمان والسيرة', atlasId(0), 'أطلس المعالم'),
    ('مختبر البيت: البيضة الطافية', labId(0), 'مختبر البيت'),
    ('مختبر البيت: القلم المكسور', labId(1), 'مختبر البيت'),
  ]),
  ('البناء', 'توسع في معارفك', const Color(0xFF0EA5E9), [
    ('كنوز الكلمات: المستوى الثاني', wordLevelId(1), 'كنوز الكلمات'),
    ('أسماء الله الحسنى: المجموعة 2', nameLevelId(1), 'أسماء الله الحسنى'),
    ('أطلس المعالم: معالم بلادي', atlasId(1), 'أطلس المعالم'),
    ('فقه العبادات: المرحلة الأولى', stageId(kGrowTracks.first, 0), 'منصة الإنجاز'),
    ('مختبر البيت: برج السوائل', labId(3), 'مختبر البيت'),
  ]),
  ('التمكن', 'أتقن وصر قدوة', const Color(0xFF8B5CF6), [
    ('كنوز الكلمات: المستوى الثالث', wordLevelId(2), 'كنوز الكلمات'),
    ('كنوز الكلمات: المستوى الرابع', wordLevelId(3), 'كنوز الكلمات'),
    ('أسماء الله الحسنى: المجموعة 3', nameLevelId(2), 'أسماء الله الحسنى'),
    ('أطلس المعالم: حضارة المسلمين', atlasId(2), 'أطلس المعالم'),
    ('فقه العبادات: المرحلة الثانية', stageId(kGrowTracks.first, 1), 'منصة الإنجاز'),
  ]),
  ('الريادة', 'جرب بيدك وأكمل فقهك', const Color(0xFFF59E0B), [
    ('مختبر البيت: حبة الفول تكبر', labId(4), 'مختبر البيت'),
    ('مختبر البيت: ساعة الظل', labId(5), 'مختبر البيت'),
    ('مختبر البيت: المغناطيس الصياد', labId(6), 'مختبر البيت'),
    ('مختبر البيت: فقاعة البركان', labId(7), 'مختبر البيت'),
    ('فقه العبادات: المرحلة الثالثة', stageId(kGrowTracks.first, 2), 'منصة الإنجاز'),
  ]),
];

/// طريق الصغار (حتى 12 سنة): حروف وقصص وقصار السور قبل الاختبارات الأثقل.
final kKidPath = <(String, String, Color, List<PathStep>)>[
  ('التأسيس', 'أول خطواتك في العلم', const Color(0xFF10B981), [
    ('حروفي: حرف الألف', 'letter_ا', 'حروفي وأرقامي'),
    ('حروفي: حرف الباء', 'letter_ب', 'حروفي وأرقامي'),
    ('بيت القصص: أصحاب الفيل', 'story_fil', 'بيت القصص'),
    ('المدرسة: سورة الفاتحة', 'surah_1', 'المدرسة'),
    ('مختبر البيت: البيضة الطافية', labId(0), 'مختبر البيت'),
  ]),
  ('البناء', 'توسع في معارفك', const Color(0xFF0EA5E9), [
    ('حروفي: حرف التاء', 'letter_ت', 'حروفي وأرقامي'),
    ('حروفي: حرف الثاء', 'letter_ث', 'حروفي وأرقامي'),
    ('بيت القصص: النملة الحريصة', 'story_naml', 'بيت القصص'),
    ('المدرسة: سورة الإخلاص', 'surah_112', 'المدرسة'),
    ('موسوعة فانوسي: رف ديني', 'enc_deen', 'موسوعة فانوسي'),
  ]),
  ('التمكن', 'أتقن وصر قدوة', const Color(0xFF8B5CF6), [
    ('كنوز الكلمات: المستوى الأول', wordLevelId(0), 'كنوز الكلمات'),
    ('أسماء الله الحسنى: المجموعة 1', nameLevelId(0), 'أسماء الله الحسنى'),
    ('بيت القصص: التمرات الخمس', 'story_tamr', 'بيت القصص'),
    ('المدرسة: سورة الفلق', 'surah_113', 'المدرسة'),
    ('المبرمج الصغير: المستوى 1', 'code_1', 'المبرمج الصغير'),
  ]),
  ('الريادة', 'جرب بيدك واكتشف', const Color(0xFFF59E0B), [
    ('أطلس المعالم: الحرمان والسيرة', atlasId(0), 'أطلس المعالم'),
    ('المدرسة: سورة الناس', 'surah_114', 'المدرسة'),
    ('موسوعة فانوسي: رف سيرة ونور', 'enc_seerah', 'موسوعة فانوسي'),
    ('مختبر البيت: القلم المكسور', labId(1), 'مختبر البيت'),
    ('المبرمج الصغير: المستوى 2', 'code_2', 'المبرمج الصغير'),
  ]),
];

/// الطريق المناسب للفئة العمرية، ومعرف شهادة كل مرحلة فيه.
List<(String, String, Color, List<PathStep>)> pathFor(int band) => band <= 2 ? kKidPath : kLearningPath;
String pathCertId(int band, int s) => band <= 2 ? 'kpath_stage_$s' : 'path_stage_$s';

/// اختبار المرحلة: أسئلة مخلوطة من اختبارات خطواتها. null إذا خطواتها بلا أسئلة كافية.
Question _mc(String id, String text, String right, Iterable<String> wrong, Random r, String explain) {
  final opts = [right, ...(wrong.where((w) => w != right).toSet().toList()..shuffle(r)).take(2)]..shuffle(r);
  return Question(id, 0, text, opts, opts.indexOf(right), explain);
}

List<Question>? stageExam(List<PathStep> steps, [Random? r]) {
  r ??= Random();
  final pool = <Question>[
    for (final e in steps) ...[
      for (final l in kLetters)
        if (e.$2 == l.id) _mc('lt_${l.char}', 'وش اسم هذا الحرف: «${l.char}»؟', l.name, [for (final x in kLetters) x.name], r, 'هذا حرف ال${l.name}، ومن كلماته: ${l.words.first}'),
      for (final t in kStories)
        if (e.$2 == t.id) _mc('st_${t.id}', 'وش نتعلم من قصة «${t.title}»؟', t.moral, [for (final x in kStories) x.moral], r, 'قصة ${t.title} من ${t.source}'),
      for (final u in kSurahs)
        if (e.$2 == 'surah_${u.number}')
          _mc('su_${u.number}', 'كم عدد آيات سورة ${u.name}؟', '${u.ayat.length}', ['${u.ayat.length + 1}', '${u.ayat.length - 1}', '${u.ayat.length + 2}'], r, 'افتح المصحف على سورة ${u.name} وعد آياتها'),
    ],
    for (final e in steps)
      for (var i = 0; i < 4; i++) ...[
        if (e.$2 == wordLevelId(i)) ...wordQuiz(i),
        if (i < kNameLevels.length && e.$2 == nameLevelId(i)) ...nameQuiz(i),
        if (i < kAtlas.length && e.$2 == atlasId(i)) ...atlasQuiz(i),
        if (i < 3 && e.$2 == stageId(kGrowTracks.first, i)) ...stageQuiz(kGrowTracks.first, i),
      ],
  ]..shuffle(r);
  return pool.length < 4 ? null : pool.take(6).toList();
}

/// عدد الإجابات المطلوبة للنجاح: الثلثان.
int examPass(int n) => (n * 2 / 3).ceil();

/// شاشة الدرس نفسه إن أمكن فتحها مباشرة، وإلا null فيفتح القسم.
Widget? stepScreen(String id) {
  for (final f in kLetterFamilies) {
    for (final l in f.letters) {
      if (id == l.id) return LetterLessonScreen(letter: l, family: f);
    }
  }
  for (final t in kStories) {
    if (id == t.id) return StoryReader(story: t);
  }
  for (final h in kEncShelves) {
    if (id == 'enc_${h.id}') return EncShelfScreen(shelf: h);
  }
  for (var i = 0; i < kExperiments.length; i++) {
    if (id == labId(i)) return ExperimentScreen(index: i);
  }
  for (var i = 0; i < kWordLevels.length; i++) {
    if (id == wordLevelId(i)) return WordCardsScreen(level: i);
  }
  for (var i = 0; i < kNameLevels.length; i++) {
    if (id == nameLevelId(i)) return NameCardsScreen(level: i);
  }
  for (var i = 0; i < kAtlas.length; i++) {
    if (id == atlasId(i)) return AtlasCardsScreen(level: i);
  }
  return null;
}

/// أول خطوة لم تنجز بترتيب المراحل، أو null إذا اكتمل الطريق.
PathStep? nextPathStep(Set<String> completed, [List<(String, String, Color, List<PathStep>)>? path]) {
  for (final s in path ?? kLearningPath) {
    for (final e in s.$4) {
      if (!completed.contains(e.$2)) return e;
    }
  }
  return null;
}

/// بطاقة في الرئيسية تدل على الخطوة التالية.
class PathNextCard extends StatelessWidget {
  const PathNextCard({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current;
    if (c == null || !HomeMapScreen.isOpen(st, 'مراحل التعليم')) return const SizedBox.shrink();
    final path = pathFor(c.ageBand);
    final next = nextPathStep(c.completed.toSet(), path);
    if (next == null) return const SizedBox.shrink();
    final total = path.fold(0, (n, s) => n + s.$4.length);
    final done = path.fold(0, (n, s) => n + s.$4.where((e) => c.completed.contains(e.$2)).length);
    return Chunky(
      color: const Color(0xFF166534),
      radius: 22,
      semanticLabel: 'خطوتك التالية: ${next.$1}',
      onTap: () => HomeMapScreen.openByTitle(context, 'مراحل التعليم'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          const Icon(Icons.stairs_rounded, color: Colors.white, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('خطوتك التالية ($done من $total)', style: RT.display(13, color: const Color(0xFFBBF7D0))),
              Text(next.$1, style: RT.display(17, color: Colors.white)),
            ]),
          ),
          const Icon(Icons.chevron_left_rounded, color: Colors.white),
        ]),
      ),
    );
  }
}

class LearningPathScreen extends StatelessWidget {
  const LearningPathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    final path = pathFor(c.ageBand);
    bool stageDone(int s) => path[s].$4.every((e) => c.completed.contains(e.$2));
    final total = path.fold(0, (n, s) => n + s.$4.length);
    final done = path.fold(0, (n, s) => n + s.$4.where((e) => c.completed.contains(e.$2)).length);
    return ChildShell(
      theme: SceneTheme.journey,
      child: Column(children: [
        const KidBar(title: 'مراحل التعليم'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('أنجزت $done من $total خطوة', textAlign: TextAlign.center, style: RT.display(18, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 8),
            CandyProgress(value: done / total, color: const Color(0xFF10B981)),
            if (done == total) Padding(padding: const EdgeInsets.only(top: 10), child: Text('أتممت الطريق كله، بارك الله في علمك', textAlign: TextAlign.center, style: RT.display(18, color: Colors.white))),
            for (var s = 0; s < path.length; s++) ...[
              SectionRibbon('المرحلة ${s + 1}: ${path[s].$1}', color: path[s].$3),
              Text(s == 0 || stageDone(s - 1) ? '${path[s].$2} (${path[s].$4.where((e) => c.completed.contains(e.$2)).length} من ${path[s].$4.length})' : 'تفتح بعد إتمام المرحلة السابقة', textAlign: TextAlign.center, style: RT.body(14, color: RC.onDarkSoft, weight: FontWeight.w600)),
              const SizedBox(height: 8),
              for (final step in path[s].$4)
                Builder(builder: (context) {
                  final open = s == 0 || stageDone(s - 1);
                  final ok = c.completed.contains(step.$2);
                  final locked = !HomeMapScreen.isOpen(st, step.$3);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Chunky(
                      color: ok ? const Color(0xFF10B981) : (open ? const Color(0xFF312E81) : const Color(0xFF334155)),
                      radius: 18,
                      depth: ok ? 1 : 5,
                      semanticLabel: step.$1,
                      onTap: !open || ok || locked
                          ? null
                          : () {
                              final direct = stepScreen(step.$2);
                              if (direct == null) {
                                HomeMapScreen.openByTitle(context, step.$3);
                              } else {
                                Navigator.of(context).push(ChannelRoute<void>(builder: (_) => direct));
                              }
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                        child: Row(children: [
                          Icon(ok ? Icons.check_circle_rounded : (open && !locked ? Icons.play_circle_rounded : Icons.lock_rounded), color: Colors.white),
                          const SizedBox(width: 10),
                          Expanded(child: Text(step.$1, style: RT.display(16, color: Colors.white))),
                        ]),
                      ),
                    ),
                  );
                }),
              if (stageDone(s) && !c.completed.contains(pathCertId(c.ageBand, s)))
                Builder(builder: (context) {
                  final exam = stageExam(path[s].$4);
                  void grant(BuildContext ctx) {
                    if (st.complete(pathCertId(c.ageBand, s), stars: 20)) showReward(ctx, stars: 20, title: 'أتممت مرحلة ${path[s].$1}');
                  }

                  return PrimaryButton(
                    label: exam == null ? 'استلم شهادة المرحلة و20 نجمة' : 'ادخل اختبار المرحلة وخذ الشهادة',
                    icon: Icons.workspace_premium_rounded,
                    color: const Color(0xFFF59E0B),
                    onTap: exam == null
                        ? () => grant(context)
                        : () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (ctx) => QuizRunner(
                                title: 'اختبار مرحلة ${path[s].$1}',
                                questions: exam,
                                onFinish: (right) async {
                                  if (right >= examPass(exam.length)) {
                                    st.complete(pathCertId(c.ageBand, s), stars: 20);
                                    await showReward(ctx, stars: 20, title: 'نجحت في مرحلة ${path[s].$1}: $right من ${exam.length}');
                                  } else {
                                    await showReward(ctx, stars: 0, title: '$right من ${exam.length}، تحتاج ${examPass(exam.length)}. راجع وحاول مرة ثانية');
                                  }
                                },
                              ),
                            )),
                  );
                }),
              if (c.completed.contains(pathCertId(c.ageBand, s)))
                PrimaryButton(
                  label: 'شهادة مرحلة ${path[s].$1}',
                  icon: Icons.ios_share_rounded,
                  color: const Color(0xFF0F6B4F),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StageCertScreen(stage: s))),
                ),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// شهادة مرحلة قابلة للمشاركة كصورة: الاسم والمرحلة وما أنجزه فيها.
class StageCertScreen extends StatefulWidget {
  final int stage;
  const StageCertScreen({super.key, required this.stage});
  @override
  State<StageCertScreen> createState() => _StageCertScreenState();
}

class _StageCertScreenState extends State<StageCertScreen> {
  final _key = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final b = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 3);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/fanoosi_cert.png');
      await f.writeAsBytes(data!.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(files: [XFile(f.path)], text: 'شهادتي في تطبيق فانوسي'));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذرت المشاركة، حاول مرة ثانية')));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).current!;
    final g = pathFor(c.ageBand)[widget.stage];
    return ChildShell(
      theme: SceneTheme.journey,
      child: Column(children: [
        const KidBar(title: 'شهادة المرحلة'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            RepaintBoundary(
              key: _key,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F6B4F),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFFFE48A), width: 3),
                ),
                child: Column(children: [
                  SvgPicture.asset('assets/brand/fanoos_mark.svg', width: 64, height: 64, excludeFromSemantics: true),
                  const SizedBox(height: 8),
                  Text('شهادة إتمام', style: RT.body(15, color: const Color(0xFFFFE48A), weight: FontWeight.w700)),
                  Text('مرحلة ${g.$1}', style: RT.display(28, color: Colors.white)),
                  const SizedBox(height: 10),
                  Text(c.name, textAlign: TextAlign.center, style: RT.display(24, color: const Color(0xFFFFE48A))),
                  const SizedBox(height: 12),
                  for (final e in g.$4)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(children: [
                        const Icon(Icons.check_circle_rounded, color: Color(0xFFBBF7D0), size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(e.$1, style: RT.body(14, color: Colors.white, weight: FontWeight.w600))),
                      ]),
                    ),
                  const SizedBox(height: 10),
                  Text('تطبيق فانوسي', style: RT.body(13, color: const Color(0xFFBBF7D0), weight: FontWeight.w700)),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: _busy ? 'لحظة...' : 'شارك الشهادة', icon: Icons.ios_share_rounded, color: const Color(0xFFF59E0B), onTap: _busy ? null : _share),
          ]),
        ),
      ]),
    );
  }
}
