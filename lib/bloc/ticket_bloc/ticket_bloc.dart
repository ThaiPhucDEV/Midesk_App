import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../model/home/ticket/ticket2/tickets.dart';
part 'ticket_event.dart';
part 'ticket_state.dart';

//bussiness logic
class TicketBloc extends Bloc<TicketEvent, TicketState> {
  TicketBloc() : super(TicketInitial()) {
    on<TicketInitialEvent>(onInitial);
    on<onLoadingTicket>(onLoading);
    on<onRemoveTicktes>(onRemoveTickets);
  }

  List<Tickets?> selected = [];

  void onInitial(event, emit) {
    // emit(TicketInitial());
    emit(TicketLoaded());
  }

  void onRemoveTickets(onRemoveTicktes event, Emitter<TicketState> emit) {}

  void onLoading(onLoadingTicket event, Emitter<TicketState> emit) async {
    // final api = ApiProvider();
    // emit(TicketLoaded(tickets: api.getAllTicket()));
    // emit(TicketInitial());
    if (selected.isEmpty) {
      emit(TicketLoaded());
      print('on trues');
    } else {
      emit(TicketLoaded());
      print('on false');
    }

    // await Future.delayed(Duration(seconds: 1), () {
    //   emit(TicketLoaded());
    // });
  }
}
