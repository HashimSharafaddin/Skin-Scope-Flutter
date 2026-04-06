import 'package:skin_scope/domain/models/history.dart';

class HistoryListResponse {
  List<HistoryModel>? historyList;

  HistoryListResponse({this.historyList});

  factory HistoryListResponse.fromJson(Map<String, dynamic> json,) {
    return HistoryListResponse(
        historyList: json['uploadsHistoryList'] == null ? null :
        List.from(json['uploadsHistoryList']).map((item) => HistoryModel?.fromJson(item)).toList());
  }
}
