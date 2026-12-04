import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';

/// نعم يختار منها المستخدم ثلاثا كل يوم (بلا كتابة حرة).
const kBlessings = <(String, IconData)>[
  ('الإسلام', Icons.mosque_rounded),
  ('صحتي', Icons.favorite_rounded),
  ('أهلي', Icons.cottage_rounded),
  ('بيتي', Icons.home_rounded),
  ('الأكل', Icons.restaurant_rounded),
  ('الماء', Icons.water_drop_rounded),
  ('أصحابي', Icons.handshake_rounded),
  ('مدرستي', Icons.school_rounded),
  ('القرآن', Icons.menu_book_rounded),
  ('النوم المريح', Icons.bedtime_rounded),
  ('الأمان', Icons.shield_rounded),
  ('عيوني', Icons.visibility_rounded),
  ('المطر', Icons.umbrella_rounded),
  ('الشمس', Icons.wb_sunny_rounded),
  ('العلم', Icons.lightbulb_rounded),
  ('وقت اللعب', Icons.sports_soccer_rounded),
  ('بلادي', Icons.flag_rounded),
  ('الملابس', Icons.checkroom_rounded),
  ('الهواء', Icons.air_rounded),
  ('الوقت', Icons.schedule_rounded),
  ('جيراني', Icons.holiday_village_rounded),
  ('الكتب', Icons.auto_stories_rounded),
  ('الصلاة', Icons.wb_twilight_rounded),
  ('الأشجار', Icons.park_rounded),
];

String _k(DateTime d, int i) => 'dq_${todayKey(d)}_gr_$i';

class GratitudeScreen extends StatelessWidget {
  const GratitudeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final now = DateTime.now();
    final picked = [for (var i = 0; i < kBlessings.length; i++) if (st.counter(_k(now, i)) > 0) i];
    final week = [for (var d = 6; d >= 0; d--) now.subtract(Duration(days: d))];
    bool any(DateTime d) => [for (var i = 0; i < kBlessings.length; i++) st.counter(_k(d, i))].any((v) => v > 0);
    const dayNames = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    return ChildShell(
      theme: SceneTheme.garden,
      child: Column(children: [
        const KidBar(title: 'نعمي اليوم'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('اختر ثلاث نعم تشكر الله عليها اليوم', textAlign: TextAlign.center, style: RT.display(18, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 4),
            Text('قال الله تعالى: لئن شكرتم لأزيدنكم، سورة إبراهيم', textAlign: TextAlign.center, style: RT.body(14, color: RC.onDarkSoft, weight: FontWeight.w600)),
            const SizedBox(height: 14),
            Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
              for (var i = 0; i < kBlessings.length; i++)
                Chunky(
                  color: picked.contains(i) ? const Color(0xFF10B981) : const Color(0xFF2A2A5C),
                  radius: 18,
                  depth: picked.contains(i) ? 2 : 5,
                  semanticLabel: kBlessings[i].$1,
                  onTap: () {
                    final on = st.counter(_k(now, i)) > 0;
                    if (!on && picked.length >= 3) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اخترت ثلاث نعم، شل وحدة لو تبي تغير')));
                      return;
                    }
                    Haptics.tap();
                    st.setCounter(_k(now, i), on ? 0 : 1);
                    if (!on && picked.length == 2 && st.complete('grat_${todayKey()}', stars: 2)) {
                      st.setCounter('total_grat', st.counter('total_grat') + 1);
                      showReward(context, stars: 2, title: 'الحمد لله على نعمه');
                    }
                  },
                  child: SizedBox(
                    width: 96,
                    height: 82,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(picked.contains(i) ? Icons.check_circle_rounded : kBlessings[i].$2, color: Colors.white, size: 28),
                      const SizedBox(height: 4),
                      Text(kBlessings[i].$1, textAlign: TextAlign.center, style: RT.display(14, color: Colors.white)),
                    ]),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            Text('أسبوع الشكر', textAlign: TextAlign.center, style: RT.display(16, color: Colors.white)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (final d in week)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: any(d) ? const Color(0xFF10B981) : Colors.white12, shape: BoxShape.circle),
                  child: Text(dayNames[d.weekday - 1], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
