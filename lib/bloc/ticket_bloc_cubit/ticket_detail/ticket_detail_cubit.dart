import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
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

  sendImageToServer(int id) async {
    var dataImage = state.images;

    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepository.uploadImage(dataImage, id);
    emit(state.copyWith(ticketstatus: TicketDetailStatus.success, images: []));
  }

  Future loadingImage() async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
  }

  sendFileToServe(int id) async {
    var value = state.files;
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepository.uploadFile(value, id).whenComplete(() async {
      Ticketdetail data =
          await ticketRepository.fetchTicketDetail(id.toString());
      emit(state.copyWith(
          files: [], ticketstatus: TicketDetailStatus.success, ticket: data));
    });
  }

  loadingImages(List<XFile> imagePatch) async {
    var dataImage = state.images.toList();
    dataImage.addAll(imagePatch);
    print('--------111----- ' + dataImage.toString());
    // var res = await ticketRepository.uploadImage(dataImage, id);
    // print(res.toString());
    emit(state.copyWith(
        images: dataImage, ticketstatus: TicketDetailStatus.success));
  }

  loadingFile(List<String>? imagePatch) async {
    var dataImage = state.files.toList();
    dataImage.addAll(imagePatch!);
    print(dataImage.toList());
    // var res = await ticketRepository.uploadFile(dataImage, id);
    // print(res.toString());
    emit(state.copyWith(
        files: dataImage, ticketstatus: TicketDetailStatus.success));
    // return dataImage;
  }

  loadingImageCamera({required XFile imagePatch}) async {
    var dataImage = state.images;
    dataImage.add(imagePatch);
    // var res = await ticketRepository.uploadImage(dataImage, id);
    // print(res.toString());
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

  Future fetchTicketNoLoading(
      {required String id, bool refresh = false}) async {
    try {
      var db = await ticketRepository.fetchTicketDetail(id);
      emit(
          state.copyWith(ticketstatus: TicketDetailStatus.success, ticket: db));
    } on AppException catch (e) {
      Future.error(e.toString());
    }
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
  }

  changeStateIsShowOption(bool isCheck) {
    emit(state.copyWith(isShowOption: isCheck));
  }

  removeItem(int index) {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    // state.images.removeAt(index);
    emit(state.copyWith(
      ticketstatus: TicketDetailStatus.success,
    ));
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
    await ticketRepository.classComment(
        classifyComment: classifyComment, content: content, idTicket: idTicket);
  }

  Future updateTicketCubitStatusPiority(
      {required Ticketdetail data, required int id}) async {
    await ticketRepository.updateTicketRepoStatusPriority(id: id, data: data);
    emit(state.copyWith(ticket: data.copyWith(status: data.status.toString())));
  }

  Future updateTicketCubit2(
      {String? data, required int id, int? idLabel, int? idCategory}) async {
    await ticketRepository.updateTicketRepo2(
        id: id, data: data, idLabel: idLabel, idCategory: idCategory);

    emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
  }

  Future updateCategoryTicketCubit({required int id, int? idCategory}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepository
        .updateTicketRepo2(id: id, idCategory: idCategory)
        .then((value) async {
      Ticketdetail data =
          await ticketRepository.fetchTicketDetail(id.toString());

      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.success, ticket: data));
    });
  }

  Future updateAssignAgent({required int idAgent, required int id}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepository.updateAssignAgentTicket(idAgent: idAgent, id: id);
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
  Future getCategorysCubit({int idParent = 0}) async {
    var categorys = await seemoreRepo.getCategorys(idParent: idParent);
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
