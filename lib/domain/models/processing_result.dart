
class SkinDetectionItem {
  final String? className;
  final String? label;
  final double? confidence;
  final int? index;
  final List<dynamic>? bbox;
  final String? model;

  SkinDetectionItem({
    this.className,
    this.label,
    this.confidence,
    this.index,
    this.bbox,
    this.model,
  });

  factory SkinDetectionItem.fromJson(Map<String, dynamic> json) {
    return SkinDetectionItem(
      className: json['class_name']?.toString(),
      label: json['label']?.toString(),
      confidence: (json['confidence'] is num) ? (json['confidence'] as num).toDouble() : null,
      index: json['index'] is int ? json['index'] as int : int.tryParse('${json['index']}'),
      bbox: json['bbox'] is List ? List<dynamic>.from(json['bbox'] as List) : null,
      model: json['model']?.toString(),
    );
  }
}

class ProcessingResultModel {

  String? status;
  String? processed_image_url;
  String? statusReport;
  List<SkinDetectionItem>? detections;
  String? historyId;
  double? existingRating;


  ProcessingResultModel({
    this.status,
    this.processed_image_url,
    this.statusReport,
    this.detections,
    this.historyId,
    this.existingRating,
  });


  factory ProcessingResultModel.fromJson(Map<String, dynamic> json,) {
    List<SkinDetectionItem>? dets;
    final raw = json['detections'];
    if (raw is List) {
      dets = raw.whereType<Map>().map((e) => SkinDetectionItem.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return ProcessingResultModel(
      status: json['status']?.toString() ?? '',
      processed_image_url: json['processed_image_url']?.toString() ?? '',
      statusReport: json['statusReport']?.toString() ?? '',
      detections: dets,
      historyId: json['historyId']?.toString(),
      existingRating: _parseRating(json['rating'] ?? json['existingRating']),
    );
  }

}

double? _parseRating(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}
