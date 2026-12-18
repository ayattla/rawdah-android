import 'dart:math';

import 'package:flutter/material.dart';

import 'package:rawdah/core/content/content.dart';
import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/quizzes/presentation/quizzes_screen.dart';

/// معلم: الاسم، المكان، معلومة قصيرة، أيقونة. بلا صور لذوات الأرواح.
typedef Landmark = (String, String, String, IconData);

const kAtlas = <(String, Color, List<Landmark>)>[
  ('الحرمان والسيرة', Color(0xFF059669), [
    ('المسجد الحرام', 'مكة المكرمة', 'فيه الكعبة المشرفة قبلة المسلمين، وبئر زمزم.', Icons.mosque_rounded),
    ('غار حراء', 'جبل النور بمكة', 'كان النبي ﷺ يتعبد فيه، ونزل عليه فيه أول الوحي.', Icons.terrain_rounded),
    ('غار ثور', 'جنوب مكة', 'اختبأ فيه النبي ﷺ وأبو بكر رضي الله عنه في طريق الهجرة.', Icons.landscape_rounded),
    ('جبل عرفات', 'شرق مكة', 'يقف فيه الحجاج يوم التاسع من ذي الحجة، والحج عرفة.', Icons.filter_hdr_rounded),
    ('منى', 'بين مكة ومزدلفة', 'يبيت فيها الحجاج ويرمون الجمرات أيام التشريق.', Icons.holiday_village_rounded),
    ('المسجد النبوي', 'المدينة المنورة', 'بناه النبي ﷺ بعد الهجرة، وفيه الروضة الشريفة.', Icons.mosque_rounded),
    ('مسجد قباء', 'جنوب المدينة', 'أول مسجد بني في الإسلام، بناه النبي ﷺ عند وصوله المدينة.', Icons.account_balance_rounded),
    ('جبل أحد', 'شمال المدينة', 'وقعت عنده غزوة أحد سنة 3 للهجرة.', Icons.terrain_rounded),
    ('المسجد الأقصى', 'القدس', 'أولى القبلتين وثالث المساجد التي تشد إليها الرحال.', Icons.mosque_rounded),
  ]),
  ('معالم بلادي', Color(0xFF0EA5E9), [
    ('الدرعية', 'شمال غرب الرياض', 'عاصمة الدولة السعودية الأولى، وفيها حي الطريف التاريخي.', Icons.fort_rounded),
    ('الحجر', 'محافظة العلا', 'أول موقع سعودي يسجل في قائمة اليونسكو للتراث العالمي.', Icons.museum_rounded),
    ('جبل طويق', 'وسط نجد', 'سلسلة جبال طويلة تمتد مئات الكيلومترات في قلب الجزيرة.', Icons.filter_hdr_rounded),
    ('الربع الخالي', 'جنوب الجزيرة العربية', 'من أكبر الصحاري الرملية المتصلة في العالم.', Icons.wb_sunny_rounded),
    ('واحة الأحساء', 'المنطقة الشرقية', 'من أكبر واحات النخيل في العالم، ومسجلة في التراث العالمي.', Icons.park_rounded),
    ('جزر فرسان', 'البحر الأحمر قرب جازان', 'أرخبيل جزر فيه شعاب مرجانية وطيور مهاجرة.', Icons.sailing_rounded),
    ('مرتفعات السودة', 'منطقة عسير', 'من أعلى قمم المملكة، وجوها معتدل أغلب السنة.', Icons.cloud_rounded),
    ('قصر المصمك', 'الرياض', 'قلعة طينية تاريخية ارتبطت بتوحيد المملكة.', Icons.castle_rounded),
  ]),
  ('حضارة المسلمين', Color(0xFF8B5CF6), [
    ('الجامع الأزهر', 'القاهرة', 'من أقدم الجامعات في العالم، عمره أكثر من ألف سنة.', Icons.school_rounded),
    ('جامع القرويين', 'فاس بالمغرب', 'أسسته فاطمة الفهرية، ويعد من أقدم الجامعات القائمة.', Icons.menu_book_rounded),
    ('الجامع الأموي', 'دمشق', 'بني في عهد الوليد بن عبدالملك، ومن أشهر مساجد التاريخ.', Icons.mosque_rounded),
    ('قصر الحمراء', 'غرناطة بالأندلس', 'قصر بناه المسلمون، مشهور بنقوشه وحدائقه.', Icons.castle_rounded),
    ('مسجد قرطبة', 'قرطبة بالأندلس', 'مشهور بأقواسه المزدوجة الحمراء والبيضاء.', Icons.account_balance_rounded),
    ('قبة الصخرة', 'القدس', 'قبة ذهبية في ساحات المسجد الأقصى.', Icons.brightness_7_rounded),
    ('بيت الحكمة', 'بغداد', 'مركز علم وترجمة اشتهر في العصر العباسي.', Icons.local_library_rounded),
    ('جامع السلطان أحمد', 'إسطنبول', 'يسمى المسجد الأزرق لكثرة البلاط الأزرق في داخله.', Icons.mosque_rounded),
  ]),
];

String atlasId(int l) => 'atlas_$l';

List<Question> atlasQuiz(int level) {
  final ls = kAtlas[level].$3;
  return [
    for (var i = 0; i < ls.length; i++)
      () {
        final r = Random(level * 50 + i);
        final others = {for (final g in kAtlas) for (final x in g.$3) if (x.$2 != ls[i].$2) x.$2}.toList()..shuffle(r);
        final opts = [ls[i].$2, others[0], others[1]]..shuffle(r);
        return Question('at_${level}_$i', 1, 'وين يقع «${ls[i].$1}»؟', opts, opts.indexOf(ls[i].$2), '${ls[i].$1}: ${ls[i].$3}');
      }(),
  ];
}

class AtlasScreen extends StatelessWidget {
  const AtlasScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).current!;
    return ChildShell(
      theme: SceneTheme.learn,
      child: Column(children: [
        const KidBar(title: 'أطلس المعالم'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('سافر بين معالم الإسلام وبلادك، واختبر نفسك', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 12),
            for (var l = 0; l < kAtlas.length; l++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BigTile(
                  title: kAtlas[l].$1,
                  subtitle: '${kAtlas[l].$3.length} معالم، ثم اختبار',
                  icon: kAtlas[l].$3.first.$4,
                  color: kAtlas[l].$2,
                  done: c.completed.contains(atlasId(l)),
                  onTap: () => Navigator.of(context).push(ChannelRoute<void>(builder: (_) => AtlasCardsScreen(level: l))),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class AtlasCardsScreen extends StatefulWidget {
  final int level;
  const AtlasCardsScreen({super.key, required this.level});
  @override
  State<AtlasCardsScreen> createState() => _AtlasCardsScreenState();
}

class _AtlasCardsScreenState extends State<AtlasCardsScreen> {
  int _i = 0;

  Future<void> _quiz() async {
    final l = widget.level;
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (ctx) => QuizRunner(
        title: 'اختبار ${kAtlas[l].$1}',
        questions: atlasQuiz(l),
        onFinish: (right) async {
          final st = AppScope.read(ctx);
          final n = kAtlas[l].$3.length;
          if (right >= (n * 0.75).ceil()) {
            final first = st.complete(atlasId(l), stars: 6);
            st.bump('learn');
            await showReward(ctx, stars: first ? 6 : 0, title: 'أحسنت، $right من $n');
          } else {
            await showReward(ctx, stars: 0, title: '$right من $n، راجع البطاقات وحاول مرة ثانية');
          }
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final g = kAtlas[widget.level];
    final m = g.$3[_i];
    final last = _i + 1 == g.$3.length;
    return ChildShell(
      theme: SceneTheme.learn,
      child: Column(children: [
        KidBar(title: g.$1),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(18), children: [
            CandyProgress(value: (_i + 1) / g.$3.length, color: g.$2),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, a) => SlideTransition(position: Tween(begin: const Offset(-0.15, 0), end: Offset.zero).animate(a), child: FadeTransition(opacity: a, child: child)),
              child: TvFrame(
                key: ValueKey(_i),
                body: g.$2,
                child: Column(children: [
                  MiniTv(icon: m.$4, color: g.$2, size: 70, seed: _i),
                  const SizedBox(height: 10),
                  Text(m.$1, textAlign: TextAlign.center, style: RT.display(26, color: Colors.white)),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.place_rounded, color: Color(0xFFFFE48A), size: 18),
                    const SizedBox(width: 4),
                    Flexible(child: Text(m.$2, textAlign: TextAlign.center, style: RT.display(15, color: const Color(0xFFFFE48A)))),
                  ]),
                  const SizedBox(height: 10),
                  Text(m.$3, textAlign: TextAlign.center, style: RT.display(18, color: Colors.white, weight: FontWeight.w700)),
                ]),
              ),
            ),
            TextButton.icon(onPressed: () => Voice.instance.say('${m.$1}، في ${m.$2}. ${m.$3}'), icon: const Icon(Icons.volume_up_rounded), label: const Text('اسمعها')),
            Row(children: [
              Expanded(child: PrimaryButton(label: 'السابق', color: const Color(0xFF6366F1), onTap: _i == 0 ? null : () => setState(() => _i--))),
              const SizedBox(width: 10),
              Expanded(child: PrimaryButton(label: last ? 'ابدأ الاختبار' : 'التالي', color: g.$2, onTap: last ? _quiz : () => setState(() => _i++))),
            ]),
          ]),
        ),
      ]),
    );
  }
}
