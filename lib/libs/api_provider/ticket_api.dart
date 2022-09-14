import 'dart:convert';

import 'package:midesk/constants.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/util/preference_utils.dart';

import '../../network/rest_api.dart';

class TicketAPI {
  static String url = 'api/v3/ticket?page=1&limit=25&order_by=id:desc';
  static String mainUrl = "https://api-dev2021.midesk.vn/api/v3";
  var loginUrl = '$mainUrl/auth/login';

  Map<String, dynamic>? userMap =
      jsonDecode(PreferenceUtils.getString("profile")!);

  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchTicket() async {
    var user = User.fromJson(userMap!);
    // String token = user.access_token!;
    print('tokenn');
    //print(token);
    var url = apiUrl + 'ticket?page=1&order_by=id:DESC&limit=50';
    var res = await _apiDioHttpProvider.dioGetRequest(url, null // token
        );
    return res;
  }

  Future<Map<String, dynamic>> getTicketDetail(String id) async {
    // var user = User.fromJson(userMap!);
    //    String token = user.access_token!;
    print('tokeen');
    //print(token);
    var url = apiUrl + 'ticket/${id}';
    var res = await _apiDioHttpProvider.dioGetRequest(url, null);
    return res;
  }
}
