import 'package:skin_scope/data/network/utils/serializable.dart';

class Result implements Serializable {
  String ErrMsg;
  int ErrNo;

  Result({required this.ErrMsg, required this.ErrNo});

  factory Result.fromJson(Map<String, dynamic> json) {
    final errNo = json["ErrNo"];
    final int errNoInt = errNo is int ? errNo : (int.tryParse(errNo?.toString() ?? '') ?? -1);
    return Result(
      ErrMsg: json["ErrMsg"]?.toString() ?? '',
      ErrNo: errNoInt,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        "ErrMsg": this.ErrMsg,
        "ErrNo": this.ErrNo,
      };
}
