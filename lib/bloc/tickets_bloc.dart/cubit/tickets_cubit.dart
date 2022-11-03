import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

import '../../../main.dart';
import '../../../model/user/User.dart';
import '../../../utils/preference_utils.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(const TicketsState());
  final TicketRepository repository;
  // var a = PreferenceUtils.init();
  int limit = 10;
  bool canLoadmore = true;

  var userMap = jsonDecode(PreferenceUtils.getString('profile')!);

  changeTicketFilter(TicketsFilter filters) async {
    emit(state.copyWith(
      filter: filters,
      status: StateStatus.success,
    ));
    await loadTickets(
      refresh: true, // filter: filters
    );
  }

  Future<void> loadTickets({
    bool refresh = false,
    int id = 0,
    // TicketsFilter? filter
  }) async {
    // var user = User.fromJson(userMap);
    // var id = user.data_user.agent_id;

/*-----tickets------*/

    // emit(state.copyWith(status: StateStatus.loading));refresh == true;
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading));
      canLoadmore = true;
      limit = 10;
    }
    if (canLoadmore == false) {
      return;
    }
    var rs = await repository.fetchTickets(
      id: id,
      limit: limit,
      filter: state.filter,
    );
    if (rs.data.isEmpty) {
      canLoadmore = false;
      return;
    }
    limit = rs.data.length + 10;
    emit(state.copyWith(
        tickets: rs, status: StateStatus.success, filter: state.filter));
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

  //--filter status--//

  // Future changeFilterStatus2(
  //     {required FilterTicketStatus filterTimeTicketStatus,
  //     required int id,
  //     required FilterTimeTicketContact filterTimeTicketContact}) async {
  //   emit(state.copyWith(
  //       filterTicketStatus: filterTimeTicketStatus,
  //       status: StateStatus.success));
  //   await loadTicketsContactFilterStatus(
  //       id: id,
  //       filterTicketStatus: filterTimeTicketStatus,
  //       filterTimeTicketContact: filterTimeTicketContact);
  // }

  // Future loadTicketsContactFilterStatus(
  //     {int? id,
  //     FilterTicketStatus? filterTicketStatus,
  //     FilterTimeTicketContact? filterTimeTicketContact}) async {
  //   emit(
  //       state.copyWith(status: StateStatus.loading, message: "loading status"));
  //   var rs = await repository.filerPhysic(
  //       filterTicketStatus: state.filterTicketStatus,
  //       id: id!,
  //       filter: state.filterTimeTicketContact);

  //   emit(state.copyWith(
  //       contacts: rs,
  //       status: StateStatus.success,
  //       filterTimeTicketContact: state.filterTimeTicketContact,
  //       filterTicketStatus: state.filterTicketStatus));
  // }
}
