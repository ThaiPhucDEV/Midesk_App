import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';

import '../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../model/chat/ChatMessage.dart';
import '../model/user/user_locator.dart';
import '../screen/home_screen/bottomNav/ticket/export/export_main.dart';
import '../screen/navigation/Argument/agrument.dart';
import 'local_notification_service.dart';

class FireBaseService {
  FireBaseService();

  File? _logFile;
  Future<void> writeLog(String message) async {
    if (_logFile != null) {
      final logMessage = "${DateTime.now()}: $message\n";
      await _logFile!.writeAsString(logMessage, mode: FileMode.append);
      logger.i(logMessage); // In ra log nếu cần debug trong lúc phát triển
    }
  }

  Future<void> initLogFile() async {
    // final directory = await getApplicationDocumentsDirectory();
    // _logFile = File('${directory.path}/app_log_fcm.txt');
    // logger.d('_logFile $_logFile');
    // print('_logFile $_logFile');
    // if (!(await _logFile!.exists())) {
    //   await _logFile!.create();
    // }
  }

  var logger = Logger();
  init() async {
    initLogFile();
    //run when kill
    await LocalNotificationService().intialize();
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        var naviKey = locator<NavigationService>().navigatorKey;
        print('getInitialMessage ${message.data}');
        String isChat = message.data['name_router'] ?? "";
        if (isChat.isNotEmpty) {
          var data = message.data;
          naviKey.currentState!.pushNamed(RoutePaths.screen_chatDetail,
              arguments: ArgChatDetail(
                  isFromFCM: true,
                  flag: 0,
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
                  idKey: data['key_id']));
          return;
        }
        bool isLogout = message.data['logoutAccount'] == '1';
        if (isLogout) {
          var context =
              locator<NavigationService>().navigatorKey.currentContext!;
          //case 2 : no remove token and logout
          logger.d("Logging to file in release mode");
          _resetData(context);
          return;
        }
        var route = message.data['screen'];
        var dataId = message.data["code"];
        if (route != null) {
          locator<NavigationService>()
              .navigatorKey
              .currentState
              ?.pushNamed('/$route',
                  arguments: ArgDetailTicket(
                    id: int.parse(dataId),
                  ));
        }
        logger.d('run when kill 2');
        handleFetchNotify();
      }
    }); // get UniqueDevice
    Future<String> _getId() async {
      var deviceInfo = DeviceInfoPlugin();
      if (Platform.isIOS) {
        // import 'dart:io'
        IosDeviceInfo iosDeviceInfo = await deviceInfo.iosInfo;
        return iosDeviceInfo.identifierForVendor ?? ""; // unique ID on iOS
      } else if (Platform.isAndroid) {
        AndroidDeviceInfo androidDeviceInfo = await deviceInfo.androidInfo;
        return androidDeviceInfo.id; // unique ID on Android
      }
      return "";
    }

    //get token
    var token = await FirebaseMessaging.instance.getToken();
    print('getToken Device:$token');
    //when app foreground // app using open
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print("Message nhận được:  ${message.data}");
      if (message.notification != null) {
        // LocalNotificationService().showNotification(
        //     id: message.notification.hashCode,
        //     title: message.notification?.title ?? "",
        //     body: _parseHtmlString(message.notification!.body ?? ""),
        //     payload: message.data['payload'] ?? "payload is null"); //jsonEncode(message.data) ??

        // if this message is a Logout message
        bool isLogout = message.data['logoutAccount'] == '1';
        print('Message also contained a notification: ${message.notification}');
        if (isLogout) {
          var context =
              locator<NavigationService>().navigatorKey.currentContext!;
          //case 2 : no remove token and logout
          print("####==deleteToken==######");
          _resetData(context);
          return;
        }
        handleFetchNotify();
      }
    });

    ///When the app is in background but opened and user taps
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('[FCM] Tab in Background:  ${message.data}');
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
      bool isLogout = message.data['logoutAccount'] == '1';
      if (isLogout) {
        var context = locator<NavigationService>().navigatorKey.currentContext!;
        //case 2 : no remove token and logout
        print("####==deleteToken==######");
        _resetData(context);
        return;
      }
      NotificationResponse rsp = NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: jsonEncode(message.data),
      );
      LocalNotificationService().onSelectNotification(rsp);
      handleFetchNotify();
    });
  }

  void _resetData(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    BlocProvider.of<TicketsCubit>(context).closeSocketChat();
    BlocProvider.of<AuthenticationBloc>(context).add(AuthenticationLoggedOut());
    BlocProvider.of<TicketsCubit>(context).resetState();
    BlocProvider.of<ChatCubit>(context).resetState();
  }

  //handle call update notify for badge
  void handleFetchNotify() {
    Future.delayed(const Duration(milliseconds: 500), () {
      var context = locator<NavigationService>().navigatorKey.currentContext!;
      var getId = locator<UserLocator>().getId();
      BlocProvider.of<NotificationCubit>(context).fetchNotifications(id: getId);
    });
  }

  void listenToNotification() => LocalNotificationService()
      .onNotificationClick
      .stream
      .listen(onNotifyListener);

  void onNotifyListener(String? payload) {
    if (payload != null && payload.isNotEmpty) {
      print('String Payload:::: $payload');
    }
  }
}
