import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/reminders.dart';

/// تنبيهاتي: تذكير يومي بأدوات الإنجاز في وقت يختاره المستخدم.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});
  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final Map<int, int?> _on = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    for (final k in kReminders) {
      _on[k.id] = await Reminders.instance.minutesFor(k);
    }
    if (mounted) setState(() {});
  }

  String _fmt(int m) {
    final h = m ~/ 60, mm = (m % 60).toString().padLeft(2, '0');
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:$mm ${h < 12 ? 'صباحا' : 'مساء'}';
  }

  Future<void> _pick(ReminderKind k) async {
    final cur = _on[k.id] ?? k.defaultMinutes;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60));
    if (t == null || !mounted) return;
    await _set(k, t.hour * 60 + t.minute);
  }

  Future<void> _set(ReminderKind k, int minutes) async {
    final ok = await Reminders.instance.enable(k, minutes);
    if (!mounted) return;
    if (ok) {
      setState(() => _on[k.id] = minutes);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ما قدرنا نفعل التنبيه، تأكد من السماح بالإشعارات لفانوسي')));
    }
  }

  @override
  Widget build(BuildContext context) => ChildShell(
        theme: SceneTheme.workshop,
        child: Column(children: [
          const KidBar(title: 'تنبيهاتي'),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text('اختر التنبيهات اللي تساعدك تلتزم كل يوم', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
              const SizedBox(height: 12),
              for (final k in kReminders)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _on[k.id] != null ? const Color(0xFF14B8A6) : Colors.white24, width: 2),
                  ),
                  child: SwitchListTile(
                    value: _on[k.id] != null,
                    onChanged: (v) async {
                      if (v) {
                        await _set(k, k.defaultMinutes);
                      } else {
                        await Reminders.instance.disable(k);
                        if (mounted) setState(() => _on[k.id] = null);
                      }
                    },
                    title: Text(k.title, style: RT.display(18, color: Colors.white)),
                    subtitle: InkWell(
                      onTap: _on[k.id] == null ? null : () => _pick(k),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          _on[k.id] == null ? 'مطفأ' : 'كل يوم ${_fmt(_on[k.id]!)}، اضغط لتغيير الوقت',
                          style: RT.body(14, color: _on[k.id] == null ? RC.onDarkSoft : const Color(0xFF9DFFB8), weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              Text('التنبيه بصوت الجهاز الافتراضي، بلا موسيقى', textAlign: TextAlign.center, style: RT.body(13, color: RC.onDarkSoft)),
            ]),
          ),
        ]),
      );
}
