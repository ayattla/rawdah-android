import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';

/// ذكر: النص، العدد، المصدر. الآيات تذكر كإرشاد فقط لتقرأ من المصحف.
typedef AdhkarItem = (String, int, String);

const kAdhkar = <(String, IconData, Color, List<AdhkarItem>)>[
  ('الصباح', Icons.wb_sunny_rounded, Color(0xFFF59E0B), [
    ('اقرأ آية الكرسي من المصحف', 1, 'رواه النسائي في الكبرى وصححه العلماء'),
    ('اقرأ سورة الإخلاص والفلق والناس من المصحف', 3, 'رواه أبو داود والترمذي وصححه'),
    ('اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور', 1, 'رواه الترمذي وصححه'),
    ('اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت', 1, 'سيد الاستغفار، رواه البخاري'),
    ('بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم', 3, 'رواه أبو داود والترمذي وصححه'),
    ('لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير', 10, 'متفق عليه في فضلها'),
    ('سبحان الله وبحمده', 100, 'رواه مسلم'),
  ]),
  ('المساء', Icons.nights_stay_rounded, Color(0xFF6366F1), [
    ('اقرأ آية الكرسي من المصحف', 1, 'رواه النسائي في الكبرى وصححه العلماء'),
    ('اقرأ سورة الإخلاص والفلق والناس من المصحف', 3, 'رواه أبو داود والترمذي وصححه'),
    ('اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير', 1, 'رواه الترمذي وصححه'),
    ('اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت', 1, 'سيد الاستغفار، رواه البخاري'),
    ('أعوذ بكلمات الله التامات من شر ما خلق', 3, 'رواه الترمذي وصححه'),
    ('بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم', 3, 'رواه أبو داود والترمذي وصححه'),
    ('سبحان الله وبحمده', 100, 'رواه مسلم'),
  ]),
  ('النوم', Icons.bedtime_rounded, Color(0xFF0EA5E9), [
    ('اقرأ آية الكرسي من المصحف', 1, 'رواه البخاري'),
    ('اقرأ الإخلاص والفلق والناس في كفيك وامسح بهما جسدك', 3, 'رواه البخاري'),
    ('سبحان الله', 33, 'متفق عليه'),
    ('الحمد لله', 33, 'متفق عليه'),
    ('الله أكبر', 34, 'متفق عليه'),
    ('باسمك اللهم أموت وأحيا', 1, 'رواه البخاري'),
  ]),
];

class DailyAdhkarScreen extends StatefulWidget {
  final int initial;
  const DailyAdhkarScreen({super.key, this.initial = -1});
  @override
  State<DailyAdhkarScreen> createState() => _DailyAdhkarScreenState();
}

class _DailyAdhkarScreenState extends State<DailyAdhkarScreen> {
  late int _tab = widget.initial >= 0 ? widget.initial : (DateTime.now().hour < 12 ? 0 : (DateTime.now().hour < 21 ? 1 : 2));
  final Map<String, int> _n = {};

  String _key(int t, int i) => '$t-$i';

  void _tap(int i) {
    final d = kAdhkar[_tab].$4[i];
    final k = _key(_tab, i);
    final v = (_n[k] ?? 0);
    if (v >= d.$2) return;
    Haptics.tap();
    setState(() => _n[k] = v + 1);
    final allDone = [for (var j = 0; j < kAdhkar[_tab].$4.length; j++) (_n[_key(_tab, j)] ?? 0) >= kAdhkar[_tab].$4[j].$2].every((e) => e);
    if (allDone) {
      final st = AppScope.read(context);
      Haptics.celebrate();
      if (st.complete('adhkar_${_tab}_${todayKey()}', stars: 3)) {
        st.bump('adhkar');
        showReward(context, stars: 3, title: 'أتممت أذكار ${kAdhkar[_tab].$1}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = kAdhkar[_tab];
    final total = g.$4.length;
    final done = [for (var j = 0; j < total; j++) if ((_n[_key(_tab, j)] ?? 0) >= g.$4[j].$2) j].length;
    return ChildShell(
      theme: SceneTheme.islamic,
      child: Column(children: [
        const KidBar(title: 'أذكاري'),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Row(children: [
            for (var t = 0; t < kAdhkar.length; t++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Chunky(
                    color: t == _tab ? kAdhkar[t].$3 : const Color(0xFF2A2A5C),
                    radius: 16,
                    depth: t == _tab ? 2 : 5,
                    semanticLabel: 'أذكار ${kAdhkar[t].$1}',
                    onTap: () => setState(() => _tab = t),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(children: [
                        Icon(kAdhkar[t].$2, color: Colors.white),
                        Text(kAdhkar[t].$1, style: RT.display(15, color: Colors.white)),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: CandyProgress(value: done / total, color: g.$3)),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            for (var i = 0; i < total; i++)
              Builder(builder: (context) {
                final d = g.$4[i];
                final v = _n[_key(_tab, i)] ?? 0;
                final ok = v >= d.$2;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: ok ? const Color(0xFFE7F8EF) : const Color(0xFFFFF8E7),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: ok ? const Color(0xFF10B981) : g.$3, width: 3),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(d.$1, textAlign: TextAlign.center, style: RT.display(19, color: const Color(0xFF1E1B4B), weight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(child: Text(d.$3, style: RT.body(12.5, color: const Color(0xFF6B6B8F), weight: FontWeight.w600))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(color: ok ? const Color(0xFF10B981) : g.$3, borderRadius: BorderRadius.circular(14)),
                            child: Text(ok ? 'تم' : '$v / ${d.$2}', textDirection: TextDirection.ltr, style: RT.display(16, color: Colors.white)),
                          ),
                        ]),
                      ]),
                    ),
                  ),
                );
              }),
            Text('اضغط على الذكر كل ما قلته، والآيات تقرأ من المصحف', textAlign: TextAlign.center, style: RT.body(13, color: RC.onDarkSoft)),
          ]),
        ),
      ]),
    );
  }
}
