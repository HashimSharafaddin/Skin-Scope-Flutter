import 'dart:io';

import 'package:dio/dio.dart';
import 'package:skin_scope/config/constants.dart';
import 'package:skin_scope/domain/models/article_model.dart';
import 'package:skin_scope/domain/models/processing_result.dart';
import 'package:skin_scope/domain/request/main_request.dart';
import 'package:skin_scope/domain/response/history_list_response.dart';

import '../../data/network/utils/api_callBack.dart';
import '../../data/network/utils/base_response.dart';
import '../../data/network/utils/end_points.dart';
import '../../data/network/utils/request_manager.dart';
import '../../data/network/utils/request_body.dart';
import '../../data/network/utils/result.dart';
import '../response/login_response.dart';

class AppRepository {

  RequestManager requestManager;

  AppRepository({required this.requestManager});

  /// Third-party news APIs may return 429/502/503 HTML; Dio would throw and spam [LogInterceptor].
  /// We accept HTTP statuses < 600 and treat non-2xx / invalid JSON as an empty list.
  static Dio _newsDio(String baseUrl) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 600,
      ),
    );
  }



  Future<void> registerUser(AppRequestBody<MainRequest> request, {ApiCallBack<LoginResponse>? callBack}) async {
    try {
      BaseResponse res = await requestManager.POST(EndPoints.register, request);
      if (res.status == Status.Completed) {
        var apiResponse1 = LoginResponse.fromJson(res.myData);
        callBack?.onSuccess(apiResponse1);
      }
      else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    }
    on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }



  Future<void> checkLogin(AppRequestBody<MainRequest> request, {ApiCallBack<LoginResponse>? callBack}) async {
    try {
      BaseResponse res = await requestManager.POST(EndPoints.checkLogin, request);
      if (res.status == Status.Completed) {
        var apiResponse1 = LoginResponse.fromJson(res.myData);
        callBack?.onSuccess(apiResponse1);
      }
      else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    }
    on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }


  Future<void> uploadProfileImage(File file, String fileName, {ApiCallBack<LoginResponse>? callBack}) async {
    try {
      final headers = <String, dynamic>{};
      final res = await requestManager.uploadProfileImage(EndPoints.uploadProfileImage, file, fileName, headers);
      if (res.status == Status.Completed) {
        final raw = res.myData;
        if (raw is! Map<String, dynamic>) {
          callBack?.onError(Result(ErrMsg: 'Invalid response', ErrNo: -1));
          return;
        }
        final apiResponse = LoginResponse.fromJson(raw);
        callBack?.onSuccess(apiResponse);
      } else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    } on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }

  Future<void> editUserInfo(AppRequestBody<MainRequest> request, {ApiCallBack<LoginResponse>? callBack}) async {
    try {
      BaseResponse res = await requestManager.POST(EndPoints.editUserData, request);
      if (res.status == Status.Completed) {
        var apiResponse1 = LoginResponse.fromJson(res.myData);
        callBack?.onSuccess(apiResponse1);
      }
      else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    }
    on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }



  Future<void> uploadImage(File file, String fileName,  String userId, {ApiCallBack<ProcessingResultModel>? callBack}) async {
    try {
      Map<String, dynamic> headers = {};
      BaseResponse res = await requestManager.uploadImage(EndPoints.processImage, file, fileName, userId, headers);
      if (res.status == Status.Completed) {
        var apiResponse1 = ProcessingResultModel.fromJson(res.myData);

        callBack?.onSuccess(apiResponse1);
      }
      else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    } on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }



  Future<void> getUploadsHistoryList(AppRequestBody<MainRequest> request, {ApiCallBack<HistoryListResponse>? callBack}) async {
    try {
      BaseResponse res = await requestManager.POST(EndPoints.getUploadsHistoryList, request);
      if (res.status == Status.Completed) {
        var apiResponse1 = HistoryListResponse.fromJson(res.myData);
        callBack?.onSuccess(apiResponse1);
      } else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    } on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }




  Future<void> deleteHistoryItem(AppRequestBody<MainRequest> request, {ApiCallBack<String>? callBack}) async {
    try {
      BaseResponse res = await requestManager.POST(EndPoints.deleteHistoryItem, request);
      if (res.status == Status.Completed) {
        var apiResponse1 =  res.result;
        callBack?.onSuccess(apiResponse1.ErrMsg);
      } else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    } on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }

  Future<void> setReportRating(AppRequestBody<MainRequest> request, {ApiCallBack<String>? callBack}) async {
    try {
      BaseResponse res = await requestManager.POST(EndPoints.setReportRating, request);
      if (res.status == Status.Completed) {
        callBack?.onSuccess('');
      } else if (res.status == Status.Error) {
        callBack?.onError(res.result);
      }
    } on Exception catch (e) {
      callBack?.onError(Result(ErrMsg: e.toString(), ErrNo: 77));
    }
  }



  /// Fetch skincare articles from GNews.
  ///
  /// NOTE: This intentionally does NOT use the app's existing `RequestManager`,
  /// because GNews has a different response format than our backend.
  Future<List<ArticleModel>> fetchSkinCareArticlesFromGNews({
    String? query = 'skincare tips',
    String? lang = 'en',
  }) async {
    try {
      final dio = _newsDio('https://gnews.io/api/v4/');

      final response = await dio.get<Map<String, dynamic>>(
        'search',
        queryParameters: {
          'q': query,
          'lang': lang,
          'apikey': AppConstants.articlesApiKey,
          'max': 10,
        },
      );

      final code = response.statusCode ?? 0;
      if (code < 200 || code >= 300) return <ArticleModel>[];

      final data = response.data;
      if (data is! Map<String, dynamic>) return <ArticleModel>[];

      final articlesRaw = data['articles'];
      if (articlesRaw is! List) return <ArticleModel>[];

      return articlesRaw
          .whereType<Map<String, dynamic>>()
          .map((a) => ArticleModel.fromJson(a))
          .toList();
    } on DioException {
      return <ArticleModel>[];
    } catch (_) {
      return <ArticleModel>[];
    }
  }


  /// Fetch Arabic skin-related articles from NewsAPI.org (/v2/everything).
  ///
  /// Example response shape (per NewsAPI): status/totalResults/articles[] where each
  /// article has: source{id,name}, author, title, description, url, urlToImage,
  /// publishedAt, content.
  Future<List<ArticleModel>> fetchArticlesFromNewsApi({
    required String query,
    int pageSize = 10,
  }) async {
    try {
      final dio = _newsDio('https://newsapi.org/v2/');

      final response = await dio.get<Map<String, dynamic>>(
        'everything',
        queryParameters: {
          'q': query,
          'apiKey': 'b54bb61d6f2a4417be6c7680178bd051',
          'pageSize': pageSize,
        },
      );

      final code = response.statusCode ?? 0;
      if (code < 200 || code >= 300) return <ArticleModel>[];

      final data = response.data;
      if (data is! Map<String, dynamic>) return <ArticleModel>[];

      final articlesRaw = data['articles'];
      if (articlesRaw is! List) return <ArticleModel>[];

      return articlesRaw
          .whereType<Map<String, dynamic>>()
          .map((a) => ArticleModel.fromJson(a))
          .toList();
    } on DioException {
      return <ArticleModel>[];
    } catch (_) {
      return <ArticleModel>[];
    }
  }


  /// Fetch Arabic skin-related articles from NewsData.io (/api/1/latest).
  ///
  /// Typical response shape: status/totalResults/results[]/nextPage.
  Future<List<ArticleModel>> fetchArticlesFromNewsData({
    required String queryInTitle,
    String language = 'ar',
  }) async {
    try {
      final dio = _newsDio('https://newsdata.io/api/1/');

      final response = await dio.get<Map<String, dynamic>>(
        'latest',
        queryParameters: {
          'apikey': 'pub_1cd091bd84e04d68b3ac0671a9f9ea30',
          'qInTitle': queryInTitle,
          'language': language,
        },
      );

      final code = response.statusCode ?? 0;
      if (code < 200 || code >= 300) return <ArticleModel>[];

      final data = response.data;
      if (data is! Map<String, dynamic>) return <ArticleModel>[];

      final resultsRaw = data['results'];
      if (resultsRaw is! List) return <ArticleModel>[];

      return resultsRaw
          .whereType<Map<String, dynamic>>()
          .map((a) => ArticleModel.fromJson(a))
          .toList();
    } on DioException {
      return <ArticleModel>[];
    } catch (_) {
      return <ArticleModel>[];
    }
  }



}