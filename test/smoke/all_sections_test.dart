import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rawdah/core/content/content.dart';
import 'package:rawdah/core/di/providers.dart';
import 'package:rawdah/features/learn/domain/letters.dart';
import 'package:rawdah/core/services/voice.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/core/storage/local_store.dart';
import 'package:rawdah/core/storage/parental_store.dart';
import 'package:rawdah/features/atlas/atlas.dart';
import 'package:rawdah/features/encyclopedia/encyclopedia.dart';
import 'package:rawdah/features/lab/home_lab.dart';
import 'package:rawdah/features/learn/presentation/letters_screens.dart';
import 'package:rawdah/features/names/names.dart';
import 'package:rawdah/features/stories/presentation/stories_screen.dart';
import 'package:rawdah/features/words/words.dart';
import 'package:rawdah/features/home/presentation/home_light.dart';
import 'package:rawdah/features/home/presentation/home_screen.dart';
import 'package:rawdah/features/path/learning_path.dart';
import 'package:rawdah/features/recitation/presentation/recitation_controller.dart';

import '../features/recitation/recitation_fakes.dart';

/// يفتح كل قسم في التطبيق بفئة صغيرة وفئة كبيرة ويتأكد أنه ما يطيح ولا يفيض.
Future<AppState> _state(int band) async {
  SharedPreferences.setMockInitialValues({});
  final st = AppState(parental: MemoryParentalStore(), local: MemoryLocalStore());
  await st.load();
  final c = st.addChild('اختبار', 'moon', band);
  c.stars = 50;
  st.enterChild(c.id);
  st.pauseClock();
  return st;
}

Future<void> _open(WidgetTester t, AppState st, Widget home) async {
  t.view.physicalSize = const Size(360 * 2, 740 * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [
      appStateProvider.overrideWithValue(st),
      ayahCacheProvider.overrideWithValue(FakeCache()),
      ayahPlayerFactoryProvider.overrideWithValue(() => FakePlayer(auto: false)),
    ],
    child: AppScope(
      state: st,
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: home,
      ),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  testWidgets('مراحل التعليم: زر الاختبار يفتح اختبار المرحلة والشهادة تعطي 20 نجمة مرة واحدة', (t) async {
    final st = await _state(1);
    for (final e in pathFor(1).first.$4) {
      st.current!.completed.add(e.$2);
    }
    await _open(t, st, const LearningPathScreen());
    t.view.physicalSize = const Size(360 * 2, 2000 * 2); // شاشة طويلة حتى تبنى كل عناصر السؤال
    await t.pump();
    await t.tap(find.text('ادخل اختبار المرحلة وخذ الشهادة'));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('اختبار مرحلة التأسيس'), findsOneWidget);
    expect(st.current!.completed, isNot(contains('kpath_stage_0')));
    // يحل الاختبار كاملا بإجابات صحيحة ويتأكد أن الشهادة تمنح
    final answers = {
      for (final l in kLetters) '«${l.char}»': l.name,
      for (final x in kStories) '«${x.title}»': x.moral,
      'سورة الفاتحة': '7',
    };
    for (var n = 0; n < 4; n++) {
      final key = answers.keys.firstWhere((k) => find.textContaining(k).evaluate().isNotEmpty);
      final opt = find.text(answers[key]!);
      await t.tap(opt);
      await t.pump(const Duration(milliseconds: 400));
      final next = find.text(n == 3 ? 'النتيجة' : 'التالي');
      await t.tap(next);
      await t.pump(const Duration(milliseconds: 400));
    }
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(st.current!.completed, contains('kpath_stage_0'));
    expect(st.current!.stars, greaterThanOrEqualTo(70)); // 20 للشهادة غير نجوم الإجابات
    expect(st.complete('kpath_stage_0', stars: 20), isFalse);
  });

  testWidgets('شهادة المرحلة تفتح للصغار والكبار بلا فيضان', (t) async {
    for (final band in [1, 4]) {
      final st = await _state(band);
      final errs = <String>[];
      final old = FlutterError.onError;
      FlutterError.onError = (d) => errs.add(d.toString());
      await _open(t, st, const StageCertScreen(stage: 3));
      FlutterError.onError = old;
      expect(errs, isEmpty);
      expect(find.text('مرحلة الريادة'), findsOneWidget);
    }
  });

  for (final (band, path) in [(1, kKidPath), (4, kLearningPath)]) {
    for (final step in [for (final g in path) ...g.$4]) {
      final screen = stepScreen(step.$2);
      if (screen == null) continue;
      testWidgets('خطوة «${step.$1}» تفتح درسها مباشرة للفئة $band', (t) async {
        final st = await _state(band);
        final errs = <String>[];
        final old = FlutterError.onError;
        FlutterError.onError = (d) => errs.add(d.toString());
        await _open(t, st, screen);
        FlutterError.onError = old;
        expect(errs, isEmpty);
      });
    }
  }

  // كل الدروس الداخلية على شاشة صغيرة: حروف وقصص ورفوف وتجارب
  final lessons = <(String, Widget)>[
    for (final f in kLetterFamilies)
      for (final l in f.letters) ('حرف ${l.name}', LetterLessonScreen(letter: l, family: f)),
    for (final x in kStories) ('قصة ${x.title}', StoryReader(story: x)),
    for (final h in kEncShelves) ('رف ${h.id}', EncShelfScreen(shelf: h)),
    for (var i = 0; i < kExperiments.length; i++) ('تجربة $i', ExperimentScreen(index: i)),
  ];
  for (final (name, screen) in lessons) {
    testWidgets('درس «$name» يفتح بلا فيضان', (t) async {
      final st = await _state(2);
      final errs = <String>[];
      final old = FlutterError.onError;
      FlutterError.onError = (d) => errs.add(d.toString().split('\n').take(2).join(' '));
      await _open(t, st, screen);
      FlutterError.onError = old;
      expect(errs, isEmpty);
    });
  }

  // كل بطاقة في كنوز الكلمات وأسماء الله الحسنى وأطلس المعالم
  final decks = <(String, int, Widget Function(int))>[
    ('كنوز الكلمات', kWordLevels.length, (l) => WordCardsScreen(level: l)),
    ('أسماء الله الحسنى', kNameLevels.length, (l) => NameCardsScreen(level: l)),
    ('أطلس المعالم', kAtlas.length, (l) => AtlasCardsScreen(level: l)),
  ];
  for (final (name, levels, build) in decks) {
    for (var l = 0; l < levels; l++) {
      testWidgets('بطاقات «$name» المستوى $l كلها بلا فيضان', (t) async {
        final st = await _state(2);
        final errs = <String>[];
        final old = FlutterError.onError;
        FlutterError.onError = (d) => errs.add(d.toString().split('\n').take(2).join(' '));
        await _open(t, st, build(l));
        var seen = 1;
        final next = find.byWidgetPredicate((w) => w is Text && (w.data == 'التالي' || w.data == 'التالية'));
        while (next.evaluate().isNotEmpty && seen < 40) {
          await t.tap(next, warnIfMissed: false);
          await t.pump(const Duration(milliseconds: 400));
          seen++;
        }
        FlutterError.onError = old;
        expect(errs, isEmpty);
        expect(seen, greaterThan(3));
        expect(find.text('ابدأ الاختبار'), findsOneWidget);
      });
    }
  }

  setUpAll(() {
    Voice.instance.enabled = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (_) async => null);
  });

  for (final band in [1, 4]) {
    for (final (title, builder) in HomeMapScreen.sectionBuilders) {
      testWidgets('يفتح «$title» للفئة $band', (t) async {
        final st = await _state(band);
        final errs = <String>[];
        final old = FlutterError.onError;
        FlutterError.onError = (d) => errs.add(d.toString());
        await _open(t, st, Builder(builder: builder));
        FlutterError.onError = old;
        expect(errs, isEmpty, reason: '$title\n${errs.join('\n')}');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
      });
    }
    testWidgets('الواجهتان للفئة $band', (t) async {
      final st = await _state(band);
      await _open(t, st, const HomeMapScreen());
      expect(t.takeException(), isNull);
      for (var tab = 0; tab < 4; tab++) {
        await _open(t, st, LightHome(initialTab: tab));
        expect(t.takeException(), isNull, reason: 'تبويب $tab');
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  }
}
