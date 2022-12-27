import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';

part 'ticket_detail_state.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  final TicketRepository ticketRepository;
  final SeemoreRepository seemoreRepo;
  TicketDetailCubit(this.ticketRepository, this.seemoreRepo)
      : super(TicketDetailState());

  Future fetchDepartmentsCubit() async {
    var data = await ticketRepository.fetchDepartmentsRepo();
    emit(state.copyWith(
        ticketstatus: TicketDetailStatus.success, departments: data));
  }

  @override
  onChange(Change<TicketDetailState> state) {}

  changeClassifyComment(ClassifyComment classifys) async {
    print('------------classity data------------');
    print(classifys.toString());
    emit(state.copyWith(
      classify: classifys,
      ticketstatus: TicketDetailStatus.success,
    ));
  }

  getImages(List<String> imagePatch, int id) async {
    var dataImage = state.images.toList();
    dataImage.addAll(imagePatch);

    var res = await ticketRepository.uploadImage(dataImage, id);
    print(res.toString());
    emit(state.copyWith(
        images: dataImage, ticketstatus: TicketDetailStatus.success));
    print(state.images);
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

  Future fetchTicket({required String id, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    }
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    //TicketDetails abc = await ticketRepository.fetchTicketDetail(id);//
    try {
      var db = await ticketRepository.fetchTicketDetail(id);
      emit(
          state.copyWith(ticketstatus: TicketDetailStatus.success, ticket: db));
    } on AppException catch (e) {
      Future.error(e.toString());
    }
    // .then((value) {

    // }).onError((error, stackTrace) {
    //   print('Exceptions Failure Fetch Tickets ' + error.toString());

    //   emit(state.copyWith(
    //       ticketstatus: TicketDetailStatus.failure, mess: error.toString()));
    // });
  }

  changeStateIsShowOption(bool isCheck) {
    emit(state.copyWith(isShowOption: isCheck));
  }

  Future deleteTicket({required int id}) async {
    await ticketRepository.deleteTicketRepo(id: id);
    // emit(state.copyWith(
    //     mess: state.mess, ticketstatus: TicketDetailStatus.success));
  }

  //classify comment
  Future classifyCommentCubit(
      {required ClassifyComment classifyComment,
      required String content,
      required String id,
      required int idTicket}) async {
    await ticketRepository
        .classComment(
            classifyComment: classifyComment,
            content: content,
            idTicket: idTicket)
        .whenComplete(() async {
      Ticketdetail data = await ticketRepository.fetchTicketDetail(id);
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.success, ticket: data));
    });
  }

  Future updateTicketCubitStatusPiority(
      {required Ticketdetail data, required int id}) async {
    await ticketRepository.updateTicketRepoStatusPriority(id: id, data: data);
    emit(state.copyWith(ticket: data.copyWith(status: data.status.toString())));
  }

  Future updateTicketCubit2(
      {String? data, required int id, int? idLabel}) async {
    await ticketRepository.updateTicketRepo2(
        id: id, data: data, idLabel: idLabel);

    emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
  }

  Future updateAssignAgent({required int idAgent, required int id}) async {
    await ticketRepository.updateAssignAgentTicket(idAgent: idAgent, id: id);
    emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
  }
  //seemor

  Future getTagsCubit() async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var tags = await ticketRepository.getTagsRepo();

    // db.add(tags['id']);
    print('===============id=============');
    emit(state.copyWith(tags: tags, ticketstatus: TicketDetailStatus.success));
  }

  //-get labels
  Future getLabelsCubit() async {
    var labels = await seemoreRepo.getLabels();
    emit(state.copyWith(
        labels: labels, ticketstatus: TicketDetailStatus.success));
  }

  //-get category
  Future getCategorysCubit() async {
    var categorys = await seemoreRepo.getCategorys();
    emit(state.copyWith(
        categorys: categorys, ticketstatus: TicketDetailStatus.success));
  }

  // update tag
  Future updateTagCubit({required int idTicket, required int idTag}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));

    await seemoreRepo.updateTagRepo(idTag: idTag, idTicket: idTicket);

    emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
  }

  //delete tag
  Future deleteTagCubit({required int idTicket, required int idTag}) async {
    var data =
        await seemoreRepo.deleteTagRepo(idTicket: idTicket, idTag: idTag);
    emit(state.copyWith(
        tags: data['data'], ticketstatus: TicketDetailStatus.success));
  }
}
