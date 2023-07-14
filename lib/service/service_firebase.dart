import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';

import '../screen/navigation/Argument/agrument.dart';
import '../utils/aes_cruypto.dart';
import 'local_notification_service.dart';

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
    // foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      var data = message.notification!;
      LocalNotificationService().showNotification(
          id: data.hashCode,
          title: data.title ?? "",
          body: data.body ?? "",
          payload: message.data['payload']);
    });

    // String? value = PreferenceUtils.getString("key-sip");
    // if (value != null) {
    //   getSIP(value);
    // }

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

    FirebaseMessaging.onBackgroundMessage(backgroundHandler);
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

  getSIP(String value) async {
    print('\n=================================================\n');
    print(value);
    String parseData = DecryptionUtil.DecryptAES(value);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    String sipProxy = decodedData['pr'];
    String port = '${decodedData['wss']}';
    String ext = decodedData['u'];
    String password = decodedData['p'];
    String domain = decodedData['d'];
    String platform = 'android';
    String appId = '12312312312312';
    String token = 'StringTokenFCM';
    String? deviceName = await _getDeviceName();
    MifoneSdkFlutter.instance.setConfigureAccount(sipProxy, port, ext, password,
        domain, deviceName!, platform, appId, token, false);
  }

  Future<String?> _getDeviceName() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.name;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.device;
    }
    return null;
  }

  Future<void> backgroundHandler(RemoteMessage message) async {
    String? value = PreferenceUtils.getString("key-sip");
    if (value != null) {
      getSIP(value);
    } else {
      return;
    }
  }
}
