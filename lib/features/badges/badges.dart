import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';

/// أوسمتي: أهداف طويلة بدرجات (برونزي، فضي، ذهبي، ماسي) تحسب من عدادات الطفل.
class BadgeTrack {
  final String title;
  final String unit;
  final IconData icon;
  final Color color;
  final List<int> levels;
  final int Function(ChildProfile c) value;
  const BadgeTrack(this.title, this.unit, this.icon, this.color, this.levels, this.value);
}

int _t(ChildProfile c, String k) => c.counters['total_$k'] ?? 0;

final kBadgeTracks = <BadgeTrack>[
  BadgeTrack('العالم الصغير', 'إجابة صحيحة', Icons.lightbulb_rounded, const Color(0xFF8B5CF6), [50, 200, 600, 1500], (c) => _t(c, 'correct')),
  BadgeTrack('بطل الألغاز', 'لغز محلول', Icons.extension_rounded, const Color(0xFFFF5D8F), [20, 80, 250, 700], (c) => _t(c, 'tower')),
  BadgeTrack('النشيط', 'نشاط', Icons.bolt_rounded, const Color(0xFFF59E0B), [10, 40, 120, 300], (c) => _t(c, 'activity')),
  BadgeTrack('حافظ المراجعة', 'مراجعة سورة', Icons.menu_book_rounded, const Color(0xFF10B981), [5, 25, 80, 200], (c) => _t(c, 'review')),
  BadgeTrack('المواظب', 'يوم متتالي', Icons.local_fire_department_rounded, const Color(0xFFEF4444), [3, 7, 21, 60], (c) => c.streak),
  BadgeTrack('حافظ السور', 'سورة محفوظة', Icons.auto_stories_rounded, const Color(0xFF0EA5E9), [3, 10, 25, 40], (c) => c.hifz.length),
  BadgeTrack('متابع الحلقات', 'حلقة', Icons.live_tv_rounded, const Color(0xFF6366F1), [7, 30, 60, 78], (c) => c.counters['ep_done'] ?? 0),
  BadgeTrack('بطل الأسبوع', 'وسام أسبوعي', Icons.military_tech_rounded, const Color(0xFFFFC23F), [1, 4, 12, 30], (c) => c.counters['medals'] ?? 0),
  BadgeTrack('سريع الحساب', 'أفضل نتيجة في الدقيقة', Icons.speed_rounded, const Color(0xFFEF4444), [8, 15, 25, 35], (c) => c.counters['speed_best'] ?? 0),
  BadgeTrack('سيد الجداول', 'جدول متقن', Icons.calculate_rounded, const Color(0xFF8B5CF6), [1, 3, 6, 9], (c) => [for (var t = 2; t <= 10; t++) c.counters['mul_t$t'] ?? 0].where((v) => v >= 10).length),
  BadgeTrack('باني المدينة', 'مستوى مدينة', Icons.location_city_rounded, const Color(0xFF10B981), [3, 10, 20, 40], (c) => [for (final e in c.counters.entries) if (e.key.startsWith('b_')) e.value].fold(0, (a, b) => a + b)),
  BadgeTrack('جامع البطاقات', 'بطاقة', Icons.collections_bookmark_rounded, const Color(0xFF6366F1), [5, 15, 30, 40], (c) => c.owned.where((x) => x.startsWith('card_')).length),
  BadgeTrack('المبرمج', 'مستوى برمجة', Icons.code_rounded, const Color(0xFF0EA5E9), [5, 15, 35, 70], (c) => c.counters['code_lvl'] ?? 0),
  BadgeTrack('بطل الجمعة', 'بطولة جمعة', Icons.emoji_events_rounded, const Color(0xFFFFC23F), [1, 4, 12, 30], (c) => c.counters['fri_count'] ?? 0),
  BadgeTrack('متسابق عالمي', 'سباق أونلاين', Icons.public_rounded, const Color(0xFFEF4444), [1, 7, 30, 100], (c) => c.counters['race_count'] ?? 0),
  BadgeTrack('قارئ الموسوعة', 'معلومة', Icons.local_library_rounded, const Color(0xFFFF9F1C), [12, 36, 54, 72], (c) => [for (final e in c.counters.entries) if (e.key.startsWith('enc_')) e.value].fold(0, (a, b) => a + b)),
  BadgeTrack('المركز', 'دقيقة تركيز', Icons.timer_rounded, const Color(0xFF0EA5E9), [60, 300, 1000, 3000], (c) => _t(c, 'focus')),
  BadgeTrack('صاحب العادات', 'عادة منجزة', Icons.checklist_rounded, const Color(0xFF10B981), [20, 100, 300, 700], (c) => c.counters['total_hb'] ?? 0),
  BadgeTrack('سالك المسارات', 'مرحلة مجتازة', Icons.flag_rounded, const Color(0xFF14B8A6), [3, 9, 18, 27], (c) => _t(c, 'grow')),
  BadgeTrack('بطل التحدي الأسبوعي', 'تحدي أسبوع', Icons.emoji_events_rounded, const Color(0xFFF59E0B), [1, 4, 12, 26], (c) => c.counters['gweeks'] ?? 0),
  BadgeTrack('المحافظ على الصلاة', 'صلاة مسجلة', Icons.mosque_rounded, const Color(0xFF0D9488), [35, 150, 500, 1500], (c) => c.counters['total_prayer'] ?? 0),
  BadgeTrack('محقق الأهداف', 'هدف محقق', Icons.flag_circle_rounded, const Color(0xFF14B8A6), [1, 5, 15, 40], (c) => c.counters['total_goals'] ?? 0),
  BadgeTrack('عائلة متعاونة', 'تحدي عائلي', Icons.cottage_rounded, const Color(0xFFDB2777), [3, 10, 30, 90], (c) => c.counters['total_family'] ?? 0),
  BadgeTrack('الشاكر', 'يوم شكر', Icons.favorite_rounded, const Color(0xFF16A34A), [3, 15, 40, 100], (c) => c.counters['total_grat'] ?? 0),
  BadgeTrack('بطل المواسم', 'موسم مكتمل', Icons.emoji_events_rounded, const Color(0xFFCA8A04), [1, 3, 6, 12], (c) => c.counters['total_seasons'] ?? 0),
  BadgeTrack('الذاكر', 'ذكر', Icons.touch_app_rounded, const Color(0xFF7C3AED), [100, 1000, 5000, 20000], (c) => _t(c, 'tasbeeh')),
  BadgeTrack('ختمات القرآن', 'ختمة', Icons.auto_stories_rounded, const Color(0xFF059669), [1, 3, 6, 12], (c) => c.counters['khatmat'] ?? 0),
  BadgeTrack('متسلق السلم', 'قمة سلم المعرفة', Icons.stairs_rounded, const Color(0xFF14B8A6), [1, 5, 20, 50], (c) => c.counters['ladder_top'] ?? 0),
];

const kBadgeTiers = ['برونزي', 'فضي', 'ذهبي', 'ماسي'];
const kTierColors = [Color(0xFFD97706), Color(0xFF94A3B8), Color(0xFFFFC23F), Color(0xFF67E8F9)];

/// كم درجة وصلها الطفل في المسار (0 = لا شيء).
int tierOf(BadgeTrack t, int v) => t.levels.where((l) => v >= l).length;

int totalTiers(ChildProfile c) => kBadgeTracks.fold(0, (n, t) => n + tierOf(t, t.value(c)));

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).current!;
    const outline = Color(0xFF2A1A66);
    return ChildShell(
      theme: SceneTheme.quiz,
      child: Column(children: [
        const KidBar(title: 'أوسمتي'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('جمعت ${totalTiers(c)} من ${kBadgeTracks.length * 4} وسام', textAlign: TextAlign.center, style: RT.display(20, color: RC.onDark)),
            const SizedBox(height: 12),
            for (final t in kBadgeTracks)
              Builder(builder: (_) {
                final v = t.value(c);
                final tier = tierOf(t, v);
                final next = tier < 4 ? t.levels[tier] : t.levels.last;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: outline, width: 3)),
                  child: Row(children: [
                    KhatamBadge(size: 56, icon: t.icon, color: tier == 0 ? RC.sandDark : kTierColors[tier - 1]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tier == 0 ? t.title : '${t.title} • ${kBadgeTiers[tier - 1]}', style: RT.display(17)),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: CandyProgress(value: (v / next).clamp(0, 1).toDouble(), minHeight: 10, color: t.color, backgroundColor: RC.sand),
                        ),
                        const SizedBox(height: 3),
                        Text(tier == 4 ? 'وصلت الماسي! $v ${t.unit}' : '$v من $next ${t.unit}', style: RT.body(13, color: RC.inkSoft)),
                      ]),
                    ),
                  ]),
                );
              }),
          ]),
        ),
      ]),
    );
  }
}
