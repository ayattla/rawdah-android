import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/path/learning_path.dart';
import 'package:rawdah/features/atlas/atlas.dart';
import 'package:rawdah/features/grow/grow_hub.dart';
import 'package:rawdah/features/grow/tracks.dart';
import 'package:rawdah/features/names/names.dart';
import 'package:rawdah/features/words/words.dart';

/// تقدمي: نسبة الإنجاز في كل مجال، وأرقام العمر كله.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    int doneOf(int n, String Function(int) id) => [for (var i = 0; i < n; i++) if (c.completed.contains(id(i))) i].length;
    final path = pathFor(c.ageBand);
    final areas = <(String, IconData, Color, int, int)>[
      ('مراحل التعليم', Icons.stairs_rounded, const Color(0xFF16A34A), [for (final g in path) ...g.$4].where((e) => c.completed.contains(e.$2)).length, path.fold(0, (n, g) => n + g.$4.length)),
      ('كنوز الكلمات', Icons.diamond_rounded, const Color(0xFF0D9488), doneOf(kWordLevels.length, wordLevelId), kWordLevels.length),
      ('أسماء الله الحسنى', Icons.auto_awesome_rounded, const Color(0xFF0F766E), doneOf(kNameLevels.length, nameLevelId), kNameLevels.length),
      ('أطلس المعالم', Icons.travel_explore_rounded, const Color(0xFF0284C7), doneOf(kAtlas.length, atlasId), kAtlas.length),
      ('مسارات التعلم', Icons.school_rounded, const Color(0xFF14B8A6), GrowHubScreen.doneStages(st), tracksFor(c.ageBand).length * 3),
    ];
    final totals = <(String, IconData, int)>[
      ('إجابة صحيحة', Icons.check_circle_rounded, st.counter('total_correct')),
      ('درس وقصة', Icons.menu_book_rounded, st.counter('total_learn')),
      ('لعبة', Icons.extension_rounded, st.counter('total_games')),
      ('تحدي عائلي', Icons.cottage_rounded, st.counter('total_family')),
      ('دقيقة تركيز', Icons.timer_rounded, st.counter('total_focus')),
      ('ختمة', Icons.auto_stories_rounded, st.counter('khatmat')),
    ];
    final overall = areas.fold(0.0, (a, e) => a + (e.$5 == 0 ? 0 : e.$4 / e.$5)) / areas.length;
    return ChildShell(
      theme: SceneTheme.quiz,
      child: Column(children: [
        const KidBar(title: 'تقدمي'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TvFrame(
              body: const Color(0xFFFFC23F),
              screen: const Color(0xFF1E1B4B),
              child: Column(children: [
                Text('رحلتك في فانوسي', style: RT.display(16, color: const Color(0xFFFFE48A))),
                const SizedBox(height: 8),
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(alignment: Alignment.center, children: [
                    SizedBox(width: 120, height: 120, child: CircularProgressIndicator(value: overall, strokeWidth: 12, backgroundColor: Colors.white12, color: const Color(0xFF34D399), strokeCap: StrokeCap.round)),
                    Text('${(overall * 100).round()}%', style: RT.display(30, color: Colors.white)),
                  ]),
                ),
                const SizedBox(height: 6),
                Text('المستوى ${c.level} • ${c.stars} نجمة', style: RT.body(15, color: RC.onDarkSoft, weight: FontWeight.w600)),
              ]),
            ),
            const SectionRibbon('مجالاتي', color: Color(0xFF14B8A6)),
            for (final a in areas)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: a.$3.withValues(alpha: 0.7), width: 2)),
                child: Row(children: [
                  Icon(a.$2, color: a.$3, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(a.$1, style: RT.display(17, color: Colors.white))),
                        Text('${a.$4} من ${a.$5}', style: RT.body(14, color: const Color(0xFFFFE48A), weight: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 6),
                      CandyProgress(value: a.$5 == 0 ? 0 : a.$4 / a.$5, color: a.$3),
                    ]),
                  ),
                ]),
              ),
            const SectionRibbon('أرقامي', color: Color(0xFFFF9F1C)),
            for (var r = 0; r < totals.length; r += 3)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(children: [
                  for (var k = r; k < r + 3 && k < totals.length; k++) ...[
                    if (k > r) const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(18)),
                        child: Column(children: [
                          Icon(totals[k].$2, color: const Color(0xFFFFC23F)),
                          Text('${totals[k].$3}', style: RT.display(22, color: Colors.white)),
                          Text(totals[k].$1, style: RT.body(12, color: RC.onDarkSoft, weight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ],
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
