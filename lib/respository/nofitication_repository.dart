import 'package:dio/dio.dart';
import 'package:midesk/network/api_provider/nofitication_api.dart';
import 'package:midesk/model/home/notification/notification.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/timeoutException.dart';

import '../utils/app_string.dart';

class NotificationRepo {
  NotificationAPI api = NotificationAPI();

  Future fetchNotifications({required int id, int page = 1}) async {
    try {
      var rs = await api.fetchNotificationsAPI(id: id, page: page);
      //  return Notification.fromJson(rs['data']);
      return rs['data'];
    } on AppException catch (e) {
      print('error API fetchNotifications $e');
      return Future.error(e);
    }
    // on TimeOutException catch (e) {
    //   return Future.error(AppString.textInternetFail);
    // } on PageNotFoundException catch (e) {
    //   return Future.error('Page not found');
    // } on ManyRequestException catch (e) {
    //   return Future.error('Many requester to Server');
    // } on BadRequestException catch (e) {
    //   return Future.error("Bad Request");
    // }
  }

  Future maskReadAllRepo({required int id}) async {
    try {
      await api.maskReadAll(id: id);
    } catch (e) {
      print(e.toString());
      throw (e);
    }
  }

  Future maskReadRepo({required int idUser, required int idNoti}) async {
    try {
      return await api.maskRead(idUser: idUser, idNoti: idNoti);
    } on AppException catch (e) {
      throw (e.message);
    }
  }
}
