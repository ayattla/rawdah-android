import 'package:flutter_test/flutter_test.dart';

import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/grow/grow_hub.dart';
import 'package:rawdah/features/grow/review.dart';
import 'package:rawdah/features/grow/tracks.dart';

void main() {
  test('ست فئات عمرية حتى 40 سنة، والكبار يأخذون أعلى مستوى أسئلة الأطفال', () {
    expect(kAgeBandNames.length, 6);
    final c = ChildProfile(id: '1', name: 'فواز', symbol: 'star', ageBand: 5);
    expect(c.kb, 2);
    expect(c.grown, true);
    c.ageBand = 1;
    expect(c.kb, 1);
    expect(c.grown, false);
  });

  test('مسارات الإنجاز: ثلاث مراحل كاملة وإجابات صحيحة', () {
    expect(kGrowTracks.length, 12);
    expect(tracksFor(3).length, 10);
    expect(tracksFor(5).any((t) => t.id == 'usra'), true);
    expect(tracksFor(1).any((t) => t.id == 'usra'), false);
    final ids = <String>{};
    for (final t in kGrowTracks) {
      expect(ids.add(t.id), true);
      expect(t.stages.length, 3, reason: t.id);
      for (var s = 0; s < 3; s++) {
        expect(t.stages[s].length, 4, reason: '${t.id} $s');
        for (final g in t.stages[s]) {
          expect(g.options.length, 3);
          expect(g.answer, inInclusiveRange(0, 2));
          expect(g.options.toSet().length, 3, reason: g.q);
        }
        expect(stageQuiz(t, s).length, 4);
      }
    }
    expect(openStages(3), 1);
    expect(openStages(5), 2);
    expect(stageNames(4).length, 3);
  });

  test('تحدي الأسبوع يبدأ من السبت وأهدافه حسب الفئة', () {
    final d = weekDays(DateTime(2026, 11, 29)); // الأحد
    expect(d.length, 2);
    expect(d.first.weekday, DateTime.saturday);
    expect(weekDays(DateTime(2026, 11, 28)).length, 1);
    expect(weekTargets(0).$1, 60);
    expect(weekTargets(4).$3, 3);
  });

  test('المراجعة المتباعدة: الصحيح يتباعد والخطأ يرجع لبكرة', () {
    final c = ChildProfile(id: '1', name: 'س', symbol: 'star', ageBand: 4);
    final now = DateTime(2026, 11, 29);
    expect(dueReview(c, now), isEmpty);
    c.completed.add(stageId(kGrowTracks.first, 0));
    expect(dueReview(c, now).length, 4);
    final id = dueReview(c, now).first.id;
    recordReview(c, id, true, now);
    expect(dueReview(c, now).length, 3);
    expect(dueReview(c, now.add(const Duration(days: 3))).length, 4);
    recordReview(c, id, false, now);
    expect(dueReview(c, now.add(const Duration(days: 1))).any((q) => q.id == id), true);
    expect(factOfDay(now).fact, isNotEmpty);
  });

  test('ورد الختمة يتوزع على الأيام', () {
    expect(khatmaTarget(days: 30, start: 100, today: 100), 21);
    expect(khatmaTarget(days: 30, start: 100, today: 129), 604);
    expect(khatmaTarget(days: 30, start: 100, today: 200), 604);
  });
}
