import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert' show jsonDecode, jsonEncode;
// ignore: import_of_legacy_library_into_null_safe
import 'package:midesk/constants.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_env.dart';

class UserRepository {
  static String mainUrl = AppEnvironment(version: 'v3').getApiURL();

  var loginUrl = '$mainUrl' 'auth/login';
  bool isLogin = false;
  final Dio _dio = Dio();

  final Authorize authorize = Authorize();
  Future<bool> hasToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var value = await prefs.getString('token');
    if (value != null) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> persistToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', "$token");
  }

  Future<void> deleteToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
  }

  Future<void> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.getString('token');
  }

  Future<String> login(String username, String password) async {
    PreferenceUtils.init();
    print(loginUrl);
    Response response = await _dio.post(loginUrl, data: {
      "email": username,
      "password": password,
    });
    //save user to local data\

    Map<String, dynamic> jsonInput = jsonDecode(response.toString());
    String user = jsonEncode(User.fromJson(jsonInput['data']));

    PreferenceUtils.setString("profile", user);
    print('------USER-------');
    print(user.toString());

    return jsonInput['data']['access_token'];
  }
}
