import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket/channel1.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket/tickets.dart';
import 'package:midesk/repositories/ticket_repository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import '../../../../main.dart';
import '../../../../model/home/ticket/ticket/tags.dart';
import '../../../../model/user/User.dart';
import '../../../../model/user/user_locator.dart';
import '../../../../network/app_exception.dart';
import '../../../../service/file_local_txt/read_write_tag.dart';
import '../../../../service/service_singleton.dart';
import '../../../../service/socket/socket_service_chat.dart';
import '../../../../service/status_network/network_service.dart';
import '../../../../utils/preference_utils.dart';
part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  final SocketChat socket;
  final TicketRepository repository;
  String? time;
  static TicketsFilter valueFilterSelected = TicketsFilter.yourUnresolved;
  static String currentTotal = '';
  static List<dynamic> totalAll = [];

  TicketsCubit(this.repository, this.socket) : super(TicketsState()) {
    //init socket when call class TicketsCubit
  }
  int? idSelectedDepartment;
  int? idSelectedAgent;
  List departments = [];
  List<DataContacts> agents = [];
  bool isLoadMore = false;
  int page = 1;

  //initial data tag
  Future initLabelTag() async {
    await TagService().deleteFile();
    await repository.getTagsRepo().then((value) async {
      List<Tags> data = value;
      await TagService().writeFile(data);
      // return readData;
    });
  }

//Search contact //Call this function when there are incoming and outgoing calls
  static Future getContactByPhone(String phone) async => await TicketRepository().getContactByPhone(phone);

  //add float button call
  updateButtonCall(bool data) {
    emit(state.copyWith(addButtonCall: data, status: StateStatus.success));
  }

//delete multiple tickets
  Future removeMultipleTicket() async {
    try {
      List<String> idTicket = [];
      newData.map((e) => idTicket.add('${e.id}')).toList();
      await repository.deleteMultiTicket(idTicket).then((data) {
        List<Tickets> data = state.tickets.toList();
        for (var item in idTicket) {
          data.removeWhere((e) => e.id.toString() == item);
          IsarService().deleteDetailTicket(int.parse(item));
        }
        // changeTicketFilter(
        //     refresh: false,
        //     userMap: locator.get<UserLocator>().getUser(),
        //     assigneeId: id.toString(),
        //     filters: TicketsCubit.valueFilterSelected);
        getTotalTicketCubit();
        emit(state.copyWith(status: StateStatus.success, tickets: data));
        emit(state.copyWith(status: StateStatus.deleteSucces, message: 'delete ticket'));
      });
    } on AppException catch (e) {
      tryCatchError(e, alert: true);
    }
  }

  //reset state of cubit
  void resetState() {
    emit(TicketsState());
  }

  //clear and reset Pin //remove  local database
  void resetPin() {
    var data = PreferenceUtils.setBool('showPin', false);
    print('showPinn $data');
    PreferenceUtils.remove('idTicketPin');
    PreferenceUtils.remove('ticketId');
    PreferenceUtils.remove('titleTicketPin');
    emit(state.copyWith(showPin: false, status: StateStatus.success, message: "${DateTime.now()}"));
  }

//handle merge ticket, call api update
  Future onMergeTicket() async {
// List<int> listId, String content, String eventId, int idTicket
    List<int> values = [];
    for (var i in state.listMerges) {
      if (i.id != state.itemSelected.id) {
        values.add(i.id);
      }
    }
    await repository.mergeTicket(values, '1', '1', state.itemSelected.id).then((value) {
      if (value["status"] == true) {
        IsarService().deleteDetailTicket(state.itemSelected.id);
        for (var i in value['data']['sub']['id_sub']) {
          IsarService().deleteTicketDetail(i);
          log('data delete $i');
        }
      }
      emit(state.copyWith(status: StateStatus.mergeSucces, message: 'mergeSuccess'));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.mergeFailed, message: error));
    });
  }

  //get list requester
  Future<void> fetchRequester({String? name}) async {
    emit(state.copyWith(status: StateStatus.searchLoading));
    var data = await repository.fetchRequester(name: name);
    agents = data.data;
    emit(TicketsState(searchedAgents: data.data, channels: state.channels)); //status: StateStatus.success,
  }

//search agent by name
  Future<void> fetchAgentByName(String name) async {
    emit(state.copyWith(status: StateStatus.searchLoading));
    try {
      agents = await repository.fetchAgentByNameRepo(name);
      print('DATA AGENT SEARCHED: $agents');
      state.searchedAgents = agents;
      emit(state.copyWith(status: StateStatus.success, searchedAgents: agents, channels: state.channels));
    } catch (e) {
      state.searchedAgents = [];
      emit(state.copyWith(status: StateStatus.success, searchedAgents: state.searchedAgents, channels: state.channels));
    }
  }

  bool socketEvent = false;
  List dataTotal = [];

  /// dispose socket
  void closeSocketChat() {
    socket.disposes();
  }

  //initial socket
  void initSocket() {
    socket.connect();
    socket.openTicket((p0) {
      //handle update when call
      print("open ticket TicketsCubit $p0");
    });
    socket.insertTicket(
      (data) async {
        int id = locator.get<UserLocator>().getId();

        String groupId = locator.get<UserLocator>().getGroupId().toString();

        // int idTicket = int.parse(data['assignee']);
        if (groupId == data["groupid"]) {
          fetchTickets(
              refresh: false,
              filter: TicketsCubit.valueFilterSelected,
              id: id,
              time: time,
              status: status,
              assigneeId: assigneeId,
              departmentId: departmentId,
              priority: priority,
              requesterId: requesterId);
          emit(state.copyWith(status: StateStatus.notifiSocket, message: 'new_ticket'));
          getTotalTicketCubit();
        }
      },
    );
    socket.onFollowTicket((p0) {}); // {user_id: "1047", ticketid: "5768", groupid: "2", type: "follow", room: "room_2"}
    socket.onReStoreTicket((p0) async {
      int idGroup = locator.get<UserLocator>().getGroupId();
      int idGroupUser = int.tryParse(p0['groupid']) ?? 0;
      if (idGroup == idGroupUser) {
        emit(state.copyWith(status: StateStatus.notifiSocket, message: 'restore_ticket'));
        if (p0['ticketid'] is List) {
          List idTicket = p0['ticketid'] as List;
          for (String item in idTicket) {
            await IsarService().restoreTicket(int.parse(item));
          }
        } else {
          String idTicket = p0['ticketid'];
          await IsarService().restoreTicket(int.parse(idTicket));
        }
        // List idTicket = p0['ticketid'] as List;
        // for (String item in idTicket) {
        //  await IsarService().restoreTicket(int.parse(item));
        // }

        fetchTickets(
            refresh: false,
            filter: valueFilterSelected,
            id: id,
            time: time,
            status: status,
            assigneeId: assigneeId,
            departmentId: departmentId,
            priority: priority,
            requesterId: requesterId);
        getTotalTicketCubit();
      }
    }); //{is_restore_creby: "1047", ticketid: ["5814"], groupid: "2", room: "room_2"}
    socket.removeTicket(
      (data) async {
        int idGroupUser = int.tryParse(data['groupid']) ?? 0;
        String groupId = locator.get<UserLocator>().getGroupId().toString();

        if (groupId == idGroupUser.toString()) {
          emit(state.copyWith(message: 'remove_ticket'));
          // status: StateStatus.notifiSocket,
          List idTicket = data['ticketid'] as List;
          print('list idRemove $idTicket');
          for (String i in idTicket) {
            // IsarService().deleteTicketDetail(int.parse(i));
            IsarService().updateDeleteTicket(int.parse(i));
          }
          fetchTickets(
              refresh: false,
              filter: valueFilterSelected,
              id: id,
              time: time,
              status: status,
              assigneeId: assigneeId,
              departmentId: departmentId,
              priority: priority,
              requesterId: requesterId);
          getTotalTicketCubit();
        }
      },
    );
    socket.listenMessageTicket(
      (newData) async {
        String groupId = locator.get<UserLocator>().getGroupId().toString();
        if (groupId == newData.first.groupdId.toString()) {
          emit(state.copyWith(status: StateStatus.notifiSocket, message: 'new_update_ticket'));
          socketEvent = true;
          var idTicket = newData.first.ticketId;
          if (valueFilterSelected != TicketsFilter.yourUnresolved) {
            await IsarService().updateTickets(newData.first);
          }
          await fetchTickets(
                  refresh: false,
                  filter: valueFilterSelected,
                  id: id,
                  time: time,
                  status: status,
                  assigneeId: assigneeId,
                  departmentId: departmentId,
                  priority: priority,
                  requesterId: requesterId)
              .then((value) => fetchTicketsDetail('$idTicket'));
          getTotalTicketCubit();
        }
      },
    );
  }

  //get ticket detail
  Future fetchTicketsDetail(String id) async {
    var data = await repository.fetchTicketDetail(id);
    IsarService().saveTicketDetail(data);
    return data;
  }

  //hide time
  void isHideTime(bool data) {
    emit(state.copyWith(hideTime: data));
  }

  //init pin if there is data
  initialPinTicket() {
    String initPins = PreferenceUtils.getString('PinTickets') ?? "";
    if (initPins.isNotEmpty) {
      List<Tickets> users = parseJsonTicketList(initPins);
      emit(state.copyWith(isPinTicket: state.isPinTicket.copyWith(ticketId: users.last.ticketId, title: users.last.title)));
      print("logg #111");
    }
  }

/*-----tickets------*/
  void loadMoreTicket({
    TicketsFilter? filter,
    String? time,
    String? priority,
    String? ticketId,
    String? status,
    String? channel,
    String? timeEnd,
    String? timeStart,
    String? isSelectDate,
    String? isSelectDateMost,
    String? isSelectNoDateMost,
    String? requesterId,
    String? assignAgents,
    String? departmentId,
  }) async {
    isLoadMore = true;
    page++;
    print("Current page: $page");
    try {
      emit(state.copyWith(canLoadmore: true));
      if (state.canLoadmore == false) return;
      emit(state.copyWith(page: state.page + 1));
      String? startDate;
      String? endDate;
      String? startDateMost;
      String? endDateMost;
      String? startNoDateMost;
      String? endNoDateMost;
      String? newValue = time ?? isSelectDate;
      if (time != null || isSelectDate != null) {
        DateTime endDateObj = DateTime.now();
        DateTime? startDateObj;
        switch (newValue) {
          case "Today":
            startDateObj = endDateObj;
            break;
          case "1 week":
            startDateObj = endDateObj.subtract(const Duration(days: 6));
            break;
          case "1 month":
            startDateObj = endDateObj.subtract(const Duration(days: 29));
            break;
        }
        startDate = "${startDateObj!.day}/${startDateObj.month}/${startDateObj.year}";
        endDate = "${endDateObj.day}/${endDateObj.month}/${endDateObj.year}";
      }

      if (isSelectDateMost != null) {
        DateTime endDateObj = DateTime.now();
        DateTime? startDateObj;
        String? newValue = isSelectDateMost;
        switch (newValue) {
          case "Today":
            startDateObj = endDateObj;
            break;
          case "1 week":
            startDateObj = endDateObj.subtract(const Duration(days: 6));
            startDateObj;
            break;
          case "1 month":
            startDateObj = endDateObj.subtract(const Duration(days: 29));
            break;
        }
        startDateMost = "${startDateObj!.day}/${startDateObj.month}/${startDateObj.year}";
        endDateMost = "${endDateObj.day}/${endDateObj.month}/${endDateObj.year}";
      }
      if (isSelectNoDateMost != null) {
        DateTime endDateObj = DateTime.now();
        DateTime? startDateObj;
        String? newValue = isSelectNoDateMost;
        switch (newValue) {
          case "Today":
            startDateObj = endDateObj;
            break;
          case "1 week":
            startDateObj = endDateObj.subtract(const Duration(days: 6));

            break;
          case "1 month":
            startDateObj = endDateObj.subtract(const Duration(days: 29));
            break;
        }
        startNoDateMost = "${startDateObj!.day}/${startDateObj.month}/${startDateObj.year}";
        endNoDateMost = "${endDateObj.day}/${endDateObj.month}/${endDateObj.year}";
      }
      var dataTickets = state.tickets.isNotEmpty ? state.tickets.last.datecreate : 0;
      int dateCreate = dataTickets;
      // int inputDate = state.page;
      var data = await repository.fetchTicketsRepo(
          isLoadMore: isLoadMore,
          ticketId: ticketId,
          valueChannel: channel,
          timeEnd: timeEnd,
          timeStart: timeStart,
          page: page,
          departmentId: departmentId,
          priority: priority,
          isFilterAdvance: isFilterAdvance,
          requesterId: requesterId,
          status: status,
          idAssign: assignAgents,
          filter: filter ?? TicketsFilter.yourUnresolved,
          // filter: state.filter,
          datecreate: dateCreate,
          date: (startDate != null) ? "$startDate<=>$endDate" : null,
          isSelectDateMost: (startDateMost != null) ? "$startDateMost<=>$endDateMost" : null,
          isSelectNoDateMost: (startNoDateMost != null) ? "$startNoDateMost<=>$endNoDateMost" : null);
      List<Tickets> newTickets = parseTicket(data);
      // IsarService().saveAllTickets(dataNew);

      int lengthTotal = data['data']['total'] ?? 0;
      int lengthTo = data['data']['to'] ?? lengthTotal;

      emit(state.copyWith(
          canLoadmore: true, page: state.page, tickets: [...state.tickets, ...newTickets], status: StateStatus.success, filter: state.filter));
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
    } on AppException catch (e) {
      tryCatchError(e);
      // isLoadMore = false;
      // print('====isLoadmored==== finally $isLoadMore');
    }
  }

  int unsolvedCount = 0;
  int solvedCount = 0;
  int unsolvedDepartment = 0;
  int notAssignCount = 0;
  int pendingCount = 0;

  // get total ticket
  Future getTotalTicketCubit() async {
    try {
      await repository.getTotalTicketRepo().then((value) async {
        print('===GET COUNT TICKET===');
        List<dynamic> dataCount = value['data']['data2'];
        unsolvedCount = dataCount[0]['MyUnsolved'] as int;
        unsolvedDepartment = dataCount[1]['UnsolvedTeam'] as int;
        notAssignCount = dataCount[2]['ticketUnassinged'] as int;
        pendingCount = dataCount[3]['PendingTickets'] as int;
        solvedCount = dataCount[4]['ticketSolved'] as int;
        emit(state.copyWith(status: StateStatus.success, dataTotal: dataCount));
        dataTotal = dataCount;
        print('${state.dataTotal}');
      });
    } on AppException catch (error) {
      tryCatchError(error);
    }
  }

//insert item to pin
  addItemToPin(Tickets ticket) {
    // List<Tickets> data = state.tickets.toList();
    // data.remove(ticket);
    // data.insert(0, ticket);
    // state.isPin = true;
    // Future.delayed(const Duration(seconds: 3), () {
    //   emit(state.copyWith(isPin: false));
    // });
    // emit(state.copyWith(
    //     tickets: data,
    //     // isPin: state.isPin,
    //     isPinTicket: ticket,
    //     showPin: state.showPin = true,
    //     status: StateStatus.success));
    PreferenceUtils.setInt('deleteTicket', ticket.isDeleted);
    PreferenceUtils.setString('titleTicketPin', ticket.title);
    PreferenceUtils.setInt('idTicketPin', ticket.id);
    PreferenceUtils.setString('ticketId', ticket.ticketId);
    PreferenceUtils.setBool('showPin', true);
    //PinTickets
    String initPins = PreferenceUtils.getString('PinTickets') ?? "";
    if (initPins.isNotEmpty) {
      print('init data pin  $initPins');
      print('init data pin type  ${initPins.runtimeType}');
      List<Tickets> users = parseJsonTicketList(initPins);
      bool isExists = users.any((element) => element.ticketId == ticket.ticketId);
      //if exists data
      if (!isExists) {
        String jsDecode = jsonEncode(ticket);
        String newJson = '$initPins,$jsDecode';
        PreferenceUtils.setString('PinTickets', newJson);
      }
    } else {
      String encodeTicket = jsonEncode(ticket);
      PreferenceUtils.setString('PinTickets', encodeTicket);
    }
    String dataTicket = PreferenceUtils.getString('PinTickets') ?? "";
    List<Tickets> jsonData = TicketsCubit.parseJsonTicketList(dataTicket);
    emit(state.copyWith(ticketPins: jsonData, message: 'add data ticket', status: StateStatus.success));
  }

  //init data for screen
  Future initialData(int id) async {
    // await getDataFromLocal();
    changeTicketFilter(
        refresh: false, userMap: locator.get<UserLocator>().getUser(), assigneeId: id.toString(), filters: TicketsFilter.yourUnresolved);

    if (await shouldCallApi()) {
      fetchDepartmentsCubit();
      fetchAgentByName("");
      await saveApiCallTime(); // Cập nhật thời gian mới nhất
    } else {
      print('Chưa đến 2 phút, không gọi API.');
    }
    fetchIdFollow();
    await getTotalTicketCubit();
  }

  Future<void> saveApiCallTime() async {
    final currentTime = DateTime.now().millisecondsSinceEpoch; // epoch time (ms)
    await PreferenceUtils.setInt('lastApiCallTicketScreen', currentTime);
    print('Saved time: $currentTime');
  }

  Future<bool> shouldCallApi() async {
    print('shouldCallApi');
    final lastCallTime = PreferenceUtils.getInt('lastApiCallTicketScreen');

    if (lastCallTime == null) {
      print("Chưa từng gọi API ");
      return true; // Chưa từng gọi API -> gọi lần đầu
    }
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    final timeDiff = currentTime - lastCallTime; // Khoảng cách thời gian (ms)

    // 2 phút = 2 * 60 * 1000 ms
    return timeDiff >= 1 * 60 * 1000;
  }

  static List<int> idFollows = [];
  int? id;
  String? timer;
  String? status;
  String? requesterId;
  String? assigneeId;
  String? departmentId;
  String? priority;
  int selectIndex = 0;
  bool isFilterAdvance = false;

  //on update filter advanced
  Future<void> changeTicketFilter(
      {TicketsFilter? filters,
      int? id,
      String? time,
      String? isSelectDateMost,
      String? isSelectNoDateMost,
      String? isSelectDate,
      bool isFilterAdvance = false,
      String? status,
      required User userMap,
      String? requesterId,
      String? assigneeId,
      String? departmentId,
      String? priority,
      String? timeStart,
      String? timeEnd,
      String? dataChannel,
      String? idTicket,
      bool? refresh}) async {
    page = 1;
    this.id = id;
    this.isFilterAdvance = isFilterAdvance;
    timer = time;
    this.status = status;
    this.requesterId = requesterId;
    this.assigneeId = assigneeId;
    this.departmentId = departmentId;
    this.priority = priority;
    TicketsCubit.valueFilterSelected = filters ?? TicketsFilter.yourUnresolved;
    state.page = 1;
    if (MyApp.network == NetworkStatus.connect) {
      if (socketEvent) {
        fetchTickets(
            refresh: refresh ?? false,
            filter: filters,
            id: userMap.data_user.agent_id,
            time: time,
            status: status,
            assigneeId: assigneeId,
            departmentId: departmentId,
            priority: priority,
            requesterId: requesterId);
        socketEvent = false;
        return;
      }
      fetchTickets(
          refresh: refresh ?? false,
          filter: filters,
          id: id,
          isSelectDate: isSelectDate,
          time: time,
          status: status,
          isSelectDateMost: isSelectDateMost,
          isSelectNoDateMost: isSelectNoDateMost,
          timeStart: timeStart,
          timeEnd: timeEnd,
          valueChannel: dataChannel,
          isFilterAdvance: this.isFilterAdvance,
          ticketId: idTicket,
          assigneeId: assigneeId,
          departmentId: departmentId,
          priority: priority,
          requesterId: requesterId);
    }
  }

  //isar database
  void requestIsar(int idUser, int selectIndex, List<int> idAssignTeam, TicketsFilter? filters, bool? refresh, int? id, String? time, String? status,
      String? assigneeId, String? departmentId, String? priority, String? requesterId,
      {List<int>? idTicketFl, bool? selectChannel, String? dataChannel}) {
    IsarService()
        .getTicketFilter(idUser, selectIndex, idAssignTeam, idTicketFl: idTicketFl, dataChannel: dataChannel ?? "", selectChannel: selectChannel)
        .then((value) async {
      if (value.isNotEmpty) {
        emit(state.copyWith(filter: filters, tickets: value, status: StateStatus.success, canLoadmore: false));
        // emit(state.copyWith());
      } else {
        await callFetchTickets(refresh, filters, id, time, status, assigneeId, departmentId, priority, requesterId);
      }
    });
  }

  Future<void> callFetchTickets(bool? refresh, TicketsFilter? filters, int? id, String? time, String? status, String? assigneeId,
      String? departmentId, String? priority, String? requesterId) {
    getTotalTicketCubit();
    return fetchTickets(
        refresh: refresh ?? false,
        filter: filters,
        id: id,
        time: time,
        status: status,
        assigneeId: assigneeId,
        departmentId: departmentId,
        priority: priority,
        requesterId: requesterId);
  }

  updateDepartmentId(int depart) {
    emit(state.copyWith(idDepartment: depart));
    emit(state.copyWith(status: StateStatus.success));
  }

  onUpdateDepartmentName({String? data, String? agentName}) {
    emit(state.copyWith(status: StateStatus.success, department: data, agent: agentName));
  }

//change id contact
  onUpdateIdContact(int id) {
    emit(state.copyWith(idcontact: id));
  }

//no loading
  Future loadTicketBack({required int id, TicketsFilter? filters}) async {
    var resultTickets = await repository.fetchTicketsRepo(datecreate: state.page, idAssign: id.toString(), filter: state.filter);
    var resultTotal = await repository.getTotalTicketRepo();
    if (resultTickets != null && resultTotal != null) {
      var data = (resultTickets['data']['data'] as List).map((e) => Tickets.fromRawJson(e)).toList();
      emit(state.copyWith(tickets: data, status: StateStatus.success, dataTotal: resultTotal['data']['data2']));
    }
  }

  // get ticket by agent //assign_agent<=>26,assign_team<like>79
  Future getTicketByAgentCubit({required int idAgent, required int idDepartment}) async {
    idSelectedAgent = idAgent;
    emit(state.copyWith(status: StateStatus.loading));
    var data = await repository.getTicketByAgent(idAgent: idAgent, idDepartment: idDepartment);
    var value = (data['data']['data'] as List).map((e) => Tickets.fromRawJson(e)).toList();
    emit(state.copyWith(tickets: value, status: StateStatus.success));
  }

//get agents by department
  Future<List<DataContacts>> fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await repository.fetchAgentByTeamRepoTicket(id: id);
    agents = data;
    emit(state.copyWith(status: StateStatus.success, agents: data));
    return data;
  }

//get ticket by department
  Future getTicketByDepartmentCubit({required int id}) async {
    idSelectedDepartment = id;
    emit(state.copyWith(status: StateStatus.loading));
    await repository.getTicketByDepartmentRepo(id: id).then((value) {
      emit(state.copyWith(tickets: value, status: StateStatus.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, message: error));
    });
  }

//get list of department
  Future fetchDepartmentsCubit() async {
    try {
      await repository.fetchDepartmentsRepo().then((value) {
        departments = value;
        print('DEPARTMENTSSSSS: ${state.departments}');
        emit(state.copyWith(status: StateStatus.success, departments: newData));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateStatus.failure, message: error));
      }).onError((UnauthorisedException error, stackTrace) {
        emit(state.copyWith(status: StateStatus.failureToken, message: 'Please refresh layout !'));
      });
    } on AppException catch (error) {
      tryCatchError(error);
    }
  }

//get list id follow
  Future fetchIdFollow() async {
    try {
      var data = locator.get<UserLocator>().getUser();
      var idUser = data.data_user.agent_id;
      var result = await repository.fetchIdFollow(idUser);
      if (await shouldCallApi()) {
        List<DataChannel> channels = await repository.fetchChannels();
        emit(state.copyWith(channels: channels));
      }
      idFollows.clear();
      for (var i in result['data']) {
        idFollows.add(i);
      }
    } on AppException catch (e) {
      tryCatchError(e);
      // if (e is TimeOutException) {
      //   emit(state.copyWith(status: StateStatus.timeOutRequest, message: 'TimeOutException'));
      // }
    }
  }

  //get list ticket and handle logic
  Future<void> fetchTickets(
      {bool refresh = false,
      bool alert = false,
      TicketsFilter? filter,
      int? id,
      String? valueChannel,
      String? ticketId,
      bool isFilterAdvance = false,
      String? status,
      String? timeStart,
      String? timeEnd,
      String? requesterId,
      String? assigneeId,
      String? departmentId,
      String? priority,
      String? isSelectDate,
      String? isSelectDateMost,
      String? isSelectNoDateMost,
      String? time,
      bool isLoadingTime = false}) async {
    //emit(state.copyWith(page: 1, status: StateStatus.loading));
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading, page: 1));
    }
    TicketsCubit.valueFilterSelected = filter ?? TicketsFilter.yourUnresolved;
    String? startDate;
    String? endDate;
    String? startDateMost;
    String? endDateMost;
    String? startNoDateMost;
    String? endNoDateMost;
    if (time != null || isSelectDate != null) {
      //|| isSelectDateMost != null
      DateTime endDateObj = DateTime.now();
      DateTime? startDateObj;
      String? newValue = time ?? isSelectDate;
      switch (newValue) {
        case "Today":
          startDateObj = endDateObj;
          break;
        case "1 week":
          startDateObj = endDateObj.subtract(const Duration(days: 6));
          break;
        case "1 month":
          startDateObj = endDateObj.subtract(const Duration(days: 29));
          break;
      }
      startDate = "${startDateObj!.day}/${startDateObj.month}/${startDateObj.year}";
      endDate = "${endDateObj.day}/${endDateObj.month}/${endDateObj.year}";
    }
    if (isSelectDateMost != null) {
      DateTime endDateObj = DateTime.now();
      DateTime? startDateObj;
      String? newValue = isSelectDateMost;
      switch (newValue) {
        case "Today":
          startDateObj = endDateObj;
          break;
        case "1 week":
          startDateObj = endDateObj.subtract(const Duration(days: 6));
          break;
        case "1 month":
          startDateObj = endDateObj.subtract(const Duration(days: 29));
          break;
      }
      startDateMost = "${startDateObj!.day}/${startDateObj.month}/${startDateObj.year}";
      endDateMost = "${endDateObj.day}/${endDateObj.month}/${endDateObj.year}";
    }
    if (isSelectNoDateMost != null) {
      DateTime endDateObj = DateTime.now();
      DateTime? startDateObj;
      String? newValue = isSelectNoDateMost;
      switch (newValue) {
        case "Today":
          startDateObj = endDateObj;
          break;
        case "1 week":
          startDateObj = endDateObj.subtract(const Duration(days: 6));
          break;
        case "1 month":
          startDateObj = endDateObj.subtract(const Duration(days: 29));
          break;
      }
      startNoDateMost = "${startDateObj!.day}/${startDateObj.month}/${startDateObj.year}";
      endNoDateMost = "${endDateObj.day}/${endDateObj.month}/${endDateObj.year}";
    }
    try {
      await repository
          .fetchTicketsRepo(
              departmentId: departmentId,
              isFilterAdvance: isFilterAdvance,
              priority: priority,
              timeStart: timeStart,
              timeEnd: timeEnd,
              requesterId: requesterId,
              status: status,
              valueChannel: valueChannel,
              ticketId: ticketId,
              idAssign: assigneeId,
              filter: filter ?? TicketsFilter.yourUnresolved,
              datecreate: 0,
              isSelectDateMost: (isSelectDateMost != null) ? "$startDateMost<=>$endDateMost" : null,
              isSelectNoDateMost: (isSelectNoDateMost != null) ? "$startNoDateMost<=>$endNoDateMost" : null,
              date: (startDate != null) ? "$startDate<=>$endDate" : null)
          .then((value) {
        List<Tickets>? data2 = parseTicket(value);
        // IsarService().saveAllTickets(data2);
        int lengthTo = value['data']['to'] ?? value['data']['total'];
        int lengthTotal = value['data']['total'] ?? 0;

        if (lengthTo == lengthTotal) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        emit(state.copyWith(tickets: data2, status: StateStatus.success, filter: filter));

        // var data1 = data2.first
        //     .copyWith(first: data2.first.firstNotify.copyWith(hasView: true));
        // data2.removeWhere(
        //   (element) => element.ticketId == data1.ticketId,
        // );
        // data2.insert(0, data1);
        // for (Tickets item in data2) {
        //   if (item.ticketId.contains(state.isPinTicket.ticketId)) {
        //     state.isPinTicket = item;
        //     emit(state.copyWith(isPinTicket: item));
        //   }
        // }
        // emit(state.copyWith(isPinTicket: state.isPinTicket));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateStatus.failure, message: error));
      }).onError((UnauthorisedException error, stackTrace) {
        emit(state.copyWith(status: StateStatus.failureToken, message: 'Please refresh layout !'));
      });
    } on AppException catch (e) {
      tryCatchError(e, alert: true);
    }
  }

  static List<Tickets> parseTicket(value) {
    List<Tickets> dd = value['data']['data'] != null ? (value['data']['data'] as List).map((e) => Tickets.fromRawJson(e)).toList() : [];
    return dd;
  }

//try catch error
  void tryCatchError(AppException e, {bool alert = false}) {
    if (e is TimeOutException) {
      // emit(state.copyWith(status: StateStatus.handleByStatusCode, message: 'TimeOutException'));
    } else if (e is NoInternet) {
      if (alert) {
        emit(state.copyWith(status: StateStatus.noInternet, message: 'noInternet'));
      } else {
        emit(state.copyWith(status: StateStatus.noInternet, message: 'NoInternet'));
      }
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, message: 'PageNotFoundException'));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, message: 'ManyRequestException'));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, message: 'UnauthorisedException'));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, message: 'BadRequestException'));
    }
  }

//notify create ticket when offline
  void alertCreateTicketOff() {
    emit(state.copyWith(status: StateStatus.createTicketOff, message: 'createTicketOff'));
  }

//update filter
  changeFilter({FilterTicketStatus? filterTicketStatus, FilterTimeTicketContact? filterTimeTicketContact}) {
    emit(state.copyWith(filterTicketStatus: filterTicketStatus, filterTimeTicketContact: filterTimeTicketContact));
  }

  /*----ticket contacts---*/
  // filter on contact
  onChangeFilter({
    required FilterTimeTicketContact filterTimeTicket,
    required int id,
    required FilterTicketStatus filterTicketStatus,
  }) async {
    emit(state.copyWith(status: StateStatus.loading));
    try {
      await repository
          .fetchTicketContacts(id: id, page: state.page = 1, filter: state.filterTimeTicketContact, filterTicketStatus: state.filterTicketStatus)
          .then((value) {
        if (value.to == value.total) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        emit(state.copyWith(
          contacts: value,
          status: StateStatus.success,
          filterTimeTicketContact: state.filterTimeTicketContact,
          filterTicketStatus: state.filterTicketStatus,
        ));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateStatus.failure, message: error));
      });
    } on AppException catch (e) {
      emit(state.copyWith(
          //   status: StateStatus.failure,
          //   message: e.toString(),
          filterTimeTicketContact: FilterTimeTicketContact.home,
          filterTicketStatus: FilterTicketStatus.statusDefault));
      tryCatchError(e);
    }
  }

//load ticket of contact
  Future<void> loadTicketsContact(
      {bool refresh = true, int? id, required FilterTimeTicketContact filter, required FilterTicketStatus filterTicketStatus}) async {
    try {
      if (refresh == true) {
        emit(state.copyWith(status: StateStatus.loading, message: "loading status"));
      }
      emit(state.copyWith(status: StateStatus.loading));
      await repository.fetchTicketContacts(page: 1, id: id!, filter: filter, filterTicketStatus: filterTicketStatus).then((value) {
        int lengthTotal = value.total;
        int? lengthTo = value.to ?? value.total;
        print('lengthTotal ${lengthTotal}lengthTo$lengthTo');
        if (lengthTo == lengthTotal) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        emit(state.copyWith(
            contacts: value, page: 1, status: StateStatus.success, filterTimeTicketContact: filter, filterTicketStatus: filterTicketStatus));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateStatus.failure, message: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//load more data ticket for contact
  Future<void> loadMoreTicketsContact({bool refresh = true, int? id}) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) return;
    emit(state.copyWith(page: state.page + 1));
    await repository
        .fetchTicketContacts(page: state.page, id: id!, filter: state.filterTimeTicketContact, filterTicketStatus: state.filterTicketStatus)
        .then((value) {
      int lengthTotal = value.total;
      int? lengthTo = value.to;
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      var data1 = state.contacts;
      data1.data.addAll(value.data);
      emit(state.copyWith(
          contacts: data1,
          status: StateStatus.success,
          filterTimeTicketContact: state.filterTimeTicketContact,
          filterTicketStatus: state.filterTicketStatus));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, message: error));
    });
    // print('data from servec' + repository.filerPhysic().toString());
  }

// update item merge
  changeItemMerge({Datas2 data = const Datas2.empty(), bool close = false}) {
    List<Datas2> list = [];
    list.add(data);
    emit(state.copyWith(status: StateStatus.success, itemSelected: data, mergesSelected: list));
    if (close) {
      emit(state.copyWith(status: StateStatus.success, itemSelected: const Datas2.empty()));
    }
  }

// handle action merge ticket
  Future<void> onActionMerge({bool close = false}) async {
    List<Datas2> list = [];
    if (state.ticketMerges.length == 1 || state.ticketMerges.isEmpty) {
      emit(state.copyWith(status: StateStatus.success, lengthMerge: false));
    } else if (state.ticketMerges.length >= 2) {
      emit(state.copyWith(status: StateStatus.success, lengthMerge: true));
      for (var i in state.ticketMerges) {
        var data = Datas2.convertTicketToData(i);
        if (list.contains(data)) {
        } else {
          list.add(data);
          emit(state.copyWith(status: StateStatus.success, listMerges: list));
        }
      }
    }
    if (close) {
      emit(state.copyWith(status: StateStatus.success, lengthMerge: false));
    }
  }

  List<Tickets> newData = [];
  //insert item merge , can clear data merge
  void addItemMergesAndClear({Tickets item = const Tickets.empty(), bool? isClearMerges}) {
    if (state.ticketMerges.contains(item)) {
      newData = state.ticketMerges.toList();
      newData.remove(item);
    } else {
      newData = state.ticketMerges.toList();
      newData.add(item);
    }
    emit(state.copyWith(
      status: StateStatus.success,
      ticketMerges: newData,
    ));
    //clear
    if (isClearMerges ?? false) {
      emit(state.copyWith(
        ticketMerges: [],
        mergesSelected: [],
        listMerges: [],
      ));
    }
  }

//update drop down
//   void onUpdateDropDown() {
//     // emit(state.copyWith(status: StateStatus.success));
//   }

//handle parse json to list ticket
  List<Tickets> parseJsonToList(String jsonString) {
    String json = '[$jsonString]';
    final parsed = jsonDecode(json);
    return List<Tickets>.from(parsed.map((userJson) => Tickets.fromRawJson(jsonDecode(userJson))));
  }

//convert json to list ticket (pin list)
  static List<Tickets> parseJsonTicketList(String jsonString) {
    String json = '[$jsonString]';
    final parsed = jsonDecode(json);
    return List<Tickets>.from(parsed.map((userJson) => Tickets.fromRawJson(userJson)));
  }

  // init data of ticket local(pined)
  void initialTicketLocal() {
    String data = PreferenceUtils.getString('PinTickets') ?? "";
    List<Tickets> jsonData = TicketsCubit.parseJsonTicketList(data);
    emit(state.copyWith(ticketPins: jsonData, message: 'load data ticket', status: StateStatus.success));
  }

//get data from local and remove it after emit
  void initialPinTicketLocal() {
    var data = PreferenceUtils.getString('ticketsOff') ?? "";
    if (data != '') {
      List<Tickets> users = parseJsonToList(data);
      var tickets = state.tickets.toList();
      emit(state.copyWith(status: StateStatus.success, tickets: [...users, ...tickets], canLoadmore: false));
      PreferenceUtils.remove('ticketsOff');
      emit(state.copyWith(status: StateStatus.success, canLoadmore: false));
    }
  }

// remove item pin in list
  void removePinTicket(Tickets ticket) {
    String initPins = PreferenceUtils.getString('PinTickets') ?? "";
    if (initPins.isNotEmpty) {
      log('data remove pins : $initPins');
      List<Tickets> users = parseJsonTicketList(initPins);
      users.removeWhere((element) => element.ticketId == ticket.ticketId);
      String jsDecode = jsonEncode(users);
      if (jsDecode.isNotEmpty && jsDecode.startsWith('[') && jsDecode.endsWith(']')) {
        jsDecode = jsDecode.substring(1, jsDecode.length - 1);
      }
      PreferenceUtils.setString('PinTickets', jsDecode);
      String data = PreferenceUtils.getString('PinTickets') ?? "";
      List<Tickets> jsonData = TicketsCubit.parseJsonTicketList(data);
      emit(state.copyWith(ticketPins: jsonData, message: 'remove data ticket', status: StateStatus.success));

      if (data == '' || data.isEmpty) {
        resetPin();
        emit(state.copyWith(message: 'close dialog pin ticket', status: StateStatus.closeDialogPinEmpty));
      }
    }
  }
}
