import 'package:flutter/foundation.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/constants_base.dart';

import '../network/rest_api.dart';
import '../service/service_singleton.dart';

class FirebaseTokenRepository {
  final apiDioHttpProvider = locator<DioHttpProvider>();

  Future insertToken(String token, String platform, String deviceId, String deviceName, int? userId, String? extension, {String? apnsToken}) async {
    Map<String, dynamic> body = {
      "deviceId": deviceId,
      "userId": userId,
      "deviceName": deviceName,
      "token": token, // token firebase
      "apnsToken": apnsToken, // token apns
      "extension": extension,
      "platform": platform + (kDebugMode ? ".dev" : ""), //xoá dấu ! khi build lên store
      // "platform": platform + (!kDebugMode ? ".dev" : ""), //xoá dấu ! khi build lên store
    };
    print('dioPost Method insertToken $body');
    final response = await apiDioHttpProvider.dioPostRequest(ConstantBase.addTokenFirebase, body: body);
    print('response insert Token $response');
    return response;
  }

  Future deleteToken(String deviceId, int? userId) async {
    Map<String, dynamic>? body = {
      "deviceId": deviceId,
      "userId": userId,
    };
    final response = await apiDioHttpProvider.dioDeleteRequest(ConstantBase.deleteTokenFirebase, body: body);
    print("response delete token $response");
    return response;
  }

  // get user config
  Future fetchUserConfig() async {
    try {
      final response = await apiDioHttpProvider.dioGetRequest(ConstantBase.getUserConfigSIP);
      print("[DEBUG SIP CONFIG] ${response.toString()}");
      return response;
    } catch (e) {
      print("[DEBUG SIP CONFIG] ${e.toString()}");
    }
  }

  // get user config
  Future fetchListExtension({int page = 1, int limit = 10, String search = ''}) async {
    try {
      var params = {
        'page': page,
        'limit': limit,
        if (search.isNotEmpty) "search": "extension<=>$search",
      };
      final response = await apiDioHttpProvider.dioGetRequest(ConstantBase.getExtensions, params: params);
      print("[DEBUG SIP getExtensions] ${response.toString()}");
      return response;
    } on AppException catch (e) {
      if (e is PageNotFoundException) {
        print("[DEBUG SIP CONFIG] ${e.toString()}");
        return e;
      }
    }
  }
}
