import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(const TicketsState());
  final TicketRepository repository;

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
    //emit(TicketsLoading());
    // await Future.delayed(Duration.zero, () {
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading));
      canLoadmore = true;
      limit = 10;
    }
    if (canLoadmore == false) {
      return;
    }

    var rs = await repository.fetchTickets(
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
