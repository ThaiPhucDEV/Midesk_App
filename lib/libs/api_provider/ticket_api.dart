import 'package:midesk/bloc/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/network/app_exception.dart';

import '../../network/rest_api.dart';

class TicketAPI {
  final _apiDioHttpProvider = DioHttpProvider();

  Future<dynamic> filterTicketsContactApi(
      {FilterTimeTicketContact filterTimeFilter = FilterTimeTicketContact.home,
      required int limit,
      FilterTicketStatus filterTicketStatus = FilterTicketStatus.statusDefault,
      required int id}) async {
    var param = {
      'page': '1',
      'limit': 20,
      'datetime': filterTimeFilter.time,
      'search_or': 'status<like>${filterTicketStatus.status}'
    };
    var res = await _apiDioHttpProvider
        .dioGetRequestWithV2('contact/ticket/$id', params: param);
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterUnassignedTeam(TicketsFilter filter, int limit, int id) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:desc,groupid:desc',
      'search_or': 'status<like>pending,status<like>open,status<like>new',
    };
    try {
      var res = await _apiDioHttpProvider.dioGetRequestWithV2('ticket',
          params: params);
      print('ket qua from api');
      print(res.toString());
      if (res != null) {
        return res;
      }
      return {};
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future filterUnassigned(TicketsFilter filter, int limit) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'assign_agent<=>0,assign_team<=>0',
    };
    try {
      var res = await _apiDioHttpProvider.dioGetRequestWithV2('ticket',
          params: params);
      print('ketqua');
      print(res.toString());
      if (res != null) {
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future filterPending(TicketsFilter filter, int limit) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:desc',
    };
    try {
      var res = await _apiDioHttpProvider.dioGetRequestWithV2('pending/ticket',
          params: params);
      print('ketqua');
      print(res.toString());
      if (res != null) {
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future filterProcessed(TicketsFilter filter, int limit, int id) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:desc,groupid:desc',
      'field': 'tag',
      'search_or': 'status<like>solved',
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

  Future filterFollow(TicketsFilter filter, int limit, int id) async {
    var params = {
      'page': 1,
      'limit': limit,
      // 'order_by': 'id:DESC',
      // 'search': 'assign_agent<=>$id,createby<like>$id',
    };
    var res = await _apiDioHttpProvider
        .dioGetRequestWithV2('ticket/ticketFollow/$id');
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterCreated(TicketsFilter filter, int limit, int id) async {
    var params = {
      'page': 1,
      'order_by': 'id:DESC',
      'limit': limit,
      'search': 'createby<like>$id',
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

  Future filterClosed(TicketsFilter filter, int limit, int id) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
      'search': 'assign_agent<=>$id,status<like>closed',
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

  Future filterDeleted(TicketsFilter filter, int limit) async {
    var params = {
      'page': 1,
      'limit': limit,
    };
    var res = await _apiDioHttpProvider.dioGetRequestWithV2('deleteList/ticket',
        params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future filterUnresolved(TicketsFilter filter, int limit, int id) async {
    var params = {
      'page': 1,
      'limit': limit,
      'filed': 'tag,createby',
      'order_by': 'id:desc,groupid:desc',
      'search': 'assign_agent<like>$id',
      'search_or':
          'status<like>pending,status<like>open,status<like>new,createby<=>$id'
    };
    try {
      var res = await _apiDioHttpProvider.dioGetRequestWithV2('getall/ticket',
          params: params);
      print('ketqua');
      print(res.toString());
      if (res != null) {
        return res;
      }
      return;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  Future updateTicketApi({required String status, required int id}) async {
    var c = await _apiDioHttpProvider
        .dioPutRequest('ticket/$id', body: {"status": status});
    print('KET QUA' + c.toString());
    // params: {'status': status},
  }

//{{url}}api/v3/ticket/5770
  Future deleteTicketApi({required int id}) async {
    var kq = await _apiDioHttpProvider.dioDeleteRequestWithV2('ticket/$id');
    print('KET QUA' + kq.toString());
    // params: {'status': status},
  }

  Future filterTicketAPI(
    TicketsFilter filter,
    int limit,
  ) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
    };
    var res = await _apiDioHttpProvider.dioPostRequestWithV2(
      'ticket',
      params: params,
    );
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future<Map<String, dynamic>> getTicketDetail(String id) async {
    var url = 'ticket/$id';
    var res = await _apiDioHttpProvider.dioGetRequestWithV2(url);
    return res;
  }
}
