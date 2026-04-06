import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../domain/models/health_tip.dart';

class HealthTipsLoader {
  HealthTipsLoader._();

  static List<HealthTipBodyItem> _parseBody(dynamic raw) {
    if (raw == null) return [];
    if (raw is String) {
      final t = raw.trim();
      if (t.isEmpty) return [];
      return [HealthTipBodyItem(subTitle: null, description: t)];
    }
    if (raw is! List) return [];
    final out = <HealthTipBodyItem>[];
    for (final e in raw) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      final item = HealthTipBodyItem(
        subTitle: _nullableString(m['sub_title']),
        description: _nullableString(m['description']),
      );
      if (item.hasContent) out.add(item);
    }
    return out;
  }

  static String? _nullableString(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static HealthTipImageSource _resolveImageSource(String image, dynamic rawSource) {
    final s = rawSource?.toString().trim().toLowerCase();
    if (s == 'assets') return HealthTipImageSource.assets;
    if (s == 'network') return HealthTipImageSource.network;
    final t = image.trim().toLowerCase();
    if (t.startsWith('http://') || t.startsWith('https://')) {
      return HealthTipImageSource.network;
    }
    return HealthTipImageSource.assets;
  }

  static Future<List<HealthTip>> loadAllForLanguage(String languageCode) async {
    final raw = await rootBundle.loadString('assets/data/health_tips.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final list = map['tips'];
    if (list is! List) return [];
    final lang = languageCode == 'ar' ? 'ar' : 'en';
    final out = <HealthTip>[];
    for (final e in list) {
      if (e is! Map) continue;
      final m = Map<String, dynamic>.from(e);
      final loc = m[lang];
      if (loc is! Map) continue;
      final lm = Map<String, dynamic>.from(loc);
      final id = m['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final imageStr = lm['image']?.toString() ?? '';
      out.add(
        HealthTip(
          id: id,
          title: lm['title']?.toString() ?? '',
          body: _parseBody(lm['body']),
          image: imageStr,
          imageSource: _resolveImageSource(imageStr, lm['image_source']),
        ),
      );
    }
    return out;
  }

  /// Picks [count] tips in random order (copies shuffled list).
  static List<HealthTip> pickRandom(List<HealthTip> all, int count, Random random) {
    if (all.isEmpty) return [];
    final copy = List<HealthTip>.from(all);
    copy.shuffle(random);
    if (copy.length <= count) return copy;
    return copy.sublist(0, count);
  }
}
