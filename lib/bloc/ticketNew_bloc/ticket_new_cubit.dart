import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/contacts/contact.dart';

import '../../model/home/contacts/contacts.dart';
import '../../respository/ticket_repository.dart';

part 'ticket_new_state.dart';

class TicketNewCubit extends Cubit<TicketNewState> {
  TicketNewCubit({required this.ticketRepo}) : super(TicketNewState());
  final TicketRepository ticketRepo;
  Future fetchRequester() async {
    var data = await ticketRepo.fetchRequester();
    emit(state.copyWith(contacts: data, state: StateStatus.success));
  }

  changeRequest(String data) {
    emit(state.copyWith(request: data, state: StateStatus.success));
  }

  Future createRequester(DataContacts contact) async {
    await ticketRepo.createRequesterRepo(contact).then((value) async {
      var data = await ticketRepo.fetchRequester();
      emit(state.copyWith(contacts: data, state: StateStatus.success));
    });
  }
}
