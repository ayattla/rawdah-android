import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/remote_content.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/hifz/domain/hifz_schedule.dart' show dayNumber;

/// تحدي العائلة اليومي: نشاط تسوونه مع بعض في البيت بلا جوال.
const kFamilyActivities = <(String, String, IconData)>[
  ('كل واحد يذكر نعمة', 'اجلسوا مع بعض، وكل فرد يذكر نعمة من نعم الله عليه اليوم.', Icons.favorite_rounded),
  ('سورة الملك مع بعض', 'اقرؤوا سورة الملك جماعة قبل النوم، وكل واحد يقرأ آيات.', Icons.menu_book_rounded),
  ('مسابقة أسماء الأنبياء', 'من يقدر يعد أكثر أسماء أنبياء مذكورة في القرآن؟', Icons.emoji_events_rounded),
  ('وجبة بلا جوالات', 'تعشوا اليوم مع بعض والجوالات بعيدة، وتكلموا عن يومكم.', Icons.restaurant_rounded),
  ('اتصال بالأجداد', 'اتصلوا على الجد أو الجدة أو قريب كبير واسألوا عنه.', Icons.call_rounded),
  ('ركن الصدقة', 'جهزوا صندوق صدقة في البيت، وكل واحد يحط فيه ولو قليل.', Icons.redeem_rounded),
  ('أذكار المساء جماعة', 'اقرؤوا أذكار المساء مع بعض بصوت مسموع.', Icons.nights_stay_rounded),
  ('ترتيب البيت فريق', 'كل واحد يرتب مكان لمدة 15 دقيقة، وبعدها تجتمعون.', Icons.cleaning_services_rounded),
  ('قصة من السيرة', 'واحد يحكي قصة من سيرة النبي ﷺ، والباقين يستنتجون الفائدة.', Icons.auto_stories_rounded),
  ('شكر الوالدين', 'كل ولد يقول كلمة شكر لأبوه وأمه، ويسوي لهم خدمة صغيرة.', Icons.redeem_rounded),
  ('سؤال ثقافي عائلي', 'كل واحد يجهز سؤال عن معلومة تعلمها هالأسبوع ويسأل الباقين.', Icons.quiz_rounded),
  ('مشي عائلي', 'امشوا مع بعض 20 دقيقة، وسبحوا وأنتم تمشون.', Icons.route_rounded),
  ('هدية للجيران', 'جهزوا شي بسيط وأهدوه للجيران.', Icons.card_giftcard_rounded),
  ('حفظ آية جماعة', 'اختاروا آية قصيرة واحفظوها كلكم، وسمعوها لبعض آخر اليوم.', Icons.mic_rounded),
  ('لعبة الكلمة الطيبة', 'كل واحد يقول عن الثاني صفة حلوة فيه.', Icons.auto_awesome_rounded),
  ('دعاء جماعي', 'كل فرد يدعو بدعوة لأهل البيت، والباقين يؤمنون.', Icons.wb_twilight_rounded),
  ('سفرة من صنع الكل', 'حضروا وجبة بسيطة مع بعض، وكل واحد له مهمة.', Icons.soup_kitchen_rounded),
  ('تبرع بالألعاب والملابس', 'كل واحد يختار شي ما يستخدمه ويتبرع فيه.', Icons.inventory_2_rounded),
  ('سواليف الطفولة', 'الوالدين يحكون للأولاد موقف من طفولتهم وفيه عبرة.', Icons.history_edu_rounded),
  ('تحدي الصمت عن الشكوى', 'يوم كامل بدون تذمر، وكل ما تبي تشتكي قل الحمد لله.', Icons.spa_rounded),
  ('زيارة قريب', 'زوروا قريب أو جار كبير بالسن، ولو زيارة قصيرة.', Icons.home_rounded),
];

(String, String, IconData) familyActivityOf(DateTime d) {
  final all = [...kFamilyActivities, for (final f in RemoteContent.instance.family) (f.$1, f.$2, Icons.cottage_rounded)];
  return all[dayNumber(d) % all.length];
}

String familyDoneId(DateTime d) => 'family_${todayKey(d)}';

/// بطاقة تحدي العائلة لليوم: تظهر في الواجهة وفي صفحتها.
class FamilyDayCard extends StatelessWidget {
  const FamilyDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current;
    if (c == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final a = familyActivityOf(now);
    final done = c.completed.contains(familyDoneId(now));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF3B1C5A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFF8FC8), width: 3),
        boxShadow: const [BoxShadow(color: Color(0x88000000), offset: Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: const Color(0xFFFF8FC8), borderRadius: BorderRadius.circular(16)),
            child: Icon(a.$3, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('تحدي العائلة اليوم', style: RT.display(14, color: const Color(0xFFFFD6EC))),
              Text(a.$1, style: RT.display(20, color: Colors.white)),
            ]),
          ),
          IconButton(onPressed: () => Voice.instance.say(a.$2), icon: const Icon(Icons.volume_up_rounded, color: Colors.white70)),
        ]),
        const SizedBox(height: 8),
        Text(a.$2, style: RT.body(15, color: Colors.white, weight: FontWeight.w600)),
        const SizedBox(height: 10),
        PrimaryButton(
          label: done ? 'أنجزتوها اليوم، بارك الله فيكم' : 'سويناها مع بعض',
          icon: done ? Icons.check_circle_rounded : Icons.cottage_rounded,
          color: done ? const Color(0xFF10B981) : const Color(0xFFFF5DB1),
          onTap: done
              ? null
              : () {
                  if (st.complete(familyDoneId(now), stars: 5)) {
                    st.setCounter('total_family', st.counter('total_family') + 1);
                    showReward(context, stars: 5, title: 'أحسنتم، تحدي العائلة تم');
                  }
                },
        ),
      ]),
    );
  }
}

class FamilyDayScreen extends StatelessWidget {
  const FamilyDayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final now = DateTime.now();
    final next = [for (var i = 1; i <= 3; i++) familyActivityOf(now.add(Duration(days: i)))];
    return ChildShell(
      theme: SceneTheme.garden,
      child: Column(children: [
        const KidBar(title: 'تحدي العائلة'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            const FamilyDayCard(),
            const SizedBox(height: 16),
            Text('أنجزتوا ${st.counter('total_family')} تحدي مع بعض', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 14),
            Text('القادم', style: RT.display(17, color: Colors.white)),
            const SizedBox(height: 8),
            for (final a in next)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white24)),
                child: Row(children: [
                  Icon(a.$3, color: const Color(0xFFFF8FC8)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(a.$1, style: RT.display(16, color: Colors.white))),
                  const Icon(Icons.lock_clock_rounded, color: Colors.white38, size: 18),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
