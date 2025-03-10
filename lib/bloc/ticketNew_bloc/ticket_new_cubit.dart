import 'dart:async';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/home/ticket/ticket/category.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/service/file_local_txt/read_write_label.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/new_ticket/department.dart';
import '../../model/home/ticket/ticket/macros.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../network/app_exception.dart';
import '../../repositories/ticket_repository.dart';
import '../../screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import '../../service/file_local_txt/read_write_category.dart';
import '../../service/file_local_txt/read_write_tag.dart';
import '../../service/status_network/network_service.dart';
import '../../service/service_singleton.dart';
import '../../service/socket/socket_service_chat.dart';
import '../../utils/app_string.dart';
import '../../utils/components/widgets/advanced_search.dart';
import '../../utils/components/widgets/nested_menu_dialog.dart';
part 'ticket_new_state.dart';

class TicketNewCubit extends Cubit<TicketNewState> {
  TicketNewCubit({required this.ticketRepo, required this.socket}) : super(TicketNewState());

  final TicketRepository ticketRepo;
  final SocketChat socket;
  List<Departments> departmentsBackup = [];
  // Contacts requestersBackup = Contacts.empty();
  bool loadDepartmentFirst = true;
  bool loadRequesterFirst = true;

  //get requesters
  Future fetchRequester() async {
    if (MyApp.network == NetworkStatus.connect) {
      // Contacts data = await IsarService().getAllContacts();
      if (state.contacts.data.isEmpty) {
        try {
          var data = await ticketRepo.fetchRequester();
          IsarService().saveAllContacts(data: data);
          emit(state.copyWith(contacts: data, state: StateStatus.success));
        } on AppException catch (e) {
          emit(state.copyWith(contacts: const Contacts.empty(), state: StateStatus.success));
        }
      } else {
        emit(state.copyWith(contacts: state.contacts, state: StateStatus.success));
      }
    } else {
      Contacts data = await IsarService().getAllContacts();
      emit(state.copyWith(contacts: data, state: StateStatus.success));
    }
  }

//get departments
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
    print('changeTitleMacros ${data}');
    late String result;
    for (var i in state.macros) {
      if (i.macros.action.value == data) {
        result = i.macros.title;
      }
    }
    if (result.isEmpty) {
      return result = state.titleTicket;
    }
    return result;
  }

//update content
  void changeContent({String content = ''}) {
    emit(state.copyWith(content: content, state: StateStatus.success));
  }

//update title of ticket
  void changeTitleTicket({String title = ''}) {
    emit(state.copyWith(
      titleTicket: title,
      state: StateStatus.success,
    ));
  }

//reset data of field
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

  //clear data  html
  void clearHtml() {
    emit(state.copyWith(isSend: false, dataMic: state.dataMic.copyWith(action: ActionMacro(type: 'public_reply'))));
  }

// update answer
  updateTextFieldAnswer(String data, String dataType) {
    if (dataType.contains('public_reply_template')) {
      emit(state.copyWith(isAnswerText: false));
    } else {
      emit(state.copyWith(isAnswerText: true));
    }
    for (var i in state.macros) {
      if (i.macros.action.value == data) {
        return i.macros.answer;
      }
      emit(state.copyWith(isSend: true));
    }
  }

  //get data macros
  getMacros() async {
    var data = await ticketRepo.getMacros();

    var listMacro = (data['data']['data'] as List).map((e) => ParentMacro.fromJson(e)).toList();
    // listMacro.removeWhere((e) => e.macros.action.value.isEmpty); //remove html
    emit(state.copyWith(macros: listMacro, state: StateStatus.success));
  }

//reset data of macros
  resetMacros() {
    emit(state.copyWith(
        state: StateStatus.success,
        title: '',
        dbPriority: '',
        onTapCategory: [],
        dataMic: const Macros.empty(),
        department: '',
        idAgentDepartment: -1,
        idCategory: ''));
  }

//on upate macros
  onUpdateMacro(Macros data) async {
    for (var i in state.macros) {
      log("select macro ${state.dataMic.action.type}");
      if (i.macros == data) {
        var dataCate = data.category.titleCate.reversed.toList();
        String nameDepartment = data.assignee.agent.nameAgent;
        int idAgentDepartment = data.assignee.agent.id;
        String priority = data.priority.nameEn;
        String idCate = data.category.id;
        String title = data.action.value;
        print("abc ${state.dataMic.action.type}");
        emit(state.copyWith(
            state: StateStatus.success,
            title: title.isEmpty ? state.title : title,
            dbPriority: priority.isEmpty ? state.dbPriority : priority,
            onTapCategory: dataCate.isEmpty ? state.onTapCategory : dataCate,
            dataMic: data.action.type.isEmpty ? data.copyWith(action: data.action.copyWith(type: 'public_reply')) : data,
            department: nameDepartment.isEmpty ? state.department : nameDepartment,
            idAgentDepartment: idAgentDepartment == -1 ? state.idAgentDepartment : idAgentDepartment,
            idCategory: idCate.isEmpty ? state.idCategory : idCate));
      }
    }
  }

//initial dropdown
  initDropdownMacros() {
    Macros data = Macros(action: ActionMacro(type: 'public_reply', value: ""));
    emit(state.copyWith(state: StateStatus.success, dataMic: data));
  }

//control send file
  sendFileToServe(int id) async {
    var dataImage = state.images;
    var value = state.files;
    emit(state.copyWith(state: StateStatus.loadingImage));
    await ticketRepo.uploadImage(dataImage, id);
    await ticketRepo.uploadFile(value, id);
    emit(state.copyWith(state: StateStatus.success));
  }

//handle images after pick
  loadingImages(List<XFile> imagePatch) async {
    var dataImage = state.images.toList();
    dataImage.addAll(imagePatch);
    emit(state.copyWith(images: dataImage, state: StateStatus.success));
  }

//handle file after pick
  loadingFile(List<XFile>? imagePatch) async {
    var dataImage = state.files.toList();
    dataImage.addAll(imagePatch!);
    print(dataImage.toList());
    emit(state.copyWith(files: dataImage, state: StateStatus.success));
  }

//update private or public(internal,pubic)
  onUpdatePrivate({int data = 1}) {
    emit(state.copyWith(private: data));
    print('data private ${state.private}');
  }

//handle get image from camera
  Future loadingImageCamera({required XFile imagePatch}) async {
    var dataImage = state.images.toList();
    dataImage.add(imagePatch);
    emit(state.copyWith(images: dataImage, state: StateStatus.success));
    print(state.images);
  }

//update state send or not send
  isSend(bool isSend) {
    emit(state.copyWith(isSend: isSend, state: StateStatus.success));
  }

//init data for screen
  initialScreen() async {
    try {
      emit(state.copyWith(state: StateStatus.loading));
      getCategorysCubit();
      getLabelsCubit();
      getTags();
    } on AppException catch (e) {
      emit(state.copyWith(state: StateStatus.failure, message: e.toString()));
    }
  }

  //update kind send , public or private
  onUpdateKindSend({required bool value}) {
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
      // print('DATA CREATED ${value['data']['id']}');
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

//handle if ticket create for me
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
      TicketDetailCubit.updateByMySelf = true;
      socket.connect();
      socket.sendInsertTicket(
          idAssigne: idAssign.toString(),
          createby: locator.get<UserLocator>().getId(),
          groupid: locator.get<UserLocator>().getGroupId(),
          requester: idRequester);
      emit(state.copyWith(idTicket: value['data']['id'], state: StateStatus.submitted));

      Future.delayed(const Duration(seconds: 1), () => TicketDetailCubit.updateByMySelf = false);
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

//search contact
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

//clear data search requester
  void resetSearchRequester() async {
    var data = await IsarService().getAllContacts();
    emit(state.copyWith(contacts: data, state: StateStatus.success));
  }

  @override
  void onChange(Change<TicketNewState> change) {
    // TODO: implement onChange
    super.onChange(change);
  }

//update priority
  onUpdatePriority(String data) {
    emit(state.copyWith(dbPriority: data, state: StateStatus.success));
  }

//update Label
  onUpdateIdLabel({String id = ''}) {
    emit(state.copyWith(idLabel: id));
  }

//update Label
  changeIdPriority(int data) {
    emit(state.copyWith(dbPriorityNumber: data, state: StateStatus.success));
  }

//update label
  changeLabel({String? idLabel, required String data}) {
    emit(state.copyWith(label: data, state: StateStatus.success, idLabel: idLabel));
  }

//update Tag
  onUpdateTag({required String data, String? idTag, required String colorTag}) {
    print(idTag.toString());
    emit(state.copyWith(tag: data, state: StateStatus.success, idTag: idTag, colorTag: colorTag));
  }

//update Requester
  onUpdateRequester({String? requester, String? phone, int? idRequest, String? email, int? parentId}) {
    emit(state.copyWith(request: requester, parentId: parentId, state: StateStatus.success, phone: phone, email: email, idRequester: idRequest));
  }

//update Category
  changeCategory({required String data, String? idcate}) async {
    emit(state.copyWith(category: data, state: StateStatus.success, idCategory: idcate));
  }

//handle category
  Future onTapCategoryCubit(String data, String id) async {
    List<String> select = state.onTapCategory.toList();
    if (!select.contains(data)) {
      select.add(data);
    }
    emit(state.copyWith(onTapCategory: select));
  }

//clear selected category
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

  //get agent by department
  Future fetchAgentByDepartmentsCubit({required int id}) async {
    if (MyApp.network == NetworkStatus.connect) {
      List<AssignAgents> newAgents = await IsarService().getAgentsByDepartment(id);
      if (newAgents.isEmpty) {
        var data = await ticketRepo.fetchAgentByDepartmentNewTicket(id: id);
        List<AssignAgents> newAgents = (data as List).map((e) => AssignAgents.fromJson(e)).toList();
        IsarService().saveAgents(data: newAgents);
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

//update assignee
  onUpdateAssign({required String data, int? id}) {
    emit(state.copyWith(department: data, state: StateStatus.success, idAgentDepartment: id));
  }

//update IdRequester
  onUpdateIdRequester({required int idRequest}) {
    emit(state.copyWith(idRequester: idRequest));
  }

//handle action create new requester
  Future createRequester(DataContacts contact) async {
    try {
      await ticketRepo.createRequesterRepo(contact).then((value) async {
        String mess = value['message'] as String;
        if (!mess.contains('exists')) {
          emit(state.copyWith(state: StateStatus.createRequesterSuccess));
          var data = await ticketRepo.searchContactsRepo(contact.phone);
          for (var item in data.dataMockup) {
            if (item.phone == contact.phone) {
              emit(state.copyWith(contacts: data, state: StateStatus.success, request: item.fullname, phone: item.phone));
            } else {
              emit(state.copyWith(contacts: data, state: StateStatus.createRequesterFailed, message: 'Cant find ${contact.fullname}'));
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

//try catch error
  void tryCatchError(AppException e) {
    if (e is TimeOutException) {
      // emit(state.copyWith(state: StateStatus.appException, message: 'TimeOutException'));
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

//get list label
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

  // get categories
  Future getCategorysCubit({int idParent = 0, String data = ''}) async {
    var readData = await CategorySerivce().readFile();
    print('data read file ${readData}');
    if (readData.isEmpty) {
      return await ticketRepo.getCategorys(idParent: idParent).then((value) async {
        List<NestedCategoryItem> data = value;
        await CategorySerivce().writeFile(data);
        var readData = await CategorySerivce().readFile();
        emit(state.copyWith(state: StateStatus.success, categories: readData));
        return readData;
      });
    } else {
      var readData = await CategorySerivce().readFile();
      emit(state.copyWith(state: StateStatus.success, categories: readData));
      return readData;
    }
  }

//handle search tag
  Future searchTagCubit(String query) async {
    List<Tags> searchResult = [];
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
  }

//get list tags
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
}
