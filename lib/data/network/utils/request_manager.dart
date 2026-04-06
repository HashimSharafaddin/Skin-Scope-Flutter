import 'package:skin_scope/data/network/utils/request_body.dart';
import 'package:skin_scope/data/network/utils/result.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import 'package:dio/dio.dart';
import 'package:dio/dio.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../config/constants.dart';

import 'dart:io';

import '../../../config/strings.dart';
import '../client/dio_client.dart';
import 'base_response.dart';

class RequestManager {
  Api api;

  RequestManager._init(this.api);
  static RequestManager? instance;

  factory RequestManager({required Api api}) {
    instance = RequestManager._init(api);
    return instance!; // Return singleton instance
  }

  Future<BaseResponse> POST(String endPoint, AppRequestBody<dynamic> requestObj) async {
    BaseResponse object = BaseResponse(status: Status.Loading, result: Result(ErrMsg: '', ErrNo: 555));

    try {
      var response = await api.dio.post(
        endPoint,
        data: requestObj.toJson(),
        options: Options(contentType: Headers.jsonContentType),
      );

      if (response.statusCode == 200) {
        var response2 = response.data as Map<String, dynamic>?;
        if (response2 == null) {
          object = BaseResponse(status: Status.Error, result: Result(ErrMsg: 'Invalid response', ErrNo: -1));
          return object;
        }
        var receivedData = response2['Data'];

        if (response2['Result'] != null) {
          var r = Result.fromJson(Map<String, dynamic>.from(response2['Result'] as Map));

          if (r.ErrNo == 0) {
            object = BaseResponse(status: Status.Completed, myData: receivedData, result: r);
          }

          else { // ErrNo != 0
            object = BaseResponse(
              status: Status.Error,
              result: Result(
                  ErrMsg: ErrorMessages.getErrorMessage(r.ErrMsg, r.ErrNo).toString(),
                  ErrNo: r.ErrNo));
          }
        }
        else {
          object = BaseResponse(status: Status.Error, result: Result(ErrMsg: ErrorMessages.getErrorMessage('', 105).toString(), ErrNo: 105));
        }

      }
      else {
        if (response.statusCode == 401) {
          deleteExistUser();
        }
        object = BaseResponse(status: Status.Error, result: Result(ErrMsg: response.statusMessage.toString(), ErrNo: response.statusCode ?? -1));
      }
    }

    on DioException catch (e) {
      var result = _mapDioException(e);
      object = BaseResponse(status: Status.Error, myData: null, result: result);
    }

    return object;
  }


  Future<BaseResponse> uploadImage(
      String endPoint,
      File imageFile,
      String fileName,
      String userID,
      Map<String, dynamic> headersData) async {

    headersData['Content-Type'] = 'multipart/form-data';
    final token = await getAuthToken();
    if (token != null && token.isNotEmpty) {
      headersData['Authorization'] = 'Bearer $token';
    }
    BaseResponse object = BaseResponse(status: Status.Loading, result: Result(ErrMsg: '', ErrNo: 555));

    try {
      final lngID = await getLangId();
      final fileStream = imageFile.openRead();
      final length = await imageFile.length();

      final fileMultipart = MultipartFile.fromStream(() => fileStream, length, filename: fileName);

      FormData formData = FormData.fromMap({'image': fileMultipart, 'languageID' : lngID});




      var dio =  api.dio;

      var response = await dio.post(endPoint, data: formData, options: Options(
          contentType: "multipart/form-data",
          headers: headersData));

      if (response.statusCode == 200) {
        var response2 = response.data as Map<String, dynamic>?;
        if (response2 == null) {
          object = BaseResponse(status: Status.Error, result: Result(ErrMsg: 'Invalid response', ErrNo: -1));
          return object;
        }
        var resultMap = response2['Result'];
        if (resultMap != null && (resultMap is Map) && (resultMap['ErrNo'] == 0 || resultMap['ErrNo'] == '0')) {
          object = BaseResponse(
              status: Status.Completed,
              myData: response2['Data'],
              result: Result.fromJson(Map<String, dynamic>.from(resultMap as Map)));
        } else {
          var r = Result.fromJson(Map<String, dynamic>.from((response2['Result'] ?? {}) as Map));
          object = BaseResponse(
              status: Status.Error,
              myData: null,
              result: Result(ErrMsg: ErrorMessages.getErrorMessage(r.ErrMsg, r.ErrNo), ErrNo: r.ErrNo));
        }
      } else {
        if (response.statusCode == 401) deleteExistUser();
        object = BaseResponse(
            status: Status.Error,
            myData: null,
            result: Result(
                ErrMsg: ErrorMessages.getErrorMessage(response.statusMessage.toString(), response.statusCode!).toString(),
                ErrNo: response.statusCode!)
            );
      }
    }


    on DioException catch (e) {
      var result = _mapDioException(e);
      object = BaseResponse(status: Status.Error, myData: null, result: result);
    }

    return object;
  }

  /// Profile photo upload: multipart field `image` only (no `languageID`).
  Future<BaseResponse> uploadProfileImage(
    String endPoint,
    File imageFile,
    String fileName,
    Map<String, dynamic> headersData,
  ) async {
    headersData['Content-Type'] = 'multipart/form-data';
    final token = await getAuthToken();
    if (token != null && token.isNotEmpty) {
      headersData['Authorization'] = 'Bearer $token';
    }
    BaseResponse object = BaseResponse(status: Status.Loading, result: Result(ErrMsg: '', ErrNo: 555));

    try {
      final fileStream = imageFile.openRead();
      final length = await imageFile.length();
      final fileMultipart = MultipartFile.fromStream(() => fileStream, length, filename: fileName);
      final formData = FormData.fromMap({'image': fileMultipart});
      final dio = api.dio;
      final response = await dio.post(
        endPoint,
        data: formData,
        options: Options(contentType: 'multipart/form-data', headers: headersData),
      );

      if (response.statusCode == 200) {
        final response2 = response.data as Map<String, dynamic>?;
        if (response2 == null) {
          object = BaseResponse(status: Status.Error, result: Result(ErrMsg: 'Invalid response', ErrNo: -1));
          return object;
        }
        final resultMap = response2['Result'];
        if (resultMap != null && (resultMap is Map) && (resultMap['ErrNo'] == 0 || resultMap['ErrNo'] == '0')) {
          object = BaseResponse(
            status: Status.Completed,
            myData: response2['Data'],
            result: Result.fromJson(Map<String, dynamic>.from(resultMap as Map)),
          );
        } else {
          final r = Result.fromJson(Map<String, dynamic>.from((response2['Result'] ?? {}) as Map));
          object = BaseResponse(
            status: Status.Error,
            myData: null,
            result: Result(ErrMsg: ErrorMessages.getErrorMessage(r.ErrMsg, r.ErrNo), ErrNo: r.ErrNo),
          );
        }
      } else {
        if (response.statusCode == 401) deleteExistUser();
        object = BaseResponse(
          status: Status.Error,
          myData: null,
          result: Result(
            ErrMsg: ErrorMessages.getErrorMessage(
              response.statusMessage.toString(),
              response.statusCode!,
            ).toString(),
            ErrNo: response.statusCode!,
          ),
        );
      }
    } on DioException catch (e) {
      final result = _mapDioException(e);
      object = BaseResponse(status: Status.Error, myData: null, result: result);
    }

    return object;
  }

  Result _mapDioException(DioException e) {
    final errMessage = e.message ?? 'Unknown error';
    var errNo = e.response != null ? e.response!.statusCode : ErrorNumbers.errorOccured.value;


    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Result(ErrMsg: ErrorMessages.getErrorMessage(errMessage, ErrorNumbers.timeOut.value).toString(), ErrNo: ErrorNumbers.timeOut.value);


      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 500;
        final statusMessage = e.response?.statusMessage ?? 'Server responded with an error.';
        if (statusCode == 401) deleteExistUser();
        return Result(ErrMsg: ErrorMessages.getErrorMessage(statusMessage, statusCode), ErrNo: statusCode);



      case DioExceptionType.unknown:
      case DioExceptionType.connectionError:
        if (e.error is SocketException) {
          final msg = (e.error as SocketException).message.toLowerCase();

          if (msg.contains('failed host lookup')) {
            // Device is offline
            return Result(
              ErrMsg: ErrorMessages.getErrorMessage(errMessage, ErrorNumbers.noInternetConnection.value),
              ErrNo: ErrorNumbers.noInternetConnection.value,
            );
          }

          else if (msg.contains('connection refused') || msg.contains('timed out')) {
            // Server unreachable
            return Result(
              ErrMsg: ErrorMessages.getErrorMessage(errMessage, ErrorNumbers.failedToConnect.value),
              ErrNo: ErrorNumbers.failedToConnect.value,
            );
          }

          else {
            return Result(
              ErrMsg: ErrorMessages.getErrorMessage(errMessage, ErrorNumbers.failedToConnect.value),
              ErrNo: ErrorNumbers.failedToConnect.value,
            );
          }
        }
        else {
          return Result(
            ErrMsg: ErrorMessages.getErrorMessage(errMessage, ErrorNumbers.failedToConnect.value),
            ErrNo: ErrorNumbers.failedToConnect.value,
          );
        }

      default:
        return Result(ErrMsg: ErrorMessages.getErrorMessage(errMessage, ErrorNumbers.errorOccured.value).toString(), ErrNo:  ErrorNumbers.errorOccured.value);
    }



  }




}

////////////////////////////////////////////////////////////////////////////////////////////////////

class ErrorMessages {
  static String getErrorMessage(String errorMsg, int errorNo) {
    switch (errorNo) {
      case 1: return Strings.noData.tr();
      case 10: return Strings.invalidCredentials.tr();
      case 105: return 'Error occurred';
      case 522: return 'Time out';
      case 14: return 'No internet connection';
      case 401: return 'Session expired. Please log in again.';
      case 7000: return errorMsg.isNotEmpty ? errorMsg : 'Field required';
      default: return errorMsg.isNotEmpty ? errorMsg : 'Something went wrong';
    }
  }
}


enum ErrorNumbers {
  noDataFound(1),
  noInternetConnection(14),
  noNetworkConnection(15),
  failedToConnect(3),
  timeOut(522),
  unAuthorized(401),
  notFoundService(404),
  errorOccured(105),
  serverError(7);

  final int value;
  const ErrorNumbers(this.value);
}