import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'ticket_detail_state.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  final TicketRepository ticketRepository;
  TicketDetailCubit(this.ticketRepository) : super(TicketDetailState());

  Future fetchDepartmentsCubit() async {
    var data = await ticketRepository.fetchDepartmentsRepo();
    emit(state.copyWith(
        ticketstatus: TicketDetailStatus.success, departments: data));
  }

  reloadName({String? data, Ticketdetail? data2}) {
    emit(state.copyWith(
      ticketstatus: TicketDetailStatus.success,
    ));
  }

  Future fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await ticketRepository.fetchAgentByDepartmentRepo(id: id);
    emit(
        state.copyWith(ticketstatus: TicketDetailStatus.success, agents: data));
  }

  fetchTicket({required String id, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    }
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    //TicketDetails abc = await ticketRepository.fetchTicketDetail(id);//

    await ticketRepository.fetchTicketDetail(id).then((value) {
      if (value != null) {
        Future.delayed(const Duration(milliseconds: 100), () {
          emit(state.copyWith(
              ticketstatus: TicketDetailStatus.success, ticket: value));
        });
      }
    }).onError((error, stackTrace) {
      print('Exceptions Failure Fetch Tickets ' + error.toString());

      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.failure, mess: error.toString()));
    });
  }

  void edit({required bool edit}) {
    emit(state.copyWith(isEdit: edit));
  }

  deleteTicket({required int id}) async {
    await ticketRepository.deleteTicketRepo(id: id);
    // emit(state.copyWith(
    //     mess: state.mess, ticketstatus: TicketDetailStatus.success));
  }

  updateTicketCubit({required Ticketdetail data, required int id}) async {
    if (state.ticketstatus == TicketDetailStatus.success) {
      await ticketRepository.updateTicket(id: id, data: data);
      emit(state.copyWith(
          ticket: data.copyWith(status: data.status.toString())));
    }
  }
}
