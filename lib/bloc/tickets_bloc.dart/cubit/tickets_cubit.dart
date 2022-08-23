import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repo) : super(TicketsInitial());
  TicketRepository? repo;
  void loadTickets() {
    if (state is TicketsLoading) {
      Future.delayed(Duration(seconds: 2), () {});
    }
    var _tickets = <Tickets>[];
    final currentState = state;
    if (currentState is TicketsLoaded) {
      // Timer(Duration(seconds: 2), () {
      //   res!.fetchTickets().then((value) {
      //     emit(TicketsLoaded(tickets: value));
      //   });
      Future.delayed(Duration(seconds: 2), () {
        // _tickets = currentState.tickets;
        repo!
            .fetchTickets()
            .then((value) => emit(TicketsLoaded(tickets: _tickets)));
      });
    }
    ;
  }
}
