import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/grow/tracks.dart';
import 'package:rawdah/features/quizzes/presentation/quizzes_screen.dart';

/// منصة الإنجاز: تركيز وعادات ومسارات تعلم، مصممة للشباب والكبار وتصلح للجميع.
class GrowHubScreen extends StatelessWidget {
  const GrowHubScreen({super.key});

  static int doneStages(AppState st) {
    final c = st.current;
    if (c == null) return 0;
    var n = 0;
    for (final t in kGrowTracks) {
      for (var s = 0; s < t.stages.length; s++) {
        if (c.completed.contains(stageId(t, s))) n++;
      }
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    final focusToday = st.todayCount('focus');
    final habitsToday = [for (final h in kHabits) if (st.counter('dq_${todayKey()}_hb_${h.$1}') > 0) h].length;
    final total = kGrowTracks.length * 3;
    final done = doneStages(st);
    void open(Widget w) => Navigator.of(context).push(ChannelRoute<void>(builder: (_) => w));
    return ChildShell(
      theme: SceneTheme.workshop,
      child: Column(children: [
        const KidBar(title: 'منصة الإنجاز'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TvFrame(
              body: const Color(0xFF14B8A6),
              screen: const Color(0xFF0B3B3A),
              child: Column(children: [
                Text(kAgeBandNames[c.ageBand], style: RT.display(16, color: const Color(0xFFFFE48A))),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _Stat('$focusToday', 'دقيقة تركيز'),
                  _Stat('$habitsToday/${kHabits.length}', 'عادات اليوم'),
                  _Stat('$done/$total', 'مراحل'),
                ]),
              ]),
            ),
            const SectionRibbon('أدواتي', color: Color(0xFF14B8A6)),
            BigTile(
              title: 'مؤقت التركيز',
              subtitle: 'جلسات 15 و25 و50 دقيقة بلا مشتتات',
              icon: Icons.timer_rounded,
              color: const Color(0xFF0EA5E9),
              onTap: () => open(const FocusScreen()),
            ),
            const SizedBox(height: 12),
            BigTile(
              title: 'عاداتي اليومية',
              subtitle: 'علم على ما أنجزته اليوم وتابع أسبوعك',
              icon: Icons.checklist_rounded,
              color: const Color(0xFF10B981),
              onTap: () => open(const HabitsScreen()),
            ),
            const SectionRibbon('مسارات التعلم', color: Color(0xFFFF9F1C)),
            for (final t in kGrowTracks)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BigTile(
                  title: t.title,
                  subtitle: t.hint,
                  icon: t.icon,
                  color: t.color,
                  done: [for (var s = 0; s < 3; s++) c.completed.contains(stageId(t, s))].every((e) => e),
                  badge: '${[for (var s = 0; s < 3; s++) if (c.completed.contains(stageId(t, s))) s].length}/3',
                  onTap: () => open(TrackScreen(track: t)),
                ),
              ),
            Text('المحتوى الديني بانتظار اعتماد اللجنة الشرعية', textAlign: TextAlign.center, style: RT.body(13, color: RC.onDarkSoft)),
          ]),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: RT.display(24, color: Colors.white)),
        Text(label, style: RT.body(13, color: RC.onDarkSoft, weight: FontWeight.w600)),
      ]);
}

/// مسار واحد: ثلاث مراحل، كل مرحلة بطاقات معلومات ثم اختبار قصير.
class TrackScreen extends StatelessWidget {
  final GrowTrack track;
  const TrackScreen({super.key, required this.track});

  static bool unlocked(ChildProfile c, GrowTrack t, int s) =>
      s < openStages(c.ageBand) || c.completed.contains(stageId(t, s - 1));

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).current!;
    final names = stageNames(c.ageBand);
    return ChildShell(
      theme: SceneTheme.workshop,
      child: Column(children: [
        KidBar(title: track.title),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            for (var s = 0; s < track.stages.length; s++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BigTile(
                  title: 'المرحلة ${s + 1}: ${names[s]}',
                  subtitle: unlocked(c, track, s) ? '${track.stages[s].length} بطاقات ثم اختبار قصير' : 'تفتح بعد اجتياز المرحلة السابقة',
                  icon: unlocked(c, track, s) ? track.icon : Icons.lock_rounded,
                  color: unlocked(c, track, s) ? track.color : const Color(0xFF475569),
                  done: c.completed.contains(stageId(track, s)),
                  onTap: () {
                    if (!unlocked(c, track, s)) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اجتز المرحلة السابقة أولا')));
                      return;
                    }
                    Navigator.of(context).push(ChannelRoute<void>(builder: (_) => StageScreen(track: track, stage: s)));
                  },
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class StageScreen extends StatefulWidget {
  final GrowTrack track;
  final int stage;
  const StageScreen({super.key, required this.track, required this.stage});
  @override
  State<StageScreen> createState() => _StageScreenState();
}

class _StageScreenState extends State<StageScreen> {
  int _i = 0;

  Future<void> _quiz() async {
    final t = widget.track;
    final s = widget.stage;
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (ctx) => QuizRunner(
        title: '${t.title}: اختبار المرحلة',
        questions: stageQuiz(t, s),
        onFinish: (right) async {
          final st = AppScope.read(ctx);
          final need = (t.stages[s].length * 3 / 4).ceil();
          if (right >= need) {
            final first = st.complete(stageId(t, s), stars: 5);
            st.bump('grow');
            await showReward(ctx, stars: first ? 5 : 0, title: 'اجتزت المرحلة $right من ${t.stages[s].length}');
          } else {
            await showReward(ctx, stars: 0, title: '$right من ${t.stages[s].length}، تحتاج $need لتجتاز');
          }
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.track;
    final cards = t.stages[widget.stage];
    final f = cards[_i].fact;
    final last = _i + 1 == cards.length;
    return ChildShell(
      theme: SceneTheme.workshop,
      child: Column(children: [
        KidBar(title: t.title),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            CandyProgress(value: (_i + 1) / cards.length, color: t.color),
            const SizedBox(height: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              transitionBuilder: (child, a) => ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: FadeTransition(opacity: a, child: child)),
              child: TvFrame(
                key: ValueKey(_i),
                body: t.color,
                variant: _i % 2 == 0 ? 0 : 3,
                child: Column(children: [
                  MiniTv(icon: t.icon, color: t.color, size: 64, seed: _i),
                  const SizedBox(height: 10),
                  Text('بطاقة ${_i + 1} من ${cards.length}', style: RT.display(15, color: const Color(0xFFFFE48A))),
                  const SizedBox(height: 6),
                  Text(f, textAlign: TextAlign.center, style: RT.display(19, color: Colors.white, weight: FontWeight.w700)),
                ]),
              ),
            ),
            TextButton.icon(onPressed: () => Voice.instance.say(f), icon: const Icon(Icons.volume_up_rounded), label: const Text('اسمعها')),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: PrimaryButton(label: 'السابقة', color: const Color(0xFF6366F1), onTap: _i == 0 ? null : () => setState(() => _i--)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: last ? 'ابدأ الاختبار' : 'التالية',
                  color: t.color,
                  onTap: last ? _quiz : () => setState(() => _i++),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// مؤقت تركيز بلا صوت ولا موسيقى: حلقة تتناقص، ونجمتان لكل جلسة مكتملة.
class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});
  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const _sets = [(15, 3), (25, 5), (50, 10)];
  int _pick = 1;
  bool _rest = false;
  int _left = 25 * 60;
  Timer? _t;

  int get _total => (_rest ? _sets[_pick].$2 : _sets[_pick].$1) * 60;

  void _start() {
    _t?.cancel();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) _finish();
    });
    setState(() {});
  }

  void _pause() {
    _t?.cancel();
    setState(() => _t = null);
  }

  void _reset() {
    _t?.cancel();
    setState(() {
      _t = null;
      _rest = false;
      _left = _sets[_pick].$1 * 60;
    });
  }

  Future<void> _finish() async {
    _t?.cancel();
    _t = null;
    final st = AppScope.read(context);
    if (!_rest) {
      st.bump('focus', _sets[_pick].$1);
      st.bump('activity');
      st.addStars(2);
      Haptics.celebrate();
      await showReward(context, stars: 2, title: 'أنهيت جلسة ${_sets[_pick].$1} دقيقة');
      if (!mounted) return;
      setState(() {
        _rest = true;
        _left = _sets[_pick].$2 * 60;
      });
    } else {
      setState(() {
        _rest = false;
        _left = _sets[_pick].$1 * 60;
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final running = _t != null;
    final mm = (_left ~/ 60).toString().padLeft(2, '0');
    final ss = (_left % 60).toString().padLeft(2, '0');
    final color = _rest ? const Color(0xFF10B981) : const Color(0xFF0EA5E9);
    return ChildShell(
      theme: SceneTheme.workshop,
      child: Column(children: [
        const KidBar(title: 'مؤقت التركيز'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
              for (var i = 0; i < _sets.length; i++)
                ChoiceChip(
                  label: Text('${_sets[i].$1} دقيقة', style: const TextStyle(fontSize: 16)),
                  selected: _pick == i,
                  onSelected: running
                      ? null
                      : (_) => setState(() {
                            _pick = i;
                            _rest = false;
                            _left = _sets[i].$1 * 60;
                          }),
                ),
            ]),
            const SizedBox(height: 14),
            TvFrame(
              body: color,
              screen: const Color(0xFF0B1E3A),
              child: AspectRatio(
                aspectRatio: 1.3,
                child: CustomPaint(
                  painter: _RingPainter(1 - _left / _total, color),
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_rest ? 'راحة' : 'تركيز', style: RT.display(18, color: const Color(0xFFFFE48A))),
                      Text('$mm:$ss', textDirection: TextDirection.ltr, style: RT.display(46, color: Colors.white)),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: PrimaryButton(label: running ? 'إيقاف مؤقت' : 'ابدأ', icon: running ? Icons.pause_rounded : Icons.play_arrow_rounded, color: color, onTap: running ? _pause : _start)),
              const SizedBox(width: 10),
              Expanded(child: PrimaryButton(label: 'من جديد', icon: Icons.replay_rounded, color: const Color(0xFF6366F1), onTap: _reset)),
            ]),
            const SizedBox(height: 14),
            Text('ركزت اليوم ${st.todayCount('focus')} دقيقة، ومجموعك ${st.counter('total_focus')} دقيقة',
                textAlign: TextAlign.center, style: RT.body(16, color: RC.onDark, weight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('ابعد الجوال عنك، واكتب مهمة واحدة في ورقة قبل ما تبدأ', textAlign: TextAlign.center, style: RT.body(14, color: RC.onDarkSoft)),
          ]),
        ),
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color color;
  _RingPainter(this.v, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width, size.height) / 2 - 8;
    final c = size.center(Offset.zero);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..color = Colors.white.withValues(alpha: 0.12);
    canvas.drawCircle(c, r, base);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi * v.clamp(0, 1), false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.color != color;
}

/// عادات يومية من قائمة مختارة، مع شبكة آخر 7 أيام.
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  static String key(DateTime d, String id) => 'dq_${todayKey(d)}_hb_$id';

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    const dayNames = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    final doneToday = [for (final h in kHabits) if (st.counter(key(now, h.$1)) > 0) h].length;
    return ChildShell(
      theme: SceneTheme.garden,
      child: Column(children: [
        const KidBar(title: 'عاداتي اليومية'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('أنجزت اليوم $doneToday من ${kHabits.length}', textAlign: TextAlign.center, style: RT.display(18, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 8),
            CandyProgress(value: doneToday / kHabits.length, color: const Color(0xFF10B981)),
            const SizedBox(height: 12),
            for (final h in kHabits)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white24, width: 1.5),
                ),
                child: Row(children: [
                  Chunky(
                    color: st.counter(key(now, h.$1)) > 0 ? const Color(0xFF10B981) : const Color(0xFF334155),
                    radius: 16,
                    depth: 4,
                    semanticLabel: h.$2,
                    onTap: () {
                      final k = key(now, h.$1);
                      final on = st.counter(k) == 0;
                      st.setCounter(k, on ? 1 : 0);
                      if (on) {
                        st.setCounter('total_hb', st.counter('total_hb') + 1);
                        Haptics.tap();
                      }
                    },
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(st.counter(key(now, h.$1)) > 0 ? Icons.check_rounded : h.$3, color: Colors.white, size: 30),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(h.$2, style: RT.display(17, color: Colors.white, weight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Row(children: [
                        for (final d in days)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 5),
                            child: Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: st.counter(key(d, h.$1)) > 0 ? const Color(0xFF10B981) : Colors.white12,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(dayNames[d.weekday - 1], style: const TextStyle(fontSize: 11, color: Colors.white)),
                            ),
                          ),
                      ]),
                    ]),
                  ),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}
