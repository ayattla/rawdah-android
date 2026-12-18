import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:rawdah/core/content/content.dart';
import 'package:rawdah/core/content/quran_data.dart';
import 'package:rawdah/features/encyclopedia/encyclopedia.dart';
import 'package:rawdah/features/learn/domain/letters.dart';
import 'package:rawdah/features/home/presentation/home_screen.dart';
import 'package:rawdah/features/path/learning_path.dart';

void main() {
  test('أغلب الخطوات تفتح درسها مباشرة، والباقي يفتح قسمه', () {
    int direct(List<(String, String, dynamic, List<PathStep>)> p) => [for (final g in p) ...g.$4].where((e) => stepScreen(e.$2) != null).length;
    expect(direct(kKidPath), 14);
    expect(direct(kLearningPath), 17);
  });

  test('اختبار المرحلة: كل مرحلة في الطريقين لها أسئلة سليمة', () {
    for (final g in [...kLearningPath, ...kKidPath]) {
      final e = stageExam(g.$4, Random(1))!;
      for (final q in e) {
        expect(q.options.toSet().length, q.options.length);
      }
      expect(e.length, inInclusiveRange(4, 6));
      expect({for (final q in e) q.id}.length, e.length);
      for (final q in e) {
        expect(q.answer, inInclusiveRange(0, q.options.length - 1));
      }
    }
    expect({for (final u in kSurahs) if ([1, 112, 113, 114].contains(u.number)) u.number: u.ayat.length}, {1: 7, 112: 4, 113: 5, 114: 6});
    expect(examPass(6), 4);
  });

  test('طريق الصغار يشير لمحتوى موجود فعلا', () {
    final ids = {for (final l in kLetters) l.id, for (final s in kStories) if (s.minBand == 0) s.id, for (final s in kSurahs) 'surah_${s.number}', for (final s in kEncShelves) 'enc_${s.id}'};
    for (final e in [for (final s in kKidPath) ...s.$4]) {
      if (RegExp('^(letter_|story_|surah_|enc_)').hasMatch(e.$2)) expect(ids, contains(e.$2));
    }
    expect(pathFor(2), kKidPath);
    expect(pathFor(3), kLearningPath);
  });

  for (final path in [kLearningPath, kKidPath]) {
  test('مراحل التعليم (${path.length} مراحل، ${path.first.$4.first.$1}): المعرفات غير مكررة وكل خطوة تفتح قسما موجودا', () {
    final steps = [for (final s in path) ...s.$4];
    expect({for (final e in steps) e.$2}.length, steps.length);
    final titles = {for (final b in HomeMapScreen.sectionBuilders) b.$1, 'منصة الإنجاز'};
    for (final e in steps) {
      expect(titles, contains(e.$3));
    }
  });
  }

  test('الخطوة التالية تمشي بالترتيب وتنتهي بعد آخر خطوة', () {
    final steps = [for (final s in kLearningPath) ...s.$4];
    final done = <String>{};
    for (final e in steps) {
      expect(nextPathStep(done), e);
      done.add(e.$2);
    }
    expect(nextPathStep(done), isNull);
  });
}
