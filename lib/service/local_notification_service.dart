import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:midesk/service/service_singleton.dart';
import 'package:rxdart/subjects.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../model/chat/ChatMessage.dart';
import '../screen/navigation/Argument/agrument.dart';
import '../screen/navigation/router.dart';

class LocalNotificationService {
  LocalNotificationService();

  final _localNotificationService = FlutterLocalNotificationsPlugin();

  final BehaviorSubject<String?> onNotificationClick = BehaviorSubject();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    // final NotificationAppLaunchDetails? notificationAppLaunchDetails =
    //     await _localNotificationService.getNotificationAppLaunchDetails();
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    await _localNotificationService.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: onSelectNotification,
    );
  }

  Future<NotificationDetails> _notificationDetails() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'channel_id3',
      'channel_name',
      channelDescription: 'description',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('notification'),
      priority: Priority.max,
      playSound: true,
    );

    return const NotificationDetails(
      android: androidNotificationDetails,
      iOS: const DarwinNotificationDetails(
        presentAlert: true, // Hiển thị cảnh báo
        presentBadge: true, // Hiển thị badge
        presentSound: true, // Phát âm thanh
        badgeNumber: 1,
      ),
    );
  }

  Future<void> showNotification(
      {required int id,
      required String title,
      required String body,
      required String payload}) async {
    final details = await _notificationDetails();
    print('[showNotification]  $payload');
    await _localNotificationService.show(id, title, body, details,
        payload: payload);
  }

  void onDidReceiveLocalNotification(
      int id, String? title, String? body, String? payload) {
    print('id $id');
  }

  void onSelectNotification(NotificationResponse details) {
    final payload = details.payload;
    log('payload onSelectNotification ${payload}');
    var naviKey = locator<NavigationService>().navigatorKey;
    var data = jsonDecode(payload!);
    if (data.isNotEmpty) {
      if (data['name_router']!.contains('chat_detail')) {
        //ChatsScreen
        // ScrollController scrollController = ScrollController();
        // naviKey.currentState!.push(MaterialPageRoute(builder: (context) => ChatsScreen(scrollController: scrollController)));

        log('payload data $data');
        naviKey.currentState!
            .pushNamed(RoutePaths.screen_chatDetail,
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
                    id_key: data['key_id'],
                  ),
                  idKey: data['key_id'],
                ))
            .then((value) => print("vavaava"));
        return;
      }
      String router = data['name_router'] ?? payload;
      if (router.contains('ticket_detail')) {
        naviKey.currentState!.pushNamed("/${data['name_router']}",
            arguments: ArgDetailTicket(id: data['code']));
      }
    }
  }
}
