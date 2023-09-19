import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:midesk/service/service_location.dart';
import '../screen/navigation/Argument/agrument.dart';
import 'local_notification_service.dart';
import 'package:html_unescape/html_unescape.dart';

class ServiceFireBase {
  ServiceFireBase();
  init() async {
    //run when kill
    await LocalNotificationService().intialize();
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        var route = message.data['screen'];
        var dataId = message.data["code"];
        var datatitle = message.data["title"];
        if (route != null) {
          locator<NavigationService>()
              .navigatorKey
              .currentState
              ?.pushNamed('/$route',
                  arguments: ArgDetailTicket(
                    index: 2,
                    id: int.parse(dataId),
                  ));
        }
      }
    });

    //get token
    var token = await FirebaseMessaging.instance.getToken();
    print('getToken Device:' + token.toString());

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Message nhận được:  ${message.data}");
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        LocalNotificationService().showNotification(
            id: message.notification.hashCode,
            title: message.notification?.title ?? "",
            body: _parseHtmlString(message.notification!.body ?? ""),
            payload: message.data['payload']);
      }
    });

    ///When the app is in background but opened and user taps
    ///on the notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('[FCM] Tab in Background:  ${message.data}');
      LocalNotificationService().onSelectNotification(message.data['payload']);
      var route = message.data['screen'];
      var dataid = message.data["code"];
      var datatitle = message.data["title"];
      print('123123' + dataid.toString());
      if (route != null) {
        locator<NavigationService>()
            .navigatorKey
            .currentState
            ?.pushNamed('/$route',
                arguments: ArgDetailTicket(
                  index: 2,
                  id: int.parse(dataid),
                ));
      }
      print('Background Tapped Notification  ${message}');
    });
  }

  void listenToNotification() => LocalNotificationService()
      .onNotificationClick
      .stream
      .listen(onNoticationListener);

  void onNoticationListener(String? payload) {
    if (payload != null && payload.isNotEmpty) {
      print('String Payload:::: $payload');
    }
  }

  String _parseHtmlString(String htmlString) {
    var unescape = HtmlUnescape();
    var text =
        unescape.convert(htmlString);
    return text;
  }
}
