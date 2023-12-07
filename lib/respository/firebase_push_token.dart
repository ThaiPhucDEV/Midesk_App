import 'package:midesk/network/constants_base.dart';
import '../network/rest_api.dart';
import '../service/service_location.dart';

class FirebaseTokenRepository {
  final apiDioHttpProvider = locator<DioHttpProvider>();

  Future insertToken(String token, String platform, String deviceId,
      String deviceName, int? userId, String? extension) async {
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
      final response =
          await apiDioHttpProvider.dioGetRequest(ConstantBase.getUserConfigSIP);
      print("[DEBUG SIP CONFIG] ${response.toString()}");
      return response;
    } catch (e) {
      print("[DEBUG SIP CONFIG] ${e.toString()}");
    }
  }
}
