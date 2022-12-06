import 'dart:convert';
import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'ticket_detail_state.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  final TicketRepository _ticketRepository;
  TicketDetailCubit(this._ticketRepository) : super(TicketDetailState());

  fetchTicket({required String id, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    }
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    await _ticketRepository.fetchTicketDetail(id).then((value) {
      if (value != null) {
        Future.delayed(const Duration(milliseconds: 100), () {
          emit(state.copyWith(
              ticketstatus: TicketDetailStatus.success, ticket: value));
        });
      }
    }).onError((error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.failure, mess: 'Error Data'));
    });
  }

  void edit({required bool edit}) {
    emit(state.copyWith(isEdit: edit));
  }

  deleteTicket({required int id}) async {
    await _ticketRepository.deleteTicketRepo(id: id);
    // emit(state.copyWith(
    //     mess: state.mess, ticketstatus: TicketDetailStatus.success));
  }

  updateTicketCubit({required String data, int id = 5709}) async {
    if (state.ticketstatus == TicketDetailStatus.loading) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    }

    if (state.ticketstatus == TicketDetailStatus.success) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
      var a = await _ticketRepository.updateTicket(id: id, data: data);
      // emit(TicketDetailLoaded(
      //     ticketstatus: TicketDetailStatus.loading,
      //     ticket: (state as TicketDetailLoaded).ticket.copyWith(status: data)));
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.success,
          ticket: state.ticket.copyWith(status: data)));
    }
  }
}
