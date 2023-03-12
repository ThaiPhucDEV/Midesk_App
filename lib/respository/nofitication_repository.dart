import 'package:dio/dio.dart';
import 'package:midesk/libs/api_provider/nofitication_api.dart';
import 'package:midesk/model/home/notification/notification.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/timeoutException.dart';

class NotificationRepo {
  NotificationAPI api = NotificationAPI();

  Future fetchNotifications({required int id}) async {
    try {
      var rs = await api.fetchNotificationsAPI(id: id);
      // return Notification.fromJson(rs['data']);
      if (rs == null) {
        throw TimeOutException(message: 'asdasd');
      }
      return rs['data'];
    } on TimeOutException catch (e) {
      return Future.error("Khong the ket noi");
    } on AppException catch (e) {
      return Future.error(e.toString() + '1111');
    }
  }

  Future maskReadAllRepo({required int id}) async {
    try {
      await api.maskReadAll(id: id);
    } catch (e) {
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
