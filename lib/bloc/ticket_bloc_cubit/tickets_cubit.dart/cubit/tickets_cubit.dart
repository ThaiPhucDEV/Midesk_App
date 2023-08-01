import 'dart:async';
import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:get/get.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

import '../../../../model/home/ticket/ticket/tags.dart';
import '../../../../model/user/User.dart';
import '../../../../network/app_exception.dart';
import '../../../../service/file_local_txt/read_write_tag.dart';
import '../../../../service/socket/socket_service_chat.dart';
import '../../../../utils/preference_utils.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  final SocketChat socket;
  final TicketRepository repository;

  TicketsCubit(this.repository, this.socket) : super(TicketsState());
  int limit = 10;
  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);

  Future initLabelTag() async {
    await TagService().deleteFile();
    await repository.getTagsRepo().then((value) async {
      List<Tags> data = value;
      await TagService().writeFile(data);
      // return readData;
    });
  }

  initSocket() {
    var data = User.fromJson(userMap);
    var idUser = data.data_user.agent_id;
    socket.connect();
    socket.listenMessageTicket(
      (newData) async {
        var id = newData.first.content.assignAgent.id;
        var idTicket = newData.first.ticketId;

        if (int.tryParse(id) == idUser) {
          Ticketdetail dbTicket = await fetchTicketsDetail(idTicket.toString());
          // content: item.getTicketsComment.content,
          // contentSystem: item.getTicketsComment.contentSystem,
          var channel = dbTicket.channel;
          var title = dbTicket.title;
          var nameRequest = dbTicket.requesterInfo.fullname;
          var ticketId = dbTicket.ticketId;
          int dateupdate = dbTicket.dateupdate;
          var idticket = dbTicket.id;
          var priority = dbTicket.priority;
          var status = dbTicket.status;
          String nameAssign = dbTicket.getTicketAssign.fullname;
          String content = dbTicket.getTicketsDetail.last.content;
          // String contentSymstem = dbTicket.getTicketsComment.contentSystem;
          Tickets msgNew = Tickets.empty(
              channel: channel,
              id: idticket,
              title: title,
              ticketId: ticketId,
              getTicketsComment: GetTicketsComment.empty(content: content),
              requesterInfo: RequesterInfo.empty(fullname: nameRequest),
              priority: priority,
              dateupdate: dateupdate,
              getTicketsAssign: GetTicketsAssign.empty(fullname: nameAssign),
              status: status);

          var msg = state.tickets.toList();

          msg.removeWhere((element) {
            return element.title == newData.first.content.title;
          });
          msg.insert(0, msgNew);
          emit(state.copyWith(status: StateStatus.success, tickets: msg));
        } else {
          await fetchTickets(id: idTicket, filter: state.filter);
        }
      },
    );
  }

  Future fetchTicketsDetail(String id) async {
    return await repository.fetchTicketDetail(id);
  }

  dispose() {
    // socket.dispose();
  }

/*-----tickets------*/
  void loadmoreTicket({TicketsFilter? filter, int? id}) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) return;

    emit(state.copyWith(page: state.page + 1));
    var data = await repository.fetchTicketsRepo(
      id: id ?? 0,
      filter: state.filter,
      page: state.page,
    );
    var dataNew = data['data']['data'] != null
        ? (data['data']['data'] as List)
            .map((e) => Tickets.fromRawJson(e))
            .toList()
        : [];

    int lengthTotal = data['data']['total'];
    int lengthTo = (data['data']['to']) != null
        ? data['data']['to']
        : data['data']['total'];

    emit(state.copyWith(
        canLoadmore: true,
        page: state.page,
        tickets: [...state.tickets, ...dataNew],
        status: StateStatus.success,
        filter: state.filter));
    if (lengthTo == lengthTotal) {
      emit(state.copyWith(canLoadmore: false));
    } else {
      emit(state.copyWith(canLoadmore: true));
    }
  }

  getTicket() {
    var data = User.fromJson(userMap);
    var idUser = data.data_user.agent_id;
    if (state.department != null) {
      // khong chon department
      final id = state.selectedDepartment;
      getTicketByDepartmentCubit(id: id);
    } else {
      // da chon department
      final id = idUser;
      final filter = state.filter;
      fetchTickets(id: id, refresh: false, filter: filter);
    }
  }

  Future getTotalTicketcubit() async {
    await repository.getTotalTicketRepo().then((value) {
      print('===GET COUNT TICKET');
      emit(state.copyWith(
          status: StateStatus.success, dataTotal: value['data']['data2']));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, message: error));
    });
  }

  initial(int id) async {
    await Future.wait([
      this.fetchTickets(id: id),
      this.getTotalTicketcubit(),
      this.fetchDepartmentsCubit()
    ]);
  }

  changeTicketFilter(TicketsFilter filters, int? id) async {
    emit(state.copyWith(filter: filters, status: StateStatus.success));
    await fetchTickets(refresh: true, filter: filters, id: id);
  }

  realoadData(int depart) {
    emit(state.copyWith(idDepartment: depart));
    emit(state.copyWith(status: StateStatus.success));
  }

  payloadData(int agent) {
    emit(state.copyWith(idAgent: agent));
    emit(state.copyWith(status: StateStatus.success));
  }

  changeNameDepart({String? data, String? agentName}) {
    emit(state.copyWith(
        status: StateStatus.success, department: data, agent: agentName));
  }

//change id contact
  changeIdcontact(int id) {
    emit(state.copyWith(idcontact: id));
  }

//no loading
  Future loadTicketBack({required int id, TicketsFilter? filters}) async {
    // if (state.status == StateStatus.success) {
    // emit(state.copyWith(status: StateStatus.loading));

    var resultTickets = await repository.fetchTicketsRepo(
        page: state.page, id: id, filter: state.filter);
    var resultTotal = await repository.getTotalTicketRepo();
    if (resultTickets != null && resultTotal != null) {
      var data = (resultTickets['data']['data'] as List)
          .map((e) => Tickets.fromRawJson(e))
          .toList();
      emit(state.copyWith(
          tickets: data,
          status: StateStatus.success,
          dataTotal: resultTotal['data']['data2']));
    }
  }

  //change Read & unRead
  changeIsCount() {
    emit(state.copyWith(isCount: state.isCount + 1));
  }

  // get ticket by agent //assign_agent<=>26,assign_team<like>79
  Future getTicketByAgentCubit(
      {required int idAgent, required int idDepartment}) async {
    emit(state.copyWith(status: StateStatus.loading));
    var data = await repository.getTicketByAgent(
        idAgent: idAgent, idDepartment: idDepartment);
    var value = (data['data']['data'] as List)
        .map((e) => Tickets.fromRawJson(e))
        .toList();
    emit(state.copyWith(tickets: value, status: StateStatus.success));
  }

  Future fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await repository.fetchAgentByDepartmentRepo(id: id);
    emit(state.copyWith(status: StateStatus.success, agents: data));
  }

  Future getTicketByDepartmentCubit({required int id}) async {
    emit(state.copyWith(status: StateStatus.loading));
    await repository.getTicketByDepartmentRepo(id: id).then((value) {
      emit(state.copyWith(tickets: value, status: StateStatus.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, message: error));
    });
  }

  Future fetchDepartmentsCubit() async {
    await repository.fetchDepartmentsRepo().then((value) {
      emit(state.copyWith(status: StateStatus.success, departments: value));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, message: error));
    }).onError((UnauthorisedException error, stackTrace) {
      emit(state.copyWith(
          status: StateStatus.failureToken,
          message: 'Please refresh layout !'));
    });
  }

  Future<void> fetchTickets(
      //initValue
      {bool refresh = false,
      TicketsFilter? filter,
      int? id}) async {
    emit(state.copyWith(page: 1));
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading, page: 1));
      limit = 10;
    }
    await repository
        .fetchTicketsRepo(id: id ?? 0, filter: state.filter, page: 1)
        .then((value) {
      List<Tickets>? data2 = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => Tickets.fromRawJson(e))
              .toList()
          : [];
      int lengthTo = value['data']['to'] ?? value['data']['total'];
      int lengthTotal = value['data']['total'];
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      emit(state.copyWith(
          tickets: data2, status: StateStatus.success, filter: state.filter));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, message: error));
    }).onError((UnauthorisedException error, stackTrace) {
      emit(state.copyWith(
          status: StateStatus.failureToken,
          message: 'Please refresh layout !'));
    });
  }

  changeFilter(
      {FilterTicketStatus? filterTicketStatus,
      FilterTimeTicketContact? filterTimeTicketContact}) {
    emit(state.copyWith(
        filterTicketStatus: filterTicketStatus,
        filterTimeTicketContact: filterTimeTicketContact));
  }

  /*----ticket contacts---*/
  actionChangeFilter({
    required FilterTimeTicketContact filterTimeTicket,
    required int id,
    required FilterTicketStatus filterTicketStatus,
  }) async {
    emit(state.copyWith(status: StateStatus.loading));
    try {
      await repository
          .fetchTicketContacts(
              id: id,
              page: state.page = 1,
              filter: state.filterTimeTicketContact,
              filterTicketStatus: state.filterTicketStatus)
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
    } catch (e) {
      emit(state.copyWith(
        status: StateStatus.failure,
        message: e.toString(),
        filterTimeTicketContact: FilterTimeTicketContact.home,
        filterTicketStatus: FilterTicketStatus.statusDefault,
      ));
    }
  }

  Future<void> loadTicketsContact(
      {bool refresh = true,
      int? id,
      required FilterTimeTicketContact filter,
      required FilterTicketStatus filterTicketStatus}) async {
    if (refresh == true) {
      emit(state.copyWith(
          status: StateStatus.loading, message: "loading status"));
    }
    emit(state.copyWith(status: StateStatus.loading));
    await repository
        .fetchTicketContacts(
            page: 1,
            id: id!,
            filter: filter,
            filterTicketStatus: filterTicketStatus)
        .then((value) {
      int lengthTotal = value.total;
      int lengthTo = value.to;
      print('lengthTotal ' +
          lengthTotal.toString() +
          'lengthTo' +
          lengthTo.toString());
      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      emit(state.copyWith(
          contacts: value,
          status: StateStatus.success,
          filterTimeTicketContact: filter,
          filterTicketStatus: filterTicketStatus));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, message: error));
    });
    // print('data from servec' + repository.filerPhysic().toString());
  }

  Future<void> loadMoreTicketsContact({bool refresh = true, int? id}) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));
    await repository
        .fetchTicketContacts(
            page: state.page,
            id: id!,
            filter: state.filterTimeTicketContact,
            filterTicketStatus: state.filterTicketStatus)
        .then((value) {
      int lengthTotal = value.total;
      int lengthTo = value.to;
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
}
