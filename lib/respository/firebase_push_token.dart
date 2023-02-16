import '../network/rest_api.dart';

class FirebaseTokenRepository {
  Future insertToken(String token, String platform, String deviceId) async {
    final apiDioHttpProvider = DioHttpProvider();
    // Map<String, dynamic>? params = {
    //   "page": '$page',
    //   "limit": 10,
    //   "search": "name<like>$searched",
    //   "orderby": "id:DESC",
    // };

    // final response =
    //     await apiDioHttpProvider.dioGetRequest('chat', params: params);
    // return DataMessage?.fromRawJson(
    //     response?['data'] == null ? [] : (response['data']));
  }
}
