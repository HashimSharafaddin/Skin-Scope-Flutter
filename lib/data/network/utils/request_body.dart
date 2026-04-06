import '../utils/serializable.dart';

class AppRequestBody<T extends Serializable> {
  T value;
  AppRequestBody({required this.value});

  factory AppRequestBody.fromJson(Map<String, dynamic> json, Function(Map<String, dynamic>) create) {
    return AppRequestBody<T>(value: json["Value"]);
  }

  Map<String, dynamic> toJson() => {"Value": value.toJson()};
}
