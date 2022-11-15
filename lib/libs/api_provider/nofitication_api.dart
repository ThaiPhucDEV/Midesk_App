import '../../network/rest_api.dart';

class NotificationAPI {
  final _apiDioHttpProvider = DioHttpProvider();
  Future<dynamic> fetchNotificationsAPI({required int id}) async {
    var param = {'order_by': 'id:desc', 'limit': 20};
    var res = await _apiDioHttpProvider.dioGetRequestWithV2('notification/$id',
        params: param);
    if (res != null) {
      return res;
    }
    return {};
  }
}
