import 'dart:convert';

import 'package:flutter/material.dart';

import '../../config/colors.dart';
import '../../utils/common_themes.dart';

/// One block in about / privacy JSON: has a [title], optional [description]
/// directly under the title, and optional [items] with [sub_title] + [description].
class LegalSection {
  LegalSection({
    required this.title,
    this.description,
    this.items = const [],
  });

  final String title;
  final String? description;
  final List<LegalItem> items;

  factory LegalSection.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'];
    final items = <LegalItem>[];
    if (itemsRaw is List) {
      for (final x in itemsRaw) {
        if (x is Map<String, dynamic>) {
          items.add(LegalItem.fromJson(x));
        } else if (x is Map) {
          items.add(LegalItem.fromJson(Map<String, dynamic>.from(x)));
        }
      }
    }
    final desc = json['description'];
    return LegalSection(
      title: json['title']?.toString() ?? '',
      description: desc == null || desc.toString().isEmpty ? null : desc.toString(),
      items: items,
    );
  }
}

class LegalItem {
  LegalItem({
    this.subTitle,
    required this.description,
  });

  final String? subTitle;
  final String description;

  factory LegalItem.fromJson(Map<String, dynamic> json) {
    final st = json['sub_title'];
    final sub = st == null || st.toString().trim().isEmpty ? null : st.toString();
    return LegalItem(
      subTitle: sub,
      description: json['description']?.toString() ?? '',
    );
  }
}

List<LegalSection> parseLegalSections(String rawJson, {required String languageCode}) {
  final map = jsonDecode(rawJson) as Map<String, dynamic>;
  final key = languageCode == 'ar' ? 'ar' : 'en';
  final list = map[key];
  if (list is! List) return [];
  return list
      .map((e) {
        if (e is Map<String, dynamic>) return LegalSection.fromJson(e);
        if (e is Map) return LegalSection.fromJson(Map<String, dynamic>.from(e));
        return null;
      })
      .whereType<LegalSection>()
      .toList();
}


class LegalDocumentScrollView extends StatelessWidget {

  const LegalDocumentScrollView({super.key, required this.sections,});

  final List<LegalSection> sections;

  static TextStyle titleStyle(BuildContext context) => cairoBold.copyWith(fontSize: 18, height: 1.35, color: Colors.black87);

  static TextStyle subTitleStyle(BuildContext context) => cairoMedium.copyWith(fontSize: 15, height: 1.4, color: mainTextColor, fontWeight: FontWeight.w600);

  static TextStyle bodyStyle(BuildContext context) => cairoRegular.copyWith(fontSize: 15, height: 1.5, color: textColor2);

  @override
  Widget build(BuildContext context) {
    final ts = titleStyle(context);
    final sts = subTitleStyle(context);
    final bs = bodyStyle(context);

    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          for (var si = 0; si < sections.length; si++) ...[
            if (si > 0) const SizedBox(height: 20),
            Text(sections[si].title, style: ts),
            const SizedBox(height: 10),
            if (sections[si].description != null && sections[si].description!.isNotEmpty) ...[
              Text(sections[si].description!, style: bs),
              const SizedBox(height: 12),
            ],
            for (final item in sections[si].items) ...[
              if (item.subTitle != null && item.subTitle!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(item.subTitle!, style: sts),
                const SizedBox(height: 6),
              ],
              if (item.description.isNotEmpty) Text(item.description, style: bs),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}
