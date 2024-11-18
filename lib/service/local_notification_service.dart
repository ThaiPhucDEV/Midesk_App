import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/Setting_screen.dart';
import 'package:rxdart/subjects.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:midesk/service/service_singleton.dart';

import '../model/chat/ChatMessage.dart';
import '../screen/chat/chat_screen.dart';
import '../screen/home_screen/home_screen.dart';
import '../screen/navigation/Argument/agrument.dart';
import '../screen/navigation/router.dart';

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
    log('payload onSelectNotification $payload');
    var naviKey = locator<NavigationService>().navigatorKey;
    var data = jsonDecode(payload!);
    if (data.isNotEmpty) {
      if (data['name_router']!.contains('chat_detail')) {
        //ChatsScreen
        // ScrollController scrollController = ScrollController();
        // naviKey.currentState!.push(MaterialPageRoute(builder: (context) => ChatsScreen(scrollController: scrollController)));

        log('payload data $data');
        naviKey.currentState!.pushNamed(RoutePaths.screen_chatDetail,
            arguments: ArgChatDetail(
              flag: 0,
              isFromFCM: true,
              newChats: [],
              avatar: data['zalo_avatar'],
              countNewChat: 0,
              idChat: int.parse(data['id']),
              typeChat: data['type'],
              chats: ChatMessage(
                name: data['name'],
                channel: data['channel'],
                id_page: data['id_page'],
                groupid: int.parse(data['groupid']),
                id_key: data['key_id'] == "null" || data['key_id'] == null ? data['chat_id'].toString() : data['key_id'],
              ),
              idKey: data['key_id'] == "null" || data['key_id'] == null ? data['chat_id'].toString() : data['key_id'],
            ));
        return;
      }
      String router = data['name_router'] ?? payload;
      if (router.contains('ticket_detail')) {
        naviKey.currentState!.pushNamed("/${data['name_router']}", arguments: ArgDetailTicket(id: data['code']));
      }
    }
  }
}
