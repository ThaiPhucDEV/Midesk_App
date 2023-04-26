import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:midesk/service/service_location.dart';

import '../screen/navigation/Argument/agrument.dart';
import 'local_notification_service.dart';

class ServiceFireBase {
  ServiceFireBase();
  init() async {
    //run when kill
    await LocalNotificationService().intialize();
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      //print('[FCM] Tab in run when kill:  ${message!.data}');
      if (message != null) {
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
      }
    });
    //get token
    var token = FirebaseMessaging.instance.getToken();
    print('getToken Device:' + token.toString());

    // foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      var data = message.notification!;
      LocalNotificationService().showNotification(
          id: data.hashCode,
          title: data.title ?? "",
          body: data.body ?? "",
          payload: message.data['payload']);
    });

    ///When the app is in background but opened and user taps
    ///on the notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('[FCM] Tab in Background:  ${message.data}');
      LocalNotificationService().onSelectNotification(message.data['payload']);
      // var route = message.data['screen'];
      // var dataid = message.data["code"];
      // var datatitle = message.data["title"];
      // print('123123' + dataid.toString());
      // if (route != null) {
      //   locator<NavigationService>()
      //       .navigatorKey
      //       .currentState
      //       ?.pushNamed('/$route',
      //           arguments: ArgDetailTicket(
      //             index: 2,
      //             id: int.parse(dataid),
      //           ));
      // }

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
}
