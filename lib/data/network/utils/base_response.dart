import 'package:skin_scope/data/network/utils/result.dart';

class BaseResponse<T> {
  Status status;
  T? myData;
  Result result;

  BaseResponse({required this.status, this.myData, required this.result});
}

enum Status { Loading, Completed, Error }
