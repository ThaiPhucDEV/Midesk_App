import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/rest_api.dart';
import '../utils/app_env.dart';

class UserRepository {
  bool isLogin = false;
  final Dio _dio = Dio();

  final Authorize authorize = Authorize();
  Future<bool> hasToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var value = prefs.getString('token');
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

  Future login(String username, String password, String? key) async {
    String mainUrl = "";
    String urlUat = "";
    String urlDomain = PreferenceUtils.getString('socketChat') ?? "";
    String inPut = PreferenceUtils.getString('customDomain') ?? "";
    if (inPut != "") {
      mainUrl = inPut;
    } else {
      mainUrl = AppEnvironment().getApiURL();
    }

    // if case update link socket by api -> uncomment
    if (urlDomain != '') {
      locator<SocketChat>().setBaseUrl(urlDomain);
    } else {
      urlUat = AppEnvironment().getSocketURL();
      // if case update link socket by api -> uncomment
      locator<SocketChat>().setBaseUrl(urlUat);
    }
    //set url custom domain
    var loginUrl = '${mainUrl}v3/auth/login';
    locator<DioHttpProvider>().setBaseUrl(mainUrl);
    PreferenceUtils.setString("customDomain", mainUrl);
    print('loginUrl $loginUrl $username $password');
    //call api get data user
    try {
      // if (key != '') {
      Response response = await _dio.post(loginUrl, data: {"email": username, "password": password});
      Map<String, dynamic> jsonInput = jsonDecode('$response');
      String user = jsonEncode(User.fromJson(jsonInput['data']));
      await PreferenceUtils.remove("profile");
      // await PreferenceUtils.remove("userMenu");
      await PreferenceUtils.setString("profile", user);
      //handle cache user Menu   // save data for user to check new value and old value -> show hide customize BottomBar
      var userMenu = PreferenceUtils.getString("userMenu") ?? "";
      if (userMenu == '') {
        // await PreferenceUtils.setString("userMenu", user);
      } else {
        // var getProfile = PreferenceUtils.getString("profile") ?? "";
        // var dataGetProfile = User.fromJson(jsonDecode(getProfile));
        // var getUserMenu = User.fromJson(jsonDecode(userMenu));
        //
        // if (dataGetProfile == getUserMenu) {
        //   log('User Equal ${dataGetProfile.data_user.email}');
        // } else {
        //   // await PreferenceUtils.setString("userMenu", user);
        //   log('User Not Equal $user');
        // }
      }

      var dataUser = User.fromJson(jsonInput['data']);
      // print('------USER-------');
      log("dataUser $dataUser");
      return jsonInput['data']['access_token'];
      // }
    } catch (e, stacktrace) {
      log("error login: $e, $stacktrace");
      return;
    }
  }
}
