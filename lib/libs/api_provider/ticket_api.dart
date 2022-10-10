import 'dart:convert';

import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/util/preference_utils.dart';

import '../../network/rest_api.dart';

class TicketAPI {
  // static String url = 'api/v3/ticket?page=1&limit=25&order_by=id:desc';
  var loginUrl = '$ApiUrl/auth/login';

  Map<String, dynamic>? userMap =
      jsonDecode(PreferenceUtils.getString("profile")!);

  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchTicket(
      {required int limit, required TicketsFilter filter}) async {
    var user = User.fromJson(userMap!);
    print('tokenn');
    // var params = {'page': page, 'order_by': 'id:DESC', 'limit': limit};
    var params = {'order_by': 'id:DESC', 'limit': limit};
    //var url = apiUrl + 'ticket';
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);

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
