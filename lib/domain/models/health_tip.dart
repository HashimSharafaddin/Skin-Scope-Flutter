/// One point inside a tip's [HealthTip.body] from [health_tips.json].
class HealthTipBodyItem {
  const HealthTipBodyItem({
    this.subTitle,
    this.description,
  });

  /// Section heading; may be null if this block is description-only.
  final String? subTitle;

  /// Paragraph text; may be null if this block is title-only.
  final String? description;

  bool get hasContent {
    final s = subTitle?.trim() ?? '';
    final d = description?.trim() ?? '';
    return s.isNotEmpty || d.isNotEmpty;
  }
}

/// How [HealthTip.image] should be loaded (see `image_source` in [health_tips.json]).
enum HealthTipImageSource {
  /// [HealthTip.image] is a path under the app assets (e.g. `assets/img/logo.png`).
  assets,

  /// [HealthTip.image] is an `http(s)://` URL.
  network,
}

/// One localized row from [health_tips.json] (`tips[].en` / `tips[].ar`).
class HealthTip {
  HealthTip({
    required this.id,
    required this.title,
    required this.body,
    required this.image,
    required this.imageSource,
  });

  final String id;
  final String title;

  /// Structured sections; each may use [HealthTipBodyItem.subTitle] and/or
  /// [HealthTipBodyItem.description] (either can be null).
  final List<HealthTipBodyItem> body;

  /// Asset path or full URL, per [imageSource].
  final String image;

  /// Declares whether [image] is a bundled asset path or a network URL.
  final HealthTipImageSource imageSource;

  String get heroImageTag => 'health_tip_image_$id';
}
