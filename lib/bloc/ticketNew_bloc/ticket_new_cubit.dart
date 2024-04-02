import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/home/ticket/ticket/category.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/service/file_local_txt/read_write_label.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../../libs/widgets/advanced_search.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/new_ticket/department.dart';
import '../../model/home/ticket/ticket/macros.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../network/app_exception.dart';
import '../../respository/ticket_repository.dart';
import '../../screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import '../../service/file_local_txt/read_write_category.dart';
import '../../service/file_local_txt/read_write_tag.dart';
import '../../service/network_service/network_service.dart';
import '../../service/service_location.dart';
import '../../service/socket/socket_service_chat.dart';
import '../../utils/app_string.dart';

part 'ticket_new_state.dart';

class TicketNewCubit extends Cubit<TicketNewState> {
  TicketNewCubit({required this.ticketRepo, required this.socket}) : super(TicketNewState());
  final TicketRepository ticketRepo;
  final SocketChat socket;
  List<Departments> departmentsBackup = [];
  // Contacts requestersBackup = Contacts.empty();
  bool loadDepartmentFirst = true;
  bool loadRequesterFirst = true;
  Future fetchRequester() async {
    if (MyApp.network == NetworkStatus.connect) {
      if (loadRequesterFirst) {
        try {
          loadRequesterFirst = false;
          var data = await ticketRepo.fetchRequester();

          IsarService().saveAllContacts(data: data);
          emit(state.copyWith(contacts: data, state: StateStatus.success));
        } on AppException catch (e) {
          emit(state.copyWith(contacts: const Contacts.empty(), state: StateStatus.success));
        }
      } else {
        Contacts data = await IsarService().getAllContacts();
        emit(state.copyWith(contacts: data, state: StateStatus.success));
      }
    } else {
      Contacts data = await IsarService().getAllContacts();
      emit(state.copyWith(contacts: data, state: StateStatus.success));
    }
  }

  Future fetchDepartmentsCubit({String? name}) async {
    if (MyApp.network == NetworkStatus.connect) {
      if (loadDepartmentFirst) {
        try {
          loadDepartmentFirst = false;
          Map<String, dynamic> data = await ticketRepo.fetchDepartmentsRepoNewTicket();
          List<Departments> dataJson = (data['data']['data'] as List).map((e) => Departments.fromJson(e)).toList();
          departmentsBackup = dataJson;
          IsarService().saveDepartments(data: dataJson);
          emit(state.copyWith(state: StateStatus.success, departments: dataJson));
        } on AppException catch (e) {
          emit(state.copyWith(departments: [], state: StateStatus.success));
        }
      } else {
        if (name != null) {
          Map<String, dynamic> data = await ticketRepo.fetchDepartmentsRepoNewTicket(name: name);
          List<Departments> dataJson = (data['data']['data'] as List).map((e) => Departments.fromJson(e)).toList();
          emit(state.copyWith(state: StateStatus.success, departments: dataJson));
        } else {
          emit(state.copyWith(state: StateStatus.success, departments: departmentsBackup));
        }
//
      }
    } else {
      if (name != null) {
        List<Departments> newValue = await IsarService().getDepartments();
        List<Departments> newValue2 = [];

        name = AdvancedSearch.searchUnikey(name);
        for (var element in newValue) {
          var data = element.teamName.toLowerCase();
          data = AdvancedSearch.searchUnikey(data);
          if (data.contains(name.toLowerCase())) {
            newValue2.add(element);
          }
        }
        emit(state.copyWith(state: StateStatus.success, departments: newValue2));
      } else {
        List<Departments> newValue = await IsarService().getDepartments();
        emit(state.copyWith(state: StateStatus.success, departments: newValue));
      }
    }
  }

// change title of macros when onTap it
  String changeTitleMacros(String data) {
    String result = '';
    for (var i in state.macros) {
      if (i.action.value == data) {
        return result = i.title;
      }
    }
    return result;
  }

  void changeContent({String content = ''}) {
    emit(state.copyWith(
      content: content,
    ));
  }

  void changeTitleTicket({String title = ''}) {
    emit(state.copyWith(titleTicket: title));
  }

  void resetField({int? pri, String? tag, String? label, List<String> category = const []}) {
    if (tag == '') {
      emit(state.copyWith(idTag: '', tag: tag));
    } else if (pri == 0) {
      emit(state.copyWith(dbPriorityNumber: 0, dbPriority: ''));
    } else if (label == '') {
      emit(state.copyWith(idLabel: '', label: label));
    } else if (category.isEmpty) {
      emit(state.copyWith(idCategory: '', onTapCategory: []));
    }
    emit(state.copyWith(state: StateStatus.success));
  }

  void clearHtml() {
    emit(state.copyWith(isSend: false, dataMic: state.dataMic.copyWith(action: ActionMacro(type: 'public_reply'))));
  }

  changeEdittingAnswer(String data, String dataType) {
    if (dataType.contains('public_reply_template')) {
      emit(state.copyWith(isAnswerText: false));
    } else {
      emit(state.copyWith(isAnswerText: true));
    }
    for (var i in state.macros) {
      if (i.action.value == data) {
        return i.answer;
      }
      emit(state.copyWith(isSend: true));
    }
  }

  Future getMacros() async {
    var data = await ticketRepo.getMacros();

    // print('==log===' + pr1.toString());
    var newdata = (data['data']['data'] as List).map((e) => Macros.fromJson(e["data"])).toList();
    newdata.removeWhere((e) {
      return e.action.value.contains('che anh') || e.action.value.isEmpty;
    }); //remove html
    emit(state.copyWith(macros: newdata, state: StateStatus.success));
  }

  resetMacros() {
    emit(state.copyWith(
        state: StateStatus.success,
        title: '',
        dbPriority: '',
        onTapCategory: [],
        dataMic: Macros.empty(),
        department: '',
        idAgent: -1,
        idCategory: ''));
  }

  changeDataMacro(Macros data) async {
    // emit(state.copyWith(state: StateStatus.success, categorys: readData));
    // return readData;
    // for (var i in ) {
    if (state.macros.contains(data)) {
      var dataCate = data.category.titleCate.reversed.toList();
      print('CATEGORY $dataCate');
      emit(state.copyWith(
          state: StateStatus.success,
          title: data.action.value,
          dbPriority: data.priority.nameEn,
          onTapCategory: dataCate,
          dataMic: data,
          department: data.assignee.agent.nameAgent,
          idAgent: data.assignee.agent.id,
          idCategory: data.category.id));
    }
    // }
  }

  initDropdown() {
    Macros data = Macros(action: ActionMacro(type: 'public_reply', value: ""));
    emit(state.copyWith(state: StateStatus.success, dataMic: data));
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

  changePrivate({int data = 1}) {
    emit(state.copyWith(private: data));
    print('data private ${state.private}');
  }

  loadingImageCamera({required XFile imagePatch}) async {
    var dataImage = state.images.toList();
    dataImage.add(imagePatch);
    emit(state.copyWith(images: dataImage, state: StateStatus.success));
    print(state.images);
  }

  isSend(bool issend) {
    emit(state.copyWith(isSend: state.isSend = issend, state: StateStatus.success));
  }

  removeItem(int index) {
    // emit(state.copyWith(state: StateStatus.loadingImage));
    // state.images.removeAt(index);
    emit(state.copyWith(state: StateStatus.success));
  }

  init() async {
    try {
      emit(state.copyWith(state: StateStatus.loading));
      this.getCategorysCubit();
      this.getLabelsCubit();
      this.getTags();
    } on AppException catch (e) {
      emit(state.copyWith(state: StateStatus.failure, message: e.toString()));
    }
  }

  changeKindSend({required bool value}) {
    emit(state.copyWith(checkKindSend: value));
  }

  //create ticket
  Future createTicket(
      {required String title,
      required DataContacts contact,
      required int idAssign,
      required String content,
      required int idPriority,
      required int private,
      int? parentId,
      required String idCategory,
      required String idTag,
      required String idLabel,
      NewScreen newScreen = NewScreen.newticket}) async {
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
            nameTag: state.tag,
            contact: contact,
            nameLabel: state.label,
            idAssign: idAssign,
            titleCategory: state.onTapCategory.toString(),
            nameAssign: state.department,
            nameRequester: state.request,
            content: content,
            file: db,
            parentId: parentId,
            newScreen: newScreen,
            private: private,
            // images: dataImage,
            idPriority: idPriority,
            idCategory: idCategory,
            idTag: idTag,
            idLabel: idLabel)
        .then((value) {
      print('DATA CREATED ${value['data']['id']}');

      socket.connect();
      socket.sendInsertTicket(
          idAssigne: idAssign.toString(),
          createby: locator.get<UserLocator>().getId(),
          groupid: locator.get<UserLocator>().getGroupId(),
          requester: contact.id);
      emit(state.copyWith(idTicket: value['data']['id'], state: StateStatus.submitted));
      print('id created ${state.idTicket}');
    }).onError((AppException error, stackTrace) async {
      if (error.errorCode != 200) {
        var isConnect = await NetWorkService.listenConnect();
        if (MyApp.network == NetworkStatus.connect) {
          emit(state.copyWith(message: 'New creation failed, please try again!', state: StateStatus.failure));
        } else {
          emit(state.copyWith(message: "no internet create", state: StateStatus.noInternet));
        }
      }
    });
  }

  Future createTicketTakeMe(
      {required String title,
      required String idRequester,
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
            nameAssign: state.department,
            nameRequester: state.request,
            nameTag: state.tag,
            nameLabel: state.label,
            titleCategory: state.onTapCategory.toString(),
            private: state.private,
            idRequester: idRequester,
            idAssign: idAssign,
            content: content,
            file: db,
            idPriority: idPriority,
            idCategory: idCategory,
            idTag: idTag,
            idLabel: idLabel)
        .then((value) {
      socket.connect();
      socket.sendInsertTicket(
          idAssigne: idAssign.toString(),
          createby: locator.get<UserLocator>().getId(),
          groupid: locator.get<UserLocator>().getGroupId(),
          requester: idRequester);
      emit(state.copyWith(idTicket: value['data']['id'], state: StateStatus.submitted));
      print('id created takeme ${state.idTicket}');
    }).onError((AppException error, stackTrace) async {
      if (error.errorCode != 200) {
        var isConnect = await NetWorkService.listenConnect();
        if (MyApp.network == NetworkStatus.connect) {
          emit(state.copyWith(message: 'New creation failed, please try again!', state: StateStatus.failure));
        } else {
          emit(state.copyWith(message: "no internet create", state: StateStatus.noInternet));
        }
      }
    });
  }

  Future searchContactsCubit({required String data}) async {
    if (MyApp.network == NetworkStatus.connect) {
      emit(state.copyWith(state: StateStatus.loadingDepartment));
      await ticketRepo.searchContactsRepo(data).then((value) {
        emit(state.copyWith(contacts: value, state: StateStatus.success));
      }).onError((error, stackTrace) {
        emit(state.copyWith(state: StateStatus.loadDepartmentFailed, message: AppString.textSearchFailNameContact));
      });
    } else {
      String query = data.toLowerCase();
      List<DataContacts> newData = [];
      query = AdvancedSearch.searchUnikey(query);
      List<DataContacts> currentData = state.contacts.data.toList();

      for (var item in currentData) {
        var itemCurrent = item.fullname.toLowerCase();
        itemCurrent = AdvancedSearch.searchUnikey(itemCurrent);
        if (itemCurrent.contains(query)) {
          newData.add(item);
        }
      }
      emit(state.copyWith(contacts: state.contacts.copyWith(data: newData), state: StateStatus.success));
    }
  }

  void resetSearchRequester() async {
    var data = await IsarService().getAllContacts();
    emit(state.copyWith(contacts: data, state: StateStatus.success));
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
    emit(state.copyWith(label: data, state: StateStatus.success, idLabel: idLabel));
  }

  changeTag({required String data, String? idTag, required String colorTag}) {
    print(idTag.toString());
    emit(state.copyWith(tag: data, state: StateStatus.success, idTag: idTag, colorTag: colorTag));
  }

  changeRequester({String? requester, String? phone, int? idRequest, String? email, int? parentId}) {
    emit(state.copyWith(
        request: requester, parentId: parentId, state: StateStatus.success, phone: phone, email: email, idRequester: idRequest));
  }

  Future changeCategory({required String data, String? idcate}) async {
    emit(state.copyWith(category: data, state: StateStatus.success, idCategory: idcate));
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
    if (MyApp.network == NetworkStatus.connect) {
      List<AssignAgents> newAgents = await IsarService().getAgentsByDepartment(id);
      if (newAgents.isEmpty) {
        var data = await ticketRepo.fetchAgentByDepartmentNewTicket(id: id);
        List<AssignAgents> newAgents = (data as List).map((e) => AssignAgents.fromJson(e)).toList();
        IsarService().saveAgents(data: newAgents);
        // emit(state.copyWith(state: StateStatus.success, agents: newAgents));
        return newAgents;
      } else {
        List<AssignAgents> newAgents = await IsarService().getAgentsByDepartment(id);
        return newAgents;
      }
    } else {
      List<AssignAgents> newAgents = await IsarService().getAgentsByDepartment(id);
      return newAgents;
    }
  }

  changeAssign({required String data, int? id}) {
    print(data);
    emit(state.copyWith(department: data, state: StateStatus.success, idAgent: id));
  }

  changeIdRequester({required int idRequest}) {
    emit(state.copyWith(idRequester: idRequest));
  }

  Future createRequester(DataContacts contact) async {
    try {
      await ticketRepo.createRequesterRepo(contact).then((value) async {
        String mess = value['message'] as String;
        if (!mess.contains('exists')) {
          emit(state.copyWith(state: StateStatus.createRequesterSuccess));
          var data = await ticketRepo.searchContactsRepo(contact.phone);
          for (var item in data.data) {
            if (item.phone == contact.phone) {
              emit(state.copyWith(contacts: data, state: StateStatus.success, request: item.fullname, phone: item.phone));
            } else {
              emit(state.copyWith(
                  contacts: data, state: StateStatus.createRequesterFailed, message: 'Cant find ${contact.fullname}'));
            }
          }
        } else {
          emit(state.copyWith(state: StateStatus.createRequesterFailed, message: 'exists'));
        }
      }).onError((String error, stackTrace) {
        emit(state.copyWith(state: StateStatus.failure, message: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

  void tryCatchError(AppException e) {
    if (e is TimeOutException) {
      emit(state.copyWith(state: StateStatus.appException, message: 'TimeOutException'));
    } else if (e is NoInternet) {
      emit(state.copyWith(state: StateStatus.noInternet, message: 'no internet'));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(state: StateStatus.appException, message: 'PageNotFoundException'));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(state: StateStatus.appException, message: 'ManyRequestException'));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(state: StateStatus.appException, message: 'UnauthorisedException'));
    } else if (e is BadRequestException) {
      emit(state.copyWith(state: StateStatus.appException, message: 'BadRequestException'));
    } else if (e is NoPermissionException) {
      emit(state.copyWith(state: StateStatus.appException, message: 'BadRequestException'));
    }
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
    print('data read file ${readData}');
    if (readData.isEmpty) {
      return await ticketRepo.getCategorys(idParent: idParent).then((value) async {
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
      query = query.replaceAll(AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i]).toLowerCase();
      print('=QUERY=$query');
    }
    for (var element in state.tags) {
      var data = element.name.toLowerCase();
      for (var i = 0; i < AdvancedSearch.vietnamese.length; ++i) {
        data = data.replaceAll(AdvancedSearch.vietnameseRegex[i], AdvancedSearch.vietnamese[i]);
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
    var categorys = await ticketRepo.searchCategorys(name: name, level: state.tabLevel);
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
