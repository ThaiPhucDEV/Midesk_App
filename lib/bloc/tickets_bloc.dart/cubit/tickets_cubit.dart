import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/ticket/list_ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this.repository) : super(TicketsInitial());
  final TicketRepository repository;
  Future<void> loadTickets() async {
    //emit(TicketsLoading());

    // await Future.delayed(Duration.zero, () {
    var rs = repository.fetchTickets();
    emit(TicketsLoaded(tickets: rs));
    // });

    // final currentState = state;
    // if (currentState is TicketsLoaded) {
    //   // await Timer(Duration(seconds: 2), () {
    //   //   res!.fetchTickets().then((value) {
    //   //     emit(TicketsLoaded(tickets: value));
    //   //
    //   // Future.delayed(Duration(seconds: 2), () {
    //   // _tickets = currentState.tickets;
    //   var rs = TicketRepository().fetchTickets();
    //   emit(TicketsLoaded(tickets: rs));
    //   // TicketRepository().fetchTickets().then
    //   print('Taskk');
    //  emit(TicketsLoaded(tickets: db));

    // .then((value) => emit(TicketsLoaded(tickets: value)));
    //}); //}
    //  );
    // }
    // ;
  }
}
