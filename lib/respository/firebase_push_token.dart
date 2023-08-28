import 'package:midesk/network/constants_base.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../network/app_exception.dart';
import '../network/rest_api.dart';

class FirebaseTokenRepository {
  Future insertToken(String token, String platform, String deviceId,
      String deviceName, int? userId, String? extension) async {
    final apiDioHttpProvider = DioHttpProvider();
    Map<String, dynamic>? params = {
      "deviceId": deviceId,
      "userId": userId,
      "deviceName": deviceName,
      "token": token,
      "extension": extension,
      "platform": platform
    };
    print('dioPost Method insertToken');
    final response = await apiDioHttpProvider
        .dioPostRequest(ConstantBase.addTokenFirebase, params: params);
    print('response insert Token $response');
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
      print('fetchUserConfig success: ' + response.toString());
      return response;
    } on AppException catch (e) {
      // if (e.errorCode == 403 || e.errorCode == '403') {
      PreferenceUtils.setBool('isTurnOn', false);
      PreferenceUtils.setBool('RegisterFailed', false);
      //   print('fetchUserConfig ' + e.toString());
      // }
      print('fetchUserConfig ' + e.toString());
    }
  }
}
