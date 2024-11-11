part of 'ticket_new_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  createRequesterSuccess,
  createRequesterFailed,
  failure,
  loadDepartmentFailed,
  submitted,
  loadingImage,
  loadingDepartment,
  loadingData,
  searchFailed,
  appException,
  noInternet,
  loadDataFail
}

class TicketNewState {
  bool isSend;
  bool isAnswerText;
  int private;
  bool loadingCategory;
  final StateStatus state;
  final String message;
  final String request;
  final List<NestedCategoryItem> categories;
  final String category;
  final String category1;
  final String phone;
  final Contacts contacts;
  final String dbPriority;
  final int idPriority;
  final int idRequester;
  final String tag;
  final String label;
  final String ccs;
  final String idCategory;
  final String idLabel;
  final String idTag;
  final int idAgentDepartment;
  int? parentId;
  final String email;
  final String colorTag;
  final List<NestedMenuItem> labels;
  final List<Departments> departments;
  final List<AssignAgents> agents;
  final List<Tags> tags;
  final String department;
  String title;
  String titleTicket;
  String content;
  bool checkKindSend;
  List<XFile> images;
  List<XFile> files;
  List<String> onTapCategory;
  int tabLevel = 1;
  List<dynamic> searchedCategories;
  Macros dataMic;
  int idTicket;

  // List<String> micros = [
  //   "Báo giá",
  //   "CSKH",
  //   "Gọi điện",
  //   "Thông báo",
  // ];

  List<ParentMacro> macros = [];
  TicketNewState(
      {this.state = StateStatus.init,
      this.searchedCategories = const [],
      this.images = const [],
      this.tags = const [],
      this.onTapCategory = const [],
      this.checkKindSend = false,
      this.isSend = false,
      this.loadingCategory = false,
      this.isAnswerText = true,
      this.private = 1,
      this.parentId,
      this.idTicket = 0,
      this.tabLevel = 1,
      this.files = const [],
      this.contacts = const Contacts.empty(),
      this.labels = const [],
      this.departments = const [],
      this.ccs = "",
      this.phone = "",
      this.email = "",
      this.macros = const [],
      this.title = "1",
      this.dataMic = const Macros.empty(),
      this.colorTag = "",
      this.content = "",
      this.request = "Requester",
      this.dbPriority = "",
      this.tag = "",
      this.idPriority = 0,
      this.idCategory = '',
      this.idLabel = '',
      this.titleTicket = '',
      this.idTag = '',
      this.department = "",
      this.idAgentDepartment = -1,
      this.idRequester = -1,
      this.label = "",
      this.category = "",
      this.category1 = "",
      this.categories = const [],
      this.agents = const [],
      this.message = ''});

  TicketNewState copyWith(
      {StateStatus? state,
      List<XFile>? files,
      List<XFile>? images,
      List<String>? onTapCategory,
      bool? isSend,
      bool? isAnswerText,
      int? private,
      int? tabLevel,
      bool? checkKindSend,
      bool? loadingCategory,
      Contacts? contacts,
      Macros? dataMic,
      String? ccs,
      String? message,
      String? titleTicket,
      String? dbPriority,
      int? dbPriorityNumber,
      String? department,
      String? title,
      String? label,
      List<NestedMenuItem>? labels,
      List<ParentMacro>? macros,
      String? tag,
      String? colorTag,
      int? idAgentDepartment,
      int? idRequester,
      int? idTicket,
      int? parentId,
      String? idCategory,
      String? idTag,
      String? idLabel,
      String? category,
      String? category1,
      String? content,
      String? request,
      String? phone,
      String? email,
      List<dynamic>? searchedCategories,
      List<Departments>? departments,
      List<dynamic>? departments2,
      List<AssignAgents>? agents,
      List<Tags>? tags,
      List<NestedCategoryItem>? categories}) {
    return TicketNewState(
        parentId: parentId ?? this.parentId,
        ccs: ccs ?? this.ccs,
        state: state ?? this.state,
        titleTicket: titleTicket ?? this.titleTicket,
        idTicket: idTicket ?? this.idTicket,
        images: images ?? this.images,
        searchedCategories: searchedCategories ?? this.searchedCategories,
        loadingCategory: loadingCategory ?? this.loadingCategory,
        files: files ?? this.files,
        title: title ?? this.title,
        macros: macros ?? this.macros,
        tabLevel: tabLevel ?? this.tabLevel,
        content: content ?? this.content,
        dataMic: dataMic ?? this.dataMic,
        isAnswerText: isAnswerText ?? this.isAnswerText,
        isSend: isSend ?? this.isSend,
        onTapCategory: onTapCategory ?? this.onTapCategory,
        checkKindSend: checkKindSend ?? this.checkKindSend,
        idCategory: idCategory ?? this.idCategory,
        idLabel: idLabel ?? this.idLabel,
        colorTag: colorTag ?? this.colorTag,
        idTag: idTag ?? this.idTag,
        dbPriority: dbPriority ?? this.dbPriority,
        categories: categories ?? this.categories,
        category1: category1 ?? this.category1,
        private: private ?? this.private,
        category: category ?? this.category,
        request: request ?? this.request,
        idRequester: idRequester ?? this.idRequester,
        idAgentDepartment: idAgentDepartment ?? this.idAgentDepartment,
        idPriority: dbPriorityNumber ?? this.idPriority,
        departments: departments ?? this.departments,
        label: label ?? this.label,
        labels: labels ?? this.labels,
        email: email ?? this.email,
        department: department ?? this.department,
        agents: agents ?? this.agents,
        tag: tag ?? this.tag,
        tags: tags ?? this.tags,
        contacts: contacts ?? this.contacts,
        phone: phone ?? this.phone,
        message: message ?? this.message);
  }

  @override
  String toString() {
    return 'TicketNewState(state: $state,ccs: $ccs, idTicket $idTicket,message: $message, request: $request, categorys: $categories, category: $category, phone: $phone, contacts: $contacts, dbPriority: $dbPriority, idPriority: $idPriority, tag: $tag, label: $label, idCategory: $idCategory, idLabel: $idLabel, idTag: $idTag, idAgent: $idAgentDepartment, labels: $labels, departments: $departments, agents: $agents, department: $department)';
  }
}
