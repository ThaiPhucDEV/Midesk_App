import 'package:midesk/libs/api_provider/nofitication_api.dart';
import 'package:midesk/model/home/notification/notification.dart';

class NotificationRepo {
  NotificationAPI api = NotificationAPI();

  Future fetchNotifications({required int id}) async {
    try {
      var rs = await api.fetchNotificationsAPI(id: id);
      print('data from api notification');
      print(rs.toString());

      return Notification.fromJson(rs['data']);
    } on Exception catch (e) {
      print('error' + e.toString());
    }
  }

  Future maskRealAllRepo({required int id}) async {
    try {
      return await api.maskRealAll(id: id);
    } catch (e) {
      throw (e);
    }
  }
}
