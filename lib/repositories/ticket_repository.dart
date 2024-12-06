// ignore_for_file: unused_catch_clause

import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/model/chat/TemplateMess.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket/channel1.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket/tickets.dart';
import 'package:midesk/network/api_provider/ticket_api.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/utils/app_string.dart';
import '../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../model/home/contacts/contacts.dart';
import '../model/home/ticket/ticket/category.dart';
import '../model/home/ticket/ticket/event_ticket.dart';
import '../model/home/ticket/ticket/item_event.dart';
import '../model/home/ticket/ticket/tags.dart';
import '../network/rest_api.dart';
import '../screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import '../service/service_singleton.dart';
import '../utils/components/widgets/nested_menu_dialog.dart';

class TicketRepository {
  TicketAPI api = TicketAPI();

  final _apiDioHttpProvider = locator<DioHttpProvider>();

  Future getTotalTicketRepo() async {
    try {
      var rs = await api.getTotalTicket();
      print('data count $rs');
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on BadRequestException {
    //   return Future.error('Data already exists!');
    // } on ManyRequestException {
    //   return Future.error('Many requester to server');
    // } on PageNotFoundException {
    //   return Future.error(AppString.textSearchFailNameContact);
    // }
  }

  fetchIdFollow(int id) async {
    try {
      return await api.fetchIdFollow(id);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future fetchChannels() async {
    var rs = await api.fetchChannels();
    var kq = (rs['data']['data'] as List).map((e) => DataChannel.fromJson(e)).toList();
    print('LIST CHANNEL: $kq ======================================================>');
    return kq;
  }

  Future<dynamic> getTicketFilter(TicketsFilter? filter, String? startDate, String? endDate, String? priority, List<String>? status,
      String? requesterId, String? assignAgents, String? departmentId) async {
    Map<String, dynamic> params = {};
    params['page'] = 1;
    params['limit'] = 10;
    params['order_by'] = 'id:desc';

    if (startDate != null && endDate != null) {
      params['date'] = '$startDate<=>$endDate';
    }

    if (status != null && status.isNotEmpty) {
      String stringField = '';
      for (int i = 0; i < status.length; ++i) {
        if (i < status.length - 1) {
          stringField += 'status<like>${status[i].toLowerCase()},';
        } else {
          stringField += 'status<like>${status[i].toLowerCase()}';
        }
      }
      params['search_or'] = stringField;
    }

    if (departmentId != null || requesterId != null || assignAgents != null || priority != null) {
      params['search'] = "";
    }

    if (departmentId != null) {
      params['search'] += 'assign_team<=>$departmentId,';
    }

    if (requesterId != null) {
      params['search'] += 'requester<=>$requesterId,';
    }

    if (assignAgents != null) {
      params['search'] += 'assign_agent<=>$assignAgents,';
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

    if (params['search'] != null && params['search'].toString().endsWith(',')) {
      String stringSearch = params['search'].toString();
      stringSearch = stringSearch.substring(0, stringSearch.length - 1);
      print("STRINGGGGG: $stringSearch");
      params['search'] = stringSearch;
    }
    final res = (await api.filterTickets(params));
    return res;
  }

//create ticket
  Future createTicketRepo(
      {required String title,
      required DataContacts contact,
      required int idAssign,
      required String content,
      required int idPriority,
      String nameAssign = '',
      String nameRequester = '',
      String titleCategory = '',
      String nameTag = '',
      String nameLabel = '',
      int? parentId,
      required int private,
      required String idCategory,
      NewScreen newScreen = NewScreen.newticket,
      // List<XFile>? images,
      List<XFile>? file,
      required String idTag,
      required String idLabel}) async {
    return await api
        .createTicketAPI(
            title: title,
            newScreen: newScreen,
            nameRequester: nameRequester,
            nameAssign: nameAssign,
            nameLabel: nameLabel,
            nameTag: nameTag,
            titleCategory: titleCategory,
            contact: contact,
            parentId: parentId,
            idAssign: idAssign,
            content: content,
            private: private,
            // images: images,
            files: file,
            idPriority: idPriority + 1,
            idCategory: idCategory,
            idTag: idTag,
            idLabel: idLabel)
        .onError((AppException error, stackTrace) {
      return Future.error(error);
    });
  }

  Future searchContactsRepo(String data) async {
    try {
      var rs = await api.searchContactAPI(data);
      var res = Contacts.fromJson(rs['data']);
      print('search requester after create new $rs');
      return res;
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException {
    //   return Future.error(AppString.textInternetFail);
    // } on BadRequestException {
    //   return Future.error('Data already exists!');
    // } on ManyRequestException {
    //   return Future.error('Many requester to server');
    // } on PageNotFoundException {
    //   return Future.error(AppString.textSearchFailNameContact);
    // } on SyntaxRequestException {
    //   return Future.error('Character length error! Characters must be more than 6');
    // }
  }

  Future createTicketTakeMeRepo(
      {required String title,
      required String idRequester,
      required int idAssign,
      required String content,
      String nameAssign = '',
      String nameRequester = '',
      String nameTag = '',
      String nameLabel = '',
      String titleCategory = '',
      required int idPriority,
      required int private,
      required String idCategory,
      // List<XFile>? images,
      List<XFile>? file,
      required String idTag,
      required String idLabel}) async {
    return await api
        .createTicketTakeMeAPI(
            title: title,
            nameAssign: nameAssign,
            idRequester: idRequester,
            private: private,
            titleCategory: titleCategory,
            idAssign: idAssign,
            nameLabel: nameLabel,
            content: content,
            nameTag: nameTag,
            nameRequester: nameRequester,
            // images: images,
            files: file,
            idPriority: idPriority + 1,
            idCategory: idCategory,
            idTag: idTag,
            idLabel: idLabel)
        .onError((AppException error, stackTrace) {
      return Future.error(error);
    });
  }

  Future<List<NestedMenuItem>> getLabels({int idParent = 0}) async {
    try {
      var data = await api.getLables(idParent: idParent);
      return (data['data']['data'] as List).map((e) => NestedMenuItem.fromJson(e)).toList();
    } on AppException catch (e) {
      print('this is CATCH getLabels$e');
      Future.error(e.toString());
    }
    return [NestedMenuItem.empty()];
  }

  //search Requester

  //new Ticket - get requester
  Future<Contacts> fetchRequester({String? name}) async {
    try {
      var data = await api.fetchRequesterAPI(name: name);
      var result = Contacts.fromJson(data['data']);
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<Datas1> searchMergeTicket({int? id, String requester = ''}) async {
    try {
      var data = await api.searchMergeTicket(id: id, requester: requester);

      if (data['data'] != []) {
        var tickets = Datas1.fromJson(data['data']);
        // var result = Contacts.fromJson(data['data']);
        return tickets;
      } else {
        return Datas1.empty();
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<List<Tickets>> fetchParentChild(int id) async {
    try {
      var data = await api.fetchParentChild(id);
      List<Tickets> result = data['data']['data'] != null ? (data['data']['data'] as List).map((e) => Tickets.fromRawJson(e)).toList() : [];
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  //ticket-details
  Future<bool> updateRequesterTicketDetail({required int id, required int idTicket}) async {
    var updated = await api.updateRequesterDetail(id: id, idTicket: idTicket).onError((AppException error, stackTrace) {
      return Future.error(error);
    });
    return updated;
  }

  //new ticket - post requester
  Future createRequesterRepo(DataContacts contact) async {
    try {
      return await api.createRequesterAPI(contact);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<dynamic> uploadFile(List<XFile> filePaths, int id) async {
    var data = [];
    String url = 'ticket/attachfile/$id';
    for (var filePath in filePaths) {
      var file = await MultipartFile.fromFile(filePath.path, filename: filePath.path.split('/').last);
      data.add(file);
    }
    var reqData = FormData.fromMap({'file[]': data});
    try {
      var response = await _apiDioHttpProvider.dioPostRequest(url, body: reqData);
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<dynamic> uploadImage(List<XFile>? filePaths, int id) async {
    var data = [];
    String url = 'ticket/attachfile/$id';
    for (var filePath in filePaths!) {
      var file = await MultipartFile.fromFile(filePath.path, filename: filePath.path.split('/').last);
      data.add(file);
    }
    var reqData = FormData.fromMap({'file[]': data});
    try {
      var response = await _apiDioHttpProvider.dioPostRequest(url, body: reqData);
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<Ticketdetail> fetchTicketDetailCloseChat(String id) async {
    print('id fetchTicketDetailCloseChat::: $id');
    try {
      var rs = await api.getTicketDetailCloseChat(id);
      var data = rs['data'];
      log('res my data ticket  $data');
      if (data == [] || data.isEmpty) {
        return Ticketdetail.empty();
      } else {
        var tickets = Ticketdetail.fromJson(rs['data']);

        return tickets;
      }
    } on AppException catch (e) {
      print('my data ticket $e =>id $id');
      return Future.error(e);
    }
    // on TimeOutException catch (e) {
    //   return Future.error(e.message);
    // } on PageNotFoundException {
    //   return Future.error('Page not found');
    // } on ManyRequestException {
    //   return Future.error('Many requester to Server');
    // } on BadRequestException {
    //   return Future.error("Bad Request");
    // }
  }

  Future<Datas1> getTicketContact(int id) async {
    try {
      var rs = await api.getTicketContact(id);
      if (rs['data']['data'] == []) {
        return const Datas1.empty();
      } else {
        var tickets = Datas1.fromJson(rs['data']);
        return tickets;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException catch (e) {
    //   return Future.error(e.message);
    // } on PageNotFoundException {
    //   return Future.error('Page not found');
    // } on ManyRequestException {
    //   return Future.error('Many requester to Server');
    // } on BadRequestException {
    //   return Future.error("Bad Request");
    // } catch (e) {
    //   print('BUg getTicketContact $e');
    //   return Future.error(e);
    // }
  }

  Future<Ticketdetail> fetchTicketDetail(String id) async {
    try {
      var rs = await api.getTicketDetail(id);
      var tickets = Ticketdetail.fromJson(rs['data']);
      return tickets;
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException catch (e) {
    //   return Future.error(e.message);
    // } on PageNotFoundException {
    //   return Future.error('Page not found');
    // } on ManyRequestException {
    //   return Future.error('Many requester to Server');
    // } on BadRequestException {
    //   return Future.error("Bad Request");
    // }
  }

  Future reStoreTicketRepo(int id) async {
    try {
      var result = await api.reStoreTicketApi(id);
      return result;
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on PageNotFoundException {
      return Future.error('Restore failed !');
    } on ManyRequestException {
      return Future.error('Many requester to Server');
    } on BadRequestException {
      return Future.error("Bad Request");
    }
  }

  Future fetchTicketsRepo({
    required TicketsFilter filter,
    bool isLoadMore = false,
    required int datecreate,
    int page = 1,
    String? idAssign,
    String? valueChannel,
    String? timeStart,
    String? timeEnd,
    String? isSelectDateMost,
    String? isSelectNoDateMost,
    String? ticketId,
    String? priority,
    String? status,
    bool isFilterAdvance = false,
    String? requesterId,
    String? departmentId,
    String? date,
  }) async {
    try {
      var result = await api.filterTicket(
          filter: filter,
          page: page,
          isLoadMore: isLoadMore,
          assigneeId: idAssign,
          timeStart: timeStart,
          timeEnd: timeEnd,
          datecreate: datecreate,
          ticketId: ticketId,
          isFilterAdvance: isFilterAdvance,
          valueChannel: valueChannel,
          date: date,
          isSelectNoDateMost: isSelectNoDateMost,
          isSelectDateMost: isSelectDateMost,
          status: status,
          departmentId: departmentId,
          priority: priority,
          requesterId: requesterId);
      return result;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future classComment({required ClassifyComment classifyComment, required String content, required int idTicket}) async {
    try {
      var rs = await api.classifyCommentApi(classify: classifyComment, content: content, idTicket: idTicket);
      return rs;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  Future removeTicketRepo({required int id}) async {
    try {
      var rs = await api.removeTicketApi(id: id);
      return rs;
    } on TimeOutException catch (e) {
      return Future.error(e.message);
    } on PageNotFoundException {
      return Future.error('Page not found');
    } on ManyRequestException {
      return Future.error('Many requester to Server');
    } on BadRequestException {
      return Future.error("Bad Request");
    } catch (e) {
      return Future.error(e);
    }
  }

  Future updateTicketRepoStatusPriority({required int id, required Ticketdetail data}) async {
    try {
      var rs = await api.updateTicketApi(status: data, id: id);
      return rs;
    } on Exception {}
  }

  Future updateTicketRepo({required int id, String? data, int? idLabel, int? idCategory, int? idRequester}) async {
    try {
      var rs = await api.updateTicketApi2(id: id, status: data, idLabel: idLabel, idCategory: idCategory, idRequester: idRequester);
      return rs;
    } on TimeOutException {
      return Future.error('Cannot communication to server');
    } on PageNotFoundException {
      return Future.error(AppString.textUpdateLabelFailed);
    } on ManyRequestException {
      return Future.error('Many requester to Server');
    } on BadRequestException {
      return Future.error("Bad Request");
    }
  }

  Future updateTicket(
      {required String title,
      required String content,
      required int priority,
      required String status,
      required int category,
      ClassifyComment? classifys,
      required List<XFile> files,
      required int idRequester,
      required int idAgent,
      required int idTicket}) async {
    try {
      var data = [];
      for (var filePath in files) {
        var file = await MultipartFile.fromFile(filePath.path, filename: filePath.path.split('/').last);
        data.add(file);
      }
      var rs = await api.updateTicketAPI(
          category: category,
          files: data,
          classifys: classifys ?? ClassifyComment.public,
          content: content,
          idAgent: idAgent,
          idRequester: idRequester,
          idTicket: idTicket,
          priority: priority,
          status: status,
          title: title);
      return rs;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future createCloseChat(
      {required String title,
      required String content,
      required int priority,
      required String status,
      required int category,
      required int idRequester,
      required int idAgent,
      required int idTicket,
      required List<String> idTags,
      required List<String> idCate}) async {
    try {
      var rs = await api.createCloseChat(
          idCate: idCate,
          category: category,
          content: content,
          idTags: idTags,
          idAgent: idAgent,
          idRequester: idRequester,
          idTicket: idTicket,
          priority: priority,
          status: status,
          title: title);
      return rs;
    } on TimeOutException catch (e) {
      return Future.error(e.message);
    } on PageNotFoundException {
      return Future.error('Page not found');
    } on ManyRequestException {
      return Future.error('Many requester to Server');
    } on BadRequestException {
      return Future.error("Bad Request");
    } catch (e) {
      return Future.error(e);
    }
  }

  Future updateAssignAgentTicket({required int id, required int idAgent}) async {
    var rs = await api.updateAssignAgentTicket(id: id, idAgent: idAgent).onError((AppException e, stackTrace) {
      return Future.error(e);
    });
    return rs;
  }

  Future<Datas1> fetchTicketContacts(
      {int? id, required int page, required FilterTimeTicketContact filter, required FilterTicketStatus filterTicketStatus}) async {
    try {
      var response = await api.filterTicketsContactApi(id: id ?? 0, page: page, filterTimeFilter: filter, filterTicketStatus: filterTicketStatus);
      return Datas1.fromJson(response['data']);
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException {
    //   return Future.error('Cannot communication to server');
    // } on PageNotFoundException {
    //   return Future.error('Page not found');
    // } on ManyRequestException {
    //   return Future.error('Many requester to Server');
    // } on BadRequestException {
    //   return Future.error("Bad Request");
    // }
  }

//-- fetch list department --//
  Future<List<dynamic>> fetchDepartmentsRepo() async {
    try {
      var response = await api.fetchDepartmentsApi();
      return response['data']['data'];
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  //-- fetch list department --//
  Future fetchDepartmentsRepoNewTicket({String? name}) async {
    try {
      var response = await api.fetchDepartmentsApi(name: name);
      return response;
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<List<DataContacts>> fetchAgentByNameRepo(String name) async {
    final response = await api.fetchAgentByNameApi(name);
    List<dynamic> listRaw = response['data']['data'];
    print(listRaw);
    List<DataContacts> data = [];
    for (int i = 0; i < listRaw.length; ++i) {
      data.add(DataContacts.fromJson(listRaw[i]));
    }
    return data;
  }

  //-- get agent by department --//
  Future fetchAgentByDepartmentRepo({required int id}) async {
    try {
      var response = await api.fetchAgentByDepartmentApiNewTicket(id: id);
      return response['data'];
    } on AppException catch (e) {
      Future.error(e.toString());
      return [];
    }
  }

  //-- get agent by department --//
  Future fetchAgentByDepartmentNewTicket({required int id}) async {
    try {
      var response = await api.fetchAgentByDepartmentApiNewTicket(id: id);
      return response['data'];
    } on AppException catch (e) {
      Future.error(e.toString());
      return [];
    }
  }

  Future<List<DataContacts>> fetchAgentByTeamRepoTicket({required int id}) async {
    try {
      List<dynamic> response = await api.fetchAgentByDepartmentApi(id: id);
      List<DataContacts> data = [];
      for (int i = 0; i < response.length; ++i) {
        data.add(response[i]);
      }
      return data;
    } on AppException catch (e) {
      Future.error(e.toString());
      return [];
    }
  }

// get ticket by agent
  Future getTicketByAgent({required int idAgent, required int idDepartment}) async {
    try {
      var res = await api.fetchTicketAgent(idAgent: idAgent, idDepartment: idDepartment);
      return res;
      // var data = ListTicket.fromRawJson(res['data']);
      // return ListTicket(data: data.data, to: data.to);
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  //--get ticket by department
  Future getTicketByDepartmentRepo({required int id}) async {
    try {
      var response = await api.getTicketByDepartment(id: id);
      var data = (response['data']['data'] as List).map((e) => Tickets.fromRawJson(e)).toList();
      return data;
      // return response['data']['data'];
    } on PageNotFoundException catch (e) {
      print(e.message);
      return Future.error('Page not found');
    } on ManyRequestException catch (e) {
      print(e.message);
      return Future.error('Many requester to Server');
    } on BadRequestException catch (e) {
      print(e.message);
      return Future.error("Bad Request");
    } on TimeOutException catch (e) {
      print(e.message);
      return Future.error(AppString.textInternetFail);
    } on UnauthorisedException catch (e) {
      print(e.message);
      return Future.error(e);
    }
  }

//--get tags --
  Future<List<Tags>> getTagsRepo() async {
    try {
      var res = await api.getTags();
      // return res['data']['data'];
      List<Tags> data = (res['data']['data'] as List).map((e) => Tags.fromJson(e)).toList();
      return data;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
    return [];
  }

  //delete tickets
  Future deleteMultiTicket(List<String> value) async {
    try {
      return await api.deleteMultiTicket(value);
      // return res['data']['data'];
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<List<Tags>> getTagsCloseChatRepo() async {
    try {
      var res = await api.getTagsCloseChat();
      // return res['data']['data'];
      List<Tags> data = (res['data']['data'] as List).map((e) => Tags.fromJson(e)).toList();
      return data;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
    return [];
  }

  Future getTagsRepoCloseChat() async {
    try {
      var res = await api.getTags();
      var rs = (res['data']['data'] as List).map((e) => Tags.fromJson(e)).toList();

      return rs;
      // return res['data']['data'];
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  //get category
  Future<List<NestedCategoryItem>> getCategorys({int idParent = 0, String name = ''}) async {
    try {
      var data = await api.getCategorys(idParent: idParent);
      if (data['status'] == true) {
        return (data['data']['data'] as List).map((e) => NestedCategoryItem.fromJson(e)).toList();
      }
    } on PageNotFoundException catch (e) {
      print(e.message);
      return Future.error('Page not found');
    } on ManyRequestException catch (e) {
      print(e.message);
      return Future.error('Many requester to Server');
    } on BadRequestException catch (e) {
      print(e.message);
      return Future.error("Bad Request");
    } on TimeOutException catch (e) {
      print(e.message);
      return Future.error(AppString.textInternetFail);
    } on UnauthorisedException catch (e) {
      print(e.message);
      return Future.error(e);
    }
    return [];
  }

  Future searchCategorys({int? level, String name = ''}) async {
    try {
      var data = await api.searchCategorys(name: name, level: level);
      if (data['status'] == false) {
        // state?.checkAction = false;
        return Future.error(data.toString());
      } else {
        // state?.checkAction = true;
        return data['data']['data'];
      }
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future createPhoneContact(String phone, int id) async {
    try {
      return await api.createPhoneContact(phone, id);
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException {
      return Future.error('Data already exists!');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on ExistsException {
      return Future.error(AppString.existsData('Phone'));
    } on SyntaxRequestException {
      return Future.error('Character length error! Characters must be more than 6');
    } on PageNotFoundException {
      return Future.error('Please check again');
    } on NoPermissionException {
      return Future.error('You don\'t have this permission');
    }
  }

  Future getMacros() async {
    try {
      return await api.getMacros();
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future linkTicket(List<int> listId, int idTicket) async {
    try {
      var res = await api.linkTicket(listId, idTicket);
      return res;
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  Future mergeTicket(List<int> listId, String content, String eventId, int idTicket) async {
    try {
      var res = await api.mergeTicket(listId, content, eventId, idTicket);
      return res;
    } on TimeOutException {
      return Future.error(AppString.textInternetFail);
    } on BadRequestException {
      return Future.error('You can not merge the child type ticket');
    } on ManyRequestException {
      return Future.error('Many requester to server');
    } on PageNotFoundException {
      return Future.error("Page not found");
    } on SyntaxRequestException {
      return Future.error('Phone number can\'t contain characters! ');
    } on ErrorServer {
      return Future.error('You can not merge the child type ticket');
    }
  }

  Future<List<Template>> getTemplateMessage(String? data, {int? page = 1, bool enableShortcut = false}) async {
    var res = await api.getTemplateMessage(data, page: page, searchShortCut: enableShortcut);
    try {
      return (res['data']['data'] as List).map((e) => Template.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<DataEvent> fetchListEventRepo(String idTicket, {String? filter}) async {
    try {
      switch (filter) {
        case '1':
          filter = 'publish';
        case '2':
          filter = 'disabled';
        default:
          filter = null;
      }
      var res = await api.fetchListEvent(idTicket, filter: filter);
      DataEvent data = DataEvent.fromJson(res['data']);
      if (data.eventTicket.isEmpty) {
        return DataEvent(
            totalEvent: TotalEvent(
          total: data.totalEvent.total,
          totalClose: data.totalEvent.totalClose,
          totalOpen: data.totalEvent.totalOpen,
        ));
      } else {
        return data;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<List<dynamic>> fetchEventFormRepo() async {
    try {
      var res = await api.fetchEventForm();
      List<dynamic> data = (res['data']['category'] as List).map((e) => e).toList();
      if (res == null) {
        return [];
      } else {
        return data;
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future<void> createEventRepo(NewEvent data, {bool update = false, bool changeState = false}) async {
    try {
      await api.createEvent(data, update: update, changeState: changeState);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future deleteEventRepo(String id) async {
    try {
      return await api.deleteEvent(id);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  updateEventRepo(NewEvent data) async {
    try {
      await api.updateEvent(data);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future getContactByPhone(String phone) async {
    try {
      return await api.getContactByPhone(phone);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future click2Call(String ticketId, String extension, String phone) async {
    try {
      return await api.click2Call(ticketId, extension, phone);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }
}
