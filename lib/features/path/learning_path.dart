import 'package:flutter/material.dart';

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
String pathCertId(int band, int s) => band <= 2 ? 'kpath_stage_$s' : pathCertId(c.ageBand, s);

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
                      onTap: !open || ok || locked ? null : () => HomeMapScreen.openByTitle(context, step.$3),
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
              if (stageDone(s))
                PrimaryButton(
                  label: c.completed.contains(pathCertId(c.ageBand, s)) ? 'استلمت شهادة ${path[s].$1}' : 'استلم شهادة المرحلة و20 نجمة',
                  icon: Icons.workspace_premium_rounded,
                  color: const Color(0xFFF59E0B),
                  onTap: c.completed.contains(pathCertId(c.ageBand, s))
                      ? null
                      : () {
                          if (st.complete(pathCertId(c.ageBand, s), stars: 20)) showReward(context, stars: 20, title: 'أتممت مرحلة ${path[s].$1}');
                        },
                ),
            ],
          ]),
        ),
      ]),
    );
  }
}
