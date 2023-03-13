import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/timeoutException.dart';

import '../../network/rest_api.dart';

class NotificationAPI {
  final _apiDioHttpProvider = DioHttpProvider();

  Future<dynamic> fetchNotificationsAPI({required int id}) async {
    var param = {'order_by': 'id:desc', 'limit': 40};
    try {
      var data = _apiDioHttpProvider.dioGetRequestWithV2('notifications/$id',
          params: param);
      return data;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future maskReadAll({required int id}) async {
    try {
      var result =
          await _apiDioHttpProvider.dioPatchRequest('notification/ViewAll/$id');
      if (result != null) {
        return result;
      }
      return;
    } on AppException catch (e) {
      throw (e.message);
    }
  }

  Future maskRead({required int idUser, required int idNoti}) async {
    try {
      var result = await _apiDioHttpProvider
          .dioPatchRequest('notification/View/$idUser/$idNoti');
      if (result != null) {
        return result;
      }
      return;
    } on AppException catch (e) {
      throw (e.message);
    }
  }
}
