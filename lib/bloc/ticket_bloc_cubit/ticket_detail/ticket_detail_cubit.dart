import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/seemore_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';

import '../../../model/home/contacts/contacts.dart';

part 'ticket_detail_state.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  final TicketRepository ticketRepo;
  final SeemoreRepository seemoreRepo;
  TicketDetailCubit(this.ticketRepo, this.seemoreRepo)
      : super(TicketDetailState());

  Future fetchDepartmentsCubit() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var data = await ticketRepo.fetchDepartmentsRepo();
    emit(state.copyWith(
        ticketstatus: TicketDetailStatus.success, departments: data));
  }

  Future fetchRequester() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var data = await ticketRepo.fetchRequester();
    emit(state.copyWith(
        contacts: data, ticketstatus: TicketDetailStatus.success));
  }

  init(String id) async {
    await Future.wait([
      this.fetchTicket(id: id),
      this.fetchRequester(),
      this.getCategorysCubit(),
      this.fetchDepartmentsCubit(),
    ]).then((value) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.failure, mess: error.toString()));
    });
  }
  /*
  _cubit
    //     .fetchTicket(id: widget.id.toString())
    //     .whenComplete(() {
    //       _cubit.fetchRequester();
    //     })
    //     .whenComplete(() => _cubit.getCategorysCubit())
    //     .whenComplete(() => _cubit.fetchDepartmentsCubit());
    // titleController.text = widget.titleTicket;
    // edittitleController.text = titleController.text;
    // _cubit.changeStateIsShowOption(false);
  */

  initSeemore(String id) async {
    await Future.wait([
      this.fetchTicket(id: id),
    ]).then((value) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
    });
  }

  Future changeRequest(
      {required Ticketdetail ticket, int? idAgent, String? name}) async {
    emit(state.copyWith(
        ticket: ticket.copyWith(
            requesterInfo: ticket.requesterInfo.copyWith(fullname: name)),
        ticketstatus: TicketDetailStatus.success,
        idAgent: idAgent));
  }

  Future changeIdAgent({int? idAgent}) async {
    emit(state.copyWith(
        ticketstatus: TicketDetailStatus.success, idAgent: idAgent));
  }

  //ticket-detail
  Future updateTicketDetailRequester(
      {required int id, required int idTicket}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepo
        .updateRequesterTicketDetail(id: id, idTicket: idTicket)
        .then((value) {
      fetchTicketNoLoading(id: idTicket.toString());
      emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
    }).onError((AppException error, stackTrace) {
      if (error.errorCode == 404) {
        emit(state.copyWith(
            ticketstatus: TicketDetailStatus.failure,
            mess: 'Please check data!'));
      }
    });
  }

  changeIdRequester({int idRequest = 0}) {
    emit(state.copyWith(idRequester: idRequest));
  }

  Future changeName({required Ticketdetail ticket, String name = ''}) async {
    emit(state.copyWith(
        ticket: ticket.copyWith(
            getTicketAssign: ticket.getTicketAssign.copyWith(fullname: name))));
  }

  changeClassifyComment(ClassifyComment classifys) async {
    print('------------classity data------------');
    print(classifys.toString());
    emit(state.copyWith(
        classify: classifys, ticketstatus: TicketDetailStatus.success));
  }

  Future sendFileToServe(int id) async {
    List<XFile> value = state.files.toList();
    List<XFile> images = state.images;
    value.addAll(images);

    emit(state.copyWith(
        ticketstatus: TicketDetailStatus.loadingImage, images: [], files: []));
    // await ticketRepo.uploadImage(dataImage, id).whenComplete(() async {
    print('POST IMAGE');
    return await ticketRepo.uploadFile(value, id).whenComplete(() async {
      emit(state.copyWith(isSendFile: false));
      Ticketdetail data = await ticketRepo.fetchTicketDetail(id.toString());

      emit(state.copyWith(
          images: [],
          files: [],
          ticketstatus: TicketDetailStatus.success,
          ticket: data));
    });
    // });
  }

  loadingImages(List<XFile> imagePatch) async {
    var dataImage = state.images.toList();
    dataImage.addAll(imagePatch);
    emit(state.copyWith(isSendFile: true));
    emit(state.copyWith(
        images: dataImage,
        ticketstatus: TicketDetailStatus.success,
        isSend: true));
  }

  loadingFile(List<XFile>? imagePatch) async {
    var dataImage = state.files.toList();
    dataImage.addAll(imagePatch!);
    emit(state.copyWith(isSendFile: true));
    print(dataImage.toList());
    emit(state.copyWith(
        files: dataImage,
        ticketstatus: TicketDetailStatus.success,
        isSend: true));
  }

  loadingImageCamera({required XFile imagePatch}) async {
    var dataImage = state.images.toList();
    dataImage.add(imagePatch);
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
    var data = await ticketRepo.fetchAgentByDepartmentRepo(id: id);
    emit(
        state.copyWith(ticketstatus: TicketDetailStatus.success, agents: data));
  }

  Future fetchTicket({required String id, bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    }
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    //TicketDetails abc = await ticketRepository.fetchTicketDetail(id);//

    await ticketRepo
        .fetchTicketDetail(id)
        .then((value) => emit(state.copyWith(
            ticketstatus: TicketDetailStatus.success, ticket: value)))
        .onError((AppException error, stackTrace) {
      if (error.errorCode == 500) {
        emit(state.copyWith(ticketstatus: TicketDetailStatus.failure));
      }
    });
  }

  Future fetchTicketNoLoading(
      {required String id, bool refresh = false}) async {
    //TicketDetails abc = await ticketRepository.fetchTicketDetail(id);//
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepo
        .fetchTicketDetail(id)
        .then((value) => emit(state.copyWith(
            ticketstatus: TicketDetailStatus.success, ticket: value)))
        .onError((AppException e, stackTrace) {
      if (e.errorCode == 500 || e.errorCode == 429) {
        emit(state.copyWith(
            ticketstatus: TicketDetailStatus.failure, mess: e.toString()));
        return Future.error(e);
      }
    });
  }

  changeStateIsShowOption(bool isCheck) {
    emit(state.copyWith(isShowOption: isCheck));
  }

  isSend({bool valueNew = false, bool isRequester = false}) {
    emit(state.copyWith(isSend: valueNew, isSendRequester: isRequester));
  }

  changeVisible({bool payload = false}) {
    emit(state.copyWith(isVisible: payload));
  }

  isAssigne({bool payload = false}) {
    emit(state.copyWith(isAssigne: payload));
  }

  removeImage(int index) {
    if (state.images.isNotEmpty) {
      state.images.removeAt(index);
      emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
    }
  }

  removeFiles(int index) {
    if (state.files.isNotEmpty) {
      state.files.removeAt(index);
      emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
    }
  }

  Future deleteTicket({required int id}) async {
    await ticketRepo.deleteTicketRepo(id: id);
    // emit(state.copyWith(
    //     mess: state.mess, ticketstatus: TicketDetailStatus.success));
  }

  Future changeTitle(String title) async {
    emit(
      state.copyWith(
        ticket: state.ticket.copyWith(title: title),
      ),
    );
  }

  //classify comment
  Future classifyCommentCubit(
      {required ClassifyComment classifyComment,
      required String content,
      required String id,
      required int idTicket}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepo
        .classComment(
            classifyComment: classifyComment,
            content: content,
            idTicket: idTicket)
        .whenComplete(() => emit(state.copyWith(isComment: false)));
    fetchTicketNoLoading(id: idTicket.toString());
    print('action Comment no IMAGE');
    emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
  }

  Future updateStatusTicketCubit(
      {required Ticketdetail data, required int id}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepo
        .updateTicketRepoStatusPriority(id: id, data: data)
        .then((value) {
      fetchTicketNoLoading(id: id.toString());
      emit(state.copyWith(
          ticket: state.ticket.copyWith(status: state.dataStatus),
          ticketstatus: TicketDetailStatus.success));
    });
  }

  Future updatePriorityTicketCubit(
      {required Ticketdetail data, required int id}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepo
        .updateTicketRepoStatusPriority(id: id, data: data)
        .then((value) {
      fetchTicketNoLoading(id: id.toString());
      emit(state.copyWith(
          ticket: state.ticket.copyWith(priority: state.dataPriority),
          ticketstatus: TicketDetailStatus.success));
    });
  }

  changeStatus() {
    emit(state.copyWith(
        ticket: state.ticket.copyWith(status: state.dataStatus)));
  }

  changePriority() {
    emit(state.copyWith(
        ticket: state.ticket.copyWith(priority: state.dataPriority)));
  }

  updateStatusPriority({String? dataStatus, int? dataPriority}) {
    emit(state.copyWith(
        dataStatus: dataStatus ?? state.dataStatus,
        dataPriority: dataPriority ?? state.dataPriority));
  }

  updateTicket(
      {required String title,
      required String content,
      required int priority,
      required String status,
      required int category,
      required int idRequester,
      required int idAgent}) {}
  Future updateTicketCubit(
      {String? title, required int id, int? idLabel, int? idRequester}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));

    await ticketRepo
        .updateTicketRepo(
            id: id, data: title, idLabel: idLabel, idRequester: idRequester)
        .then((value) {
      print('updateTitle Cubit ' + value.toString());
      fetchTicketNoLoading(id: id.toString());
      // fetchTicket(id: id.toString(), refresh: true);
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.success, isUpdateTitle: false));
    });

    // emit(state.copyWith(ticketstatus: TicketDetailStatus.success));
  }

  changeIdCategory(int category) {
    emit(state.copyWith(idCategory: category));
  }

  Future updateCategoryTicketCubit({
    required int id,
    int? idCategory,
    Ticketdetail? ticket,
  }) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepo
        .updateTicketRepo(id: id, idCategory: idCategory)
        .then((value) async {
      Ticketdetail data = await ticketRepo.fetchTicketDetail(id.toString());
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.success,
          ticket: data,
          idCategory: idCategory));
    }).onError((AppException error, stackTrace) {
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.failure,
          mess: 'Please check data!'));
    });
  }

  // changeCategory(String name) {
  //   emit(
  //     state.copyWith(
  //         ticket: state.ticket.copyWith(
  //             getTicketCategory: state.ticket.getTicketCategory.copyWith(
  //                 childrenLevel1: state.ticket.getTicketCategory.childrenLevel1
  //                     .copyWith(name: name))),
  //         ticketstatus: TicketDetailStatus.success),
  //   );
  // }

  Future updateTicketAll(
      {String? title,
      required String content,
      int? priority,
      String? status,
      int? category,
      int? idRequester,
      int? idAgent,
      required int idTicket}) async {
    var dataImage = state.images;
    var value = state.files;
    var db = <XFile>[];
    db.addAll(dataImage);
    db.addAll(value);
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));
    await ticketRepo
        .updateTicket(
            // files: db,
            category: category ?? state.ticket.category,
            content: content,
            idAgent: idAgent ?? state.ticket.assignAgent!,
            idRequester: idRequester ?? state.ticket.requester!,
            idTicket: idTicket,
            priority: priority ?? state.ticket.priority,
            status: status ?? state.ticket.status,
            title: title ?? "")
        .then((value) async {
      Ticketdetail data =
          await ticketRepo.fetchTicketDetail(idTicket.toString());
      emit(state.copyWith(
          ticketstatus: TicketDetailStatus.success, ticket: data));
    }).onError((AppException error, stackTrace) {
      if (error.errorCode != 200) {
        emit(state.copyWith(
            ticketstatus: TicketDetailStatus.failure,
            mess: 'error UpdateCategory'));
      }
    });
  }

  Future updateAssignAgent({required int idAgent, required int id}) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingImage));

    await ticketRepo
        .updateAssignAgentTicket(idAgent: idAgent, id: id)
        .then((value) => fetchTicketNoLoading(id: id.toString()))
        .onError((AppException error, stackTrace) {
      if (error.errorCode == 403) {
        emit(state.copyWith(
            ticketstatus: TicketDetailStatus.failure,
            mess: 'Please check data!'));
      }
    });
    var db = await ticketRepo.fetchTicketDetail(id.toString());
    emit(state.copyWith(ticket: db, ticketstatus: TicketDetailStatus.success));
  }
  //seemore

  Future getTagsCubit() async {
    // emit(state.copyWith(ticketstatus: TicketDetailStatus.loading));
    var tags = await ticketRepo.getTagsRepo();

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
  //search label

  Future searchLabelsCubit(String data) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingLabel));
    await seemoreRepo.searchLabelsRepo(data).then((value) {
      emit(state.copyWith(
          labels: value, ticketstatus: TicketDetailStatus.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.failure));
    });
  }

  Future searchTagCubit(String data) async {
    emit(state.copyWith(ticketstatus: TicketDetailStatus.loadingTag));
    await seemoreRepo.searchTagRepo(data).then((value) {
      emit(state.copyWith(
          tags: value, ticketstatus: TicketDetailStatus.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(ticketstatus: TicketDetailStatus.failure));
    });
  }

  //-get category
  Future getCategorysCubit({int idParent = 0, String name = ''}) async {
    var categorys =
        await ticketRepo.getCategorys(idParent: idParent, name: name);
    emit(state.copyWith(
        idParentCategory: idParent,
        categorys: categorys,
        ticketstatus: TicketDetailStatus.success));

    return categorys;
  }

  Future searchCategoryCubit({String name = ''}) async {
    emit(state.copyWith(loadingCategory: true));
    var categorys =
        await ticketRepo.searchCategorys(name: name, level: state.tabLevel);
    print('state.tabLevel.toString()');
    print(state.tabLevel.toString());

    emit(state.copyWith(searchedCategories: categorys, loadingCategory: false));
    print('state.searchedCategories');
    print(
      state.searchedCategories,
    );
    //  categorys;
  }

  clearSearchCategory() {
    emit(state.copyWith(searchedCategories: []));
  }
  // //-get category level2
  // Future<List<dynamic>> getCategorysLevel2Cubit({
  //   int idParent = 0,
  // }) async {
  //   var categorys =
  //       await ticketRepository.getCategorys(idParent: idParent, state: state);
  //   return categorys;
  // }

  //change update
  changeUpdate({bool? isComment, bool? isSend, bool? isUpdateTitle}) {
    emit(state.copyWith(
        isComment: isComment, isSend: isSend, isUpdateTitle: isUpdateTitle));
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

  selectCategory(String category) {
    var selectedCategories = state.selectedCategories.toList();
    if (!selectedCategories.contains(category)) {
      selectedCategories.add(category);
      emit(state.copyWith(selectedCategories: selectedCategories));
    }
  }

  plusLevel() {
    emit(state.copyWith(tabLevel: state.tabLevel + 1));
    print(state.tabLevel.toString());
    print(state.tabLevel.toString());
  }

  removeSelectedCategories() {
    emit(state.copyWith(selectedCategories: [], tabLevel: 1));
  }
}
