import 'package:flutter_test/flutter_test.dart';

import 'package:rawdah/features/atlas/atlas.dart';
import 'package:rawdah/features/family_day/family_day.dart';
import 'package:rawdah/features/names/names.dart';
import 'package:rawdah/features/words/words.dart';

void main() {
  test('كنوز الكلمات: كل سؤال إجابته الصحيحة هي معنى الكلمة وخياراته مختلفة', () {
    for (var l = 0; l < kWordLevels.length; l++) {
      final qs = wordQuiz(l);
      expect(qs.length, kWordLevels[l].$2.length);
      for (var i = 0; i < qs.length; i++) {
        expect(qs[i].options[qs[i].answer], kWordLevels[l].$2[i].$2);
        expect(qs[i].options.toSet().length, 3);
      }
    }
  });

  test('أسماء الله الحسنى: الإجابة الصحيحة هي الاسم نفسه', () {
    for (var l = 0; l < kNameLevels.length; l++) {
      final qs = nameQuiz(l);
      for (var i = 0; i < qs.length; i++) {
        expect(qs[i].options[qs[i].answer], kNameLevels[l][i].$1);
        expect(qs[i].options.toSet().length, 3);
      }
    }
  });

  test('تحدي العائلة يتغير كل يوم', () {
    final a = familyActivityOf(DateTime(2026, 12, 4));
    final b = familyActivityOf(DateTime(2026, 12, 5));
    expect(a.$1 == b.$1, false);
  });

  test('أطلس المعالم: الإجابة الصحيحة هي مكان المعلم والخيارات مختلفة', () {
    for (var l = 0; l < kAtlas.length; l++) {
      final qs = atlasQuiz(l);
      for (var i = 0; i < qs.length; i++) {
        expect(qs[i].options[qs[i].answer], kAtlas[l].$3[i].$2);
        expect(qs[i].options.toSet().length, 3);
      }
    }
  });
}
