import 'package:dio/dio.dart';
import '../../../../config/constants.dart';
import '../../../../utils/shared_prefrences_helper.dart';

class Api {
  final Dio dio;
  Api._internal(this.dio);

  static Api? _instance;

  factory Api() {
    Dio dio = createDio();
    _instance = Api._internal(dio);
    return _instance!;
  }

  static Dio createDio() {
    var dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseURL,
        receiveTimeout: Duration(seconds: 12),
        connectTimeout: Duration(seconds: 60),
        sendTimeout: Duration(seconds: 60),
        receiveDataWhenStatusError: true,
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    // Bearer token for all requests (JSON POSTs). Multipart upload also sets
    // Authorization in RequestManager.uploadImage so headers are never dropped.
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getAuthToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));

    dio.interceptors.addAll({
      LogInterceptor(requestBody: true, responseBody: true, request: true),
    });

    return dio;
  }
}

