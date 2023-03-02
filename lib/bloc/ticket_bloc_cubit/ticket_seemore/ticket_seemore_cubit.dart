import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_seemore.dart';

import '../../../respository/seemore_repository.dart';
import '../../../respository/ticket_repository.dart';

part 'ticket_seemore_state.dart';

class TicketSeemoreCubit extends Cubit<TicketSeemoreState> {
  final TicketRepository ticketRepo;
  final SeemoreRepository seemoreRepo;
  TicketSeemoreCubit({required this.ticketRepo, required this.seemoreRepo})
      : super(TicketSeemoreState());
  //--get tags--
  // -- payload tag
  reloadTag(String tag) {
    emit(state.copyWith(tag: tag));
  }

  searchLabelCubit(String data) {}

// get tags
  // Future getTagsCubit() async {
  //   emit(state.copyWith(status: StateStatus.loading));
  //   var tags = await ticketRepo.getTagsRepo();
  //   var db = tags["id"];
  //   print('===============id=============');
  //   print(db.toString());
  //   emit(state.copyWith(tags: tags, status: StateStatus.success));
  // }

  // //-get labels
  // Future getLabelsCubit() async {
  //   var labels = await seemoreRepo.getLabels();
  //   emit(state.copyWith(labels: labels, status: StateStatus.success));
  // }

  // //-get category
  // Future getCategorysCubit() async {
  //   var categorys = await seemoreRepo.getCategorys();
  //   emit(state.copyWith(categorys: categorys, status: StateStatus.success));
  // }
}
