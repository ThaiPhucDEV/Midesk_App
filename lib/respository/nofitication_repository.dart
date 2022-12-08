import 'package:midesk/libs/api_provider/nofitication_api.dart';
import 'package:midesk/model/home/notification/notification.dart';
import 'package:midesk/network/app_exception.dart';

class NotificationRepo {
  NotificationAPI api = NotificationAPI();

  Future fetchNotifications({required int id}) async {
    try {
      var rs = await api.fetchNotificationsAPI(id: id);
      print('data from api notification');
      print(rs.toString());

      // return Notification.fromJson(rs['data']);
      return rs['data'];
    } on Exception catch (e) {
      print('error' + e.toString());
    }
  }

  Future maskReadAllRepo({required int id}) async {
    try {
      return await api.maskReadAll(id: id);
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
