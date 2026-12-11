import 'package:flutter_test/flutter_test.dart';

import 'package:rawdah/features/home/presentation/home_screen.dart';
import 'package:rawdah/features/path/learning_path.dart';

void main() {
  test('مراحل التعليم: المعرفات غير مكررة وكل خطوة تفتح قسما موجودا', () {
    final steps = [for (final s in kLearningPath) ...s.$4];
    expect({for (final e in steps) e.$2}.length, steps.length);
    final titles = {for (final b in HomeMapScreen.sectionBuilders) b.$1, 'منصة الإنجاز'};
    for (final e in steps) {
      expect(titles, contains(e.$3));
    }
  });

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
