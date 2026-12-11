import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rawdah/features/competition/data/online_service.dart';

/// محتوى إضافي من الخادم (content/packs): يظهر فقط إذا كان معتمدا approved=true.
/// يحفظ نسخة على الجهاز ويحدثها مرة في اليوم، والتطبيق يشتغل بدونه.
class RemoteContent {
  RemoteContent._();
  static final instance = RemoteContent._();

  List<String> talk = [];
  List<(String, String)> family = [];
  bool _busy = false;

  void _apply(Map<String, dynamic> j) {
    if (j['approved'] != true) {
      talk = [];
      family = [];
      return;
    }
    talk = [for (final e in (j['talk'] as List? ?? const [])) if (e is String && e.length <= 120) e];
    family = [
      for (final e in (j['family'] as List? ?? const []))
        if (e is Map && e['t'] is String && e['d'] is String) (e['t'] as String, e['d'] as String),
    ];
  }

  Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      final p = await SharedPreferences.getInstance();
      final cached = p.getString('remote_packs');
      if (cached != null) _apply(jsonDecode(cached) as Map<String, dynamic>);
      final last = p.getInt('remote_packs_at') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - last < 20 * 3600 * 1000) return;
      if (!await Online.instance.ensure()) return;
      final snap = await FirebaseFirestore.instance.collection('content').doc('packs').get();
      final data = snap.data() ?? <String, dynamic>{};
      _apply(data);
      await p.setString('remote_packs', jsonEncode({'approved': data['approved'] == true, 'talk': talk, 'family': [for (final f in family) {'t': f.$1, 'd': f.$2}]}));
      await p.setInt('remote_packs_at', now);
    } catch (_) {
      // بلا شبكة: نكمل بالمحتوى المحفوظ
    } finally {
      _busy = false;
    }
  }
}
