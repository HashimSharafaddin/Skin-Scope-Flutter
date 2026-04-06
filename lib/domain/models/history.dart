
class HistoryModel {

  String? id;
  String? reportText;
  String? reportTextEng;
  String? isHealthy;
  String? imagePath;
  String? date;
  String? time;
  double? rating;
  /// English model label from first detection, e.g. `Rosacea`.
  String? primaryDetectionLabel;

  HistoryModel({
    this.id,
    this.reportText,
    this.reportTextEng,
    this.isHealthy,
    this.imagePath,
    this.date,
    this.time,
    this.rating,
    this.primaryDetectionLabel,
  });


  factory HistoryModel.fromJson(Map<String, dynamic> json,) {

    return HistoryModel(
      id: json['id']?.toString(),
      reportText: json['reportText'],
      reportTextEng: json['reportTextEng'] ?? '',
      isHealthy:  json['isHealthy'] ?? '1',
      imagePath: json['imagePath'] ?? '',
      date: json['date'] ?? "",
      time: json['time'],
      rating: _parseHistoryRating(json['rating']),
      primaryDetectionLabel: _extractPrimaryLabel(json['reportDetections']),
    );
  }

}

double? _parseHistoryRating(dynamic v) {
  if (v == null || v == '') return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

String? _extractPrimaryLabel(dynamic reportDetections) {
  if (reportDetections is! List || reportDetections.isEmpty) return null;
  final first = reportDetections.first;
  if (first is! Map) return null;
  final m = Map<String, dynamic>.from(first);
  return m['label']?.toString() ?? m['class_name']?.toString();
}