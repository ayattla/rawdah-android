import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';

/// تجربة منزلية آمنة: الاسم، الأيقونة، الأدوات، الخطوات، ليش يصير كذا.
typedef Experiment = (String, IconData, List<String>, List<String>, String);

const kExperiments = <Experiment>[
  ('البيضة الطافية', Icons.egg_rounded, ['بيضة نيئة', 'كأسين ماء', 'ملح'], ['حط البيضة في كأس الماء العادي وشوف وش يصير', 'ذوب ست ملاعق ملح في الكأس الثاني', 'حط البيضة فيه'], 'الماء المالح أثقل من العادي، فيرفع البيضة ويخليها تطفو.'),
  ('القلم المكسور', Icons.edit_rounded, ['كأس شفاف', 'ماء', 'قلم'], ['عبي الكأس ماء لنصه', 'حط القلم مايل داخل الكأس', 'شوف القلم من جنب الكأس'], 'الضوء يغير اتجاهه لما ينتقل من الماء للهواء، فيبان القلم كأنه مكسور.'),
  ('الماء الماشي', Icons.water_drop_rounded, ['ثلاث كاسات', 'مناديل ورق', 'ألوان طعام'], ['حط ماء ملون في الكاسة الأولى والثالثة، وخل الوسطى فاضية', 'لف منديلين وحط طرف كل واحد في كاسة ملونة وطرفه الثاني في الوسطى', 'انتظر ساعة وشوف'], 'الماء يصعد في مسامات المنديل الصغيرة، ويختلط اللونين في الكاسة الوسطى.'),
  ('برج السوائل', Icons.layers_rounded, ['كأس طويل', 'عسل', 'ماء', 'زيت'], ['صب العسل أول', 'صب الماء بهدوء على ملعقة', 'صب الزيت آخر شي'], 'كل سائل له كثافة، والأثقل ينزل تحت والأخف يطفو فوق.'),
  ('حبة الفول تكبر', Icons.spa_rounded, ['حبة فول', 'قطن', 'كأس', 'ماء'], ['بلل القطن وحطه في الكأس', 'حط حبة الفول بين القطن وجدار الكأس', 'رشه بالماء كل يوم وراقب أسبوع'], 'البذرة فيها غذاء يكفيها تطلع جذور وساق، وتحتاج ماء وهواء ودفء.'),
  ('ساعة الظل', Icons.wb_sunny_rounded, ['عود أو قلم', 'ورقة', 'حجارة صغيرة'], ['اغرس العود في الأرض في مكان مشمس', 'حط حجر عند طرف الظل كل ساعة', 'شوف كيف يتحرك الظل ويقصر ويطول'], 'الأرض تدور، فتتغير زاوية الشمس ويتحرك الظل خلال اليوم.'),
  ('المغناطيس الصياد', Icons.attractions_rounded, ['مغناطيس', 'مشابك حديد', 'أغراض بلاستيك وخشب'], ['خلط المشابك مع الأغراض الثانية', 'قرب المغناطيس منها', 'افرز الأغراض اللي انجذبت'], 'المغناطيس يجذب الحديد فقط، وما يجذب البلاستيك ولا الخشب.'),
  ('فقاعة البركان', Icons.science_rounded, ['قارورة صغيرة', 'خل', 'بيكربونات الصوديوم', 'صحن'], ['حط القارورة في صحن', 'حط ملعقة بيكربونات داخلها', 'صب الخل بهدوء وابعد وجهك'], 'الخل والبيكربونات يتفاعلون ويطلع غاز ثاني أكسيد الكربون على شكل رغوة.'),
  ('قوس المطر في البيت', Icons.looks_rounded, ['كأس ماء', 'شمس أو كشاف', 'ورقة بيضاء'], ['حط الكأس عند الشباك في الشمس', 'حط الورقة تحت الكأس', 'حرك الورقة لين تشوف الألوان'], 'الماء يفصل ضوء الشمس الأبيض لألوانه، مثل ما يصير في المطر.'),
  ('الهواء له وزن', Icons.air_rounded, ['عصا أو مسطرة', 'خيط', 'بالونتين'], ['انفخ البالونتين وعلقهم في طرفي العصا', 'علق العصا من الوسط لين تتوازن', 'فش وحدة منهم وشوف'], 'الهواء له وزن، فالبالونة المليانة تصير أثقل وتنزل.'),
];

String labId(int i) => 'lab_$i';

class HomeLabScreen extends StatelessWidget {
  const HomeLabScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).current!;
    final done = [for (var i = 0; i < kExperiments.length; i++) if (c.completed.contains(labId(i))) i].length;
    return ChildShell(
      theme: SceneTheme.science,
      child: Column(children: [
        const KidBar(title: 'مختبر البيت'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFFF4D6), borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                const Icon(Icons.shield_rounded, color: Color(0xFFEA580C)),
                const SizedBox(width: 8),
                Expanded(child: Text('سو التجارب مع شخص كبير، ولا تذوق أي شي منها', style: RT.display(15, color: const Color(0xFF7C2D12)))),
              ]),
            ),
            const SizedBox(height: 10),
            Text('سويت $done من ${kExperiments.length} تجارب', textAlign: TextAlign.center, style: RT.display(16, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 10),
            for (var i = 0; i < kExperiments.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BigTile(
                  title: kExperiments[i].$1,
                  subtitle: 'الأدوات: ${kExperiments[i].$3.join('، ')}',
                  icon: kExperiments[i].$2,
                  color: const [Color(0xFF0EA5E9), Color(0xFF10B981), Color(0xFF8B5CF6), Color(0xFFF59E0B)][i % 4],
                  done: c.completed.contains(labId(i)),
                  onTap: () => Navigator.of(context).push(ChannelRoute<void>(builder: (_) => ExperimentScreen(index: i))),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class ExperimentScreen extends StatelessWidget {
  final int index;
  const ExperimentScreen({super.key, required this.index});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final e = kExperiments[index];
    final done = st.current!.completed.contains(labId(index));
    Widget box(String title, IconData icon, Color color, Widget child) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: color, width: 2)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [Icon(icon, color: color), const SizedBox(width: 8), Text(title, style: RT.display(18, color: Colors.white))]),
            const SizedBox(height: 8),
            child,
          ]),
        );
    return ChildShell(
      theme: SceneTheme.science,
      child: Column(children: [
        KidBar(title: e.$1),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Center(child: MiniTv(icon: e.$2, color: const Color(0xFF0EA5E9), size: 80, seed: index)),
            const SizedBox(height: 12),
            box('الأدوات', Icons.inventory_2_rounded, const Color(0xFFF59E0B),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final t in e.$3) Chip(label: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)))])),
            box('الخطوات', Icons.format_list_numbered_rounded, const Color(0xFF10B981), Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var k = 0; k < e.$4.length; k++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(radius: 13, backgroundColor: const Color(0xFF10B981), child: Text('${k + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(e.$4[k], style: RT.body(16, color: Colors.white, weight: FontWeight.w600))),
                  ]),
                ),
            ])),
            box('ليش يصير كذا؟', Icons.lightbulb_rounded, const Color(0xFF8B5CF6), Text(e.$5, style: RT.body(16, color: Colors.white, weight: FontWeight.w600))),
            TextButton.icon(onPressed: () => Voice.instance.say('${e.$1}. ${e.$4.join('. ')}. ${e.$5}'), icon: const Icon(Icons.volume_up_rounded), label: const Text('اسمع التجربة')),
            PrimaryButton(
              label: done ? 'سويتها، أحسنت' : 'سويت التجربة',
              icon: Icons.check_circle_rounded,
              color: done ? const Color(0xFF10B981) : const Color(0xFF0EA5E9),
              onTap: done
                  ? null
                  : () {
                      if (st.complete(labId(index), stars: 3)) {
                        st.bump('learn');
                        showReward(context, stars: 3, title: 'عالم صغير! سويت ${e.$1}');
                      }
                    },
            ),
          ]),
        ),
      ]),
    );
  }
}
