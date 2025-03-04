// ignore_for_file: unused_local_variable, unused_element, avoid_print, prefer_typing_uninitialized_variables

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/funtion_common.dart';
import 'app_exception.dart';

class DioHttpProvider {
  String url = '';
  late String token;
  Dio? dio;

  void setBaseUrl(String vla) {
    dio?.options.baseUrl = vla;
    url = vla;
    log('current your url $url');
    // url;
  }

  bool _isLoading = false;
  DioHttpProvider() {
    // url = AppEnvironment.getApiURL();
    dio = Dio(BaseOptions(
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      receiveDataWhenStatusError: true,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      baseUrl: url,
    ));
    dio!.interceptors.clear();
    dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // String tokenExpired =
          //     "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOlwvXC9hcGktZGV2MjAyMS5taWRlc2sudm5cL2FwaVwvdjNcL2F1dGhcL2xvZ2luIiwiaWF0IjoxNjkxNzQ3MTQ4LCJleHAiOjE2OTE3NjUxNDgsIm5iZiI6MTY5MTc0NzE0OCwianRpIjoibmRpckVZUktyVUE1SEV5cyIsInN1YiI6MTAzNCwicHJ2IjoiMjNiZDVjODk0OWY2MDBhZGIzOWU3MDFjNDAwODcyZGI3YTU5NzZmNyJ9.TKMQxIk7SNLnq8M09gHfuaRuV7r-UZ9gzmmvLZneVA0";
          try {
            final storage = await SharedPreferences.getInstance();
            token = storage.getString('token') ?? '';
            if (token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
              print('Bearer token:: $token');
            }
            return handler.next(options);
          } catch (e, stackTrace) {
            print(' bug from onRequest $e $stackTrace');
          }
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            SharedPreferences storage = await SharedPreferences.getInstance();
            if (_isLoading) return;
            refreshToken().then((value) async {
              if (value.isNotEmpty) {
                token = storage.getString('token') ?? '';
                error.requestOptions.headers['Authorization'] = 'Bearer $token';
                print('shared preferences:: token api result => $token');
              }
            });
            return handler.resolve(await _retry(error.requestOptions));
          }
          return handler.next(error);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
      ),
    );
  }

  Future<dynamic> dioPutRequest(
    String? constantBase, {
    body,
    Map<String, dynamic>? params,
  }) async {
    // var responseJson;
    var responseJson;
    try {
      print("dioPutRequest $url + $constantBase + param: $params");
      Response res = await dio!.put(constantBase!,
          data: body,
          options: Options(headers: {
            HttpHeaders.contentTypeHeader: "application/json",
            'Accept': 'application/json',
          }),
          queryParameters: params);
      print('HTTP STATUS CODE ${res.statusCode}');
      responseJson = _returnResponse(res);
      // return responseJson;
    } on DioException catch (e) {
      print(e.error);
      if (e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.connectionTimeout) {
        print('Exception connecttimout or timeout ${e.message}');
        throw TimeOutException(message: "No internet!!! connectimeout or timeout");
      }
      responseJson = _returnResponse(e.response);
      print('status code ${e.response!.statusCode}');
      throw FetchDataException(message: e.message);
    }
    return responseJson;
  }

  Future<dynamic> dioPatchRequest(
    String constantBase, {
    body,
    Map<String, dynamic>? params,
  }) async {
    print("dioPatchRequest $url + $constantBase + $params");
    var responseJson;
    try {
      Response res = await dio!.patch(constantBase, data: body, queryParameters: params);
      responseJson = _returnResponse(res);
      return responseJson;
    } catch (_) {
      print("No internet");
    }
    return responseJson;
  }

  Future<dynamic> dioGetRequest(String? constantBase, {Map<String, dynamic>? params, Function(dynamic)? onError}) async {
    print("dioGetRequest $url + $constantBase + param: $params");
    var responseJson;
    try {
      Response res = await dio!.get(
        constantBase!,
        queryParameters: params,
      );
      responseJson = _returnResponse(res);
      print('STATUS CODE SUCCESS:: url :$constantBase ==> code:: ${res.statusCode}');
    } on DioException catch (e) {
      print('Exception Request:: $e BUG :: $e');
      print('STATUS CODE FAIL:: $url url:: $constantBase + params:: $params"  response::$responseJson');
      if (e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.connectionTimeout) {
        print('Exception connecttimout or timeout');
        throw TimeOutException(message: "No internet!!! connectimeout or timeout");
      }
      responseJson = _returnResponse(e.response);
      responseJson = e.response!.data;
      print('status code ${e.response!.statusCode}');
      throw FetchDataException(message: e.message);
    }
    return responseJson;
  }

  Future<dynamic> dioPostRequest(String? constantBase, {body, Map<String, dynamic>? params}) async {
    print("dioPostRequest $url + $constantBase + $params");
    var responseJson;
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    try {
      Response res = await dio!.post(
        constantBase!,
        data: body,
        queryParameters: params,
        // options: Options(contentType: 'multipart/form-data')
      );
      // if (res.statusCode == 401) {
      //   throw BadRequestException();
      // }
      responseJson = _returnResponse(res);
      print('POST RESPONSE:: $responseJson');
    } on DioException catch (e) {
      print('STATUS CODE Post FAIL:: $url url:: $constantBase + params:: $params"  response::$responseJson \n BUG:: $e');
      if (e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.connectionTimeout) {
        print('Exception connection or timeout');
        throw TimeOutException(message: "No internet!!! connectimeout or timeout");
      }
      responseJson = _returnResponse(e.response);
      print('status code ${e.response!.statusCode}');
      throw FetchDataException(message: e.message);
    }
    print('data reponse POST request$responseJson');
    return responseJson;
  }

  Future<dynamic> dioPostRequestUploadServer(String? constantBase, {body}) async {
    print("dioPostRequest $url");
    var responseJson;
    try {
      Response res = await dio!.post(constantBase!, data: body, options: Options(headers: {"Content-Type": "multipart/form-data"}));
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

  Future<dynamic> dioDeleteRequest(String constantBase, {body, Map<String, dynamic>? params}) async {
    var responseJson;
    print("dioDeleteRequest $url + $constantBase + $params");
    try {
      Response res = await dio!.delete(
        constantBase,
        data: body,
        options: Options(
          followRedirects: false,
          validateStatus: (status) {
            return status! < 500;
          },
        ),
        queryParameters: params,
      );
      responseJson = _returnResponse(res);
      print("Delete RESPONSE $res");
    } on DioError catch (e) {
      if (e.type == DioErrorType.receiveTimeout || e.type == DioErrorType.connectionTimeout) {
        print('Exception connecttimout or timeout');
        throw TimeOutException(message: "No internet!!! connectimeout or timeout");
      }
      responseJson = _returnResponse(e.response);
      print('status code ${e.response!.statusCode}');
      throw FetchDataException(message: e.message);
    }
    return responseJson;
  }

  dynamic _returnResponse(Response? response) {
    if (response == null) {
      throw NoInternet(errorCode: 0, message: " response null ,no internet");
    } else {
      switch (response.statusCode) {
        case 200:
          return response.data;
        //throw ManyRequestException(errorCode: 429, message: 'Log ManyRequestException ${response.data}');
        //throw UnauthorisedException(errorCode: 429, message: 'Log ManyRequestException ${response.data}');
        //throw TimeOutException(message: "No internet!!!  Connectimeout or timeout");
        case 201:
          //  throw ManyRequestException(errorCode: 429, message: 'Log ManyRequestException ${response.data}');
          return response.data;
        case 400:
          throw BadRequestException(errorCode: 400, message: response.data.toString());
        case 401:
          throw UnauthorisedException(errorCode: 401, message: response.data.toString());
        case 403:
          throw NoPermissionException(errorCode: 403, message: response.data.toString());
        case 404:
          throw PageNotFoundException(errorCode: 404, message: response.data.toString());
        case 406:
          throw BadRequestException(errorCode: 406, message: response.data.toString());
        case 422:
          throw SyntaxRequestException(errorCode: 422, message: response.data.toString());
        case 429:
          throw ManyRequestException(errorCode: 429, message: 'Log ManyRequestException ${response.data}');
        case 409:
          throw ExistsException(errorCode: 409, message: "data fail " + response.data.toString());

        case 500:
          print('ERROR SERVER 500');
          throw TimeOutException(errorCode: 500, message: response.data.toString());

        default:
          print("status code: ${response.statusCode}");
          throw FetchDataException(message: 'Error occured while Communication with Server #FetchDataException');
      }
    }
  }

  void performLogout() {
    final myInterceptor = InterceptorsWrapper(onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
      return handler.next(options);
    });
    dio!.interceptors.add(myInterceptor);
    dio!.interceptors.remove(myInterceptor);
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return dio!.request<dynamic>(requestOptions.path, data: requestOptions.data, queryParameters: requestOptions.queryParameters, options: options);
  }

  Future<String> refreshToken() async {
    try {
      _isLoading = true;
      SharedPreferences sharedPre = await SharedPreferences.getInstance();
      Map<String, dynamic>? userMap = jsonDecode(PreferenceUtils.getString("profile")!);

      var user = User.fromJson(userMap!);
      var id = user.data_user.agent_id;

      Response response = await dio!.post('${url}v3/auth/refresh/$id');
      log('response refreshToken : $response');
      var jsonInput = jsonDecode(response.toString());
      if (response.statusCode == 200 || response.statusCode == 201) {
        final newToken = jsonInput['data']['original']['access_token'];
        await sharedPre.setString('token', newToken);
        return newToken;
      } else {
        FunctionCommon().showMyDialog(message: "Login expired! Please log in again");
        return '';
      }
    } catch (e) {
      print('----catch refreshToken----');
      print(e.toString());
      return '';
    } finally {
      Future.delayed(const Duration(seconds: 1), () => _isLoading = false);
    }
  }

  dynamic _decodeErrorResponse(dynamic e) {
    dynamic data = {"statusCode": -1, "message": "Unknown Error"};
    if (e is DioError) {
      if (e.type == DioErrorType.badResponse) {
        final response = e.response;
        try {
          if (response != null && response.data != null) {
            final Map responseData = json.decode(response.data as String) as Map;
            data["message"] = responseData['message'] as String;
            data["statusCode"] = response.statusCode;
          }
        } catch (e) {
          data["message"] = "Internal Error Catch";
        }
      } else if (e.type == DioErrorType.connectionTimeout || e.type == DioErrorType.receiveTimeout || e.type == DioErrorType.sendTimeout) {
        data["message"] = "Request timeout";
        data["statusCode"] = 408;
      } else if (e.error is SocketException) {
        data["message"] = "No Internet Connection!";
      }
    }
    return data;
  }
}
