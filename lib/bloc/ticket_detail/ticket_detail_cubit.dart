import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'ticket_detail_state.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  final TicketRepository _ticketRepository;
  TicketDetailCubit(this._ticketRepository) : super(TicketDetailInitial());

  fetchTicket({required String id, bool refresh = false}) async {
    if (refresh == true) {
      emit(TicketDetailLoading());
    }
    emit(TicketDetailLoading());
    await _ticketRepository.fetchTicketDetail(id).then((value) {
      if (value != null) {
        Future.delayed(const Duration(milliseconds: 100), () {
          emit(TicketDetailLoaded(
            ticket: value,
          ));
        });
      }
      // else {
      //   emit(TicketDetailLoadError(mess: 'Error Data'));
      // }
      // emit(state.copyWith(
      //     ticket: value,
      //     status: TicketDetailStatus
      //         .success)); //giữ db cũ, chỉ hiển thị db cần thay đổi
      print('data detail');
      print(value.toJson());
    }).onError((error, stackTrace) {
      print(stackTrace);
      emit(TicketDetailLoadError(mess: 'Error Data'));
      // emit(state.copyWith(
      //     error: error.toString(), status: TicketDetailStatus.failure));
    });
  }

  updateTicketCubit({
    required String data,
    int id = 5709,
  }) async {
    // emit(TicketDetailLoaded(ticket: data2));
    // emit((state as TicketDetailLoaded).ticket.copyWith(ticket: data2));

    if (state is TicketDetailLoaded) {
      // emit
      await _ticketRepository.updateTicket(id: id, data: data);
      emit(TicketDetailLoaded(
          ticket: (state as TicketDetailLoaded).ticket.copyWith(status: data)));
    }
  }
}
