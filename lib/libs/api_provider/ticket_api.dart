import 'dart:convert';

import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../../network/rest_api.dart';

class TicketAPI {
  // static String url = 'api/v3/ticket?page=1&limit=25&order_by=id:desc';
  Map<String, dynamic>? userMap =
      jsonDecode(PreferenceUtils.getString("profile")!);
  // var user = User.fromJson(userMap ?? {});
  // var id = user.data_user?.agent_id ?? '';
  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchTicket(
      {required int limit, TicketsFilter? filter}) async {
    var user = User.fromJson(userMap ?? {});

    print('tokenn');
    var params = {'order_by': 'id:DESC', 'limit': limit};
    // var params = {'order_by': 'id:DESC', 'limit': limit};
    //var url = apiUrl + 'ticket';\

    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterUnassignedTeam(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      // 'order_by': 'id:desc',
      // 'search': 'assign_agent<=>0,assign_team<=>0',
    };
    var res = await _apiDioHttpProvider
        .dioGetRequestWithV2('ticket/ticketTeam/1034', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterUnassigned(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'assign_agent<=>0,assign_team<=>0',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterPending(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'status<like>pending',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterProcessed(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'assign_agent<=>1034,status<like>solved',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterFollow(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'assign_agent<=>1034,createby<like>1034',
    };
    var res = await _apiDioHttpProvider
        .dioGetRequestWithV2('ticket/ticketFollow/1034');
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterExpired(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterCreated(
    TicketsFilter filter,
    int limit,
  ) async {
    var user = User.fromJson(userMap ?? {});
    var id = user.data_user?.agent_id ?? '';
    var params = {
      'page': 1,
      'limit': limit,
      'search': 'createby<like>13',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterClosed(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'assign_agent<=>1034,status<like>closed',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterDeleted(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterUnresolved(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      // 'search': 'assign_agent<like>1034',
      // 'search_or':
      //     'status<like>pending,status<like>open,status<like>new,assign_agent<=>1034'
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterTicketAPI(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'status<like>new',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequestWithV2('ticket', params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future<Map<String, dynamic>> getTicketDetail(String id) async {
    var Url = 'ticket/$id';
    var res = await _apiDioHttpProvider.dioGetRequestWithV2(Url);
    return res;
  }

  Future getListTicketsContacts({required int id}) async {
    var Url = 'contact/ticket/$id';
    var params = {'page': 1, 'limit': 10};
    var res = await _apiDioHttpProvider.dioGetRequest(Url, params: params);
    return res;
  }
}
