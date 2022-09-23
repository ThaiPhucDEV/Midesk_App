import 'dart:convert';

import 'package:midesk/constants.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/util/preference_utils.dart';

import '../../network/rest_api.dart';

class TicketAPI {
  static String url = 'api/v3/ticket?page=1&limit=25&order_by=id:desc';
  var loginUrl = '$ApiUrl/auth/login';

  Map<String, dynamic>? userMap =
      jsonDecode(PreferenceUtils.getString("profile")!);

  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchTicket(
      {int page = 1, int limit = 10}) async {
    var user = User.fromJson(userMap!);
    // String token = user.access_token!;
    print('tokenn');
    //print(token);
    var params = {'page': page, 'order_by': 'id:DESC', 'limit': limit};
    //var url = apiUrl + 'ticket';
    var res = await _apiDioHttpProvider.dioGetRequest('ticket',
        params: params); // token

    return res;
  }

  Future<Map<String, dynamic>> getTicketDetail(String id) async {
    // var user = User.fromJson(userMap!);
    //    String token = user.access_token!;
    print('tokeen');
    var params = {'id': id};
    //print(token);
    var Url = 'ticket/$id';
    var res = await _apiDioHttpProvider.dioGetRequestWithV2(Url);
    return res;
  }
}
