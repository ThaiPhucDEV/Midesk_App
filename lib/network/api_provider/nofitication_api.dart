import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/constants_base.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/network/timeoutException.dart';

import '../../service/service_location.dart';

class NotificationAPI {
  final _apiDioHttpProvider = locator<DioHttpProvider>();

  Future<dynamic> fetchNotificationsAPI({required int id, int page = 1}) async {
    var param = {'order_by': 'id:desc', 'page': page};
    try {
      print('fetch notification');
      // return _apiDioHttpProvider.dioGetRequestWithV2('notification/$id',
      //     params: param);
      return _apiDioHttpProvider.dioGetRequest('${ConstantBase.getAllNotification}$id', params: param);
    } on AppException catch (e) {
      print('many request $e');
      return Future.error(e);
    }
  }

  Future maskReadAll({required int id}) async {
    try {
      // var result =
      //     await _apiDioHttpProvider.dioPatchRequest('notification/ViewAll/$id');

      var result = await _apiDioHttpProvider.dioPatchRequest('${ConstantBase.maskReadAll}$id');
      if (result != null) {
        return result;
      }
      print('mask read $result');
      return;
    } on AppException catch (e) {
      throw (e.message);
    }
  }

  Future maskRead({required int idUser, required int idNoti}) async {
    try {
      // var result = await _apiDioHttpProvider
      //     .dioPatchRequest('notification/View/$idUser/$idNoti');
      var result = await _apiDioHttpProvider.dioPatchRequest('${ConstantBase.maskRead}$idUser/$idNoti');
      if (result != null) {
        return result;
      }
      return;
    } on AppException catch (e) {
      throw (e.message);
    }
  }
}
