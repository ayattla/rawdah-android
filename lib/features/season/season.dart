import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';

/// لقب المستوى: يكبر مع النجوم.
String levelTitle(int level) => switch (level) {
      < 3 => 'مبتدئ',
      < 6 => 'مجتهد',
      < 10 => 'نشيط',
      < 15 => 'متميز',
      < 22 => 'بارع',
      < 30 => 'خبير',
      < 40 => 'قدوة',
      _ => 'حامل الفانوس',
    };

/// موسم الشهر: اسم ولون وثلاثة أهداف شهرية. الأسماء بالأشهر الميلادية لتثبت بلا حساب فلكي.
const _seasonNames = ['البدايات', 'القراءة', 'العطاء', 'الاكتشاف', 'الهمة', 'الصيف', 'المغامرة', 'الإبداع', 'العودة للمدارس', 'الوطن', 'الشكر', 'الإنجاز'];
const _seasonColors = [Color(0xFF0EA5E9), Color(0xFF8B5CF6), Color(0xFF10B981), Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF06B6D4), Color(0xFFEA580C), Color(0xFFDB2777), Color(0xFF6366F1), Color(0xFF16A34A), Color(0xFFCA8A04), Color(0xFF14B8A6)];

String seasonName(DateTime d) => 'موسم ${_seasonNames[d.month - 1]}';
String seasonId(DateTime d) => 'season_${d.year}_${d.month}';

/// أهداف الموسم: (العنوان، المفتاح، الهدف).
const kSeasonGoals = <(String, String, int)>[
  ('إجابة صحيحة', 'correct', 150),
  ('درس وقصة', 'learn', 20),
  ('لعبة', 'games', 25),
];

int seasonCount(ChildProfile c, String kind, DateTime now) {
  var n = 0;
  for (var day = 1; day <= now.day; day++) {
    n += c.counters['dq_${todayKey(DateTime(now.year, now.month, day))}_$kind'] ?? 0;
  }
  return n;
}

class SeasonScreen extends StatelessWidget {
  const SeasonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    final now = DateTime.now();
    final color = _seasonColors[now.month - 1];
    final got = [for (final g in kSeasonGoals) seasonCount(c, g.$2, now)];
    final all = [for (var i = 0; i < kSeasonGoals.length; i++) got[i] >= kSeasonGoals[i].$3].every((e) => e);
    final claimed = c.completed.contains(seasonId(now));
    final left = DateTime(now.year, now.month + 1, 0).day - now.day;
    return ChildShell(
      theme: SceneTheme.quiz,
      child: Column(children: [
        const KidBar(title: 'موسم الشهر'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TvFrame(
              body: color,
              child: Column(children: [
                Icon(Icons.emoji_events_rounded, color: const Color(0xFFFFE48A), size: 44),
                Text(seasonName(now), style: RT.display(28, color: Colors.white)),
                Text('باقي $left يوم على نهاية الموسم', style: RT.body(15, color: RC.onDarkSoft, weight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text('لقبك: ${levelTitle(c.level)} • المستوى ${c.level}', style: RT.display(16, color: const Color(0xFFFFE48A))),
              ]),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < kSeasonGoals.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: color, width: 2)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('${got[i] > kSeasonGoals[i].$3 ? kSeasonGoals[i].$3 : got[i]} من ${kSeasonGoals[i].$3} ${kSeasonGoals[i].$1}', style: RT.display(17, color: Colors.white)),
                  const SizedBox(height: 6),
                  CandyProgress(value: (got[i] / kSeasonGoals[i].$3).clamp(0, 1).toDouble(), color: color),
                ]),
              ),
            PrimaryButton(
              label: claimed ? 'استلمت جائزة الموسم' : 'استلم 40 نجمة',
              icon: Icons.redeem_rounded,
              color: const Color(0xFFF59E0B),
              onTap: all && !claimed
                  ? () {
                      if (st.complete(seasonId(now), stars: 40)) {
                        st.setCounter('total_seasons', st.counter('total_seasons') + 1);
                        showReward(context, stars: 40, title: 'أتممت ${seasonName(now)}');
                      }
                    }
                  : null,
            ),
          ]),
        ),
      ]),
    );
  }
}
