import 'dart:async';
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rxdart/subjects.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:midesk/service/service_singleton.dart';

import '../model/chat/ChatMessage.dart';
import '../screen/navigation/Argument/agrument.dart';

class LocalNotificationService {
  LocalNotificationService();

  final _localNotificationService = FlutterLocalNotificationsPlugin();

  final BehaviorSubject<String?> onNotificationClick = BehaviorSubject();

  Future<void> intialize() async {
    tz.initializeTimeZones();
    // final NotificationAppLaunchDetails? notificationAppLaunchDetails =
    //     await _localNotificationService.getNotificationAppLaunchDetails();

    const AndroidInitializationSettings androidInitializationSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    IOSInitializationSettings iosInitializationSettings = IOSInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      onDidReceiveLocalNotification: onDidReceiveLocalNotification,
    );

    final InitializationSettings settings = InitializationSettings(android: androidInitializationSettings, iOS: iosInitializationSettings);
    //
    // final didNotificationLaunchApp = notificationAppLaunchDetails?.didNotificationLaunchApp ?? false;
    // // if (didNotificationLaunchApp) {
    // //   var payload = notificationAppLaunchDetails!.notificationResponse!.payload;
    // //   onSelectNotification(payload);
    // // } else {
    // //   await _localNotificationService.initialize(
    // //     settings,
    // //     onDidReceiveNotificationResponse: onSelectNotificationForeground,
    // //   );
    // // }

    await _localNotificationService.initialize(
      settings,
      onSelectNotification: onSelectNotification,
    );
  }

  Future<NotificationDetails> _notificationDetails() async {
    const AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails('channel_id3', 'channel_name',
        channelDescription: 'description',
        importance: Importance.max,
        sound: RawResourceAndroidNotificationSound('notification'),
        priority: Priority.max,
        playSound: true);

    const IOSNotificationDetails iosNotificationDetails = IOSNotificationDetails();

    return const NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );
  }

  Future<void> showScheduledNotification({required int id, required String title, required String body, required int seconds}) async {
    final details = await _notificationDetails();
    await _localNotificationService.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(
        DateTime.now().add(Duration(seconds: seconds)),
        tz.local,
      ),
      details,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Future<void> showNotificationWithPayload(
  //     {required int id,
  //     required String title,
  //     required String body,
  //     required String payload}) async {
  //   final details = await _notificationDetails();
  //   print('[showNotificationWithPayload]  $payload');
  //   await _localNotificationService.show(id, title, body, details,
  //       payload: payload);
  // }

  Future<void> showNotification({required int id, required String title, required String body, required String payload}) async {
    final details = await _notificationDetails();
    print('[showNotification]  $payload');
    await _localNotificationService.show(id, title, body, details, payload: payload);
  }

  void onDidReceiveLocalNotification(int id, String? title, String? body, String? payload) {
    print('id $id');
  }

  void onSelectNotification(String? payload) {
    print('payload onSelectNotification $payload');
    var naviKey = locator<NavigationService>().navigatorKey;

    var data = jsonDecode(payload!);
    if (payload != null && payload.isNotEmpty) {
      //
      if (data['name_router'].toString().contains('ticket_detail')) {
        naviKey.currentState!.pushNamed("/${data['name_router']}", arguments: ArgDetailTicket(id: data['code']));
        //
      } else if (data['name_router'].toString().contains('chat_detail')) {
        var chat = ChatMessage(
            tags: [],
            seen: true,
            id: 644,
            groupid: 2,
            name: 'Tiiến',
            message: 'namtest',
            datecreate: 1722486333,
            type: 'inbox',
            typeChat: 'Unsolved',
            channel: 'zalo',
            id_channel: '1609214366351331746',
            id_page: '2724886159161384491',
            id_key: '1609214366351331746_2724886159161384491',
            avatar: 'https:s240-ava-talk.zadn.vn/a/3/8/2/21/240/aefbb33a6b559ad6177cfa368817c383.jpg',
            assign_name: 'Dân  DEV',
            flag: 0,
            reply: 1);
        naviKey.currentState!.pushNamed("/${data['name_router']}",
            arguments: ArgChatDetail(
              flag: 0,
              newChats: [],
              avatar: '',
              countNewChat: -1,
              idChat: 0,
              chats: chat,
              typeChat: 'inbox',
              idKey: chat.id_key,
            ));
      }
    }
  }
}
