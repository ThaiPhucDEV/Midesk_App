import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(TicketsLoading());
  final TicketRepository repository;

  int limit = 10;
  bool canLoadmore = true;
  Future<void> loadTickets({bool refresh = false}) async {
    //emit(TicketsLoading());
    // await Future.delayed(Duration.zero, () {
    if (refresh == true) {
      emit(TicketsLoading());
      limit = 10;
      canLoadmore = true;
    }
    if (canLoadmore == false) {
      return;
    }
    var rs = await repository.fetchTickets(limit: limit);
    if (rs.data == null) {
      canLoadmore = false;
      return;
    }
    limit = rs.data!.length + 10;
    emit(TicketsLoaded(tickets: rs));
  }
}
