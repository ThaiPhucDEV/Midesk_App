import 'package:dio/dio.dart';
import 'dart:convert' show jsonDecode, jsonEncode;
// ignore: import_of_legacy_library_into_null_safe
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/util/preference_utils.dart';
import 'package:midesk/network/rest_api.dart';

class UserRepository {
  static String mainUrl = "https://api-dev2021.midesk.vn/api/v3";
  var loginUrl = '$mainUrl/auth/login';
  bool isLogin = false;
  final FlutterSecureStorage storage = FlutterSecureStorage();
  final Dio _dio = Dio();

  Future<bool> hasToken() async {
    var value = await storage.read(key: 'token');
    if (value != null) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> persistToken(String token) async {
    await storage.write(key: 'token', value: token);
  }

  Future<void> deleteToken() async {
    storage.delete(key: 'token');
    storage.deleteAll();
  }

  Future<void> getToken() async {
    await storage.read(key: 'token');
  }

  Future<String> login(String username, String password) async {
    PreferenceUtils.init();
    Response response = await _dio.post(loginUrl, data: {
      "email": username,
      "password": password,
    });
    Map jsonInput = jsonDecode(response.toString());
    String user = jsonEncode(User.fromJson(jsonInput['data']));
    PreferenceUtils.setString("profile", user);
    // var ab = PreferenceUtils.getString("profile");
    // Map<String, dynamic> userMap =
    //     jsonDecode(PreferenceUtils.getString('profile').toString());
    // var s = User.fromJson(userMap);
    // print('data cuar s');
    // print(s.data_user?.agent_id.toString());
    return jsonInput['data']['access_token'];
  }
}
