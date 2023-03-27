import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:midesk/libs/src/utils.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

import '../../../../model/user/User.dart';
import '../../../../utils/preference_utils.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(TicketsState());
  final TicketRepository repository;

  // var a = PreferenceUtils.init();

  int limit = 10;

  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);

/*-----tickets------*/
  void loadmoreTicket({TicketsFilter? filter, int? id}) async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) return;
    emit(state.copyWith(page: state.page + 1));
    var data = await repository.fetchTickets(
      id: id ?? 0,
      limit: limit,
      filter: state.filter,
      page: state.page,
    );
    var data2 = data['data']['data'] != null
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
        tickets: [...state.tickets, ...data2],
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
      loadTickets(id: id, refresh: false, filter: filter);
    }
  }

  Future getTotalTicketcubit() async {
    var rs = await repository.getTotalTicketRepo();
    if (rs != null) {
      emit(state.copyWith(
          status: StateStatus.success, dataTotal: rs['data']['data2']));
    } else {
      print('DAY LA LOI CUBIT');
    }
  }

  init(int id) async {
    await Future.wait([
      this.loadTickets(id: id),
      this.getTotalTicketcubit(),
      this.fetchDepartmentsCubit()
    ]);
  }

  dispore() {}

  changeTicketFilter(TicketsFilter filters, int? id) async {
    emit(state.copyWith(filter: filters, status: StateStatus.success));
    await loadTickets(refresh: true, filter: filters, id: id);
  }

  realoadData(int depart) {
    emit(state.copyWith(idDepartment: depart));
    emit(state.copyWith(status: StateStatus.success));
  }

  payloadData(int agent) {
    emit(state.copyWith(idAgent: agent));
    emit(state.copyWith(status: StateStatus.success));
  }

  reloadName({String? data, String? data2}) {
    emit(state.copyWith(
        status: StateStatus.success, department: data, agent: data2));
  }

//no loading
  Future loadTicketBack({required int id, TicketsFilter? filters}) async {
    // if (state.status == StateStatus.success) {
    //   emit(state.copyWith(status: StateStatus.loading));

    var resultTickets = await repository.fetchTickets(
        page: 1, id: id, limit: limit, filter: state.filter);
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
    emit(state.copyWith(tickets: data, status: StateStatus.success));
  }

  Future fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await repository.fetchAgentByDepartmentRepo(id: id);
    emit(state.copyWith(status: StateStatus.success, agents: data));
  }

  Future getTicketByDepartmentCubit({required int id}) async {
    emit(state.copyWith(status: StateStatus.loading));
    List<Tickets> data = await repository.getTicketByDepartmentRepo(id: id);
    emit(state.copyWith(tickets: data, status: StateStatus.success));
  }

  Future fetchDepartmentsCubit() async {
    var data = await repository.fetchDepartmentsRepo();
    emit(state.copyWith(status: StateStatus.success, departments: data));
  }

  Future<void> loadTickets(
      {bool refresh = false, TicketsFilter? filter, int? id}) async {
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading, page: 1));
      // canLoadmore = true;
      limit = 10;
    }
    // if (canLoadmore == false) {
    //   return;
    // }
    // emit(state.copyWith(state: StateStatus.loading));
    await repository
        .fetchTickets(id: id ?? 0, limit: limit, filter: state.filter, page: 1)
        .then((value) {
      // if (value.data.isEmpty || value.data == []) {
      //   canLoadmore = false;
      //   emit(state.copyWith(status: StateStatus.success, tickets: value));
      //   return;
      // }
      List<Tickets>? data2 = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => Tickets.fromRawJson(e))
              .toList()
          : [];
      // canLoadmore = true;
      emit(state.copyWith(
          tickets: data2, status: StateStatus.success, filter: state.filter));

      // canLoadmore = false;
      emit(state.copyWith(status: StateStatus.success));
      return;
    }).onError((error, stackTrace) {
      print("This Bug Fetchticket" + error.toString());
      // emit(state.copyWith(status: StateStatus.failure));
      // canLoadmore = false;
      print(stackTrace);
      emit(state.copyWith(status: StateStatus.failure));
    });
  }

  Future<void> loadTicketsLoadMore(
      {bool refresh = false, TicketsFilter? filter, int? id}) async {
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading));
      // canLoadmore = true;
      limit = 10;
    }
    // if (canLoadmore == false) {
    // return;
    // }

    await repository
        .fetchTickets(
            id: id ?? 0, limit: limit, filter: state.filter, page: state.page)
        .then((value) {
      if (value.data.isEmpty || value.data == []) {
        // canLoadmore = false;
        emit(state.copyWith(status: StateStatus.success));
        return;
      } else {
        // canLoadmore = true;
        limit = value.data.length + 10;
        // limit = 10;
        // if (state.tickets.data.length == value.to) {
        //   emit(state.copyWith(page: state.page + 1));
        //   emit(state.copyWith(
        //       tickets: value,
        //       status: StateStatus.success,
        //       filter: state.filter));
        //   canLoadmore = false;
        // }

        print('pagee' + state.page.toString());
        emit(state.copyWith(
            tickets: value, status: StateStatus.success, filter: state.filter));
      }
      if (value.data.length < 10 || value.data.length <= 0) {
        // canLoadmore = false;
        emit(state.copyWith(status: StateStatus.success));
        return;
      }
    });
  }

  /*----ticket contacts---*/
  changeFilter(
      {required FilterTimeTicketContact filterTimeTicket,
      required int id,
      required FilterTicketStatus filterTicketStatus}) async {
    emit(state.copyWith(status: StateStatus.loading));
    emit(state.copyWith(
        filterTimeTicketContact: filterTimeTicket,
        filterTicketStatus: filterTicketStatus,
        status: StateStatus.success));

    var rs = await repository.fetchTicketContacts(
      id: id,
      limit: limit,
      filter: filterTimeTicket,
      filterTicketStatus: filterTicketStatus,
    );
    emit(state.copyWith(contacts: rs, status: StateStatus.success));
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
    await repository
        .fetchTicketContacts(
            limit: limit,
            id: id!,
            filter: filter,
            filterTicketStatus: filterTicketStatus)
        .then((value) {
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
}
