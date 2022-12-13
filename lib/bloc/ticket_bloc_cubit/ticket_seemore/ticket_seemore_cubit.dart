import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';

import '../../../respository/ticket_repository.dart';

part 'ticket_seemore_state.dart';

class TicketSeemoreCubit extends Cubit<TicketSeemoreState> {
  final TicketRepository ticketRepo;
  TicketSeemoreCubit({required this.ticketRepo}) : super(TicketSeemoreState());
  //--get tags--

  Future getTagsCubit() async {
    var tags = await ticketRepo.getTagsRepo();
    emit(state.copyWith(ticketdetail: tags));
  }
}
