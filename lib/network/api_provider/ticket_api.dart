// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print

import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/ticket/ticket/tags.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/network/constants_base.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/status_network/network_service.dart';

import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../model/home/ticket/ticket/event_ticket.dart';
import '../../model/home/ticket/ticket/ticket_model.dart';
import '../../model/home/ticket/ticket/tickets.dart';
import '../../screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import '../../screen/home_screen/home_screen.dart';
import '../../service/service_singleton.dart';
import '../../utils/preference_utils.dart';

class TicketAPI {
  final _apiDioHttpProvider = locator<DioHttpProvider>();
  String url = '';

  Future<dynamic> filterTicketsContactApi(
      {FilterTimeTicketContact filterTimeFilter = FilterTimeTicketContact.home,
      required int page,
      FilterTicketStatus filterTicketStatus = FilterTicketStatus.statusDefault,
      required int id}) async {
    try {
      var param = {
        'page': page,
        'order_by': "id:desc",
        if (filterTimeFilter.time != '') 'datetime': filterTimeFilter.time,
        if (filterTicketStatus.status != '')
          'search': 'status<=>${filterTicketStatus.status}'
      };
      var res = await _apiDioHttpProvider.dioGetRequest(
          '${ConstantBase.filterTicketsContactApi}$id',
          params: param);
      if (res != null) {
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  fetchChannels() async {
    var params = {'limit': 20};
    dynamic res =
        (await _apiDioHttpProvider.dioGetRequest('v2/channel', params: params));
    print('api called fetchChannels: $res');
    return res;
  }

  fetchIdFollow(int id) async {
    try {
      dynamic res = await _apiDioHttpProvider
          .dioGetRequest('v2/ticket/follow-id-list/$id');
      print('api called fetchIdFollow: $res');
      return res;
    } on AppException catch (error) {
      return Future.error(error);
    }
  }

  Future<dynamic> filterTickets(Map<String, dynamic> params) async {
    try {
      var params2 = {"sub_field": "field:contact,field:creator,field:assign"};

      params.addAll(params2);
      dynamic res = (await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.filterTicketAPI, params: params))['data'];
      print('api called filterTickets:  $res');
      return res;
    } catch (e) {
      print("errororroro: $e");
      return [];
    }
  }

  // ==> {1} v3
  Future classifyCommentApi(
      {required ClassifyComment classify,
      required String content,
      required int idTicket}) async {
    int data = 1;
    String main = '${ConstantBase.classifyCommentApi}$idTicket';
    // var data2 = {"content": content, "private": data};
    switch (classify) {
      case ClassifyComment.internal:
        data;
        break;
      case ClassifyComment.public:
        data = 0;
        break;
    }
    try {
      if (content.isEmpty) {
        return content = "Dữ liệu rỗng";
      }
      content;
      var data2 = {"content": content, "private": data};
      var res = await _apiDioHttpProvider.dioPostRequest(main, body: data2);
      if (res == null) {
        print('Error Null  Ticket api');
      }
      return res;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  // insert
  reStoreTicketApi(int id) async {
    try {
      url = 'ticket/revive/$id';

      var rs = await _apiDioHttpProvider
          .dioGetRequest('${ConstantBase.reStoreTicketApi}$id');
      log('restoree $rs');
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future removeTicketApi({required int id}) async {
    try {
      var result = await _apiDioHttpProvider
          .dioDeleteRequest('${ConstantBase.deleteTicketNewApi}$id');
      print('Result from server $result');
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
    // params: {'status': status},
  }

  var subfield = {"sub_field": "field:contact,field:creator,field:assign"};

  Future filterTicket(
      {TicketsFilter? filter,
      bool isLoadMore = false,
      int limit = 10,
      int page = 1,
      int? datecreate,
      String? valueChannel,
      String? ticketId,
      String? timeStart,
      String? timeEnd,
      String? priority,
      String? status,
      bool isFilterAdvance = false,
      String? requesterId,
      String? departmentId,
      String? assigneeId,
      String? isSelectDateMost,
      String? isSelectNoDateMost,
      String? date}) async {
    String? valueSearchOrLoadMore;

    Map<String, dynamic> params = {
      'datecreate_asc': datecreate,
      // 'page': page,
      'limit': limit,
      'order_by': "id:desc",
      'sub_field': 'field:detail,field:contact,field:creator,field:assign'
    };

    var id = locator.get<UserLocator>().getUser().data_user.agent_id;
    params['search'] = '';
    params['date'] = '';
    params['dateupdate'] = '';
    params['search_or'] = '';
    if (status != null) {
      params['search_or'] = 'status<like>${status.toLowerCase()},';
    }
    if (departmentId != null) {
      params['search'] += 'assign_team<=>$departmentId,';
    }
    if (requesterId != null) {
      params['search'] += 'requester<=>$requesterId,';
    }
    if (assigneeId != null) {
      params['search'] += 'assign_agent<=>$assigneeId,';
    } else {
      assigneeId = '$id';
    }
    if (isSelectDateMost != null) {
      params['dateupdate'] += 'new<:>$isSelectDateMost';
    }
    if (isSelectNoDateMost != null) {
      params['dateupdate'] += isSelectDateMost != null
          ? ',last<:>$isSelectNoDateMost'
          : 'last<:>$isSelectNoDateMost';
    }
    if (timeStart != null) {
      params['date'] += '$timeStart<=>$timeEnd';
    }
    if (valueChannel != null) {
      params['search'] += 'channel<=>$valueChannel,';
    }
    if (ticketId != null) {
      params['search'] += 'ticket_id<=>$ticketId,';
    }

    if (priority != null) {
      String idPri = "";
      switch (priority) {
        case "Urgent":
          idPri = "1";
          break;
        case "High":
          idPri = "2";
          break;
        case "Normal":
          idPri = "3";
          break;
        case "Low":
          idPri = "4";
          break;
      }
      params['search'] += 'priority<=>$idPri';
    }
    if (date != null) {
      params['date'] = date;
    }

    if (params['search'] != null && params['search'].toString().endsWith(',')) {
      String stringSearch = params['search'].toString();
      stringSearch = stringSearch.substring(0, stringSearch.length - 1);
      params['search'] = stringSearch;
    }

    if (params['search_or'] != null &&
        params['search_or'].toString().endsWith(',')) {
      String stringSearch = params['search_or'].toString();
      stringSearch = stringSearch.substring(0, stringSearch.length - 1);
      params['search_or'] = stringSearch;
    }

    Map<String, dynamic> params2 = {};
    url = 'v2/ticket';
    switch (filter) {
      case TicketsFilter.unassigned:
        params2 = {
          'order_by': 'id:DESC',
          "sub_field": "field:contact,field:creator,field:assign",
          'search': 'assign_agent<=>0,assign_team<=>0',
          'search_or': (isLoadMore) ? valueSearchOrLoadMore : null
        };
        // == params2[subfield]
        url;
        if (!isFilterAdvance) params.addAll(params2);
        break;
      case TicketsFilter.unresolvedDepartment:
        params2 = {
          "sub_field": "field:contact,field:creator,field:assign",
          'order_by': 'id:desc',
          'limit': 20,
          'search_or': 'status<like>pending,status<like>open,status<like>new'
        };
        // == params2[subfield]
        url;
        if (!isFilterAdvance) params.addAll(params2);
        break;
      case TicketsFilter.yourUnresolved:
        params2 = {
          'filed': 'tag,createby',
          'order_by': 'id:desc,groupid:desc',
          'search': 'assign_agent<=>$assigneeId',
          'search_or': 'status<like>pending,status<like>open,status<like>new'
        };
        url = 'v2/getall/ticket';
        if (!isFilterAdvance) params.addAll(params2);
        break;

      case TicketsFilter.pending: //{{url}}api/v2/pending/ticket?page=2&limit=1

        params2 = {
          'order_by': 'id:desc',
          "search_or": (isLoadMore) ? valueSearchOrLoadMore : null
        };
        url = 'v2/pending/ticket';
        if (!isFilterAdvance) params.addAll(params2);
        break;

      case TicketsFilter.ticketSolved:
        params2 = {
          'order_by': 'id:desc,groupid:desc',
          'field': 'tag',
          'search_or':
              (isLoadMore) ? valueSearchOrLoadMore : 'status<like>solved'
        };
        url = 'v2/solved/ticket';
        if (!isFilterAdvance) params.addAll(params2);
        break;

      case TicketsFilter.follow:
        url = 'v2/ticket/ticketFollow/$assigneeId';
        if (!isFilterAdvance) {
          params.addAll(params2);
        }
        break;

      case TicketsFilter.created:
        params2 = {'order_by': 'id:DESC', 'search': 'createby<=>$assigneeId'};
        url = 'v2/getall/ticket';
        if (!isFilterAdvance) {
          params.addAll(params2);
        }
        break;

      case TicketsFilter.closed:
        params2 = {
          'order_by': 'id:DESC',
          'search_or':
              (isLoadMore) ? valueSearchOrLoadMore : 'status<like>closed',
          'groupid': 'desc&field=tag,createby'
        };
        url = 'v2/getall/ticket';

        if (!isFilterAdvance) {
          params.addAll(params2);
        }
        break;

      case TicketsFilter.deleted:
        params2 = {
          'order_by': 'is_delete_date:DESC',
          'search_or': (isLoadMore) ? valueSearchOrLoadMore : null
        };
        url = 'v2/deleteList/ticket';

        if (!isFilterAdvance) {
          params.addAll(params2);
        }
        break;

      default:
        break;
    }
    print('[PARAM]: $params');
    try {
      params.addAll(subfield);
      print("IS FILTER ADV: $isFilterAdvance");
      var res = await _apiDioHttpProvider.dioGetRequest(
          (isFilterAdvance) ? ConstantBase.filterTicketAPI : url,
          params: params);
      // print('result fetch ticket $res');
      return res;
    } on AppException catch (e) {
      print('this is bug change ticket & ticket filter: $e');
      return Future.error(e);
    }
  }

  searchMergeTicket({int? id, String requester = ''}) async {
    //ticket_id<=>$ticketId
    Map<String, String> params = {'search': ''};
    if (id != null) {
      params['search'] = (params['search']! + 'ticket_id<=>$id,');
      //ticket_id<=>$id
    }
    if (requester != '') {
      params['search'] = (params['search']! + 'requester<=>$requester,');
    }

    var res = await _apiDioHttpProvider
        .dioGetRequest(ConstantBase.filterTicketAPI, params: params);
    return res;
  }

// new ticket - fetch requester
  Future fetchRequesterAPI({String? name}) async {
    try {
      var params = {
        'order_by': 'id:asc,contact_id:desc',
        'limit': 100,
        'search_all': name
      };
      var res = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.fetchRequesterAPI, params: params);
      if (res != null) {
        print('result api contacts');
        //   print(res.toString());
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  } // new ticket - fetch fetchParentChild

  Future fetchParentChild(int id) async {
    try {
      var params = {'sub_field': 'field:contact,field:creator,field:assign'};
      var res = await _apiDioHttpProvider
          .dioGetRequest('v2/relationList/ticket/$id', params: params);
      if (res != null) {
        print('fetchParentChild');
        print(res.toString());
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  //ticket-details
  Future<bool> updateRequesterDetail(
      {required int id, required int idTicket}) async {
    bool? db;
    try {
      var body = {'contact_id': id};
      await _apiDioHttpProvider.dioPutRequest(
          '${ConstantBase.updateRequesterDetail}$idTicket',
          body: body);
      db = true;
    } on AppException catch (e) {
      db = false;
      return Future.error(e);
    }
    return db;
  }

  // new ticket - fetch requester
  Future createRequesterAPI(DataContacts contact) async {
    // var db = {
    //   "name": contact.fullname,
    //   "facebook_id": "",
    //   "email": '',
    //   "phone": contact.phone,
    //   "zalo_id": '',
    // };
    var body = {
      'fullname': contact.fullname,
      'phone': contact.phone,
      'email': contact.email,
      'address': contact.address,
      // "contact": db
    };
    try {
      return await _apiDioHttpProvider.dioPostRequest('v2/contact', body: body);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future updateTicketApi({
    required Ticketdetail status,
    required int id,
  }) async {
    var result = await _apiDioHttpProvider
        .dioPutRequest('${ConstantBase.updateTicketApi}$id', body: {
      // jsonEncode({
      "priority": status.priority,
      "status": status.status,
      // })
    }); //body: json.encode(object.toJson)

    print('KET QUA $result');
    return result;
    // params: {'status': status},
  }

  Future updateAssignAgentTicket({
    required int idAgent,
    required int id,
  }) async {
    try {
      var result = await _apiDioHttpProvider
          .dioPutRequest('${ConstantBase.updateAssignAgentTicket}$id', body: {
        // jsonEncode({
        "assign_agent": idAgent,
        // })
      }); //body: json.encode(object.toJson)

      print('KET QUA$result');
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }

    // params: {'status': status},
  }

  Future updateTicketApi2(
      {String? status,
      int? idLabel,
      required int id,
      int? idCategory,
      int? idRequester}) async {
    try {
      var result = await _apiDioHttpProvider
          .dioPutRequest('${ConstantBase.updateTicketWithID}$id', body: {
        "title": status,
        "label": idLabel,
        "category": idCategory,
        "user_id": idRequester
      });
      print('KET QUA' + result.toString());
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }

    // params: {'status': status},
  }

  Future createCloseChat(
      {required String title,
      required String content,
      required int priority,
      required List<String> idTags,
      required String status,
      required int category,
      required int idRequester,
      required int idAgent,
      required int idTicket,
      required List<String> idCate}) async {
    // var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
    // var user = User.fromJson(userMap);
    // var id = user.data_user.agent_id;
    try {
      var newIdTags = idTags.join(",");
      var newIdCate = idCate.join(",");
      // String data = '';
      // if (id == idRequester) {
      //   data = 'user_id';
      // } else {
      //   data = 'contact_id';
      // }
      var formData = FormData.fromMap({
        "title": title,
        "content": content,
        "tag": newIdTags,
        "priority": priority,
        "status": status,
        // data: idRequester,
        "assign_agent": idAgent,
        "type_close": 1,
        "message_insert": 1,
        "category_parent": newIdCate
        // 'file[]': dataImage,
      });
      var result = await _apiDioHttpProvider
          // .dioPutRequest('ticket/$idTicket', body: {
          // .dioPostRequestWithV2('${ConstantBase.updateTicketAPI}$idTicket',
          //     body: formData);
          .dioPostRequest('v3/chat/close/$idTicket', body: formData);

      print('KET QUA$result');
      return result;
    } on AppException catch (e, st) {
      log('error close chat $e , st $st');
      return Future.error(e);
    }
  }

  Future updateTicketAPI(
      {required String title,
      required String content,
      ClassifyComment? classifys,
      required int priority,
      required String status,
      required int category,
      required List<dynamic> files,
      required int idRequester,
      required int idAgent,
      required int idTicket}) async {
    try {
      var id = locator.get<UserLocator>().getUser().data_user.agent_id;
      String data = '';
      if (id == idRequester) {
        data = 'user_id';
      } else {
        data = 'contact_id';
      }
      var formData = FormData.fromMap({
        'title': title,
        'content': content,
        'priority': priority,
        "status": status,
        'category': category,
        "private": classifys?.index, //interal = 1// public =0
        if (idRequester != 0) data: idRequester,
        if (idAgent != 0) 'assign_agent': idAgent,
        if (files.isNotEmpty) 'file[]': files
        // 'file[]': dataImage,
      });
      formData;
      print("formData ${formData.fields}");
      var result = await _apiDioHttpProvider.dioPostRequest(
          '${ConstantBase.updateTicketAPI}$idTicket',
          body: formData);
      print('KET QUA $result');
      return result;
    } on AppException catch (e) {
      print("bug update all ticket $e");
      return Future.error(e);
    }
  }

  Future filterTicketAPI(TicketsFilter filter, int limit) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
    };
    var res = await _apiDioHttpProvider
        .dioPostRequest(ConstantBase.filterTicketAPI, params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future<Map<String, dynamic>> getTicketDetail(String id) async {
    try {
      // var res = await _apiDioHttpProvider.dioGetRequestWithV2('${ConstantBase.getTicketDetail}$id');
      var res = await _apiDioHttpProvider.dioGetRequest(
          '${ConstantBase.getTicketDetail}$id?notification=1'); //add notifi for Be check hasview
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<Map<String, dynamic>> getTicketDetailCloseChat(String id) async {
    try {
      // var res = await _apiDioHttpProvider.dioGetRequestWithV2('${ConstantBase.getTicketDetail}$id');
      var res = await _apiDioHttpProvider
          .dioGetRequest('v3/chat/ticket/$id'); //{{url}}api/v3/chat/ticket/109
      log('fetch ticket close $res');
      return res;
    } on AppException catch (e) {
      print('error getTicketDetailCloseChat $e');
      return Future.error(e);
    }
  }

//{{url}}api/v2/total/ticket
  getTotalTicket() async {
    //url = 'total/ticket';
    // var res = await _apiDioHttpProvider.dioGetRequestWithV2(ConstantBase.getTotalTicket);
    try {
      var res =
          await _apiDioHttpProvider.dioGetRequest(ConstantBase.getTotalTicket);
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

//--Get Ticket by Department---//
  Future getTicketByDepartment({required int id}) async {
    url = 'getall/ticket';
    var params = {
      "page": 1,
      "limit": 50,
      "order_by": "id:desc,groupid:desc",
      "search": "assign_team<like>$id"
    };
    params.addAll(subfield);

    try {
      // var res =
      //     await _apiDioHttpProvider.dioGetRequestWithV2(ConstantBase.getTicketByDepartment, params: params);

      var res = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getTicketByDepartment, params: params);
      return res;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  /*--Get List Department--*/
  Future fetchDepartmentsApi({String? name}) async {
    try {
      var params = {
        'page': 1,
        "limit": 50,
        "order_by": "team_id:asc,groupid:desc",
        if (name != null) 'search': "team_name<like>$name"
      };
      var response = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.fetchDepartmentsApi, params: params);
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  ///-Get Tags
  Future<Tags> fetchTags() async {
    url = 'tag';
    var param = {
      'order_by': 'id:asc,groupid:desc',
      'search': 'type<like>ticket'
    };
    try {
      var data = await _apiDioHttpProvider.dioGetRequest(ConstantBase.fetchTags,
          params: param);
      return Tags.fromJson(data['data']);
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future<dynamic> fetchAgentByNameApi(String name) async {
    Map<String, dynamic> params = {
      'limit': 100,
      "search": "fullname<like>$name"
    };
    final response = await _apiDioHttpProvider
        .dioGetRequest(ConstantBase.fetchAgentByName, params: params);
    return response;
  }

  ///--- Get Agent by id Department--
  Future fetchAgentByDepartmentApi({required int id}) async {
    url = 'team/agent/$id';
    try {
      var response = await _apiDioHttpProvider
          .dioGetRequest("${ConstantBase.fetchAgentByDepartmentApi}$id");
      return (response['data'] as List)
          .map((e) => DataContacts.fromJson(e))
          .toList();
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future fetchAgentByDepartmentApiNewTicket({required int id}) async {
    url = 'team/agent/$id';
    try {
      var response = await _apiDioHttpProvider
          .dioGetRequest("${ConstantBase.fetchAgentByDepartmentApi}$id");
      return response;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  ///--get ticket by agent ---
  Future fetchTicketAgent(
      {required int idAgent, required int idDepartment}) async {
    url = 'getall/ticket';
    var params = {
      "page": 1,
      "limit": 20,
      "order_by": "id:desc,groupid:desc",
      // "search": "assign_agent<=>$idAgent,assign_team<like>$idDepartment"
      "search": "assign_team<like>$idDepartment"
    };
    params.addAll(subfield);

    try {
      // var response =
      //     await _apiDioHttpProvider.dioGetRequestWithV2(ConstantBase.fetchTicketAgent, params: params);

      var response = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.fetchTicketAgent, params: params);

      return response;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  ///-- get Tag --//{{url}}api/v3/tag?page=1&limit=27&order_by=id:asc,groupid:desc
  Future getTags() async {
    url = 'tag';
    var params = {
      "page": 1,
      "limit": 10,
      "order_by": "id:asc,groupid:desc",
      "search": "type<like>ticket"
    };
    try {
      var db = await _apiDioHttpProvider.dioGetRequest(ConstantBase.fetchTags,
          params: params);
      return db;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  Future deleteMultiTicket(List<String> data) async {
    String outPut = '';
    outPut = data.reduce((value, element) => value + ',' + element);
    print('value outpuT $outPut');
    Map<String, String> params = {
      "data": outPut
    }; //{{url}}/api/v2/ticket/delete/mutiple
    try {
      return await _apiDioHttpProvider
          .dioDeleteRequest("v2/ticket/delete/mutiple", params: params);
    } on AppException catch (e) {
      print('error delete $e');
      return Future.error(e);
    }
  }

  Future getTagsCloseChat() async {
    url = 'tag';
    var params = {
      "page": 1,
      "limit": 10,
      "order_by": "id:asc,groupid:desc",
      "search": "type<like>ticket"
    };
    try {
      var db = await _apiDioHttpProvider.dioGetRequest(ConstantBase.fetchTags,
          params: params);
      return db;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  //-get labels
  Future getLables({int parent = 0, required int idParent}) async {
    url = 'label';
    Map<String, dynamic> params = {
      "page": 1,
      "limit": 13,
      "search": "parent<=>$parent"
    };
    try {
      var result = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getLabels, params: params);
      print('value of labels $result');
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future searchLablesAPI(String data, int level, int parent) async {
    url = 'label';
    Map<String, dynamic> params = {
      "page": 1,
      "limit": 13,
      "search": "level<=>$level,parent<=>$parent,name<like>$data"
    };
    try {
      var result = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getLabels, params: params);
      return result;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  // Future searchLablesAPI(String data) async {
  //   url = 'label';
  //   Map<String, dynamic> params = {
  //     "page": 1,
  //     "limit": 13,
  //     "search": "name<like>$data"
  //   };
  //   try {
  //     var result = await _apiDioHttpProvider
  //         .dioGetRequest(ConstantBase.getLabels, params: params);
  //     return result;
  //   } on AppException catch (e) {
  //     return Future.error(e.toString());
  //   }
  // }

  Future searchTagAPI(String data) async {
    url = 'tag';
    Map<String, dynamic> params = {
      "page": 1,
      "limit": 13,
      "order_by": "id:asc,groupid:desc",
      "search": "type<like>ticket,name<like>$data",
    };
    try {
      var result = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.fetchTags, params: params);
      return result;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future searchContactAPI(String value) async {
    try {
      // String url = 'contact';
      var params = {"search_all": value};
      //var params = {"search": "fullname<like>$value"};
      //searchContactAPI
      var res = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getContactsV2, params: params);
      return res;
    } catch (e) {
      return Future.error(e);
    }
  }

  Future createTicketTakeMeAPI(
      {required String title,
      required String idRequester,
      required int idAssign,
      required String content,
      required int idPriority,
      required int private,
      required String idCategory,
      String nameAssign = '',
      String nameRequester = '',
      String titleCategory = '',
      String nameTag = '',
      String nameLabel = '',
      // List<XFile>? images,
      List<XFile>? files,
      required String idTag,
      required String idLabel}) async {
    url = 'ticket';
    List<MultipartFile> dataImage = [];
    for (var filePath in files!) {
      var file = await MultipartFile.fromFile(filePath.path,
          filename: filePath.path.split('/').last);
      dataImage.add(file);
    }
    var formData = FormData.fromMap({
      'title': title,
      'content': content,
      'label': idLabel,
      'priority': idPriority,
      'private': private,
      'category': idCategory,
      'tags': idTag,
      'assign_agent': idAssign,
      'user_id': idRequester,
      'file[]': dataImage
      // 'file[]': dataImage,
    });
    try {
      // var respone =
      //     await _apiDioHttpProvider.dioPostRequestWithV2(ConstantBase.createTicketTakeMeAPI, body: formData);
      var respone = await _apiDioHttpProvider
          .dioPostRequest(ConstantBase.createTicketTakeMeAPI, body: formData);
      print('data response');
      print(respone.toString());
      return respone;
    } on AppException catch (e) {
      if (MyApp.network == NetworkStatus.disconnect) {
        List<String> file = [];
        for (var item in files) {
          file.add(item.path.toString());
        }
        saveDataLocal(title, titleCategory, nameTag, nameLabel, idAssign,
            idPriority, content, nameAssign, file, nameRequester, private);

        Map<String, dynamic> jsonData = {
          "title": title,
          "assign": "$idAssign",
          "priority": "$idPriority",
          "private": "$private",
          "category": idCategory,
          "tag": idTag,
          "label": idLabel,
          "user_id": idRequester,
          "content": content,
          "file": file
        };
        String ticketOff = PreferenceUtils.getString('ticketOff') ?? "";
        if (ticketOff != '') {
          var data = jsonEncode(jsonData);
          String newData = ticketOff + ',' + data;
          PreferenceUtils.setString('ticketOff', newData);

          String ticketOffs = PreferenceUtils.getString('ticketOff') ?? "";
          log('data ticketOff $ticketOffs');
        } else {
          //when data is empty // add new data
          var data = json.encode(jsonData);
          PreferenceUtils.setString('ticketOff', data);
          print('data json ticketOff  $data');
        }
        return Future.error(e);
      }
    }
  }

  Future createTicketAPI(
      {required String title,
      required DataContacts contact,
      required int idAssign,
      String nameAssign = '',
      String nameRequester = '',
      String titleCategory = '',
      String nameTag = '',
      String nameLabel = '',
      required String content,
      NewScreen newScreen = NewScreen.newticket,
      required int idPriority,
      required int private,
      int? parentId,
      required String idCategory,
      // List<XFile>? images,
      List<XFile>? files,
      required String? idTag,
      required String idLabel}) async {
    url = 'ticket';
    List<MultipartFile> dataImage = [];
    if (files != null) {
      for (var filePath in files) {
        var file = await MultipartFile.fromFile(filePath.path,
            filename: filePath.path.split('/').last);
        dataImage.add(file);
      }
    }
    var map = {
      'title': title,
      'content': content,
      'label': idLabel,
      'priority': idPriority,
      'category': idCategory,
      'tags': idTag,
      'private': private,
      'assign_agent': idAssign,
      'contact[name]': contact.fullname,
      'contact[phone]': contact.phone,
      'contact[facebook_id]': '',
      'contact[zalo_id]': '',
      'contact[email]': '',
      'file[]': dataImage,
    }; // 'parentId': newScreen == NewScreen.parentChild ? parentId : 0

    log('params post request :: $map');
    if (newScreen == NewScreen.parentChild) {
      map['parentId'] = parentId;
    }
    FormData formData = FormData.fromMap(map);
    try {
      var respone = await _apiDioHttpProvider
          .dioPostRequest(ConstantBase.createTicketTakeMeAPI, body: formData);
      print('data response ' + respone.toString());
      return respone;
    } on AppException catch (e) {
      print('bug when create ticket $e');
      if (MyApp.network == NetworkStatus.disconnect) {
        List<String> file = [];
        if (files != null) {
          for (var item in files) {
            file.add(item.path.toString());
          }
        }
        saveDataLocal(title, titleCategory, nameTag, nameLabel, idAssign,
            idPriority, content, nameAssign, file, nameRequester, private);
        Map<String, dynamic> jsonData = {
          "title": title,
          "assign": "$idAssign",
          "priority": "$idPriority",
          "private": "$private",
          "category": idCategory,
          "tag": idTag ?? "",
          "label": idLabel,
          "phone": contact.phone,
          "name": contact.fullname,
          "contactId": "${contact.id}",
          "content": content,
          "file": file
        };
        String ticketOff = PreferenceUtils.getString('ticketOff') ?? "";
        if (ticketOff != '') {
          String data = json.encode(jsonData);

          String newData = ticketOff + ',' + data;
          PreferenceUtils.setString('ticketOff', newData);

          //print value to check
          String ticketOffs = PreferenceUtils.getString('ticketOff') ?? "";
          log('data create Ticket API: $ticketOffs');
        } else {
          String data = json.encode(jsonData);
          PreferenceUtils.setString('ticketOff', data);
          print('data json ticketOff  $data');
        }
        return Future.error(e);
      } else {
        return Future.error(e);
      }
    }
  }

  void saveDataLocal(
      String title,
      String titleCategory,
      String nameTag,
      String nameLabel,
      int idAssign,
      int idPriority,
      String content,
      String nameAssign,
      List<String> file,
      String nameRequester,
      int private) {
    int idTicket = PreferenceUtils.getInt('idTicketOff') ?? 0;
    idTicket = idTicket + 1;
    var dataUser = locator<UserLocator>().getUser();
    PreferenceUtils.setInt('idTicketOff', idTicket);
    int date = int.parse(
        (DateTime.now().millisecondsSinceEpoch).toString().substring(0, 10));
    final ticket = Tickets(
        title: title,
        id: idTicket,
        status: "New",
        ticketId: "#**$idTicket",
        channel: "api",
        isDeleted: 0,
        assignAgent: idAssign,
        createby: dataUser.data_user.fullname,
        priority: idPriority,
        stringCategory: titleCategory,
        getTicketsComment:
            GetTicketsComment(content: content, contentSystem: content),
        datecreate: date,
        getTicketsAssign: GetTicketsAssign(fullname: nameAssign, id: idAssign),
        requesterInfo: RequesterInfo(
            fullname: dataUser.data_user.fullname,
            phone: '0909090909',
            email: dataUser.data_user.email));
    var encode = jsonEncode(ticket.toJson());
    //get data list Ticket and addpend more ticket to convert List -> show data on screen
    String ticketsOff = PreferenceUtils.getString('ticketsOff') ?? "";
    if (ticketsOff != '') {
      var data = jsonEncode(encode);
      String newData = ticketsOff + ',' + data;
      PreferenceUtils.setString('ticketsOff', newData);
      String ticketOffs = PreferenceUtils.getString('ticketsOff') ?? "";
      log('data ticketsOff $ticketOffs');
    } else {
      var data = json.encode(encode); //when data is empty // add new data
      PreferenceUtils.setString('ticketsOff', data);
      print('data json ticketsOff  $data');
    }
    //save data to IsarDB
    List<Attaments> attaments = [];
    for (var item in file) {
      Attaments data = Attaments(fileOriginal: item);
      attaments.add(data);
    }
    final ticketDetail = Ticketdetail(
        status: 'New',
        id: idTicket,
        // label: nameLabel,
        tags: [Tags(name: nameTag)],
        getTicketCategory: GetTicketCategory(
            childrenLevel1: ChildrenLevel(name: titleCategory)),
        requesterInfo: RequesterInfo(fullname: nameRequester),
        channel: 'api',
        ticketId: "#**$idTicket",
        title: title,
        priority: idPriority,
        getTicketLabel: Tags(name: nameLabel),
        assignAgent: idAssign,
        getTicketAssign: GetTicketAssign(id: idAssign, fullname: nameAssign),
        getTicketsDetail: [
          GetTicketsDetail(
              id: 1,
              content: content,
              audio: 'null',
              dateCreate: date,
              private: private,
              attaments: attaments,
              getTicketCreator:
                  GetTicketsCreator(fullname: dataUser.data_user.fullname))
        ]);
    IsarService().saveTicketDetail(ticketDetail);
  }

  Future getCategorys({int idParent = 0, String name = '', int? level}) async {
    url = 'ticketCategory';
    // Map<String, dynamic> params = {
    //   "search": "parent<=>$idParent,name<like>$name,level<=>$level"
    // };

    Map<String, dynamic> params;

    if (name == '') {
      params = {"search": "parent<=>$idParent"};
    } else {
      params = {"search": "parent<=>$idParent,name<like>$name"};
    }

    try {
      //var result = await _apiDioHttpProvider.dioGetRequest(url, params: params);
      var result = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getCategorys, params: params);
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future searchCategorys({String name = '', int? level}) async {
    url = 'ticketCategory';
    Map<String, dynamic> params = {"search": " name<like>$name,level<=>$level"};
    try {
      //var result = await _apiDioHttpProvider.dioGetRequest(url, params: params);
      var result = await _apiDioHttpProvider
          .dioGetRequest(ConstantBase.getCategorys, params: params);
      return result;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  //update Tags
  Future updateTags({required int idTicket, required int idTag}) async {
    url = 'tag/add/$idTicket';
    var params = {
      "tag": [idTag]
    };
    try {
      //var result = await _apiDioHttpProvider.dioPostRequest(url, body: params);
      var result = await _apiDioHttpProvider
          .dioPostRequest("${ConstantBase.updateTags}$idTicket", body: params);
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  //delete tags method:delete,param:{{url}}api/v3/tag/delete/4493/1138
  Future deleteTag({required int idTicket, required int idTag}) async {
    url = 'tag/delete/$idTicket/$idTag';
    try {
      //var rs = await _apiDioHttpProvider.dioDeleteRequest(url);
      var rs = await _apiDioHttpProvider
          .dioDeleteRequest('${ConstantBase.deleteTags}$idTicket/$idTag');
      print(rs.toString());
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future getMacros() async {
    try {
      Map<String, dynamic> body = {
        "page": "1",
        "order_by": "datecreate:desc,id:asc"
      };
      var rs =
          await _apiDioHttpProvider.dioGetRequest('v3/marco', params: body);
      return rs;
    } catch (e) {
      print('bug getMacros ' + e.toString());
      return Future.error(e);
    }
  }

  Future createPhoneContact(String phone, int id) async {
    try {
      Map<String, dynamic> body = {
        "phone": {"value": phone}
      };
      var rs = await _apiDioHttpProvider
          .dioPutRequest('v2/contact/special-update/$id', params: body);
      print('this is data from updateNewPhone ' + rs.toString());
      return rs;
    } catch (e) {
      print('bug createPhoneContact ' + e.toString());
      return Future.error(e);
    }
  }

  Future getTicketContact(int id) async {
    try {
      var param = {
        'limit': 100,
        'order_by': "id:desc",
        'mergeType': true
        // 'datetime': filterTimeFilter.time,
        // 'search': 'status<like>${filterTicketStatus.status}'
      };
      //{{url}}/api/v2/contact/ticket/1047?page=1&order_by=id:desc&limit=20&mergeType=true
      var res = await _apiDioHttpProvider.dioGetRequest(
          '${ConstantBase.filterTicketsContactApi}$id',
          params: param);
      if (res != null) {
        print("RESULT getTicketContact");
        return res;
      }
    } on AppException catch (e) {
      print("RESULT error $e");
      return Future.error(e);
    }
  }

  Future mergeTicket(
      List<int> listId, String content, String eventId, int idTicket) async {
    try {
      // List<String> ids = [];
      // listId.removeAt(0);
      // listId.map((e) => ids.add(e.toString())).toList();
      // print(ids.runtimeType);
      var param = {"subId": listId, "eventId": eventId, "content": content};
      var res = await _apiDioHttpProvider
          .dioPostRequest('v3/ticket/ticketMerge/$idTicket', body: param);
      if (res != null) {
        print("RESULT mergeTicket");
        return res;
      }
    } on AppException catch (e) {
      print('this is bug mergeticketAPI $e');
      return Future.error(e);
    }
  }

//{{url}}api/v3/link/ticket/4574
  //    "TicketIds":[4598,4500]
  Future linkTicket(List<int> listId, int idTicket) async {
    try {
      // List<String> ids = [];
      // listId.removeAt(0);
      // listId.map((e) => ids.add(e.toString())).toList();
      // print(ids.runtimeType);
      var param = {"TicketIds": listId};
      var res = await _apiDioHttpProvider
          .dioPostRequest('v3/link/ticket/$idTicket', body: param);
      if (res != null) {
        print("RESULT linkTicket $res");
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  getTemplateMessage(String? data,
      {int? page = 1, bool searchShortCut = false}) async {
    try {
      var param = {
        "page": page,
        'limit': searchShortCut ? 100 : 10,
        'search': searchShortCut
            ? 'key_word<like>$data'
            : data != null && data.contains('/')
                ? 'key_word<like>${data.replaceAll('/', '')}'
                : "title<like>${data ?? ""}"
      }; //{{url}}api/v3/sample-message?page=1&limit=10
      var res = await _apiDioHttpProvider.dioGetRequest('v3/sample-message',
          params: param);
      if (res != null) {
        print("RESULT getTemplateMessage $res");
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future fetchEventForm() async {
    //{{url}}api/v3/eventTicket/6976
    try {
      var res = await _apiDioHttpProvider.dioGetRequest('v3/event/eventForm');
      print("fetchEventForm --------------");
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future fetchListEvent(String idTicket, {String? filter}) async {
    Map<String, dynamic> params = {
      "event_status": filter == null
          ? {}
          : filter == 'publish'
              ? 'publish'
              : 'disabled',
      "limit": 50
    };
    print('fetchListEvent params $params');
    //{{url}}api/v3/eventTicket/6976
    try {
      var res = await _apiDioHttpProvider
          .dioGetRequest('v2/eventTicket/$idTicket', params: params);
      print("fetch event fetchListEvent $res");
      return res;
    } on AppException catch (e, st) {
      log('bug fetch list event $e ');
      return Future.error(e);
    }
  }

  Future<void> createEvent(NewEvent data,
      {bool update = false, bool changeState = false}) async {
    final params = {
      "event_title": data.eventTitle,
      "event_type": data.eventType,
      "note": data.note,
      "event_location": data.eventLocation,
      "remind_time": data.remindTime,
      "remind_type": data.remindType,
      "ticket_id": data.ticketId,
      "event_assign_team": data.assignTeam,
      "event_assign_agent": data.assignAgent,
    };
    print(
        'params create event: update:$update / changeState:$changeState / $params');
    if (update) {
      try {
        print('params update dioPostRequest: $params');
        var res = await _apiDioHttpProvider
            .dioPutRequest('v2/eventTicket/${data.eventId}', params: params);
        print('create event $res');
        return res;
      } on AppException catch (e) {
        return Future.error(e);
      }
    } else {
      if (changeState) {
        params['event_status'] = 'disabled';
        try {
          var res = await _apiDioHttpProvider
              .dioPutRequest('v2/eventTicket/${data.eventId}', params: params);
          print('delete event $res');
          return res;
        } on AppException catch (e) {
          print('error event_status $e');
          return Future.error(e);
        }
      } else {
        print('params dioPostRequest: $params');
        try {
          var res = await _apiDioHttpProvider.dioPostRequest('v2/eventTicket',
              body: params);
          print('create event $res');
          return res;
        } on AppException catch (e) {
          return Future.error(e);
        }
      }
    }
  }

  deleteEvent(String id) async {
    //{{url}}api/v3/event/6612
    try {
      // var res = await _apiDioHttpProvider.dioDeleteRequest('v3/event/$id');
      var res = await _apiDioHttpProvider.dioDeleteRequest('v3/event/$id');
      print('deleteEvent event $res');
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

//action update event ticket
  updateEvent(NewEvent data) async {
    //{{url}}api/v3/event/6612
    final params = {
      "event_title": data.eventTitle,
      "event_type": data.eventType,
      "note": data.note,
      "event_location": data.eventLocation,
      "remind_time": data.remindTime,
      "remind_type": data.remindType,
      "ticket_id": data.ticketId
    };
    try {
      var res = await _apiDioHttpProvider
          .dioPutRequest('v3/event/${data.ticketId}', params: params);
      print('updateEvent event $res');
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future getContactByPhone(String phone) async {
    try {
      var params = {'search': 'phone<=>$phone'};
      var res =
          await _apiDioHttpProvider.dioGetRequest('v2/contact', params: params);
      print('Result getContactByPhone :::: $params :: DATA: $res');
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future click2Call(String ticketId, String extension, String phone) async {
    try {
      var params = {
        'ticket_id': ticketId,
        'extension': extension,
        'phone': phone,
      };
      var res = await _apiDioHttpProvider.dioPostRequest('v2/ticket/click2call',
          params: params);
      print('Result click2Call :::: $params :: DATA: $res');
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }
}
