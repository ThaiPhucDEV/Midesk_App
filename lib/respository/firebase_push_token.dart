import 'package:midesk/network/constants_base.dart';

import '../network/rest_api.dart';

class FirebaseTokenRepository {
  Future insertToken(String token, String platform, String deviceId,
      String deviceName, int? userId) async {
    final apiDioHttpProvider = DioHttpProvider();
    Map<String, dynamic>? params = {
      "deviceId": deviceId,
      "userId": userId,
      "deviceName": deviceName,
      "token": token,
      "extension": 3000,
      "platform": platform
    };
    print('dioPost Method insertToken');
    final response = await apiDioHttpProvider
        .dioPostRequest(ConstantBase.addTokenFirebase, params: params);
    return response;
  }

  Future deleteToken(String deviceId, int? userId) async {
    final apiDioHttpProvider = DioHttpProvider();
    Map<String, dynamic>? params = {
      "deviceId": deviceId,
      "userId": userId,
    };

    final response = await apiDioHttpProvider
        .dioDeleteRequest(ConstantBase.deleteTokenFirebase, params: params);
    return response;
  }

  // get user config
  Future fetchUserConfig() async {
    try {
      final apiDioHttpProvider = DioHttpProvider();
      final response =
          await apiDioHttpProvider.dioGetRequest(ConstantBase.getUserConfigSIP);
      print(response);
      return response;
    } catch (e) {
      print('fetchUserConfig ' + e.toString());
    }
    // try {
    //   final apiDioHttpProvider = DioHttpProvider();
    //   final response = await apiDioHttpProvider
    //       .dioGetRequest(ConstantBase.getAllChat, params: params);
    //   return response;
    // }catch (Error e){

    // }
  }
}
