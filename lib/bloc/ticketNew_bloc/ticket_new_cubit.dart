import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/model/home/ticket/ticket/category.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/HtmlEditorExampleState.dart';
import 'package:midesk/service/file_local_txt/read_write_label.dart';

import '../../libs/widgets/advanced_search.dart';
import '../../model/home/contacts/contacts.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../network/app_exception.dart';
import '../../respository/ticket_repository.dart';
import '../../screen/home_screen/bottomNav/setting/screen/Setting_screen.dart';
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

  changeTitle(String data) {
    for (var i in state.macros) {
      if (i.action.value == data) {
        return i.title;
      }
    }
    return;
  }

  changeEdittingAnswer(String data, String dataType) {
    for (var i in state.macros) {
      if (i.action.value == data) {
        return i.answer;
      }
      emit(state.copyWith(isSend: true));
    }
    if (dataType.contains('public_reply')) {
      state.isAnswerText = true;
    } else {
      state.isAnswerText = false;
    }
  }

  Future getMacros() async {
    var data = await ticketRepo.getMacros();

    // print('==log===' + pr1.toString());
    var newdata = (data['data']['data'] as List)
        .map((e) => Datas.fromJson(e["data"]))
        .toList();
    newdata
        .removeWhere((e) => e.action.value.contains('che anh')); //remove html
    print('this is new data 2' + newdata.toString());
    log('==lognewdata===' + newdata.toString());
    emit(state.copyWith(macros: newdata, state: StateStatus.success));
    print('==macross===' + state.macros.toString());
  }

  changeDataMacro(Datas data) async {
    // emit(state.copyWith(state: StateStatus.success, categorys: readData));
    // return readData;
    for (var i in state.macros) {
      if (i.title == data.title) {
        emit(state.copyWith(
            state: StateStatus.success,
            title: i.action.value,
            dbPriority: i.priority.nameEn,
            onTapCategory: i.category.titlecate,
            tag: i.tag.name,
            dataMic: data,
            colorTag: i.tag.color,
            idTag: i.tag.id.toString(),
            department: i.assignee.nameAssignee,
            idAgent: i.assignee.id,
            idLabel: i.label.id.toString(),
            label: i.label.name,
            idCategory: i.category.id.toString()));
        print('data of dataMic  ' + state.dataMic.toString());
      }
    }
  }

  initDropdown() {
    // var newdata = (state.macros['data'] as List)
    //     .map((e) => Datas.fromJson(e))
    //     .toList();
    Datas data = Datas(action: Action(type: 'public_reply', value: "Báo giá"));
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

class Priority {
  final int id;
  final String name;
  final String nameEn;
  final String color;
  final int sort;

  const Priority.empty(
      {this.id = -1,
      this.name = '',
      this.nameEn = '',
      this.color = '',
      this.sort = -1});
  Priority(
      {this.id = -1,
      this.name = '',
      this.nameEn = '',
      this.color = '',
      this.sort = -1});

  factory Priority.fromJson(Map<String, dynamic> json) {
    return Priority(
        id: json['id'] ?? -1,
        name: json['name'] ?? "",
        nameEn: json['name_en'] ?? "",
        color: json['color'] ?? "",
        sort: json['sort'] ?? -1);
  }
}

class Datas {
  final String title;
  final Priority priority;
  final Category category;
  final String answer;
  final Assignee assignee;
  final Tag tag;
  final Label label;
  final Action action;

  Datas(
      {this.title = '',
      this.priority = const Priority.empty(),
      this.category = const Category.empty(),
      this.answer = '',
      this.assignee = const Assignee.empty(),
      this.tag = const Tag.empty(),
      this.label = const Label.empty(),
      this.action = const Action.empty()});

  const Datas.empty(
      {this.title = '',
      this.priority = const Priority.empty(),
      this.category = const Category.empty(),
      this.answer = '',
      this.assignee = const Assignee.empty(),
      this.tag = const Tag.empty(),
      this.label = const Label.empty(),
      this.action = const Action.empty()});
  factory Datas.fromJson(Map<String, dynamic> json) {
    print('data from server Datas $json');
    return Datas(
      title: json['title'] ?? "",
      priority: json['priority'] != null
          ? Priority.fromJson(json['priority'])
          : const Priority.empty(),
      category: json['category'] is List
          ? const Category.empty()
          : Category.fromJson(json['category']),
      answer: json['answer'] ?? "",
      assignee: json['assignee'] != null
          ? Assignee.fromJson(json['assignee'])
          : Assignee.empty(),
      tag: json['tag'] != null ? Tag.fromJson(json['tag']) : Tag.empty(),
      label:
          json['label'] != null ? Label.fromJson(json['label']) : Label.empty(),
      action: json['action'] != null
          ? Action.fromJson(json['action'])
          : const Action.empty(),
    );
  }

  Datas copyWith({
    String? title,
    Priority? priority,
    Category? category,
    String? answer,
    Assignee? assignee,
    Tag? tag,
    Label? label,
    Action? action,
  }) {
    return Datas(
      title: title ?? this.title,
      priority: priority ?? this.priority,
      // category: category ?? this.category,
      answer: answer ?? this.answer,
      assignee: assignee ?? this.assignee,
      tag: tag ?? this.tag,
      label: label ?? this.label,
      action: action ?? this.action,
    );
  }

  @override
  String toString() {
    return 'Datas(title: $title, priority: $priority, category :$category, answer: $answer, assignee: $assignee, tag: $tag, label: $label, action: $action)';
  }
}

class Category {
  final String id;
  final List<String> titlecate;

  Category({this.id = '-1', this.titlecate = const []});
  const Category.empty({this.id = '-1', this.titlecate = const []});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(id: json['id'], titlecate: List<String>.from(json['name']));
  }

  @override
  String toString() => 'Category(id: $id, titlecate: $titlecate)';
}

class Assignee {
  final int id;
  final String nameAssignee;

  const Assignee.empty({this.id = 1, this.nameAssignee = ''});

  Assignee({this.id = -1, this.nameAssignee = ''});

  factory Assignee.fromJson(Map<String, dynamic> json) {
    return Assignee(id: json['id'], nameAssignee: json['nameAssignee']);
  }
}

class Tag {
  final int id;
  final String color;
  final String name;

  Tag({this.id = -1, this.color = '', this.name = ''});
  const Tag.empty({this.id = 1, this.color = '', this.name = ''});

  factory Tag.fromJson(Map<String, dynamic> json) {
    return Tag(
      id: json['id'],
      color: json['color'],
      name: json['name'],
    );
  }
}

class Label {
  final int id;
  final String name;

  Label({this.id = -1, this.name = ''});
  const Label.empty({this.id = 0, this.name = ''});

  factory Label.fromJson(Map<String, dynamic> json) {
    return Label(id: json['id'], name: json['name']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}

class Action {
  final String type;
  final String value;

  Action({this.type = '', this.value = ''});
  const Action.empty({this.type = '', this.value = ''});

  factory Action.fromJson(Map<String, dynamic> json) {
    return Action(type: json['type'], value: json['value']);
  }

  Action copyWith({
    String? type,
    String? value,
  }) {
    return Action(
      type: type ?? this.type,
      value: value ?? this.value,
    );
  }

  @override
  String toString() => 'Action(type: $type, value: $value)';
}
