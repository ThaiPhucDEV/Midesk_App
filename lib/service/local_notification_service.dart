import 'dart:async';
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rxdart/subjects.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/service/service_location.dart';

import '../screen/navigation/Argument/agrument.dart';

class LocalNotificationService {
  LocalNotificationService();

  final _localNotificationService = FlutterLocalNotificationsPlugin();

  final BehaviorSubject<String?> onNotificationClick = BehaviorSubject();

  Future<void> intialize() async {
    tz.initializeTimeZones();
    final NotificationAppLaunchDetails? notificationAppLaunchDetails =
        await _localNotificationService.getNotificationAppLaunchDetails();

    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    IOSInitializationSettings iosInitializationSettings =
        IOSInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      onDidReceiveLocalNotification: onDidReceiveLocalNotification,
    );

    final InitializationSettings settings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    final didNotificationLaunchApp =
        notificationAppLaunchDetails?.didNotificationLaunchApp ?? false;
    // if (didNotificationLaunchApp) {
    //   var payload = notificationAppLaunchDetails!.notificationResponse!.payload;
    //   onSelectNotification(payload);
    // } else {
    //   await _localNotificationService.initialize(
    //     settings,
    //     onDidReceiveNotificationResponse: onSelectNotificationForeground,
    //   );
    // }

    await _localNotificationService.initialize(
      settings,
      onSelectNotification: onSelectNotification,
    );
  }

  Future<NotificationDetails> _notificationDetails() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails('channel_id3', 'channel_name',
            channelDescription: 'description',
            importance: Importance.max,
            sound: RawResourceAndroidNotificationSound('notification'),
            priority: Priority.max,
            playSound: true);

    const IOSNotificationDetails iosNotificationDetails =
        IOSNotificationDetails();

    return const NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );
  }

  Future<void> showScheduledNotification(
      {required int id,
      required String title,
      required String body,
      required int seconds}) async {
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
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showNotificationWithPayload(
      {required int id,
      required String title,
      required String body,
      required String payload}) async {
    final details = await _notificationDetails();
    await _localNotificationService.show(id, title, body, details,
        payload: payload);
  }

  Future<void> showNotification(
      {required int id,
      required String title,
      required String body,
      required String payload}) async {
    final details = await _notificationDetails();
    await _localNotificationService.show(id, title, body, details,
        payload: payload);
  }

  void onDidReceiveLocalNotification(
      int id, String? title, String? body, String? payload) {
    print('id $id');
  }

  void onSelectNotification(String? payload) {
    print('payload $payload');
    // var db = DataParam.fromJson(payload);
    var data = jsonDecode(payload!);

//SHow screen when have payload
    // var dataTitle = data['title'].toString().split('-');
    // var dataTitle2 = dataTitle.last.trim();
    if (payload != null && payload.isNotEmpty) {
      var naviKey = locator<NavigationService>().navigatorKey;
      naviKey.currentState!.pushNamed('/' + data['name_router'],
          arguments: ArgDetailTicket(
            index: 2,
            id: data['code'],
          ));
    }
  }

  // void onSelectNotification(String? payload) {
  //   print('[PAYLOAD] $payload');

  //   // var db = DataParam.fromJson(payload);
  //   var data = jsonDecode(payload!);

  //   //SHow screen when have payload
  //   if (payload != null && payload.isNotEmpty) {
  //     var naviKey = locator<NavigationService>().navigatorKey;
  //     naviKey.currentState!.pushNamed(data['name_router'],
  //         arguments: ArgDetailTicket(
  //             index: 2, id: data['id'], titleTicket: data['title']));
  //   }
  // }
}
