import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

import '../../../utils/preference_utils.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(const TicketsState());
  final TicketRepository repository;
  // var a = PreferenceUtils.init();

  int limit = 10;
  bool canLoadmore = true;

  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);

/*-----tickets------*/
  getTotalTicketcubit() async {
    var rs = await repository.getTotalTicketRepo();
    if (rs != null) {
      emit(state.copyWith(
          status: StateStatus.success, dataTotal: rs['data']['data2']));
    } else {
      print('DAY LA LOI CUBIT');
    }
  }

  changeTicketFilter(TicketsFilter filters, int? id) async {
    emit(state.copyWith(
      filter: filters,
      status: StateStatus.success,
    ));
    await loadTickets(refresh: true, filter: filters, id: id);
  }

  reload({String? data, String? data2}) {
    emit(state.copyWith(
        status: StateStatus.success, department: data, agent: data2));
  }

  Future loadTicketBack({required int id, TicketsFilter? filters}) async {
    // if (state.status == StateStatus.success) {
    //   emit(state.copyWith(status: StateStatus.loading));
    ListTicket resultTickets = await repository.fetchTickets(
        id: id, limit: limit, filter: state.filter);
    var resultTotal = await repository.getTotalTicketRepo();
    if (resultTickets != null && resultTotal != null) {
      emit(state.copyWith(
          tickets: resultTickets,
          status: StateStatus.success,
          dataTotal: resultTotal['data']['data2']));
    }
  }

  Future<void> loadTickets(
      {bool refresh = false, TicketsFilter? filter, int? id}) async {
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading));
      canLoadmore = true;
      limit = 10;
    }
    if (canLoadmore == false) {
      return;
    }

    await repository
            .fetchTickets(id: id ?? 0, limit: limit, filter: state.filter)
            .then((value) {
      if (value.data.isEmpty) {
        canLoadmore = false;
        return;
      } else {
        canLoadmore = true;
        limit = value.data.length + 10;
        emit(state.copyWith(
            tickets: value, status: StateStatus.success, filter: state.filter));
      }
      if (value.data.length < 10) {
        canLoadmore = false;
        return;
      }
    })
        // .onError((error, stackTrace) {
        //   print(error);
        //   print(stackTrace);
        //   emit(state.copyWith(
        //       message: error.toString(), status: StateStatus.failure));
        // }
        // )
        ;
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
    var rs = await repository.fetchTicketContacts(
        limit: limit,
        id: id!,
        filter: filter,
        filterTicketStatus: filterTicketStatus);

    emit(state.copyWith(
        contacts: rs,
        status: StateStatus.success,
        filterTimeTicketContact: filter,
        filterTicketStatus: filterTicketStatus));
    // print('data from servec' + repository.filerPhysic().toString());
  }
}
