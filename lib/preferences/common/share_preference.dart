import 'package:shared_preferences/shared_preferences.dart';

class SharePreferences {
  static SharedPreferences? _pref;

  // call this method from iniState() function of mainApp().
  static Future<SharedPreferences> init() async {
    _pref = await SharedPreferences.getInstance();
    return _pref!;
  }

  //sets
  static Future<bool?> setBool(String key, bool value) async =>
      await _pref?.setBool(key, value);

  static Future<bool?> setDouble(String key, double value) async =>
      await _pref?.setDouble(key, value);

  static Future<bool?> setInt(String key, int value) async =>
      await _pref?.setInt(key, value);

  static Future<bool?> setString(String key, String value) async =>
      await _pref?.setString(key, value);

  static Future<bool?> setStringList(String key, List<String> value) async =>
      await _pref?.setStringList(key, value);

  //gets
  static bool? getBool(String key) => _pref?.getBool(key);

  static double? getDouble(String key) => _pref?.getDouble(key);

  static int? getInt(String key) => _pref?.getInt(key);

  static String? getString(String key) => _pref?.getString(key);

  static List<String>? getStringList(String key) => _pref?.getStringList(key);

  //deletes..
  static Future<bool?> remove(String key) async => await _pref?.remove(key);

  static Future<bool?> clear() async => await _pref?.clear();
}
