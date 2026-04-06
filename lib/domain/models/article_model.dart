
class ArticleModel {

  String? title;
  String? body;
  String? imgUrl;

  // GNews fields (optional)
  String? id;
  String? description;
  String? content;
  String? url;
  DateTime? publishedAt;
  String? sourceId;
  String? sourceName;
  String? sourceUrl;

  // Which provider this item came from (optional)
  String? provider;

  


  ArticleModel({
    this.title,
    this.body,
    this.imgUrl,
    this.id,
    this.description,
    this.content,
    this.url,
    this.publishedAt,
    this.sourceId,
    this.sourceName,
    this.sourceUrl,
    this.provider,
  });


  factory ArticleModel.fromJson(Map<String, dynamic> json,) {

    // Supported formats (single unified model):
    // - Legacy assets: { title, body, imgUrl }
    // - GNews: { id, title, description, content, url, image, publishedAt, source: { id, name, url } }
    // - NewsAPI: { source:{id,name}, author, title, description, url, urlToImage, publishedAt, content }
    // - NewsData.io: { title, description, link, image_url, pubDate, source_id, source_url, ... }

    // NewsAPI detection (has urlToImage + source object)
    if (json.containsKey('urlToImage')) {
      final source = (json['source'] is Map<String, dynamic>)
          ? (json['source'] as Map<String, dynamic>)
          : <String, dynamic>{};

      final publishedAtStr = (json['publishedAt'] ?? '').toString();
      final publishedAt = publishedAtStr.isEmpty ? null : DateTime.tryParse(publishedAtStr);

      final title = _pickFirstString(json, const ['title', 'headline', 'name']);
      final descriptionRaw = _normalizeText(_pickFirstString(json, const [
        'description',
        'summary',
        'snippet',
        'excerpt',
        'short_description',
        'shortDescription',
      ]));
      final content = _normalizeText(_pickFirstString(json, const [
        'content',
        'body',
        'full_content',
        'fullText',
      ]));
      // Ensure `description` is populated even when provider only provides `content`.
      final description = descriptionRaw.isNotEmpty ? descriptionRaw : content;
      final image = _pickFirstString(json, const ['urlToImage', 'image', 'image_url', 'thumbnail', 'thumb']);
      final url = _pickFirstString(json, const ['url', 'link']);
      final body = _pickBodyText(description: description, content: content);

      return ArticleModel(
        provider: 'newsapi',
        title: title,
        description: description,
        content: content,
        url: url,
        imgUrl: image,
        publishedAt: publishedAt,
        sourceId: (source['id'] ?? '').toString(),
        sourceName: (source['name'] ?? '').toString(),
        body: body,
      );
    }

    // NewsData.io detection (uses link/pubDate/image_url or source_id)
    if (json.containsKey('link') || json.containsKey('pubDate') || json.containsKey('image_url') || json.containsKey('source_id')) {
      final publishedAtStr = (json['pubDate'] ?? '').toString();
      final publishedAtTz = (json['pubDateTZ'] ?? '').toString();
      final publishedAt = _parseDate(publishedAtStr, tz: publishedAtTz);

      final title = _pickFirstString(json, const ['title', 'name']);
      final descriptionRaw = _normalizeText(_pickFirstString(json, const [
        'description',
        'summary',
        'snippet',
        'excerpt',
        'short_description',
        'shortDescription',
      ]));
      // NewsData sometimes uses different keys depending on plan/endpoint.
      final content = _normalizeText(
        _pickFirstString(json, const ['content', 'full_description', 'fullContent', 'summary', 'body']),
      );
      // Ensure `description` is populated even when provider only provides `content`.
      final description = descriptionRaw.isNotEmpty ? descriptionRaw : content;
      final image = _pickFirstString(json, const ['image_url', 'image', 'urlToImage', 'thumbnail', 'thumb']);
      final url = _pickFirstString(json, const ['link', 'url']);
      final body = _pickBodyText(description: description, content: content);

      return ArticleModel(
        provider: 'newsdata',
        id: (json['article_id'] ?? '').toString(),
        title: title,
        description: description,
        content: content,
        url: url,
        imgUrl: image,
        publishedAt: publishedAt,
        sourceId: (json['source_id'] ?? '').toString(),
        sourceName: (json['source_name'] ?? json['source_id'] ?? '').toString(),
        sourceUrl: (json['source_url'] ?? '').toString(),
        body: body,
      );
    }

    // GNews detection (uses image + source object + publishedAt)
    if (json.containsKey('image') || (json.containsKey('source') && json.containsKey('publishedAt'))) {
      final source = (json['source'] is Map<String, dynamic>)
          ? (json['source'] as Map<String, dynamic>)
          : <String, dynamic>{};

      final publishedAtStr = (json['publishedAt'] ?? '').toString();
      DateTime? publishedAt;
      if (publishedAtStr.isNotEmpty) {
        publishedAt = DateTime.tryParse(publishedAtStr);
      }

      final title = _pickFirstString(json, const ['title', 'headline', 'name']);
      final descriptionRaw = _normalizeText(_pickFirstString(json, const [
        'description',
        'summary',
        'snippet',
        'excerpt',
        'short_description',
        'shortDescription',
      ]));
      final content = _normalizeText(_pickFirstString(json, const ['content', 'body', 'full_content', 'fullText']));
      // Ensure `description` is populated even when provider only provides `content`.
      final description = descriptionRaw.isNotEmpty ? descriptionRaw : content;
      final image = _pickFirstString(json, const ['image', 'urlToImage', 'image_url', 'thumbnail', 'thumb']);
      final url = _pickFirstString(json, const ['url', 'link']);
      final body = _pickBodyText(description: description, content: content);

      return ArticleModel(
        provider: 'gnews',
        id: (json['id'] ?? '').toString(),
        title: title,
        description: description,
        content: content,
        url: url,
        imgUrl: image,
        publishedAt: publishedAt,
        sourceId: (source['id'] ?? '').toString(),
        sourceName: (source['name'] ?? '').toString(),
        sourceUrl: (source['url'] ?? '').toString(),
        body: body,
      );
    }

    // Legacy asset structure
    return ArticleModel(
      provider: 'assets',
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      imgUrl: (json['imgUrl'] ?? '').toString(),
    );
  }

  /// Pick the best display text for details screens.
  /// - Prefer description if present (usually clean + concise)
  /// - Otherwise use content (after cleaning)
  static String _pickBodyText({required String description, required String content}) {
    final d = description.trim();
    if (d.isNotEmpty) return d;
    return content.trim();
  }

  /// Clean up common provider quirks (esp. NewsAPI content suffix "[+123 chars]")
  /// and normalize whitespace/null-like strings.
  static String _normalizeText(String raw) {
    var t = raw.trim();
    if (t.isEmpty) return '';
    if (t.toLowerCase() == 'null') return '';

    // Paid-plan placeholders (NewsData.io)
    if (RegExp(r'^ONLY AVAILABLE IN (PAID|FREE|PROFESSIONAL|CORPORATE).+PLANS$', caseSensitive: false).hasMatch(t)) {
      return '';
    }
    if (t.toUpperCase() == 'ONLY AVAILABLE IN PAID PLANS') return '';

    // Remove NewsAPI-style tail: "... [+123 chars]"
    t = t.replaceAll(RegExp(r'\s*\[\+\d+\s+chars\]\s*$'), '');

    // Collapse excessive whitespace
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t;
  }

  /// Pull a string value from a map by trying multiple possible keys.
  ///
  /// Handles the common cases where providers use different field names, or when
  /// the value itself is nested (e.g. {image: {url: "..."} } or arrays).
  static String _pickFirstString(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      if (!json.containsKey(k)) continue;
      final v = json[k];
      final s = _valueToString(v).trim();
      if (s.isNotEmpty) return s;
    }
    return '';
  }

  static String _valueToString(dynamic v) {
    if (v == null) return '';
    if (v is String) return v;
    if (v is num || v is bool) return v.toString();

    if (v is List) {
      for (final item in v) {
        final s = _valueToString(item).trim();
        if (s.isNotEmpty) return s;
      }
      return '';
    }

    if (v is Map) {
      // Common nested patterns: { url: "..." } / { link: "..." } / { value: "..." }
      for (final key in const ['url', 'link', 'value']) {
        if (v.containsKey(key)) {
          return _valueToString(v[key]);
        }
      }
      return '';
    }

    return '';
  }

  static DateTime? _parseDate(String raw, {String? tz}) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    // NewsAPI/GNews already provide ISO8601 ("2025-12-08T07:22:47Z")
    final direct = DateTime.tryParse(s);
    if (direct != null) return direct;

    // NewsData.io commonly: "2025-12-19 08:17:00" with pubDateTZ: "UTC"
    // Convert to ISO-ish: "2025-12-19T08:17:00Z" for UTC.
    final tzNorm = (tz ?? '').trim().toUpperCase();
    final isoLike = s.contains(' ') ? s.replaceFirst(' ', 'T') : s;
    if (tzNorm == 'UTC' && !isoLike.endsWith('Z')) {
      return DateTime.tryParse('${isoLike}Z');
    }

    return DateTime.tryParse(isoLike);
  }

  /// Best-effort display text for list/details UI.
  /// Many providers leave `content` empty while providing a good `description`.
  String get displayBody {
    final d = (description ?? '').trim();
    if (d.isNotEmpty) return d;

    final b = (body ?? '').trim();
    if (b.isNotEmpty) return b;

    final c = (content ?? '').trim();
    if (c.isNotEmpty) return c;

    return '';
  }

  /// Stable tag for Hero transitions between list and details.
  String get heroTag {
    final u = (url ?? '').trim();
    if (u.isNotEmpty) return 'articleHero:$u';
    final i = (id ?? '').trim();
    if (i.isNotEmpty) return 'articleHero:$provider:$i';
    final t = (title ?? '').trim();
    final p = publishedAt?.toIso8601String() ?? '';
    return 'articleHero:$provider:$t:$p';
  }

}