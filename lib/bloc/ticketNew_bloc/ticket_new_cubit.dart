import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/model/home/ticket/ticket/category.dart';
import 'package:midesk/service/file_local_txt/read_write_label.dart';

import '../../libs/widgets/advanced_search.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../network/app_exception.dart';
import '../../respository/ticket_repository.dart';
import '../../service/file_local_txt/read_write_category.dart';
import '../../service/file_local_txt/read_write_tag.dart';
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

  Map<String, dynamic> dataGiaDV = {
    "title": "Báo giá dịch vụ ",
    "priority": "New",
    "category": {
      "id": 46090,
      "titlecate": ["Yêu cầu 01", "Yêu cầu 02", "Yêu cầu 03"]
    },
    "answer": "Báo giá cho sản phẩm là 500.000VND",
    "assignee": {"id": 13, "nameAssignee": "Tiến cọo"},
    "tag": {"id": 370, "color": "#bcf2c5", "name": "Midesk"},
    "label": {"id": 313, "name": "Tư vấn"}
  };
  Map<String, dynamic> dataCSSK = {
    "title": "Chăm sóc sức khỏe là dịch vụ hot",
    "priority": "Urgent",
    "category": {
      "id": 46090,
      "titlecate": ["CHSK1", "CHSK2", "CHSK3"]
    },
    "assignee": {"id": 13, "nameAssignee": "Chế anh"},
    "answer": "Phí chăm sóc sức khỏe ",
    "tag": {"id": 370, "color": "#69BC86", "name": "MiCXM"},
    "label": {"id": 313, "name": "hỗ trợ"}
  };
  changeTitle(String data) {
    switch (data) {
      case "Báo giá":
        return data = dataGiaDV['title'];
      case "CSKH":
        return data = dataCSSK['title'];
    }
  }

  changeEdittingAnswer(String data) {
    switch (data) {
      case "Báo giá":
        return data = dataGiaDV['answer'];
      case "CSKH":
        return data = dataCSSK['answer'];
    }
  }

  changeDataMic(String data) async {
    // emit(state.copyWith(state: StateStatus.success, categorys: readData));
    // return readData;
    List<String> onData = (dataGiaDV['category']['titlecate'] as List)
        .map((e) => e.toString())
        .toList();
    List<String> onData2 = (dataCSSK['category']['titlecate'] as List)
        .map((e) => e.toString())
        .toList();
    int idcates = dataGiaDV['category']['id'];
    switch (data) {
      case "Báo giá":
        emit(state.copyWith(
            state: StateStatus.success,
            dataMic: data,
            title: dataGiaDV['title'],
            dbPriority: dataGiaDV['priority'],
            onTapCategory: onData2,
            tag: dataGiaDV['tag']['name'],
            colorTag: dataGiaDV['tag']['color'],
            idTag: dataGiaDV['tag']['id'].toString(),
            department: dataCSSK['assignee']['nameAssignee'],
            idAgent: dataGiaDV['assignee']['id'],
            idLabel: dataGiaDV['label']['id'].toString(),
            label: dataGiaDV['label']['name'],
            idCategory: '$idcates'));
        break;
      case "CSKH":
        emit(state.copyWith(
            state: StateStatus.success,
            dataMic: data,
            title: dataCSSK['title'],
            dbPriority: dataCSSK['priority'],
            onTapCategory: onData2,
            tag: dataCSSK['tag']['name'],
            colorTag: dataCSSK['tag']['color'],
            idTag: dataCSSK['tag']['id'].toString(),
            department: dataCSSK['assignee']['nameAssignee'],
            idAgent: dataCSSK['assignee']['id'],
            idLabel: dataCSSK['label']['id'].toString(),
            label: dataCSSK['label']['name'],
            idCategory: '$idcates'));
        break;
    }
  }

  inits(String data) {
    emit(state.copyWith(state: StateStatus.success, title: data));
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
      this.getCategorysCubit(),
      this.getLabelsCubit(),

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

  Future onTapCategoryCubit(String data, String id) async {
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
    if (readData.isEmpty) {
      print('READ FILE');
      await ticketRepo.getLabels(idParent: idParent).then((value) async {
        List<NestedMenuItem> data = value;
        await LabelSerivce().writeFile(data);
        var readData = await LabelSerivce().readFile();
        emit(state.copyWith(state: StateStatus.success, labels: readData));
        return readData;
      });
    } else {
      print('READ FILE 2');
      var readData = await LabelSerivce().readFile();
      emit(state.copyWith(state: StateStatus.success, labels: readData));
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
        emit(state.copyWith(state: StateStatus.success, categorys: readData));
        return readData;
      });
    } else {
      var readData = await CategorySerivce().readFile();
      emit(state.copyWith(state: StateStatus.success, categorys: readData));
      return readData;
    }
  }

  Future searchTagCubit(String query) async {
    List<Tags> searchResult = [];
    // emit(state.copyWith(ticketstatus: StatusDetail.loadingTag));

    for (var i = 0; i < AdvancedSearch.vietnamese.length; ++i) {
      query = query
          .replaceAll(
              AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i])
          .toLowerCase();
      print('=QUERY=$query');
    }
    for (var element in state.tags) {
      var data = element.name.toLowerCase();
      for (var i = 0; i < AdvancedSearch.vietnamese.length; ++i) {
        data = data.replaceAll(
            AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i]);
      }
      print('=DATA ELEMENT $data');
      if (data.contains(query)) {
        searchResult.add(element);
      }
    }
    if (searchResult.isEmpty) {
      var dataTags = await TagService().readFile();
      emit(state.copyWith(state: StateStatus.searchFailed, tags: dataTags));
    } else {
      print("--------DATA SEARCH----- $searchResult");
      emit(state.copyWith(tags: searchResult, state: StateStatus.success));
    }

    // await seemoreRepo.searchTagRepo(data).then((value) {

    // }).onError((error, stackTrace) {
    //   emit(state.copyWith(ticketstatus: StatusDetail.failureSearch));
    // });
  }

  Future getTags() async {
    emit(state.copyWith(state: StateStatus.loading));
    var readData = await TagService().readFile();
    if (readData.isEmpty) {
      print('Tag empty');
      return await ticketRepo.getTagsRepo().then((value) async {
        List<Tags> data = value;
        await TagService().writeFile(data);
        var readData = await TagService().readFile();
        emit(state.copyWith(state: StateStatus.success, tags: readData));
        // return readData;
      });
    } else {
      print('Tag not empty');
      var readData = await TagService().readFile();
      emit(state.copyWith(state: StateStatus.success, tags: readData));
    }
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
