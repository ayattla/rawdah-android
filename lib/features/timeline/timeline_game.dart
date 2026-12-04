import 'dart:math';

import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';

/// قوائم مرتبة زمنيا، بترتيب متفق عليه.
const kTimelines = <(String, String, IconData, Color, List<String>)>[
  ('الأنبياء', 'رتبهم من الأقدم إلى الأحدث', Icons.auto_stories_rounded, Color(0xFF0D9488), [
    'آدم عليه السلام', 'نوح عليه السلام', 'إبراهيم عليه السلام', 'يعقوب عليه السلام', 'يوسف عليه السلام', 'موسى عليه السلام',
    'داود عليه السلام', 'سليمان عليه السلام', 'زكريا عليه السلام', 'عيسى عليه السلام', 'محمد ﷺ',
  ]),
  ('أحداث السيرة', 'رتبها من الأقدم إلى الأحدث', Icons.route_rounded, Color(0xFFEA580C), [
    'مولد النبي ﷺ', 'البعثة ونزول الوحي', 'الإسراء والمعراج', 'الهجرة إلى المدينة', 'غزوة بدر', 'غزوة أحد',
    'غزوة الخندق', 'صلح الحديبية', 'فتح مكة', 'حجة الوداع',
  ]),
  ('الخلفاء الراشدون', 'رتبهم حسب الخلافة', Icons.account_balance_rounded, Color(0xFF7C3AED), [
    'أبو بكر الصديق', 'عمر بن الخطاب', 'عثمان بن عفان', 'علي بن أبي طالب',
  ]),
];

class TimelineHubScreen extends StatelessWidget {
  const TimelineHubScreen({super.key});
  @override
  Widget build(BuildContext context) => ChildShell(
        theme: SceneTheme.islamic,
        child: Column(children: [
          const KidBar(title: 'خط الزمن'),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text('اضغط على البطاقات بالترتيب الصحيح', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
              const SizedBox(height: 12),
              for (var i = 0; i < kTimelines.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BigTile(
                    title: kTimelines[i].$1,
                    subtitle: kTimelines[i].$2,
                    icon: kTimelines[i].$3,
                    color: kTimelines[i].$4,
                    onTap: () => Navigator.of(context).push(ChannelRoute<void>(builder: (_) => TimelineGame(set: i))),
                  ),
                ),
            ]),
          ),
        ]),
      );
}

class TimelineGame extends StatefulWidget {
  final int set;
  const TimelineGame({super.key, required this.set});
  @override
  State<TimelineGame> createState() => _TimelineGameState();
}

class _TimelineGameState extends State<TimelineGame> {
  final _r = Random();
  late List<int> _items; // فهارس من القائمة الأصلية
  late List<int> _shown;
  final List<int> _placed = [];
  int? _wrong;
  int _round = 0;
  int _mistakes = 0;
  static const _rounds = 3;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final all = kTimelines[widget.set].$5;
    final n = min(all.length, 4 + _round);
    final idx = List.generate(all.length, (i) => i)..shuffle(_r);
    _items = (idx.take(n).toList()..sort());
    _shown = [..._items]..shuffle(_r);
    _placed.clear();
  }

  Future<void> _tap(int i) async {
    if (_placed.contains(i)) return;
    final expected = _items[_placed.length];
    if (i == expected) {
      Haptics.tap();
      setState(() => _placed.add(i));
      if (_placed.length == _items.length) {
        Haptics.success();
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (!mounted) return;
        if (_round + 1 >= _rounds) {
          final st = AppScope.read(context);
          st.bump('games');
          final first = st.complete('tl_${widget.set}_${todayKey()}', stars: 4);
          await showReward(context, stars: first ? 4 : 0, title: 'رتبت كل الجولات، وأخطاؤك $_mistakes');
          if (mounted) Navigator.of(context).maybePop();
        } else {
          setState(() {
            _round++;
            _next();
          });
        }
      }
    } else {
      setState(() {
        _wrong = i;
        _mistakes++;
      });
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (mounted) setState(() => _wrong = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = kTimelines[widget.set];
    final all = t.$5;
    return ChildShell(
      theme: SceneTheme.islamic,
      child: Column(children: [
        KidBar(title: t.$1),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('${t.$2} • الجولة ${_round + 1} من $_rounds', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 12),
            // الخط المرتب
            Container(
              padding: const EdgeInsets.all(10),
              constraints: const BoxConstraints(minHeight: 70),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: t.$4, width: 2)),
              child: _placed.isEmpty
                  ? Center(child: Text('ابدأ بالأقدم', style: RT.body(15, color: RC.onDarkSoft, weight: FontWeight.w600)))
                  : Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      for (var k = 0; k < _placed.length; k++) ...[
                        if (k > 0) const Icon(Icons.arrow_forward_rounded, color: Colors.white54, size: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: t.$4, borderRadius: BorderRadius.circular(12)),
                          child: Text('${k + 1}. ${all[_placed[k]]}', style: RT.display(13, color: Colors.white)),
                        ),
                      ],
                    ]),
            ),
            const SizedBox(height: 16),
            for (final i in _shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Chunky(
                  color: _placed.contains(i) ? const Color(0xFF334155) : (_wrong == i ? const Color(0xFFEF4444) : const Color(0xFF312E81)),
                  radius: 18,
                  depth: _placed.contains(i) ? 1 : 5,
                  semanticLabel: all[i],
                  onTap: _placed.contains(i) ? null : () => _tap(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    child: Row(children: [
                      Icon(_placed.contains(i) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: Colors.white70),
                      const SizedBox(width: 10),
                      Expanded(child: Text(all[i], style: RT.display(18, color: _placed.contains(i) ? Colors.white54 : Colors.white))),
                    ]),
                  ),
                ),
              ),
            Text('الأخطاء: $_mistakes', textAlign: TextAlign.center, style: RT.body(14, color: RC.onDarkSoft, weight: FontWeight.w600)),
          ]),
        ),
      ]),
    );
  }
}
