import 'dart:math';

import 'package:flutter/material.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/services/remote_content.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';

/// أسئلة السمرة: بطاقات حوار تتداولها العائلة في جلستها، بلا محادثة داخل التطبيق.
const kTalkDecks = <(String, IconData, Color, List<String>)>[
  ('نتعارف', Icons.cottage_rounded, Color(0xFF0EA5E9), [
    'وش أحلى موقف صار لك هالأسبوع؟',
    'لو تختار أكلة وحدة لعشاء العائلة الليلة، وش تختار؟',
    'وش الشي اللي تحب تسويه مع أبوك أو أمك؟',
    'مين أكثر شخص تعلمت منه شي هالشهر؟ ووش تعلمت؟',
    'وش الهواية اللي ودك تتعلمها؟',
    'لو عندك يوم إجازة كامل، كيف تقضيه؟',
    'وش أكثر مكان تحبه في البيت وليش؟',
    'وش أحلى هدية جتك؟',
    'وش الشي اللي يضحكك دايم؟',
    'لو تكتب كتاب، وش يكون عنوانه؟',
  ]),
  ('نفكر', Icons.lightbulb_rounded, Color(0xFF8B5CF6), [
    'لو تقدر تخترع شي يساعد الناس، وش يكون؟',
    'لو تزور مدينة إسلامية تاريخية، وين تروح وليش؟',
    'كيف نقدر نوفر الماء في بيتنا؟',
    'لو صرت معلم يوم واحد، وش تعلم الطلاب؟',
    'وش الفرق بين إنك تحفظ معلومة وإنك تفهمها؟',
    'لو تقدر تسأل عالم من علماء المسلمين سؤال، مين تختار ووش تسأله؟',
    'كيف تتخيل حياة الناس قبل الكهرباء؟',
    'وش أصعب شي تعلمته ونجحت فيه؟',
    'لو تخطط لرحلة عائلية، وش تحط في البرنامج؟',
    'وش الشي اللي تتمنى تتقنه بعد سنة؟',
  ]),
  ('قيمنا', Icons.favorite_rounded, Color(0xFF10B981), [
    'وش معنى الأمانة بكلماتك أنت؟',
    'متى آخر مرة ساعدت أحد بدون ما يطلب؟',
    'لو شفت صاحبك زعلان، وش تسوي؟',
    'وش النعمة اللي تحس إننا ننساها كثير؟',
    'كيف نقدر نبر والدينا اليوم بشي بسيط؟',
    'وش الصفة اللي تحبها في الشخص الجالس جنبك؟',
    'لو أحد غلط عليك واعتذر، كيف ترد؟',
    'وش الشي اللي تسويه لجيرانك عشان تفرحهم؟',
    'ليش نقول الحمد لله حتى لو صار شي ما نحبه؟',
    'وش العمل الصالح اللي نقدر نسويه كلنا هالأسبوع؟',
  ]),
  ('نضحك', Icons.celebration_rounded, Color(0xFFF59E0B), [
    'لو صار لك اسم ثاني يوم واحد، وش تختار؟',
    'قلد صوت أي شي في البيت والباقين يخمنون',
    'وش أغرب أكلة جربتها؟',
    'لو كانت الكراسي تتكلم، وش بتقول عنا؟',
    'قول جملة بدون ما تستخدم حرف الألف',
    'وش أطرف موقف صار لك في المدرسة أو الشغل؟',
    'لو كان عندك غرفة سرية في البيت، وش تحط فيها؟',
    'عد من 1 إلى 20 بأسرع ما تقدر بدون غلط',
    'وصف أكلتك المفضلة والباقين يخمنون وش هي',
    'لو تقدر تطير يوم واحد، وين تروح أول؟',
  ]),
];

class TalkCardsScreen extends StatefulWidget {
  const TalkCardsScreen({super.key});
  @override
  State<TalkCardsScreen> createState() => _TalkCardsScreenState();
}

/// المجموعات الثابتة ومعها مجموعة «جديد» إذا وصل محتوى معتمد من الخادم.
List<(String, IconData, Color, List<String>)> talkDecks() => [
      ...kTalkDecks,
      if (RemoteContent.instance.talk.isNotEmpty) ('جديد', Icons.fiber_new_rounded, const Color(0xFFEF4444), RemoteContent.instance.talk),
    ];

class _TalkCardsScreenState extends State<TalkCardsScreen> {
  final _r = Random();
  late final kTalkDecks = talkDecks();
  int _deck = 0;
  int _card = 0;
  int _drawn = 0;

  void _draw() {
    final n = kTalkDecks[_deck].$4.length;
    var k = _r.nextInt(n);
    if (k == _card && n > 1) k = (k + 1) % n;
    Haptics.tap();
    setState(() {
      _card = k;
      _drawn++;
    });
    if (_drawn == 5) {
      final st = AppScope.read(context);
      if (st.complete('talk_${todayKey()}', stars: 3)) showReward(context, stars: 3, title: 'جلسة حلوة، خمس أسئلة مع بعض');
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = kTalkDecks[_deck];
    final q = d.$4[_card];
    return ChildShell(
      theme: SceneTheme.stories,
      child: Column(children: [
        const KidBar(title: 'أسئلة السمرة'),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('اجتمعوا، واسحبوا بطاقة، وكل واحد يجاوب', textAlign: TextAlign.center, style: RT.display(17, color: const Color(0xFFFFE48A))),
            const SizedBox(height: 12),
            Row(children: [
              for (var i = 0; i < kTalkDecks.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Chunky(
                      color: i == _deck ? kTalkDecks[i].$3 : const Color(0xFF2A2A5C),
                      radius: 16,
                      depth: i == _deck ? 2 : 5,
                      semanticLabel: kTalkDecks[i].$1,
                      onTap: () => setState(() {
                        _deck = i;
                        _card = _r.nextInt(kTalkDecks[i].$4.length);
                      }),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(children: [
                          Icon(kTalkDecks[i].$2, color: Colors.white),
                          Text(kTalkDecks[i].$1, style: RT.display(14, color: Colors.white)),
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, a) => RotationTransition(turns: Tween(begin: 0.03, end: 0.0).animate(a), child: ScaleTransition(scale: a, child: child)),
              child: TvFrame(
                key: ValueKey('$_deck-$_card-$_drawn'),
                body: d.$3,
                child: SizedBox(
                  height: 220,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(d.$2, color: const Color(0xFFFFE48A), size: 34),
                    const SizedBox(height: 12),
                    Text(q, textAlign: TextAlign.center, style: RT.display(22, color: Colors.white)),
                  ]),
                ),
              ),
            ),
            TextButton.icon(onPressed: () => Voice.instance.say(q), icon: const Icon(Icons.volume_up_rounded), label: const Text('اسمع السؤال')),
            PrimaryButton(label: 'اسحب بطاقة', icon: Icons.style_rounded, color: d.$3, onTap: _draw),
            const SizedBox(height: 10),
            Text('سحبتوا $_drawn بطاقات في هالجلسة', textAlign: TextAlign.center, style: RT.body(14, color: RC.onDarkSoft, weight: FontWeight.w600)),
          ]),
        ),
      ]),
    );
  }
}
