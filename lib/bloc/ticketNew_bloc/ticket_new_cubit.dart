import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/model/home/ticket/ticket/category.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_io/io.dart';

import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../network/app_exception.dart';
import '../../respository/ticket_repository.dart';
import '../../service/file_local_txt/readwrite_service.dart';
import '../../service/isar_service/isar_service.dart';
import '../../utils/app_string.dart';

part 'ticket_new_state.dart';

class TicketNewCubit extends Cubit<TicketNewState> {
  TicketNewCubit({required this.ticketRepo}) : super(TicketNewState());
  final TicketRepository ticketRepo;

  Future fetchRequester() async {
    var data = await ticketRepo.fetchRequester();

    emit(state.copyWith(contacts: data, state: StateStatus.success));
  }

  Future fetchDepartmentsCubit() async {
    var data = await ticketRepo.fetchDepartmentsRepo();
    emit(state.copyWith(state: StateStatus.success, departments: data));
  }

  sendFileToServe(int id) async {
    var dataImage = state.images;
    var value = state.files;
    emit(state.copyWith(state: StateStatus.loadingImage));
    await ticketRepo.uploadImage(dataImage, id);
    await ticketRepo.uploadFile(value, id);
    emit(state.copyWith(state: StateStatus.success));
  }

  loadingImages(List<XFile> imagePatch) async {
    var dataImage = state.images.toList();
    dataImage.addAll(imagePatch);
    emit(state.copyWith(images: dataImage, state: StateStatus.success));
  }

  loadingFile(List<XFile>? imagePatch) async {
    var dataImage = state.files.toList();
    dataImage.addAll(imagePatch!);
    print(dataImage.toList());
    emit(state.copyWith(files: dataImage, state: StateStatus.success));
  }

  changePrivate({int data = 0}) {
    emit(state.copyWith(private: state.private = data));
  }

  loadingImageCamera({required XFile imagePatch}) async {
    var dataImage = state.images.toList();
    dataImage.add(imagePatch);
    emit(state.copyWith(images: dataImage, state: StateStatus.success));
    print(state.images);
  }

  isSend(bool issend) {
    emit(state.copyWith(
        isSend: state.isSend = issend, state: StateStatus.success));
  }

  removeItem(int index) {
    // emit(state.copyWith(state: StateStatus.loadingImage));
    // state.images.removeAt(index);
    emit(state.copyWith(state: StateStatus.success));
  }

  init() async {
    emit(state.copyWith(state: StateStatus.loading));
    await Future.wait([
      // this.fetchRequester(),
      // this.fetchDepartmentsCubit(),
      // this.getCategorysCubit(),
      // this.getLabelsCubit(),
      this.getTags()
    ]).then((value) {
      emit(state.copyWith(state: StateStatus.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          state: StateStatus.failure, message: error.toString()));
    });
  }

  changeKindSend({required bool value}) {
    emit(state.copyWith(checkKindSend: value));
  }

  //create ticket
  Future createTicket(
      {required String title,
      required dynamic contact,
      required int idAssign,
      required String content,
      required int idPriority,
      required String idCategory,
      required String idTag,
      required String idLabel}) async {
    var dataImage = state.images;
    var value = state.files;
    var db = <XFile>[];
    db.addAll(dataImage);
    db.addAll(value);
    emit(state.copyWith(state: StateStatus.loadingImage));
    // value.addAll(dataImage);
    await ticketRepo
        .createTicketRepo(
            title: title,
            contact: contact,
            idAssign: idAssign,
            content: content,
            file: db,
            private: state.private,
            // images: dataImage,
            idPriority: idPriority,
            idCategory: idCategory,
            idTag: idTag,
            idLabel: idLabel)
        .then((value) => emit(state.copyWith(state: StateStatus.submitted)))
        .onError((AppException error, stackTrace) {
      if (error.errorCode != 200) {
        print('status code2 ' + error.errorCode.toString());
        emit(state.copyWith(
            message: 'New creation failed, please try again!',
            state: StateStatus.failure));
      }
    });
  }

  Future createTicketTakeMe(
      {required String title,
      required String idAgent,
      required int idAssign,
      required String content,
      required int idPriority,
      required String idCategory,
      required String idTag,
      required int private,
      required String idLabel}) async {
    var dataImage = state.images;

    var value = state.files;
    var db = <XFile>[];
    db.addAll(dataImage);
    db.addAll(value);
    emit(state.copyWith(state: StateStatus.loadingImage));
    // value.addAll(dataImage);
    await ticketRepo
        .createTicketTakeMeRepo(
            title: title,
            private: state.private,
            idAgent: idAgent,
            idAssign: idAssign,
            content: content,
            file: db,
            // images: dataImage,
            idPriority: idPriority,
            idCategory: idCategory,
            idTag: idTag,
            idLabel: idLabel)
        .then((value) => emit(state.copyWith(state: StateStatus.submitted)))
        .onError((AppException error, stackTrace) {
      if (error.errorCode != 200) {
        print(error.errorCode.toString() + '402');
        emit(state.copyWith(
            message: 'New creation failed, please try again!',
            state: StateStatus.failure));
      }
      // if (error.errorCode == 500) {
      //   emit(state.copyWith(message: '500!', state: StateStatus.failure));
      // }
    });
  }

  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(state: StateStatus.loadingDepartment));
    await ticketRepo.searchContactsRepo(data).then((value) {
      emit(state.copyWith(contacts: value, state: StateStatus.success));
    }).onError((error, stackTrace) {
      emit(state.copyWith(
          state: StateStatus.loadDepartmentFailed,
          message: AppString.textSearchFailNameContact));
    });
  }

  int a = 0;
  @override
  void onChange(Change<TicketNewState> change) {
    // TODO: implement onChange
    super.onChange(change);
  }

  changePriority(String data) {
    emit(state.copyWith(dbPriority: data, state: StateStatus.success));
  }

  changeIdLabel({String id = ''}) {
    emit(state.copyWith(idLabel: id));
  }

  changeIdPriority(int data) {
    emit(state.copyWith(dbPriorityNumber: data, state: StateStatus.success));
  }

  changeLabel({required String data, String? idLabel}) {
    emit(state.copyWith(
        label: data, state: StateStatus.success, idLabel: idLabel));
  }

  changeTag({required String data, String? idTag, required String colorTag}) {
    print(idTag.toString());
    emit(state.copyWith(
        tag: data,
        state: StateStatus.success,
        idTag: idTag,
        colorTag: colorTag));
  }

  changeRequest(
      {String? requester, String? phone, int? idRequest, String? email}) {
    emit(state.copyWith(
        request: requester,
        state: StateStatus.success,
        phone: phone,
        email: email,
        idRequester: idRequest));
  }

  Future changeCategory({required String data, String? idcate}) async {
    emit(state.copyWith(
        category: data, state: StateStatus.success, idCategory: idcate));
  }

  Future onTapCategoryCubit(String data) async {
    List<String> select = state.onTapCategory.toList();
    if (!select.contains(data)) {
      select.add(data);
    }
    emit(state.copyWith(onTapCategory: select));
  }

  removeSelectedCategories() {
    emit(state.copyWith(onTapCategory: [], tabLevel: 1));
  }

  // Future getTags() async {
  //   await ticketRepo.getTagsRepo().then((value) async {
  //     emit(state.copyWith(state: StateStatus.loadingData));
  //     await IsarService().saveTagToLocal(value);
  //     var data = await IsarService().getAllTag();
  //     print('DATA SAVE TAGS LOCAL $data');
  //     emit(state.copyWith(state: StateStatus.success, tags: data));
  //   });
  // }

  Future fetchAgentByDepartmentsCubit({required int id}) async {
    var data = await ticketRepo.fetchAgentByDepartmentRepo(id: id);
    emit(state.copyWith(state: StateStatus.success, agents: data));
    return data;
  }

  changeAssign({required String data, int? id}) {
    print(data);
    emit(state.copyWith(
        department: data, state: StateStatus.success, idAgent: id));
  }

  changeIdRequester({required int idRequest}) {
    emit(state.copyWith(idRequester: idRequest));
  }

  Future createRequester(DataContacts contact) async {
    await ticketRepo.createRequesterRepo(contact).then((value) async {
      emit(state.copyWith(state: StateStatus.createRequesterSuccess));
      var data = await ticketRepo.fetchRequester();
      emit(state.copyWith(
          contacts: data,
          state: StateStatus.success,
          request: contact.fullname));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(state: StateStatus.failure, message: error));
    });
  }

  Future getLabelsCubit({int idParent = 0}) async {
    var readData = await LabelSerivce().readFile();
    // emit(state.copyWith(state: StateStatus.loadingData));
    if (readData.isEmpty) {
      await ticketRepo.getLabels(idParent: idParent).then((value) async {
        List<NestedMenuItem> data = value;
        await LabelSerivce().writeFile(data);
        var readData = await LabelSerivce().readFile();
        emit(state.copyWith(state: StateStatus.success));
        return readData;
      });
    } else {
      var readData = await LabelSerivce().readFile();
      emit(state.copyWith(state: StateStatus.success));
      return readData;
    }
  }

  //-get category
  Future getCategorysCubit({int idParent = 0, String data = ''}) async {
    var readData = await CategorySerivce().readFile();
    if (readData.isEmpty) {
      return await ticketRepo
          .getCategorys(idParent: idParent)
          .then((value) async {
        List<NestedCategoryItem> data = value;
        await CategorySerivce().writeFile(data);
        var readData = await CategorySerivce().readFile();
        emit(state.copyWith(state: StateStatus.success));
        return readData;
      });
    } else {
      var readData = await CategorySerivce().readFile();
      emit(state.copyWith(state: StateStatus.success));
      return readData;
    }
  }

  Future getTags() async {
    emit(state.copyWith(state: StateStatus.loading));

    var readData = await TagService().readFile();
    if (readData.isEmpty) {
      return await ticketRepo.getTagsRepo().then((value) async {
        List<Tags> data = value;
        await TagService().writeFile(data);
        var readData = await TagService().readFile();
        emit(state.copyWith(state: StateStatus.success, tags: readData));
        // return readData;
      });
    } else {
      var readData = await TagService().readFile();
      emit(state.copyWith(state: StateStatus.success, tags: readData));
      // return readData;
    }
    // // if (await IsarService().isExistsTag() == true) {
    //   await ticketRepo.getTagsRepo().then((value) async {
    //     await IsarService().saveTagToLocal(value);
    //     var data = await IsarService().getAllTag();
    //     print('DATA SAVE TAGS LOCAL1 $data');
    //     emit(state.copyWith(state: StateStatus.success, tags: value));
    //   // });
    // } else {
    //   var data = await IsarService().getAllTag();
    //   print('DATA SAVE TAGS LOCAL2 $data');
    //   emit(state.copyWith(state: StateStatus.success, tags: data));
    // }
  }

  clearSearchCategory() {
    emit(state.copyWith(searchedCategories: []));
  }

  Future searchCategoryCubit({String name = ''}) async {
    emit(state.copyWith(loadingCategory: true));
    var categorys =
        await ticketRepo.searchCategorys(name: name, level: state.tabLevel);
    print('state.tabLevel.toString()');
    print(state.tabLevel.toString());

    emit(state.copyWith(searchedCategories: categorys, loadingCategory: false));
    print('state.searchedCategories');
    print("DATA SEARCH CATEGORY " + state.searchedCategories.toString());
    //  categorys;
  }

  plusLevel() {
    emit(state.copyWith(tabLevel: state.tabLevel + 1));
    print(state.tabLevel.toString());
    print(state.tabLevel.toString());
  }
}
