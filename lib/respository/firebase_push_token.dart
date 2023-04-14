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
    final response =
        await apiDioHttpProvider.dioPostRequest('Device', params: params);
    return response;
  }

  Future deleteToken(String deviceId, int? userId) async {
    final apiDioHttpProvider = DioHttpProvider();
    Map<String, dynamic>? params = {
      "deviceId": deviceId,
      "userId": userId,
    };

    final response = await apiDioHttpProvider.dioDeleteRequest('Device/delete',
        params: params);
    return response;
  }
}
