import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'ticket_detail_state.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  final TicketRepository _ticketRepository;
  TicketDetailCubit(this._ticketRepository)
      : super(TicketDetailState(ticket: Data()));

  fetchTicket({required String id}) async {
    await _ticketRepository.fetchTicketDetail(id).then((value) {
      emit(state.copyWith(
          ticket: value,
          status: TicketDetailStatus
              .success)); //giữ db cũ, chỉ hiển thị db cần thay đổi
      print('data detail');
      print(value.toJson());
    }).onError((error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(
          error: error.toString(), status: TicketDetailStatus.failure));
    });
  }
}
