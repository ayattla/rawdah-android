import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// تنبيه يومي يختار المستخدم وقته. بلا أصوات موسيقية: صوت التنبيه الافتراضي للجهاز فقط.
class ReminderKind {
  final int id;
  final String title;
  final String body;
  final int defaultMinutes; // دقائق من منتصف الليل
  const ReminderKind(this.id, this.title, this.body, this.defaultMinutes);
}

const kReminders = <ReminderKind>[
  ReminderKind(1, 'أذكار الصباح', 'حان وقت أذكار الصباح، افتح المسبحة في فانوسي', 6 * 60 + 30),
  ReminderKind(2, 'جلسة تركيز', 'جلسة تركيز قصيرة الحين تقربك من هدفك', 16 * 60),
  ReminderKind(3, 'ورد الختمة', 'لا تنس ورد اليوم من ختمتك', 20 * 60),
  ReminderKind(4, 'أذكار المساء', 'حان وقت أذكار المساء', 17 * 60 + 30),
  ReminderKind(5, 'مراجعتي الذكية', 'عندك بطاقات تنتظر المراجعة', 21 * 60),
];

class Reminders {
  Reminders._();
  static final instance = Reminders._();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static bool get _supported => !Platform.environment.containsKey('FLUTTER_TEST') && (Platform.isAndroid || Platform.isIOS);

  Future<bool> _init() async {
    if (_ready) return true;
    if (!_supported) return false;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      ));
      _ready = true;
    } catch (_) {}
    return _ready;
  }

  /// الوقت المحفوظ بالدقائق، أو null إذا التنبيه مطفأ.
  Future<int?> minutesFor(ReminderKind k) async {
    final p = await SharedPreferences.getInstance();
    final v = p.getInt('rem_${k.id}');
    return (v == null || v < 0) ? null : v;
  }

  Future<bool> enable(ReminderKind k, int minutes) async {
    if (!await _init()) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      final ok = Platform.isIOS
          ? (await ios?.requestPermissions(alert: true, sound: true) ?? false)
          : (await android?.requestNotificationsPermission() ?? true);
      if (!ok) return false;
      final now = DateTime.now();
      var at = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        k.id,
        k.title,
        k.body,
        tz.TZDateTime.from(at.toUtc(), tz.UTC),
        const NotificationDetails(
          android: AndroidNotificationDetails('daily', 'التنبيهات اليومية', channelDescription: 'تذكير يومي بأدوات الإنجاز', importance: Importance.defaultImportance),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      final p = await SharedPreferences.getInstance();
      await p.setInt('rem_${k.id}', minutes);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> disable(ReminderKind k) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('rem_${k.id}', -1);
    if (await _init()) {
      try {
        await _plugin.cancel(k.id);
      } catch (_) {}
    }
  }
}
