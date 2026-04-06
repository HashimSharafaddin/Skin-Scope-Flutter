import 'package:skin_scope/data/network/utils/result.dart';


class ApiCallBack<T> {
  final void Function(T) onSuccess;
  final void Function(Result result) onError;

  ApiCallBack({required this.onSuccess, required this.onError});
}
