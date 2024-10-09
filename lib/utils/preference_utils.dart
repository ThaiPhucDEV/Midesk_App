import 'dart:async' show Future;

import 'package:midesk/network/rest_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../service/service_singleton.dart';
import '../service/socket/socket_service_chat.dart';

class PreferenceUtils {
  static SharedPreferences? _preps;

  // call this method from iniState() function of mainApp().
  static Future<void> init({bool isFromPusher = false}) async {
    _preps = await SharedPreferences.getInstance();
    domain = getString('customDomain') ?? "";
    if (!isFromPusher) locator<DioHttpProvider>().setBaseUrl(domain);
    print("Your $domain ");
  }

  static String domain = '';
  static String domainSocketChat = '';

  //sets
  static Future<bool> setBool(String key, bool value) async => await _preps!.setBool(key, value);

  static Future<bool> setDouble(String key, double value) async => await _preps!.setDouble(key, value);

  static Future<bool> setInt(String key, int value) async => await _preps!.setInt(key, value);

  static Future<bool> setString(String key, String value) async => await _preps!.setString(key, value);

  static setStringDomain(String value, String chat) async {
    if (value != "https://api-dev2021.midesk.vn/api/") {
      domain = "$value/api/";
      domainSocketChat = chat;

      locator<DioHttpProvider>().setBaseUrl(domain);
      // locator<SocketChat>().setBaseUrl(domainSocketChat);
      // SocketChat().setBaseUrl(chat);

      await _preps!.setString('customDomain', domain);
      await _preps!.setString('socketChat', domainSocketChat);
      //
    } else if (value == "https://api-dev2021.midesk.vn/api/") {
      locator<DioHttpProvider>().setBaseUrl(value);
      await _preps!.setString('customDomain', value);
      await _preps!.setString('socketChat', domainSocketChat);
    }
  }

  static Future<bool> setStringList(String key, List<String> value) async => await _preps!.setStringList(key, value);

  //gets
  static bool? getBool(String key) => _preps?.getBool(key);

  static double? getDouble(String key) => _preps?.getDouble(key);

  static int? getInt(String key) => _preps?.getInt(key);

  static String? getString(String key) => _preps?.getString(key);

  static List<String>? getStringList(String key) => _preps?.getStringList(key);

  //deletes..
  static Future<bool?> remove(String key) async => await _preps?.remove(key);

  static Future<bool?> clear() async => await _preps?.clear();
}

class PrefKey {
  static String extension = "extension";
  static String extensionAddCall = "extensionAddCall";
  static String profile = "profile";
  static String prevDisplayName = "prevDisplayName";
  static String prevCallNum = "prevCallNum";
  static String isIncomingFromFCM = "isIncomingFromFCM";
  static String email = "email";
  static String password = "password";
  static String secret = "secret";
  static String isRemember = "isRemember";
  static String isAllowNotification = "isAllowNotification";
  static String fcmToken = "key-tokenFirebase";
  static String isAllowContact = "isAllowContact";
  static String isAnswerCall = "isAnswerCall";
  static String isAllowMicrophone = "isAllowMicrophone";
  static String isAllowLaunchApp = "isAllowLaunchApp";
  static String isLaunchedApp = "isLaunchedApp";
  static String isTurnOffScreen = "isTurnOffScreen";
}
