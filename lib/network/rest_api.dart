import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/chat/views/widget/bottom_loader.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/util/preference_utils.dart';
import 'package:path/path.dart';
import 'app_exception.dart';

class DioHttpProvider {
  String baseUrl = 'https://api-dev2021.midesk.vn/';
  Dio? dio;
  String token = '';
  final _storage = const FlutterSecureStorage();
  final NavigationService navigationService = locator<NavigationService>();

  DioHttpProvider() {
    dio = Dio(BaseOptions(headers: {
      'Accept': 'application/json',
    }, baseUrl: baseUrl, connectTimeout: 5000, receiveTimeout: 3000));
    dio!.interceptors
        .add(InterceptorsWrapper(onRequest: (options, handler) async {
      token = (await _storage.read(key: 'token')) ?? '';
      if (!options.path.contains('http')) {
        options.path = '$baseUrl' + options.path;
      }
      options.headers['Authorization'] = 'Bearer $token';
      return handler.next(options);
    }, onError: (DioError error, handler) async {
      print("onError:: $error");
      return handler.next(error);
    }));
  }

  Future<dynamic> dioGetRequest(String url, String? token,
      {Map<String, dynamic>? params, Function(dynamic)? onError}) async {
    var responseJson;
    try {
      var res = await dio!.get(
        url,
        queryParameters: params,
      );
      if (res != null) {
        responseJson = _returnResponse(res);
      }
    } on DioError catch (e) {
      responseJson = e.response!.data;
    }
    return responseJson;
  }

  Future<dynamic> dioPostRequest(String? url,
      {body, Map<String, dynamic>? params}) async {
    print("dioPostRequest $url -> ${const JsonEncoder().convert(params)}");
    var responseJson;
    try {
      Response res = await dio!.post(url!,
          data: body, //json , object
          queryParameters: params); //);

      print("POST RESPONSE ${res.statusCode}");

      responseJson = _returnResponse(res);
    } on DioError catch (e) {
      if (e.response!.statusCode == 403) {
        responseJson = e.response!.data;
      } else {
        // throw FetchDataException(message: 'No Internet connection');
      }
    }
    return responseJson;
  }

  Future<dynamic> dioPutRequest({body, Map<String, dynamic>? params}) async {
    print("dioPutRequest $baseUrl $body");
    // ignore: prefer_typing_uninitialized_variables
    var responseJson;
    try {
      Response res = await dio!.put(
        baseUrl,
        data: body,
        queryParameters: params,
      );
      responseJson = _returnResponse(res);
    } on DioError catch (_) {
      print("No internet");
      //  throw FetchDataException(message: 'No Internet connection');
    }

    return responseJson;
  }

  Future<dynamic> dioDeleteRequest({body, Map<String, dynamic>? params}) async {
    var responseJson;
    Response res = await dio!.delete(
      baseUrl,
      data: body,
      queryParameters: params,
    );
    responseJson = _returnResponse(res);
    return responseJson;
  }

  dynamic _returnResponse(Response response) {
    if (response == null) {
      //throw FetchDataException(message: "FETCH DATA TIME OUT");
    } else {
      switch (response.statusCode) {
        case 200:
          return response.data;
        case 201:
          return response.data;
        case 400:
          throw BadRequestException(
              errorCode: 400, message: response.data.toString());
          break;
        case 401:
          throw BadRequestException(
              errorCode: 401, message: response.data.toString());
          break;
        case 403:
          throw UnauthorisedException(
              errorCode: 403, message: response.data.toString());
          break;
        case 404:
          throw BadRequestException(
              errorCode: 404, message: response.data.toString());
          break;
        case 406:
          throw BadRequestException(
              errorCode: 406, message: response.data.toString());
          break;
        case 500:
          print('ERROR 500');
          break;
        default:
          print("status cade null");
          throw FetchDataException(
              message: 'Eror occured while Communication with Server');
      }
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return dio!.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }

  Future<bool> refreshToken(int? id) async {
    Response response =
        await dio!.post('$baseUrl' + 'api/v3/auth/refresh' + '$id', data: null);
    Map jsonInput = jsonDecode(response.toString());

    print(response.toString());
    if (response.statusCode == 200) {
      await _storage.write(
          key: 'token', value: jsonInput['data']['original']['access_token']);
      return true;
    } else {
      token = '';
      _storage.deleteAll();
      return false;
    }
  }

  dynamic _decodeErrorResponse(dynamic e) {
    dynamic data = {"statusCode": -1, "message": "Unknown Error"};
    if (e is DioError) {
      if (e.type == DioErrorType.response) {
        final response = e.response;
        try {
          if (response != null && response.data != null) {
            final Map responseData =
                json.decode(response.data as String) as Map;
            data["message"] = responseData['message'] as String;
            data["statusCode"] = response.statusCode;
          }
        } catch (e) {
          data["message"] = "Internal Error Catch";
        }
      } else if (e.type == DioErrorType.connectTimeout ||
          e.type == DioErrorType.receiveTimeout ||
          e.type == DioErrorType.sendTimeout) {
        data["message"] = "Request timeout";
        data["statusCode"] = 408;
      } else if (e.error is SocketException) {
        data["message"] = "No Internet Connection!";
      }
    }
    return data;
  }

  void logout({required BuildContext build_Context}) async {
    showDialog(
        barrierDismissible: false,
        context: build_Context,
        builder: (_) {
          return Dialog(
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  CircularProgressIndicator(),
                  SizedBox(
                    height: 15,
                  ),
                  Text('Loading...')
                ],
              ),
            ),
          );
        });
    PreferenceUtils.remove("profile");
    BlocProvider.of<AuthenticationBloc>(build_Context).add(LoggedOut());
  }
}
