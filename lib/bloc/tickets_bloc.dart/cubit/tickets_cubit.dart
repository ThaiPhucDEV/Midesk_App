import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

import '../../../model/user/User.dart';
import '../../../util/preference_utils.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(const TicketsState());
  final TicketRepository repository;
  // var a = PreferenceUtils.init();
  int limit = 10;
  bool canLoadmore = true;

  changeTicketFilter(TicketsFilter filter) async {
    emit(state.copyWith(
      filter: filter,
      status: StateStatus.success,
    ));
    await loadTickets(refresh: true, filter: filter);
  }

  Future<void> loadTickets(
      {bool refresh = false, TicketsFilter? filter}) async {
    var userMap = jsonDecode(PreferenceUtils.getString('profile').toString());
    var user = User.fromJson(userMap);
    var id = user.data_user?.agent_id;
    print('data cuar id');
    print(id.toString());
    /////----/////
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading));
      canLoadmore = true;
      limit = 10;
    }
    if (canLoadmore == false) {
      return;
    }
    var rs = await repository.fetchTickets(
      id: id!,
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

  Future loadTicketsContact({bool refresh = true, int? id}) async {
    if (refresh == true) {
      emit(state.copyWith(
          status: StateStatus.loading,
          contacts: TicketsContact.emprty(),
          message: "hahahaha"));
      Future.delayed(Duration(seconds: 1)).then((value) async {
        var rs = await repository.fetchTicketContacts(id: id!);
        emit(state.copyWith(contacts: rs, status: StateStatus.success));
      });
    }
  }
}
