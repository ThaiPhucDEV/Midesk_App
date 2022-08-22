import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/util/preference_utils.dart';
import 'app_exception.dart';

class DioHttpProvider {
  String baseUrl = 'https://api-dev2021.midesk.vn/';
  String tokens = "";
  late Dio? dio;

  DioHttpProvider() {
    dio = Dio(BaseOptions(headers: {
      'Accept': 'application/json',
    }, baseUrl: baseUrl, connectTimeout: 5000, receiveTimeout: 3000));
  }

  Future<dynamic> dioGetRequest(String url, String? token,
      {Map<String, dynamic>? params, Function(dynamic)? onError}) async {
    var responseJson;
    try {
      var res = await dio!.get(url,
          queryParameters: params,
          options: Options(
            headers: {
              "authorization": "Bearer $token",
            },
          ));
      responseJson = _returnResponse(res);
    } on DioError catch (e) {
      print(e);
      //throw FetchDataException(message: 'No Internet connection  $e');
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

  Future<dynamic> dioPostRequest({body, Map<String, dynamic>? params}) async {
    print("dioPostRequest $baseUrl -> ${JsonEncoder().convert(params)}");
    var responseJson;
    try {
      Response res = await dio!.post(baseUrl,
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

  Future<dynamic> dioDeleteRequest({body, Map<String, dynamic>? params}) async {
    var responseJson;
    try {
      Response res = await dio!.delete(
        baseUrl,
        data: body,
        queryParameters: params,
      );
      responseJson = _returnResponse(res);
    } on DioError catch (_) {
      print("No internet");
      //   throw FetchDataException(message: 'No Internet connection');
    }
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
          print("status code null");
          throw FetchDataException(
              message: 'Eror occured while Communication with Server');
      }
    }
  }
}

