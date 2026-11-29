import 'package:flutter_test/flutter_test.dart';

import 'package:rawdah/features/encyclopedia/encyclopedia.dart';
import 'package:rawdah/features/race/daily_race.dart';

void main() {
  test('سباق اليوم: نفس الأسئلة للجميع والترتيب صحيح', () {
    final d = DateTime(2026, 11, 28);
    final g = raceQuestions(d, 5);
    expect(g.length, 10);
    expect(g.where((q) => q.id.startsWith('g_')).length, 6);
    expect(g.map((q) => q.id).toSet().length, 10);
    final a = raceQuestions(d, 1), b = raceQuestions(d, 1);
    expect(a.length, 10);
    expect(a.map((q) => q.id).toList(), b.map((q) => q.id).toList());
    expect(raceKey(d, 2), 'd20261128_b2');
    final r = rankRace(const [RaceEntry('أ', 'star', 7, 30000, false), RaceEntry('ب', 'moon', 9, 50000, false), RaceEntry('ج', 'sun', 9, 40000, true)]);
    expect(r.map((e) => e.nick).toList(), ['ج', 'ب', 'أ']);
  });

  test('الموسوعة: ستة رفوف بلا تكرار', () {
    expect(kEncShelves.length, 6);
    for (final s in kEncShelves) {
      expect(s.facts.toSet().length, s.facts.length, reason: s.id);
      expect(s.facts.length, 12);
    }
  });
}
