import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/grow/goals_screen.dart';
import 'package:rawdah/features/grow/reminders_screen.dart';
import 'package:rawdah/features/grow/review.dart';
import 'package:rawdah/features/grow/tracks.dart';
import 'package:rawdah/features/hifz/domain/hifz_schedule.dart' show dayNumber;
import 'package:rawdah/features/quizzes/presentation/quizzes_screen.dart';

/// منصة الإنجاز: تركيز وعادات ومسارات تعلم، مصممة للشباب والكبار وتصلح للجميع.
class GrowHubScreen extends StatelessWidget {
  const GrowHubScreen({super.key});

  static int doneStages(AppState st) {
    final c = st.current;
    if (c == null) return 0;
    var n = 0;
    for (final t in tracksFor(c.ageBand)) {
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
    final total = tracksFor(c.ageBand).length * 3;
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
                Row(children: [
                  Expanded(child: _Stat('$focusToday', 'دقيقة تركيز')),
                  Expanded(child: _Stat('$habitsToday/${kHabits.length}', 'عادات اليوم')),
                  Expanded(child: _Stat('$done/$total', 'مراحل')),
                ]),
              ]),
            ),
            const SizedBox(height: 10),
            _FactOfDay(card: factOfDay(DateTime.now())),
            const _WeekChallenge(),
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
            const SizedBox(height: 12),
            BigTile(
              title: 'أهدافي',
              subtitle: 'حط هدفك وسجل تقدمك حتى تحققه',
              icon: Icons.flag_circle_rounded,
              color: const Color(0xFF14B8A6),
              onTap: () => open(const GoalsScreen()),
            ),
            const SizedBox(height: 12),
            BigTile(
              title: 'تنبيهاتي',
              subtitle: 'تذكير يومي بالأذكار والتركيز والختمة في الوقت اللي تختاره',
              icon: Icons.notifications_active_rounded,
              color: const Color(0xFFEA580C),
              onTap: () => open(const RemindersScreen()),
            ),
            const SizedBox(height: 12),
            BigTile(
              title: 'صلاتي',
              subtitle: 'تابع صلواتك الخمس والسنن الرواتب، صليت اليوم ${PrayerScreen.doneToday(st)} من 5',
              icon: Icons.mosque_rounded,
              color: const Color(0xFF0D9488),
              onTap: () => open(const PrayerScreen()),
            ),
            const SizedBox(height: 12),
            BigTile(
              title: 'المسبحة',
              subtitle: 'أذكار بعد الصلاة وتسبيح حر، سبحت اليوم ${st.todayCount('tasbeeh')}',
              icon: Icons.touch_app_rounded,
              color: const Color(0xFF7C3AED),
              onTap: () => open(const TasbeehScreen()),
            ),
            const SizedBox(height: 12),
            BigTile(
              title: 'ختمتي',
              subtitle: st.counter('kh_days') == 0 ? 'خطة ختم القرآن في 30 أو 60 أو 90 يوما' : 'وصلت صفحة ${st.counter('kh_page')} من 604',
              icon: Icons.auto_stories_rounded,
              color: const Color(0xFF059669),
              onTap: () => open(const KhatmaScreen()),
            ),
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final due = dueReview(c, DateTime.now());
              final pool = reviewPool(c).length;
              return BigTile(
                title: 'مراجعتي الذكية',
                subtitle: pool == 0
                    ? 'اجتز أول مرحلة وتبدأ مراجعتك هنا'
                    : (due.isEmpty ? 'ما عندك مراجعة اليوم، رجع بكرة' : '${due.length} بطاقات حان موعد مراجعتها'),
                icon: Icons.history_edu_rounded,
                color: const Color(0xFF8B5CF6),
                badge: due.isEmpty ? null : '${due.length}',
                onTap: () {
                  if (due.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ما فيه بطاقات مستحقة الحين')));
                    return;
                  }
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => QuizRunner(title: 'مراجعتي الذكية', questions: due)));
                },
              );
            }),
            const SizedBox(height: 12),
            BigTile(
              title: 'تقريري الأسبوعي',
              subtitle: 'تركيزك وعاداتك وقراءتك في آخر 7 أيام',
              icon: Icons.bar_chart_rounded,
              color: const Color(0xFF6366F1),
              onTap: () => open(const WeeklyReportScreen()),
            ),
            const SizedBox(height: 12),
            BigTile(
              title: 'بطاقة إنجازي',
              subtitle: 'صورة لإنجازك تشاركها مع أهلك',
              icon: Icons.workspace_premium_rounded,
              color: const Color(0xFFF59E0B),
              onTap: () => open(const AchievementCardScreen()),
            ),
            const SectionRibbon('مسارات التعلم', color: Color(0xFFFF9F1C)),
            for (final t in tracksFor(c.ageBand))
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
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(children: [
          Text(value, style: RT.display(24, color: Colors.white)),
          Text(label, style: RT.body(13, color: RC.onDarkSoft, weight: FontWeight.w600)),
        ]),
      );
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

  static String hk(DateTime d, String id) => 'dq_${todayKey(d)}_hb_$id';

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    const dayNames = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    final doneToday = [for (final h in kHabits) if (st.counter(hk(now, h.$1)) > 0) h].length;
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
                    color: st.counter(hk(now, h.$1)) > 0 ? const Color(0xFF10B981) : const Color(0xFF334155),
                    radius: 16,
                    depth: 4,
                    semanticLabel: h.$2,
                    onTap: () {
                      final k = hk(now, h.$1);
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
                      child: Icon(st.counter(hk(now, h.$1)) > 0 ? Icons.check_rounded : h.$3, color: Colors.white, size: 30),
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
                                color: st.counter(hk(d, h.$1)) > 0 ? const Color(0xFF10B981) : Colors.white12,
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

/// أيام الأسبوع الحالي من السبت حتى اليوم.
List<DateTime> weekDays([DateTime? now]) {
  final d = now ?? DateTime.now();
  final day = DateTime(d.year, d.month, d.day);
  final start = day.subtract(Duration(days: (day.weekday + 1) % 7));
  return [for (var x = start; !x.isAfter(day); x = x.add(const Duration(days: 1))) x];
}

/// أهداف تحدي الأسبوع حسب الفئة: (دقائق تركيز، عادات، مراحل).
(int, int, int) weekTargets(int band) => switch (band) {
      <= 2 => (60, 14, 1),
      3 => (120, 20, 2),
      4 => (240, 30, 3),
      _ => (180, 35, 2),
    };

String weekStartKey([DateTime? now]) => todayKey(weekDays(now).first);

class _WeekChallenge extends StatelessWidget {
  const _WeekChallenge();

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    final days = weekDays();
    int sum(String k) => days.fold(0, (n, d) => n + st.counter('dq_${todayKey(d)}_$k'));
    final habits = days.fold(0, (n, d) => n + [for (final h in kHabits) if (st.counter('dq_${todayKey(d)}_hb_${h.$1}') > 0) h].length);
    final t = weekTargets(c.ageBand);
    final got = [sum('focus'), habits, sum('grow')];
    final need = [t.$1, t.$2, t.$3];
    final labels = ['دقيقة تركيز', 'عادة منجزة', 'مرحلة مجتازة'];
    final all = [for (var i = 0; i < 3; i++) got[i] >= need[i]].every((e) => e);
    final id = 'gweek_${weekStartKey()}';
    final claimed = c.completed.contains(id);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFC23F), width: 2.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('تحدي الأسبوع: ${kAgeBandNames[c.ageBand]}', style: RT.display(18, color: const Color(0xFFFFE48A))),
        const SizedBox(height: 8),
        for (var i = 0; i < 3; i++) ...[
          Text('${got[i] > need[i] ? need[i] : got[i]} من ${need[i]} ${labels[i]}', style: RT.body(14, color: Colors.white, weight: FontWeight.w600)),
          const SizedBox(height: 4),
          CandyProgress(value: (got[i] / need[i]).clamp(0, 1).toDouble(), color: const [Color(0xFF0EA5E9), Color(0xFF10B981), Color(0xFFFF9F1C)][i]),
          const SizedBox(height: 8),
        ],
        PrimaryButton(
          label: claimed ? 'استلمت جائزة الأسبوع' : 'استلم 15 نجمة',
          icon: Icons.emoji_events_rounded,
          color: const Color(0xFFF59E0B),
          onTap: all && !claimed
              ? () {
                  if (st.complete(id, stars: 15)) {
                    st.setCounter('gweeks', st.counter('gweeks') + 1);
                    showReward(context, stars: 15, title: 'أنهيت تحدي الأسبوع');
                  }
                }
              : null,
        ),
      ]),
    );
  }
}

/// بطاقة إنجاز تحفظ كصورة وتشارك خارج التطبيق. بلا صور لذوات الأرواح.
class AchievementCardScreen extends StatefulWidget {
  const AchievementCardScreen({super.key});
  @override
  State<AchievementCardScreen> createState() => _AchievementCardScreenState();
}

class _AchievementCardScreenState extends State<AchievementCardScreen> {
  final _key = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final b = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 3);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/rawdah_card.png');
      await f.writeAsBytes(data!.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(files: [XFile(f.path)], text: 'إنجازي في تطبيق فانوسي'));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذرت المشاركة، حاول مرة ثانية')));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    final rows = [
      (Icons.star_rounded, '${c.stars}', 'نجمة'),
      (Icons.timer_rounded, '${st.counter('total_focus')}', 'دقيقة تركيز'),
      (Icons.checklist_rounded, '${st.counter('total_hb')}', 'عادة منجزة'),
      (Icons.flag_rounded, '${GrowHubScreen.doneStages(st)}', 'مرحلة مجتازة'),
      (Icons.local_fire_department_rounded, '${c.streak}', 'يوم متتالي'),
    ];
    return ChildShell(
      theme: SceneTheme.workshop,
      child: Column(children: [
        const KidBar(title: 'بطاقة إنجازي'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            RepaintBoundary(
              key: _key,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: const Color(0xFF0B1E3A), borderRadius: BorderRadius.circular(28)),
                child: TvFrame(
                  body: const Color(0xFFF59E0B),
                  screen: const Color(0xFF1E1B4B),
                  child: Column(children: [
                    KhatamBadge(icon: symbolIcon(c.symbol), color: const Color(0xFFFFC23F), size: 70),
                    const SizedBox(height: 8),
                    Text(c.name, style: RT.display(26, color: Colors.white)),
                    Text(kAgeBandNames[c.ageBand], style: RT.body(14, color: const Color(0xFFFFE48A), weight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    for (final r in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          Icon(r.$1, color: const Color(0xFFFFC23F), size: 22),
                          const SizedBox(width: 8),
                          Text(r.$2, style: RT.display(18, color: Colors.white)),
                          const SizedBox(width: 6),
                          Expanded(child: Text(r.$3, style: RT.body(15, color: RC.onDarkSoft, weight: FontWeight.w600))),
                        ]),
                      ),
                    const SizedBox(height: 6),
                    Text('فانوسي: تعلم وأنجز', style: RT.display(14, color: const Color(0xFF9DFFB8))),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 10),
            PrimaryButton(label: _busy ? 'لحظة...' : 'شارك البطاقة', icon: Icons.ios_share_rounded, color: const Color(0xFFF59E0B), onTap: _busy ? null : _share),
          ]),
        ),
      ]),
    );
  }
}

/// معلومة اليوم من المسارات، تتغير كل يوم.
class _FactOfDay extends StatelessWidget {
  final GrowCard card;
  const _FactOfDay({required this.card});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0B3B3A).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF5EEAD4), width: 2),
        ),
        child: Row(children: [
          const Icon(Icons.tips_and_updates_rounded, color: Color(0xFFFFE48A), size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('معلومة اليوم', style: RT.display(15, color: const Color(0xFFFFE48A))),
              const SizedBox(height: 2),
              Text(card.fact, style: RT.body(15, color: Colors.white, weight: FontWeight.w600)),
            ]),
          ),
          IconButton(onPressed: () => Voice.instance.say(card.fact), icon: const Icon(Icons.volume_up_rounded, color: Colors.white70)),
        ]),
      );
}

/// حساب ورد الختمة: الصفحة المطلوب الوصول لها نهاية اليوم.
int khatmaTarget({required int days, required int start, required int today}) {
  final elapsed = (today - start + 1).clamp(1, days);
  return ((604 * elapsed) / days).ceil().clamp(1, 604);
}

/// ختمتي: خطة ختم بعدد أيام، وورد يومي يتحسب تلقائيا.
class KhatmaScreen extends StatelessWidget {
  const KhatmaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final days = st.counter('kh_days');
    final page = st.counter('kh_page');
    final today = dayNumber(DateTime.now());
    const green = Color(0xFF059669);

    void setPage(int p) {
      final v = p.clamp(0, 604);
      if (v > page) st.bump('khp', v - page);
      st.setCounter('kh_page', v);
      if (days > 0 && v >= khatmaTarget(days: days, start: st.counter('kh_start'), today: today)) {
        if (st.complete('kh_${todayKey()}', stars: 3)) Haptics.success();
      }
      if (v >= 604) {
        st.setCounter('khatmat', st.counter('khatmat') + 1);
        st.setCounter('kh_days', 0);
        st.setCounter('kh_page', 0);
        st.addStars(50);
        showReward(context, stars: 50, title: 'ختمت القرآن، تقبل الله منك');
      }
    }

    return ChildShell(
      theme: SceneTheme.quran,
      child: Column(children: [
        const KidBar(title: 'ختمتي'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            if (days == 0) ...[
              Text('اختر مدة الختمة', textAlign: TextAlign.center, style: RT.display(22, color: Colors.white)),
              const SizedBox(height: 6),
              Text('القراءة من مصحفك، والتطبيق يحسب لك ورد كل يوم', textAlign: TextAlign.center, style: RT.body(15, color: RC.onDarkSoft)),
              const SizedBox(height: 14),
              for (final d in const [30, 60, 90, 120])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PrimaryButton(
                    label: '$d يوما، تقريبا ${(604 / d).ceil()} صفحة يوميا',
                    color: green,
                    onTap: () {
                      st.setCounter('kh_days', d);
                      st.setCounter('kh_start', today);
                      st.setCounter('kh_page', 0);
                    },
                  ),
                ),
              if (st.counter('khatmat') > 0)
                Text('ختماتك: ${st.counter('khatmat')}', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
            ] else ...[
              Builder(builder: (_) {
                final target = khatmaTarget(days: days, start: st.counter('kh_start'), today: today);
                final left = (target - page).clamp(0, 604);
                return TvFrame(
                  body: green,
                  screen: const Color(0xFF062E24),
                  child: Column(children: [
                    Text('ختمة $days يوما', style: RT.display(16, color: const Color(0xFFFFE48A))),
                    const SizedBox(height: 6),
                    Text('$page', style: RT.display(48, color: Colors.white)),
                    Text('صفحة من 604', style: RT.body(15, color: RC.onDarkSoft, weight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    CandyProgress(value: page / 604, color: const Color(0xFF34D399)),
                    const SizedBox(height: 10),
                    Text(left == 0 ? 'أنهيت ورد اليوم، بارك الله فيك' : 'باقي لك اليوم $left صفحة حتى صفحة $target',
                        textAlign: TextAlign.center, style: RT.display(17, color: Colors.white, weight: FontWeight.w700)),
                  ]),
                );
              }),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: PrimaryButton(label: 'صفحة', icon: Icons.add_rounded, color: green, onTap: () => setPage(page + 1))),
                const SizedBox(width: 8),
                Expanded(child: PrimaryButton(label: 'وجه', icon: Icons.add_rounded, color: const Color(0xFF0EA5E9), onTap: () => setPage(page + 2))),
                const SizedBox(width: 8),
                Expanded(child: PrimaryButton(label: 'حزب', icon: Icons.add_rounded, color: const Color(0xFF8B5CF6), onTap: () => setPage(page + 10))),
              ]),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'قرأت ورد اليوم كاملا',
                icon: Icons.check_circle_rounded,
                color: const Color(0xFFF59E0B),
                onTap: () => setPage(khatmaTarget(days: days, start: st.counter('kh_start'), today: today)),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: () => setPage(page - 1), child: const Text('تراجع صفحة')),
              TextButton(onPressed: () => st.setCounter('kh_days', 0), child: const Text('ابدأ خطة جديدة')),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// تقرير آخر 7 أيام: أعمدة لكل مقياس وأفضل يوم.
class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    const names = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    int at(DateTime d, String k) => st.counter('dq_${todayKey(d)}_$k');
    int habitsAt(DateTime d) => [for (final h in kHabits) if (st.counter(HabitsScreen.hk(d, h.$1)) > 0) h].length;
    final metrics = <(String, String, Color, List<int>)>[
      ('دقائق التركيز', 'د', const Color(0xFF0EA5E9), [for (final d in days) at(d, 'focus')]),
      ('العادات المنجزة', '', const Color(0xFF10B981), [for (final d in days) habitsAt(d)]),
      ('صفحات الختمة', 'ص', const Color(0xFF059669), [for (final d in days) at(d, 'khp')]),
      ('مراحل ومراجعات', '', const Color(0xFFFF9F1C), [for (final d in days) at(d, 'grow') + at(d, 'correct')]),
    ];
    final focus = metrics[0].$4;
    var best = 0;
    for (var i = 1; i < 7; i++) {
      if (focus[i] > focus[best]) best = i;
    }
    return ChildShell(
      theme: SceneTheme.workshop,
      child: Column(children: [
        const KidBar(title: 'تقريري الأسبوعي'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (focus[best] > 0)
              Text('أقوى يوم تركيز: ${focus[best]} دقيقة', textAlign: TextAlign.center, style: RT.display(18, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 8),
            for (final m in metrics)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: m.$3.withValues(alpha: 0.6), width: 2),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(child: Text(m.$1, style: RT.display(16, color: Colors.white))),
                    Text('المجموع ${m.$4.fold(0, (a, b) => a + b)}', style: RT.body(14, color: RC.onDarkSoft, weight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 130,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                            Text(m.$4[i] == 0 ? '' : '${m.$4[i]}', style: const TextStyle(fontSize: 11, color: Colors.white70)),
                            const SizedBox(height: 2),
                            Container(
                              width: 18,
                              height: 4 + 70 * (m.$4[i] / (m.$4.reduce((a, b) => a > b ? a : b).clamp(1, 1 << 30))),
                              decoration: BoxDecoration(color: m.$4[i] == 0 ? Colors.white12 : m.$3, borderRadius: BorderRadius.circular(6)),
                            ),
                            const SizedBox(height: 4),
                            Text(names[days[i].weekday - 1], style: const TextStyle(fontSize: 12, color: Colors.white)),
                          ]),
                        ),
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

/// ذكر في المسبحة: النص والعدد المستهدف.
typedef Dhikr = (String, int);

/// أذكار دبر الصلاة كما في صحيح مسلم: 33 تسبيحة و33 تحميدة و33 تكبيرة، وتمام المئة التهليل.
const kAfterPrayer = <Dhikr>[
  ('سبحان الله', 33),
  ('الحمد لله', 33),
  ('الله أكبر', 33),
  ('لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير', 1),
];

const kFreeDhikr = <Dhikr>[
  ('أستغفر الله', 100),
  ('سبحان الله وبحمده', 100),
  ('لا إله إلا الله', 100),
  ('اللهم صل وسلم على نبينا محمد', 100),
  ('لا حول ولا قوة إلا بالله', 100),
];

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({super.key});
  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen> {
  List<Dhikr> _set = kAfterPrayer;
  int _i = 0;
  int _n = 0;
  bool _done = false;

  void _choose(List<Dhikr> set) => setState(() {
        _set = set;
        _i = 0;
        _n = 0;
        _done = false;
      });

  void _tap() {
    if (_done) return;
    final st = AppScope.read(context);
    st.bump('tasbeeh');
    Haptics.tap();
    setState(() {
      _n++;
      if (_n >= _set[_i].$2) {
        if (_i + 1 < _set.length) {
          _i++;
          _n = 0;
          Haptics.success();
        } else {
          _done = true;
          Haptics.celebrate();
          if (st.complete('tasbeeh_${todayKey()}_${identityHashCode(_set)}', stars: 2)) {
            showReward(context, stars: 2, title: 'تقبل الله ذكرك');
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final d = _set[_i];
    const violet = Color(0xFF7C3AED);
    return ChildShell(
      theme: SceneTheme.islamic,
      child: Column(children: [
        const KidBar(title: 'المسبحة'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
              ChoiceChip(label: const Text('بعد الصلاة'), selected: identical(_set, kAfterPrayer), onSelected: (_) => _choose(kAfterPrayer)),
              for (final f in kFreeDhikr)
                ChoiceChip(label: Text(f.$1), selected: _set.length == 1 && _set.first == f, onSelected: (_) => _choose([f])),
            ]),
            const SizedBox(height: 14),
            Semantics(
              button: true,
              label: 'سبح',
              child: GestureDetector(
                onTap: _tap,
                child: TvFrame(
                  body: violet,
                  screen: const Color(0xFF1E1038),
                  child: SizedBox(
                    height: 230,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(_done ? 'أتممت الأذكار' : d.$1, textAlign: TextAlign.center, style: RT.display(d.$1.length > 30 ? 17 : 24, color: Colors.white)),
                      const SizedBox(height: 12),
                      Text(_done ? '✓' : '$_n / ${d.$2}', textDirection: TextDirection.ltr, style: RT.display(44, color: const Color(0xFFFFE48A))),
                      const SizedBox(height: 6),
                      if (!_done) Text('اضغط في أي مكان على الشاشة', style: RT.body(13, color: RC.onDarkSoft)),
                    ]),
                  ),
                ),
              ),
            ),
            if (_set.length > 1) ...[
              const SizedBox(height: 8),
              CandyProgress(value: _done ? 1 : (_i + _n / d.$2) / _set.length, color: violet),
            ],
            const SizedBox(height: 10),
            PrimaryButton(label: 'من جديد', icon: Icons.replay_rounded, color: const Color(0xFF6366F1), onTap: () => _choose(_set)),
            const SizedBox(height: 12),
            Text('ذكرت اليوم ${st.todayCount('tasbeeh')} مرة، ومجموعك ${st.counter('total_tasbeeh')}',
                textAlign: TextAlign.center, style: RT.body(15, color: RC.onDark, weight: FontWeight.w600)),
            if (identical(_set, kAfterPrayer))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('أذكار دبر الصلاة كما في صحيح مسلم', textAlign: TextAlign.center, style: RT.body(13, color: RC.onDarkSoft)),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// متابعة الصلوات الخمس: صليت، أو في أول وقتها، مع السنن الرواتب.
class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  static const names = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];
  static String pk(DateTime d, int i) => 'dq_${todayKey(d)}_pr_$i';

  static int doneToday(AppState st) => [for (var i = 0; i < 5; i++) if (st.counter(pk(DateTime.now(), i)) > 0) i].length;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    const dayNames = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
    const teal = Color(0xFF0D9488);
    void mark(int i, int v) {
      final k = pk(now, i);
      final old = st.counter(k);
      st.setCounter(k, old == v ? 0 : v);
      if (old == 0 && v > 0) {
        st.addStars(1);
        st.setCounter('total_prayer', st.counter('total_prayer') + 1);
        Haptics.tap();
      }
    }

    final rw = 'dq_${todayKey(now)}_rw';
    return ChildShell(
      theme: SceneTheme.islamic,
      child: Column(children: [
        const KidBar(title: 'صلاتي'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('صليت اليوم ${doneToday(st)} من 5', textAlign: TextAlign.center, style: RT.display(20, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 8),
            CandyProgress(value: doneToday(st) / 5, color: teal),
            const SizedBox(height: 12),
            for (var i = 0; i < 5; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: st.counter(pk(now, i)) > 0 ? teal : Colors.white24, width: 2),
                ),
                child: Row(children: [
                  Expanded(child: Text(names[i], style: RT.display(19, color: Colors.white))),
                  ChoiceChip(label: const Text('صليت'), selected: st.counter(pk(now, i)) == 1, onSelected: (_) => mark(i, 1)),
                  const SizedBox(width: 6),
                  ChoiceChip(label: const Text('أول الوقت'), selected: st.counter(pk(now, i)) == 2, onSelected: (_) => mark(i, 2)),
                ]),
              ),
            SwitchListTile(
              value: st.counter(rw) > 0,
              onChanged: (v) => st.setCounter(rw, v ? 1 : 0),
              title: Text('صليت السنن الرواتب اليوم', style: RT.display(17, color: Colors.white)),
              subtitle: Text('ثنتا عشرة ركعة: أربع قبل الظهر وركعتان بعدها، وركعتان بعد المغرب، وركعتان بعد العشاء، وركعتان قبل الفجر',
                  style: RT.body(13, color: RC.onDarkSoft)),
            ),
            const SizedBox(height: 10),
            Text('آخر 7 أيام', style: RT.display(16, color: Colors.white)),
            const SizedBox(height: 6),
            Row(children: [
              for (final d in days)
                Expanded(
                  child: Column(children: [
                    for (var i = 0; i < 5; i++)
                      Container(
                        margin: const EdgeInsets.all(2),
                        height: 16,
                        decoration: BoxDecoration(
                          color: switch (st.counter(pk(d, i))) { 2 => const Color(0xFF34D399), 1 => teal, _ => Colors.white12 },
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(dayNames[d.weekday - 1], style: const TextStyle(fontSize: 12, color: Colors.white)),
                  ]),
                ),
            ]),
            const SizedBox(height: 10),
            Text('قال النبي ﷺ: «من صلى اثنتي عشرة ركعة في يوم وليلة بني له بهن بيت في الجنة». رواه مسلم.',
                textAlign: TextAlign.center, style: RT.body(14, color: RC.onDarkSoft, weight: FontWeight.w600)),
          ]),
        ),
      ]),
    );
  }
}
