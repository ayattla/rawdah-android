import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/remote_content.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/path/learning_path.dart';
import 'package:rawdah/features/adhkar/adhkar.dart';
import 'package:rawdah/features/family_day/family_day.dart';
import 'package:rawdah/features/gratitude/gratitude.dart';
import 'package:rawdah/features/grow/goals_screen.dart';
import 'package:rawdah/features/grow/grow_hub.dart';
import 'package:rawdah/features/grow/reminders_screen.dart';
import 'package:rawdah/features/grow/review.dart';
import 'package:rawdah/features/home/presentation/home_screen.dart';
import 'package:rawdah/features/season/season.dart';

/// مدخل الواجهة الرئيسية: يختار الشكل حسب إعداد المستخدم.
class HomeEntry extends StatelessWidget {
  const HomeEntry({super.key});
  @override
  Widget build(BuildContext context) {
    if (!LiveScene.inTest) RemoteContent.instance.refresh();
    return AppScope.of(context).homeStyle == 1 ? const LightHome() : const HomeMapScreen();
  }
}

const _ink = Color(0xFF12332A);
const _soft = Color(0xFF5E7A70);
const _bg = Color(0xFFF4F8F5);
const _line = Color(0xFFDCE8E1);

TextStyle _t(double size, {Color color = _ink, FontWeight weight = FontWeight.w800}) => RT.display(size, color: color, weight: weight);

/// واجهة النور: تصميم فاتح بهوية فانوسي، أربع صفحات وشريط تنقل سفلي.
class LightHome extends StatefulWidget {
  final int initialTab;
  const LightHome({super.key, this.initialTab = 0});
  @override
  State<LightHome> createState() => _LightHomeState();
}

class _LightHomeState extends State<LightHome> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current;
    if (c == null) return const Scaffold(body: SizedBox());
    final pages = [
      _HomeTab(onSeeAll: () => setState(() => _tab = 1)),
      const _SectionsTab(),
      const _GrowTab(),
      const _ProfileTab(),
    ];
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) st.leaveChild();
      },
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Brand.green, brightness: Brightness.light),
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
        ),
        child: Scaffold(
          backgroundColor: _bg,
          body: SafeArea(bottom: false, child: IndexedStack(index: _tab, children: pages)),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            backgroundColor: Colors.white,
            indicatorColor: Brand.mint,
            height: 72,
            onDestinationSelected: (i) {
              Haptics.tap();
              setState(() => _tab = i);
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded, color: Brand.green), label: 'الرئيسية'),
              NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded, color: Brand.green), label: 'الأقسام'),
              NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt_rounded, color: Brand.green), label: 'إنجازي'),
              NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded, color: Brand.green), label: 'ملفي'),
            ],
          ),
        ),
      ),
    );
  }
}

void _go(BuildContext context, String title) => HomeMapScreen.openByTitle(context, title);

void _push(BuildContext context, Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

class _Card extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color color;
  final EdgeInsetsGeometry padding;
  const _Card({required this.child, this.onTap, this.onLongPress, this.color = Colors.white, this.padding = const EdgeInsets.all(14)});
  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: color == Colors.white ? _line : Colors.transparent, width: 1.5)),
            child: child,
          ),
        ),
      );
}

class _IconDisc extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const _IconDisc(this.icon, this.color, [this.size = 48]);
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(size * 0.32)),
        child: Icon(icon, color: color, size: size * 0.54),
      );
}

class _PlaceCard extends StatelessWidget {
  final (String, String, IconData, Color) p;
  const _PlaceCard(this.p);
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final fav = isFav(st, p.$1);
    return _Card(
        onTap: () => _go(context, p.$1),
        onLongPress: () {
          Haptics.tap();
          st.setCounter('fav_${p.$1}', fav ? 0 : DateTime.now().millisecondsSinceEpoch ~/ 1000);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(fav ? 'شلناه من المفضلة' : 'أضفناه للمفضلة'), duration: const Duration(seconds: 1)));
        },
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _IconDisc(p.$3, p.$4),
            const Spacer(),
            if (fav) const Icon(Icons.favorite_rounded, color: Color(0xFFE11D48), size: 20),
          ]),
          const SizedBox(height: 10),
          Text(p.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(17)),
          const SizedBox(height: 2),
          Text(p.$2, maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(13, color: _soft, weight: FontWeight.w500)),
        ]),
      );
  }

  static bool isFav(AppState st, String title) => st.counter('fav_$title') > 0;
}

/// المفضلة: الأقسام المثبتة بضغطة مطولة، الأحدث أولا.
List<(String, String, IconData, Color)> _favorites(AppState st) {
  final all = [for (final ch in HomeMapScreen.channelsOf(st)) ...ch.$4];
  final f = [for (final p in all) if (_PlaceCard.isFav(st, p.$1)) p];
  f.sort((a, b) => st.counter('fav_${b.$1}').compareTo(st.counter('fav_${a.$1}')));
  return f;
}

class _Grid extends StatelessWidget {
  final List<(String, String, IconData, Color)> places;
  const _Grid(this.places);
  @override
  Widget build(BuildContext context) => Column(children: [
        for (var r = 0; r < (places.length + 1) ~/ 2; r++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: _PlaceCard(places[r * 2])),
                const SizedBox(width: 12),
                Expanded(child: r * 2 + 1 < places.length ? _PlaceCard(places[r * 2 + 1]) : const SizedBox()),
              ]),
            ),
          ),
      ]);
}

class _Title extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const _Title(this.text, {this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
        child: Row(children: [
          Expanded(child: Text(text, style: _t(20))),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!, style: _t(15, color: Brand.green))),
        ]),
      );
}

// ---------------------------------------------------------------- الرئيسية
class _HomeTab extends StatelessWidget {
  final VoidCallback onSeeAll;
  const _HomeTab({required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    final chs = HomeMapScreen.channelsOf(st);
    final all = [for (final ch in chs) ...ch.$4];
    final recent = HomeMapScreen.recentOf(st);
    final now = DateTime.now();
    final pick = all.isEmpty ? null : all[(now.year * 366 + now.month * 31 + now.day) % all.length];
    final hour = now.hour;
    final hello = hour < 12 ? 'صباح الخير' : (hour < 18 ? 'مساء الخير' : 'مساء النور');
    final fact = factOfDay(now);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      // لوحة الترحيب
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Brand.green, borderRadius: BorderRadius.circular(28)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(hello, style: _t(15, color: Brand.mint, weight: FontWeight.w600)),
                Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(28, color: Colors.white)),
              ]),
            ),
            Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(symbolIcon(c.symbol), color: Brand.green, size: 30),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            _Stat(Icons.star_rounded, '${c.stars}', 'نجمة'),
            const SizedBox(width: 8),
            _Stat(Icons.local_fire_department_rounded, '${c.streak}', 'يوم متتالي'),
            const SizedBox(width: 8),
            _Stat(Icons.trending_up_rounded, '${c.level}', 'المستوى'),
          ]),
        ]),
      ),
      if (pick != null) ...[
        const _Title('اقتراح اليوم'),
        _Card(
          color: const Color(0xFFFFF4D6),
          onTap: () => _go(context, pick.$1),
          child: Row(children: [
            _IconDisc(pick.$3, pick.$4, 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(pick.$1, style: _t(19)),
                Text(pick.$2, maxLines: 2, style: _t(14, color: _soft, weight: FontWeight.w500)),
              ]),
            ),
            const Icon(Icons.play_circle_fill_rounded, color: Brand.gold, size: 40),
          ]),
        ),
      ],
      const _Title('مهام اليوم'),
      const _Missions(),
      const SizedBox(height: 12),
      const PathNextCard(),
      if (HomeMapScreen.isOpen(st, 'تحدي العائلة')) ...[const SizedBox(height: 12), const FamilyDayCard()],
      if (HomeMapScreen.isOpen(st, 'رحلاتي')) ...[
        const SizedBox(height: 12),
        _Card(
          onTap: () => _go(context, 'رحلاتي'),
          child: Row(children: [
            const _IconDisc(Icons.route_rounded, Color(0xFF0EA5E9), 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('رحلاتي', style: _t(18)),
                Text('محطات تصل بك إلى الشهادة', style: _t(14, color: _soft, weight: FontWeight.w500)),
              ]),
            ),
            const Icon(Icons.chevron_left_rounded, color: _soft),
          ]),
        ),
      ],
      if (_favorites(st).isNotEmpty) ...[
        const _Title('مفضلتي'),
        _Grid(_favorites(st).take(4).toList()),
      ],
      if (recent.isNotEmpty) ...[
        const _Title('كمل من حيث وقفت'),
        _Grid(recent.take(2).toList()),
      ],
      _Title('الأقسام', action: 'عرض الكل', onAction: onSeeAll),
      Row(children: [
        for (var i = 0; i < chs.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _Card(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              onTap: () {
                _SectionsTab.selected = i;
                onSeeAll();
              },
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(chs[i].$2, color: chs[i].$3, size: 28),
                const SizedBox(height: 4),
                FittedBox(fit: BoxFit.scaleDown, child: Text(chs[i].$1, maxLines: 1, style: _t(13))),
              ]),
            ),
          ),
        ],
      ]),
      const _Title('فائدة اليوم'),
      _Card(
        color: Brand.mint,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.tips_and_updates_rounded, color: Brand.green, size: 28),
          const SizedBox(width: 10),
          Expanded(child: Text(fact.fact, style: _t(15, weight: FontWeight.w600))),
          IconButton(onPressed: () => Voice.instance.say(fact.fact), icon: const Icon(Icons.volume_up_rounded, color: Brand.green)),
        ]),
      ),
    ]);
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Stat(this.icon, this.value, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: Brand.deep, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, color: Brand.gold, size: 20),
              const SizedBox(width: 4),
              Text(value, style: _t(20, color: Colors.white)),
            ]),
            Text(label, style: _t(12, color: Brand.mint, weight: FontWeight.w500)),
          ]),
        ),
      );
}

// ---------------------------------------------------------------- الأقسام
class _SectionsTab extends StatefulWidget {
  const _SectionsTab();
  static int selected = 0;
  @override
  State<_SectionsTab> createState() => _SectionsTabState();
}

class _SectionsTabState extends State<_SectionsTab> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final chs = HomeMapScreen.channelsOf(st);
    if (chs.isEmpty) return Center(child: Text('كل الأقسام مقفلة من الإعدادات', style: _t(17, color: _soft)));
    final sel = _SectionsTab.selected.clamp(0, chs.length - 1);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 8), child: Text('الأقسام', style: _t(26))),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: TextField(
          onChanged: (v) => setState(() => _q = v.trim()),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'ابحث عن قسم: قرآن، ألغاز، علوم...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: _line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: _line)),
          ),
        ),
      ),
      if (_q.isNotEmpty)
        Expanded(
          child: Builder(builder: (context) {
            final hits = [
              for (final ch in chs)
                for (final p in ch.$4)
                  if (p.$1.contains(_q) || p.$2.contains(_q) || ch.$1.contains(_q)) p,
            ];
            if (hits.isEmpty) return Center(child: Text('ما لقينا قسم بهذا الاسم', style: _t(16, color: _soft)));
            return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [_Grid(hits)]);
          }),
        )
      else ...[
      SizedBox(
        height: 46,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 14), children: [
          for (var i = 0; i < chs.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                avatar: Icon(chs[i].$2, size: 18, color: i == sel ? Colors.white : chs[i].$3),
                label: Text(chs[i].$1, style: _t(15, color: i == sel ? Colors.white : _ink)),
                selected: i == sel,
                showCheckmark: false,
                selectedColor: Brand.green,
                backgroundColor: Colors.white,
                side: const BorderSide(color: _line),
                onSelected: (_) => setState(() => _SectionsTab.selected = i),
              ),
            ),
        ]),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
          _Grid(chs[sel].$4),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('اضغط مطولا على أي قسم لتضيفه للمفضلة', textAlign: TextAlign.center, style: _t(12, color: _soft, weight: FontWeight.w500)),
          ),
          if (chs[sel].$1 == 'أتعلم')
            _Card(
              onTap: () => _go(context, 'منصة الإنجاز'),
              color: Brand.mint,
              child: Row(children: [
                const Icon(Icons.bolt_rounded, color: Brand.green),
                const SizedBox(width: 8),
                Expanded(child: Text('أدوات التركيز والعادات في صفحة إنجازي', style: _t(14, weight: FontWeight.w600))),
              ]),
            ),
        ]),
      ),
      ],
    ]);
  }
}

// ---------------------------------------------------------------- إنجازي
class _GrowTab extends StatelessWidget {
  const _GrowTab();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    if (!HomeMapScreen.isOpen(st, 'منصة الإنجاز')) {
      return Center(child: Text('منصة الإنجاز مقفلة من الإعدادات', style: _t(17, color: _soft)));
    }
    final due = dueReview(c, DateTime.now()).length;
    final tools = <(String, String, IconData, Color, Widget)>[
      ('مؤقت التركيز', 'اليوم ${st.todayCount('focus')} دقيقة', Icons.timer_rounded, const Color(0xFF0EA5E9), const FocusScreen()),
      ('صلاتي', '${PrayerScreen.doneToday(st)} من 5 اليوم', Icons.mosque_rounded, const Color(0xFF0D9488), const PrayerScreen()),
      ('عاداتي', 'علم على ما أنجزته', Icons.checklist_rounded, const Color(0xFF10B981), const HabitsScreen()),
      ('أذكاري', 'الصباح والمساء والنوم', Icons.wb_twilight_rounded, const Color(0xFFF59E0B), const DailyAdhkarScreen()),
      ('نعمي اليوم', 'ثلاث نعم تشكر الله عليها', Icons.favorite_rounded, const Color(0xFF16A34A), const GratitudeScreen()),
      ('المسبحة', 'ذكرت اليوم ${st.todayCount('tasbeeh')}', Icons.touch_app_rounded, const Color(0xFF7C3AED), const TasbeehScreen()),
      ('ختمتي', st.counter('kh_days') == 0 ? 'ابدأ خطة ختم' : 'صفحة ${st.counter('kh_page')} من 604', Icons.auto_stories_rounded, const Color(0xFF059669), const KhatmaScreen()),
      ('أهدافي', 'حط هدفك وتابعه', Icons.flag_circle_rounded, const Color(0xFF14B8A6), const GoalsScreen()),
      ('تقريري الأسبوعي', 'آخر 7 أيام', Icons.bar_chart_rounded, const Color(0xFF6366F1), const WeeklyReportScreen()),
      ('تنبيهاتي', 'تذكير يومي', Icons.notifications_active_rounded, const Color(0xFFEA580C), const RemindersScreen()),
    ];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
      Text('إنجازي', style: _t(26)),
      const SizedBox(height: 12),
      _Card(
        color: Brand.green,
        onTap: () => _push(context, const GrowHubScreen()),
        child: Row(children: [
          const Icon(Icons.school_rounded, color: Colors.white, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('مسارات التعلم', style: _t(19, color: Colors.white)),
              Text(due == 0 ? 'اجتزت ${GrowHubScreen.doneStages(st)} مرحلة' : '$due بطاقات تنتظر المراجعة', style: _t(14, color: Brand.mint, weight: FontWeight.w500)),
            ]),
          ),
          const Icon(Icons.chevron_left_rounded, color: Colors.white),
        ]),
      ),
      const SizedBox(height: 14),
      for (var r = 0; r < (tools.length + 1) ~/ 2; r++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var k = 0; k < 2; k++) ...[
                if (k == 1) const SizedBox(width: 12),
                Expanded(
                  child: r * 2 + k < tools.length
                      ? Builder(builder: (context) {
                          final t = tools[r * 2 + k];
                          return _Card(
                            onTap: () => _push(context, t.$5),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                              _IconDisc(t.$3, t.$4),
                              const SizedBox(height: 10),
                              Text(t.$1, maxLines: 1, style: _t(17)),
                              Text(t.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(13, color: _soft, weight: FontWeight.w500)),
                            ]),
                          );
                        })
                      : const SizedBox(),
                ),
              ],
            ]),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------------- ملفي
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    Widget row(IconData icon, Color color, String title, String hint, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _Card(
            onTap: onTap,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              _IconDisc(icon, color, 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: _t(17)),
                  Text(hint, style: _t(13, color: _soft, weight: FontWeight.w500)),
                ]),
              ),
              const Icon(Icons.chevron_left_rounded, color: _soft),
            ]),
          ),
        );
    return ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 24), children: [
      Text('ملفي', style: _t(26)),
      const SizedBox(height: 12),
      _Card(
        child: Column(children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(color: Brand.mint, shape: BoxShape.circle),
            child: Icon(symbolIcon(c.symbol), color: Brand.green, size: 46),
          ),
          const SizedBox(height: 8),
          Text(c.name, style: _t(24)),
          Text('${kAgeBandNames[c.ageBand]} • ${levelTitle(c.level)}', style: _t(14, color: _soft, weight: FontWeight.w600)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (final s in [('${c.stars}', 'نجمة'), ('${c.level}', 'المستوى'), ('${c.streak}', 'يوم متتالي')])
              Column(children: [Text(s.$1, style: _t(22, color: Brand.green)), Text(s.$2, style: _t(13, color: _soft, weight: FontWeight.w500))]),
          ]),
        ]),
      ),
      const SizedBox(height: 14),
      if (HomeMapScreen.isOpen(st, 'أوسمتي')) row(Icons.military_tech_rounded, const Color(0xFFF59E0B), 'أوسمتي', 'برونزي وفضي وذهبي وماسي', () => _go(context, 'أوسمتي')),
      if (HomeMapScreen.isOpen(st, 'متجر فانوسي')) row(Icons.storefront_rounded, const Color(0xFFEA580C), 'المتجر', 'ألوان وألقاب بنجومك', () => _go(context, 'متجر فانوسي')),
      if (HomeMapScreen.isOpen(st, 'كنز النجوم')) row(Icons.diamond_rounded, const Color(0xFF8B5CF6), 'مهامي ومكافآتي', 'مكافآت يومية وتحديات الأسبوع', () => _go(context, 'كنز النجوم')),
      if (HomeMapScreen.isOpen(st, 'موسم الشهر')) row(Icons.emoji_events_rounded, const Color(0xFFCA8A04), seasonName(DateTime.now()), 'ثلاثة أهداف شهرية وجائزة كبيرة', () => _go(context, 'موسم الشهر')),
      if (HomeMapScreen.isOpen(st, 'تقدمي')) row(Icons.insights_rounded, const Color(0xFF22C55E), 'تقدمي', 'نسبة إنجازك في كل مجال', () => _go(context, 'تقدمي')),
      row(Icons.workspace_premium_rounded, const Color(0xFF0EA5E9), 'بطاقة إنجازي', 'صورة تشاركها مع أهلك', () => _push(context, const AchievementCardScreen())),
      const _Title('شكل الواجهة'),
      _Card(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, icon: Icon(Icons.rocket_launch_rounded), label: Text('فضاء الأطفال')),
              ButtonSegment(value: 1, icon: Icon(Icons.wb_sunny_rounded), label: Text('واجهة النور')),
            ],
            selected: {st.homeStyle},
            onSelectionChanged: (v) => st.setHomeStyle(v.first),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      OutlinedButton.icon(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.swap_horiz_rounded),
        label: const Text('تبديل الشخص'),
      ),
    ]);
  }
}

/// مهام اليوم الثلاث بحلقات تقدم، وجائزة 10 نجوم عند الإتمام.
class _Missions extends StatelessWidget {
  const _Missions();
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final c = st.current!;
    c.rollDay();
    final claimed = c.completed.contains('missions_${todayKey()}');
    final items = [
      (Icons.check_rounded, '5 إجابات', (c.correctToday / 5).clamp(0.0, 1.0).toDouble()),
      (Icons.menu_book_rounded, 'درس أو قصة', c.learnToday >= 1 ? 1.0 : 0.0),
      (Icons.extension_rounded, 'لعبة', c.gamesToday >= 1 ? 1.0 : 0.0),
    ];
    return _Card(
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          for (final it in items)
            Column(children: [
              SizedBox(
                width: 62,
                height: 62,
                child: Stack(alignment: Alignment.center, children: [
                  SizedBox(
                    width: 62,
                    height: 62,
                    child: CircularProgressIndicator(value: it.$3, strokeWidth: 6, backgroundColor: _line, color: Brand.green, strokeCap: StrokeCap.round),
                  ),
                  Icon(it.$3 >= 1 ? Icons.check_rounded : it.$1, color: it.$3 >= 1 ? Brand.green : _soft, size: 28),
                ]),
              ),
              const SizedBox(height: 6),
              Text(it.$2, style: _t(13, weight: FontWeight.w600)),
            ]),
        ]),
        const SizedBox(height: 10),
        if (claimed)
          Text('أنجزت مهام اليوم، بارك الله فيك', style: _t(15, color: Brand.green))
        else if (st.missionsDone)
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Brand.gold, foregroundColor: _ink),
            onPressed: () {
              if (st.claimMissions()) showReward(context, stars: 10, title: 'أتممت مهام اليوم');
            },
            icon: const Icon(Icons.star_rounded),
            label: const Text('استلم 10 نجوم'),
          )
        else
          Text('أكمل الثلاث وخذ 10 نجوم', style: _t(14, color: _soft, weight: FontWeight.w500)),
      ]),
    );
  }
}
