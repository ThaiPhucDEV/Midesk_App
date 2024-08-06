import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:midesk/screen/chat/infomation/user/user_data.dart';
import 'package:midesk/service/service_location.dart';
import '../bloc/notification_cubit/notification_cubit.dart';
import '../model/user/user_locator.dart';
import '../screen/home_screen/bottomNav/ticket/export/export_main.dart';
import '../screen/navigation/Argument/agrument.dart';
import 'local_notification_service.dart';
import 'package:html_unescape/html_unescape.dart';

class FireBaseService {
  FireBaseService();
  init() async {
    //run when kill
    await LocalNotificationService().intialize();
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        var route = message.data['screen'];
        var dataId = message.data["code"];
        // var datatitle = message.data["title"];
        if (route != null) {
          locator<NavigationService>().navigatorKey.currentState?.pushNamed(
                '/$route',
                arguments: ArgDetailTicket(
                  index: 2,
                  id: int.parse(dataId),
                ),
              );
        }
        log('run when kill 2');
        handleFetchNotify();
      }
    });

    //get token
    var token = await FirebaseMessaging.instance.getToken();
    print('getToken Device:$token');
    //when app foreground // app using open
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Message nhận được:  ${message.data}");
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        LocalNotificationService().showNotification(
            id: message.notification.hashCode,
            title: message.notification?.title ?? "",
            body: _parseHtmlString(message.notification!.body ?? ""),
            payload: message.data['payload']);
        handleFetchNotify();
      }
    });
    //start when tap on notify
    ///When the app is in background but opened and user taps
    ///on the notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('[FCM] Tab in Background:  ${message.data}');
      LocalNotificationService().onSelectNotification(message.data['payload']);
      // var route = message.data['screen'];
      // var dataId = message.data["code"];
      // // var datatitle = message.data["title"];
      // if (route != null) {
      //   locator<NavigationService>()
      //       .navigatorKey
      //       .currentState
      //       ?.pushNamed('/$route', arguments: ArgDetailTicket(id: int.parse(dataId)));
      // }
      //handle call update notify for badge
      handleFetchNotify();
      print('Background Tapped Notification  ${message}');
    });
  }

  //handle call update notify for badge
  void handleFetchNotify() {
    Future.delayed(const Duration(milliseconds: 500), () {
      var context = locator<NavigationService>().navigatorKey.currentContext!;
      var getId = locator<UserLocator>().getId();
      BlocProvider.of<NotificationCubit>(context).fetchNotifications(id: getId);
    });
  }

  void listenToNotification() => LocalNotificationService().onNotificationClick.stream.listen(onNotifyListener);

  void onNotifyListener(String? payload) {
    if (payload != null && payload.isNotEmpty) {
      print('String Payload:::: $payload');
    }
  }

  String _parseHtmlString(String htmlString) {
    var unescape = HtmlUnescape();
    var text = unescape.convert(htmlString);
    return text;
  }
}
