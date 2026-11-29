import 'package:rawdah/core/content/content.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/grow/tracks.dart';
import 'package:rawdah/features/hifz/domain/hifz_schedule.dart';

/// المراجعة المتباعدة لبطاقات المسارات: بعد يوم ثم 3 ثم 7 ثم 14 ثم 30.
const kReviewGaps = [1, 3, 7, 14, 30];

/// كل بطاقات المراحل المجتازة مع معرفها.
List<(String, GrowCard)> reviewPool(ChildProfile c) => [
      for (final t in kGrowTracks)
        for (var s = 0; s < t.stages.length; s++)
          if (c.completed.contains(stageId(t, s)))
            for (var i = 0; i < t.stages[s].length; i++) ('g_${t.id}_${s}_$i', t.stages[s][i]),
    ];

/// البطاقات المستحقة اليوم (التي لم تراجع قط أو حان موعدها)، بحد أقصى [max].
List<Question> dueReview(ChildProfile c, DateTime now, {int max = 8}) {
  final today = dayNumber(now);
  final due = <Question>[];
  for (final (id, g) in reviewPool(c)) {
    final next = c.counters['sr_$id'];
    if (next == null || next <= today) due.add(Question(id, 2, g.q, g.options, g.answer, g.fact));
    if (due.length >= max) break;
  }
  return due;
}

/// يسجل نتيجة بطاقة: الصحيحة تتباعد، والخاطئة ترجع لبكرة.
void recordReview(ChildProfile c, String id, bool right, DateTime now) {
  final lvl = c.counters['srl_$id'] ?? 0;
  final n = right ? (lvl + 1).clamp(0, kReviewGaps.length - 1) : 0;
  c.counters['srl_$id'] = n;
  c.counters['sr_$id'] = dayNumber(now) + kReviewGaps[right ? n : 0];
}

/// معلومة اليوم: بطاقة ثابتة لكل يوم من كل المسارات.
GrowCard factOfDay(DateTime now) {
  final all = [for (final t in kGrowTracks) if (t.bands.isEmpty) for (final s in t.stages) ...s];
  return all[dayNumber(now) % all.length];
}
