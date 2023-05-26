import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/libs/src/sanity_check.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/ticket/ticket/tickets.dart';
import 'package:midesk/network/app_exception.dart';

import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../model/home/ticket/ticket/ticket_model.dart';
import '../../model/user/User.dart';
import '../../network/rest_api.dart';
import '../../utils/preference_utils.dart';

class TicketAPI {
  final _apiDioHttpProvider = DioHttpProvider();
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
        'datetime': filterTimeFilter.time,
        'search_or': 'status<like>${filterTicketStatus.status}'
      };
      var res = await _apiDioHttpProvider
          .dioGetRequestWithV2('contact/ticket/$id', params: param);
      if (res != null) {
        return res;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future classifyCommentApi(
      {required ClassifyComment classify,
      required String content,
      required int idTicket}) async {
    int data = 1;
    String main = 'ticket/comment/$idTicket';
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

  var subfield = {"sub_field": "field:contact,field:creator,field:assign"};
  Future filterTicket(
      {TicketsFilter? filter, int page = 1, required int id}) async {
    Map<String, dynamic> params = {
      'page': page,
      'sub_field': 'field:detail,field:contact,field:assign'
    };
    print('page.toInt()');
    print(page.toInt());

    Map<String, dynamic> params2;
    url = 'ticket';

    switch (filter) {
      case TicketsFilter.unassigned:
        params2 = {
          'order_by': 'id:DESC',
          'search': 'assign_agent<=>0,assign_team<=>0'
        };
        url;
        params.addAll(params2);
        break;
      case TicketsFilter.unresolvedDepartment:
        params2 = {
          'sub_field': 'field:detail,field:contact,field:assign',
          'order_by': 'id:desc,groupid:desc',
          'search_or': 'status<like>pending,status<like>open,status<like>new'
        };
        url;
        params.addAll(params2);
        break;
      case TicketsFilter.yourUnresolved:
        params2 = {
          'filed': 'tag,createby',
          'order_by': 'groupid:desc,dateupdate:desc',
          // 'order_by': 'id:desc,groupid:desc',
          'search': 'assign_agent<like>$id',
          'search_or':
              'status<like>pending,status<like>open,status<like>new,createby<=>$id'
        };
        url = 'getall/ticket';
        params.addAll(params2);
        break;
      case TicketsFilter.pending: //{{url}}api/v2/pending/ticket?page=2&limit=1
        params2 = {'order_by': 'id:desc'};
        url = 'pending/ticket';
        params.addAll(params2);
        break;
      case TicketsFilter.processed:
        params2 = {
          'order_by': 'id:desc,groupid:desc',
          'field': 'tag',
          'search_or': 'status<like>solved'
        };
        url;
        params.addAll(params2);
        break;
      case TicketsFilter.follow:
        params2 = {};
        url = 'ticket/ticketFollow/$id';
        params.addAll(params2);
        break;
      case TicketsFilter.created:
        params2 = {'order_by': 'id:DESC', 'search': 'createby<like>$id'};
        url;
        params.addAll(params2);
        break;
      case TicketsFilter.closed:
        params2 = {
          //{{url}}api/v2/getall/ticket?page=1&limit=5&order_by=id:desc,groupid:desc&field=tag,createby&search_or=status<like>closed
          'order_by': 'id:DESC',
          // 'search': 'assign_agent<=>$id,status<like>closed',
          'search_or': 'status<like>closed',
          'groupid': 'desc&field=tag,createby'
        };
        url;
        params.addAll(params2);
        break;
      case TicketsFilter.deleted:
        params2 = {
          'order_by': 'id:DESC',
        };
        url = 'deleteList/ticket';
        params.addAll(params2);
        break;
      default:
        url = 'deleteList/ticket';
        params2 = {
          'order_by': 'id:DESC',
        };
        params.addAll(params2);

        break;
    }
    try {
      var res =
          await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);
      // if (res != null) {
      return res;
      // }
      // return {};
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

// new ticket - fetch requester
  Future fetchRequesterAPI() async {
    var params = {'order_by': 'id:asc,contact_id:desc', 'limit': 100};
    var res = await _apiDioHttpProvider.dioGetRequestWithV2('contact',
        params: params);
    if (res != null) {
      print('result api contacts');
      print(res.toString());
      return res;
    }
    return {};
  }

  //ticket-details
  Future<bool> updateRequesterDetail(
      {required int id, required int idTicket}) async {
    bool? db;
    try {
      var body = {'contact_id': id};
      await _apiDioHttpProvider.dioPutRequest('ticket/$idTicket', body: body);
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
      await _apiDioHttpProvider.dioPostRequest('contact', body: body);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future updateTicketApi({
    required Ticketdetail status,
    required int id,
  }) async {
    var result = await _apiDioHttpProvider.dioPutRequest('ticket/$id', body: {
      // jsonEncode({
      "priority": status.priority,
      "status": status.status,
      // })
    }); //body: json.encode(object.toJson)

    print('KET QUA' + result.toString());
    return result;
    // params: {'status': status},
  }

  Future updateAssignAgentTicket({
    required int idAgent,
    required int id,
  }) async {
    try {
      var result = await _apiDioHttpProvider.dioPutRequest('ticket/$id', body: {
        // jsonEncode({
        "assign_agent": idAgent,
        // })
      }); //body: json.encode(object.toJson)

      print('KET QUA' + result.toString());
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
      var result =
          await _apiDioHttpProvider.dioPutRequestWithV2('ticket/$id', body: {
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
    var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap);
    var id = user.data_user.agent_id;
    try {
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
        "private": classifys?.index,
        data: idRequester,
        'assign_agent': idAgent,
        'file[]': files
        // 'file[]': dataImage,
      });
      var result = await _apiDioHttpProvider
          // .dioPutRequest('ticket/$idTicket', body: {
          .dioPostRequestWithV2('ticket/updateWithFile/$idTicket',
              body: formData);

      print('KET QUA' + result.toString());
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

//{{url}}api/v3/ticket/5770
  Future removeTicketApi({required int id}) async {
    try {
      var result =
          await _apiDioHttpProvider.dioDeleteRequestWithV2('ticket/$id');

      print('Result from server ' + result.toString());
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
    // params: {'status': status},
  }

  Future filterTicketAPI(TicketsFilter filter, int limit) async {
    var params = {
      'page': 1,
      'limit': limit,
      'order_by': 'id:DESC',
    };
    var res = await _apiDioHttpProvider.dioPostRequestWithV2('ticket',
        params: params);
    print('ketqua');
    print(res.toString());
    if (res != null) {
      return res;
    }
    return {};
  }

  Future<Map<String, dynamic>> getTicketDetail(String id) async {
    try {
      url = 'ticket/$id';
      var res = await _apiDioHttpProvider.dioGetRequestWithV2(url);
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  reStoreTicketApi(int id) async {
    try {
      url = 'ticket/revive/$id';
      var rs = await _apiDioHttpProvider.dioGetRequestWithV2(url);
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

//{{url}}api/v2/total/ticket
  getTotalTicket() async {
    url = 'total/ticket';
    var res = await _apiDioHttpProvider.dioGetRequestWithV2(url);
    return res;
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
      var res =
          await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);
      return res;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  /*--Get List Department--*/
  Future fetchDepartmentsApi() async {
    url = 'team';
    var params = {
      'page': 1,
      "limit": 10,
      "order_by": "team_id:asc,groupid:desc"
    };
    var response = await _apiDioHttpProvider.dioGetRequest(url, params: params);
    if (response != null) {
      return response;
    }
    return;
  }

  ///-Get Tags
  Future<Tags> fetchTags() async {
    url = 'tag';
    var param = {
      'order_by': 'id:asc,groupid:desc',
      'search': 'type<like>ticket'
    };
    try {
      var data =
          await _apiDioHttpProvider.dioGetRequestWithV2(url, params: param);
      return Tags.fromJson(data['data']);
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  ///--- Get Agent by id Department--
  Future fetchAgentByDepartmentApi({required int id}) async {
    url = 'team/agent/$id';
    try {
      var response = await _apiDioHttpProvider.dioGetRequest(url);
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
      var response =
          await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);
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
      var db = await _apiDioHttpProvider.dioGetRequest(url, params: params);
      return db;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  //-get labels
  Future getLables({int idParent = 0}) async {
    url = 'label';
    Map<String, dynamic> params = {
      "page": 1,
      "limit": 13,
      "search": "parent<=>$idParent"
    };
    try {
      var result = await _apiDioHttpProvider.dioGetRequest(url, params: params);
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
      var result = await _apiDioHttpProvider.dioGetRequest(url, params: params);
      return result;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future searchTagAPI(String data) async {
    url = 'tag';
    Map<String, dynamic> params = {
      "page": 1,
      "limit": 13,
      "order_by": "id:asc,groupid:desc",
      "search": "type<like>ticket,name<like>$data",
    };
    try {
      var result = await _apiDioHttpProvider.dioGetRequest(url, params: params);
      return result;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future searchContactAPI(String value) async {
    try {
      String url = 'contact';
      var params = {"search": "fullname<like>$value"};
      var res =
          await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);

      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future createTicketTakeMeAPI(
      {required String title,
      required String idAgent,
      required int idAssign,
      required String content,
      required int idPriority,
      required int private,
      required String idCategory,
      // List<XFile>? images,
      List<XFile>? files,
      required String idTag,
      required String idLabel}) async {
    url = 'ticket';
    var dataImage = [];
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
      'user_id': idAgent,
      'file[]': dataImage
      // 'file[]': dataImage,
    });

    try {
      var respone =
          await _apiDioHttpProvider.dioPostRequestWithV2(url, body: formData);
      print('data response');
      print(respone.toString());
      return respone;
    } on AppException catch (e) {
      print('day la status code ' + e.errorCode.toString());
      return Future.error(e);
    }
  }

  Future createTicketAPI(
      {required String title,
      required DataContacts contact,
      required int idAssign,
      required String content,
      required int idPriority,
      required int private,
      required String idCategory,
      // List<XFile>? images,
      List<XFile>? files,
      required String idTag,
      required String idLabel}) async {
    url = 'ticket';
    var dataImage = [];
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
      // 'file[]': dataImage,
    });

    try {
      var respone =
          await _apiDioHttpProvider.dioPostRequestWithV2(url, body: formData);
      print('data response');
      print(respone.toString());
      return respone;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future getCategorys({int idParent = 0, String name = '', int? level}) async {
    url = 'ticketCategory';
    Map<String, dynamic> params = {
      "search": "parent<=>$idParent"
      // "search": "parent<=>$idParent,name<like>$name,level<=>$level"
    };
    try {
      var result = await _apiDioHttpProvider.dioGetRequest(url, params: params);
      return result;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  Future searchCategorys({String name = '', int? level}) async {
    url = 'ticketCategory';
    Map<String, dynamic> params = {"search": "name<like>$name,level<=>$level"};
    try {
      var result = await _apiDioHttpProvider.dioGetRequest(url, params: params);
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
      var result = await _apiDioHttpProvider.dioPostRequest(url, body: params);
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  //delete tags method:delete,param:{{url}}api/v3/tag/delete/4493/1138
  Future deleteTag({required int idTicket, required int idTag}) async {
    url = 'tag/delete/$idTicket/$idTag';
    try {
      var rs = await _apiDioHttpProvider.dioDeleteRequest(url);
      print(rs.toString());
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }
}
