import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';

/// هدف شخصي بعدد مستهدف ووحدة، يحفظ على الجهاز فقط ولا يشارك.
class Goal {
  String title;
  String unit;
  int target;
  int done;
  bool rewarded;
  Goal(this.title, this.unit, this.target, [this.done = 0, this.rewarded = false]);
  Map<String, dynamic> toJson() => {'t': title, 'u': unit, 'g': target, 'd': done, 'r': rewarded};
  static Goal fromJson(Map<String, dynamic> j) =>
      Goal(j['t'] as String, j['u'] as String, (j['g'] as num).toInt(), (j['d'] as num).toInt(), (j['r'] as bool?) ?? false);
}

/// أهداف جاهزة يختار منها الكل، والكبار يقدرون يكتبون هدفهم.
const kGoalPresets = <(String, String, int)>[
  ('حفظ سورة جديدة', 'آية', 20),
  ('قراءة كتاب', 'صفحة', 150),
  ('مشي ورياضة', 'دقيقة', 300),
  ('تعلم مهارة', 'ساعة', 10),
  ('صدقة أسبوعية', 'مرة', 4),
  ('صيام نفل', 'يوم', 4),
];

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});
  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  List<Goal> _goals = [];
  String _key = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = AppScope.read(context).current?.id ?? 'x';
    if (_key != 'goals_$id') {
      _key = 'goals_$id';
      _load();
    }
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw != null) {
      try {
        _goals = [for (final e in jsonDecode(raw) as List) Goal.fromJson(e as Map<String, dynamic>)];
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode([for (final g in _goals) g.toJson()]));
  }

  void _step(Goal g, int d) {
    setState(() => g.done = (g.done + d).clamp(0, g.target));
    if (g.done >= g.target && !g.rewarded) {
      g.rewarded = true;
      final st = AppScope.read(context);
      st.addStars(10);
      st.setCounter('total_goals', st.counter('total_goals') + 1);
      Haptics.celebrate();
      showReward(context, stars: 10, title: 'حققت هدفك: ${g.title}');
    }
    _save();
  }

  Future<void> _add() async {
    final grown = AppScope.read(context).current?.grown ?? false;
    final title = TextEditingController();
    var target = 10;
    var unit = 'مرة';
    final g = await showModalBottomSheet<Goal>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: StatefulBuilder(builder: (ctx, set) {
          return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('اختر هدفك', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in kGoalPresets)
                ActionChip(label: Text('${p.$1} (${p.$3} ${p.$2})'), onPressed: () => Navigator.of(ctx).pop(Goal(p.$1, p.$2, p.$3))),
            ]),
            if (grown) ...[
              const Divider(height: 28),
              const Text('أو اكتب هدفك', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              TextField(controller: title, maxLength: 40, decoration: const InputDecoration(hintText: 'مثال: إنهاء دورة تصميم')),
              Row(children: [
                const Text('العدد:'),
                IconButton(onPressed: () => set(() => target = (target - 1).clamp(1, 999)), icon: const Icon(Icons.remove_circle_outline)),
                Text('$target', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                IconButton(onPressed: () => set(() => target = (target + 1).clamp(1, 999)), icon: const Icon(Icons.add_circle_outline)),
                const Spacer(),
                DropdownButton<String>(
                  value: unit,
                  items: [
                    for (final u in const ['مرة', 'يوم', 'صفحة', 'ساعة', 'دقيقة', 'درس'])
                      DropdownMenuItem(value: u, child: Text(u)),
                  ],
                  onChanged: (v) => set(() => unit = v ?? unit),
                ),
              ]),
              PrimaryButton(
                label: 'أضف الهدف',
                onTap: () {
                  if (title.text.trim().isEmpty) return;
                  Navigator.of(ctx).pop(Goal(title.text.trim(), unit, target));
                },
              ),
            ],
          ]);
        }),
      ),
    );
    if (g != null && mounted) {
      setState(() => _goals.insert(0, g));
      _save();
    }
  }

  @override
  Widget build(BuildContext context) => ChildShell(
        theme: SceneTheme.workshop,
        child: Column(children: [
          const KidBar(title: 'أهدافي'),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              PrimaryButton(label: 'هدف جديد', icon: Icons.add_rounded, color: const Color(0xFF14B8A6), onTap: _add),
              const SizedBox(height: 12),
              if (_goals.isEmpty)
                Text('حط لك هدف واحد واضح، وسجل تقدمك فيه كل يوم', textAlign: TextAlign.center, style: RT.body(16, color: RC.onDarkSoft)),
              for (final g in _goals)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: g.done >= g.target ? const Color(0xFF34D399) : Colors.white24, width: 2),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Expanded(child: Text(g.title, style: RT.display(18, color: Colors.white))),
                      IconButton(
                        tooltip: 'حذف',
                        onPressed: () {
                          setState(() => _goals.remove(g));
                          _save();
                        },
                        icon: const Icon(Icons.close_rounded, color: Colors.white54),
                      ),
                    ]),
                    Text('${g.done} من ${g.target} ${g.unit}', style: RT.body(15, color: const Color(0xFFFFE48A), weight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    CandyProgress(value: g.done / g.target, color: const Color(0xFF14B8A6)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Expanded(child: PrimaryButton(label: '+1', color: const Color(0xFF10B981), onTap: g.done >= g.target ? null : () => _step(g, 1))),
                      const SizedBox(width: 8),
                      Expanded(child: PrimaryButton(label: '+5', color: const Color(0xFF0EA5E9), onTap: g.done >= g.target ? null : () => _step(g, 5))),
                      const SizedBox(width: 8),
                      Expanded(child: PrimaryButton(label: 'تراجع', color: const Color(0xFF6366F1), onTap: g.done == 0 ? null : () => _step(g, -1))),
                    ]),
                  ]),
                ),
            ]),
          ),
        ]),
      );
}
