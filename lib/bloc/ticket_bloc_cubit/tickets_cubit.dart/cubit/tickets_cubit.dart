import 'dart:convert';

import 'package:bloc/bloc.dart';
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
  bool canLoadmore = true;

  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);

/*-----tickets------*/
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
          state: StateStatus.success, dataTotal: rs['data']['data2']));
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
    emit(state.copyWith(filter: filters, state: StateStatus.success));
    await loadTickets(refresh: true, filter: filters, id: id);
  }

  realoadData(int depart) {
    emit(state.copyWith(idDepartment: depart));
    emit(state.copyWith(state: StateStatus.success));
  }

  payloadData(int agent) {
    emit(state.copyWith(idAgent: agent));
    emit(state.copyWith(state: StateStatus.success));
  }

  reloadName({String? data, String? data2}) {
    emit(state.copyWith(
        state: StateStatus.success, department: data, agent: data2));
  }

//no loading
  Future loadTicketBack({required int id, TicketsFilter? filters}) async {
    // if (state.status == StateStatus.success) {
    //   emit(state.copyWith(status: StateStatus.loading));
    ListTicket resultTickets = await repository.fetchTickets(
        id: id, limit: limit, filter: state.filter);
    var resultTotal = await repository.getTotalTicketRepo();
    if (resultTickets != null && resultTotal != null) {
      emit(state.copyWith(
          tickets: resultTickets,
          state: StateStatus.success,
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
    emit(state.copyWith(state: StateStatus.loading));
    var data = await repository.getTicketByAgent(
        idAgent: idAgent, idDepartment: idDepartment);
    emit(state.copyWith(tickets: data, state: StateStatus.success));
  }

  Future fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await repository.fetchAgentByDepartmentRepo(id: id);
    emit(state.copyWith(state: StateStatus.success, agents: data));
  }

  Future getTicketByDepartmentCubit({required int id}) async {
    emit(state.copyWith(state: StateStatus.loading));
    ListTicket data = await repository.getTicketByDepartmentRepo(id: id);
    emit(state.copyWith(tickets: data, state: StateStatus.success));
  }

  Future fetchDepartmentsCubit() async {
    var data = await repository.fetchDepartmentsRepo();
    emit(state.copyWith(state: StateStatus.success, departments: data));
  }

  Future<void> loadTickets(
      {bool refresh = false, TicketsFilter? filter, int? id}) async {
    if (refresh == true) {
      emit(state.copyWith(state: StateStatus.loading));
      canLoadmore = true;
      limit = 10;
    }
    if (canLoadmore == false) {
      return;
    }
    // emit(state.copyWith(state: StateStatus.loading));
    await repository
        .fetchTickets(id: id ?? 0, limit: limit, filter: state.filter)
        .then((value) {
      if (value.data.isEmpty || value.data == []) {
        canLoadmore = false;
        emit(state.copyWith(state: StateStatus.success, tickets: value));
        return;
      } else {
        canLoadmore = true;
        limit = value.data.length + 10;
        emit(state.copyWith(
            tickets: value, state: StateStatus.success, filter: state.filter));
      }
      if (value.data.length < 10) {
        canLoadmore = false;
        emit(state.copyWith(state: StateStatus.success));
        return;
      }
    }).onError((error, stackTrace) {
      print("This Bug Fetchticket" + error.toString());
      // emit(state.copyWith(status: StateStatus.failure));
      canLoadmore = false;
      print(stackTrace);
      emit(state.copyWith(state: StateStatus.failure));
    });
  }

  Future<void> loadTicketsLoadMore(
      {bool refresh = false, TicketsFilter? filter, int? id}) async {
    if (refresh == true) {
      emit(state.copyWith(state: StateStatus.loading));
      canLoadmore = true;
      limit = 10;
    }
    if (canLoadmore == false) {
      return;
    }

    await repository
        .fetchTickets(id: id ?? 0, limit: limit, filter: state.filter)
        .then((value) {
      if (value.data.isEmpty || value.data == []) {
        canLoadmore = false;
        emit(state.copyWith(state: StateStatus.success));
        return;
      } else {
        canLoadmore = true;
        limit = value.data.length + 10;
        emit(state.copyWith(
            tickets: value, state: StateStatus.success, filter: state.filter));
      }
      if (value.data.length < 10 || value.data.length <= 0) {
        canLoadmore = false;
        emit(state.copyWith(state: StateStatus.success));
        return;
      }
    });
  }

  /*----ticket contacts---*/
  changeFilter(
      {required FilterTimeTicketContact filterTimeTicket,
      required int id,
      required FilterTicketStatus filterTicketStatus}) async {
    emit(state.copyWith(state: StateStatus.loading));
    emit(state.copyWith(
        filterTimeTicketContact: filterTimeTicket,
        filterTicketStatus: filterTicketStatus,
        state: StateStatus.success));

    var rs = await repository.fetchTicketContacts(
      id: id,
      limit: limit,
      filter: filterTimeTicket,
      filterTicketStatus: filterTicketStatus,
    );
    emit(state.copyWith(contacts: rs, state: StateStatus.success));
  }

  Future<void> loadTicketsContact(
      {bool refresh = true,
      int? id,
      required FilterTimeTicketContact filter,
      required FilterTicketStatus filterTicketStatus}) async {
    if (refresh == true) {
      emit(state.copyWith(
          state: StateStatus.loading, message: "loading status"));
    }
    var rs = await repository.fetchTicketContacts(
        limit: limit,
        id: id!,
        filter: filter,
        filterTicketStatus: filterTicketStatus);

    emit(state.copyWith(
        contacts: rs,
        state: StateStatus.success,
        filterTimeTicketContact: filter,
        filterTicketStatus: filterTicketStatus));
    // print('data from servec' + repository.filerPhysic().toString());
  }
}
