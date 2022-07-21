import 'dart:async' show Future;
import 'package:shared_preferences/shared_preferences.dart';

class PreferenceUtils {
  static SharedPreferences? _preps;

  // call this method from iniState() function of mainApp().
  static Future<SharedPreferences> init() async {
    _preps = await SharedPreferences.getInstance();
    return _preps!;
  }

  //sets
  static Future<bool> setBool(String key, bool value) async =>
      await _preps!.setBool(key, value);

  static Future<bool> setDouble(String key, double value) async =>
      await _preps!.setDouble(key, value);

  static Future<bool> setInt(String key, int value) async =>
      await _preps!.setInt(key, value);

  static Future<bool> setString(String key, String value) async =>
      await _preps!.setString(key, value);

  static Future<bool> setStringList(String key, List<String> value) async =>
      await _preps!.setStringList(key, value);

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
