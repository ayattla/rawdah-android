import 'package:flutter_test/flutter_test.dart';

import 'package:rawdah/core/state/app_state.dart';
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
    expect(kGrowTracks.length, 6);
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
}
