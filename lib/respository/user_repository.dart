import 'package:dio/dio.dart';
import 'dart:convert' show jsonDecode, jsonEncode;
import 'package:midesk/libs/auths/authorize.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/rest_api.dart';
import '../service/service_location.dart';
import '../service/socket/socket_service_viewticket.dart';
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

  Future<String> login(String username, String password) async {
    String mainUrl = "";
    String inPut = PreferenceUtils.getString('customDomain') ?? "";
    if (inPut != "") {
      mainUrl = inPut;
    } else {
      mainUrl = AppEnvironment().getApiURL();
    }
    var loginUrl = '${mainUrl}v3/auth/login';
    locator<DioHttpProvider>().setBaseUrl(mainUrl);
    PreferenceUtils.setString("customDomain", mainUrl);
    print('loginUrl $loginUrl $username $password');
    Response response = await _dio.post(loginUrl, data: {"email": username, "password": password});

    Map<String, dynamic> jsonInput = jsonDecode(response.toString());
    String user = jsonEncode(User.fromJson(jsonInput['data']));
    await PreferenceUtils.remove("profile");
    await PreferenceUtils.setString("profile", user);
    var aa = User.fromJson(jsonInput['data']);
    await PreferenceUtils.setString('socketTicket', user);
    SocketTicket().setBaseUrl(aa.data_user.amiDomain);
    // print('------USER-------');
    // print(user.toString());
    return jsonInput['data']['access_token'];
  }
}
