part of 'ticket_new_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  createRequesterSuccess,
  failure,
  loadDepartmentFailed,
  submitted,
  loadingImage,
  loadingDepartment,
  loadingData,
  searchFailed,
}

class TicketNewState {
  bool isSend;
  int private;
  bool loadingCategory;
  final StateStatus state;
  final String message;
  final String request;
  final List<NestedCategoryItem> categorys;
  final String category;
  final String category1;
  final String phone;
  final Contacts contacts;
  final String dbPriority;
  final int idPriority;
  final int idRequester;
  final String tag;
  final String label;
  final String idCategory;
  final String idLabel;
  final String idTag;
  final int idAgent;
  final String email;
  final String colorTag;
  final List<NestedMenuItem> labels;
  final List<dynamic> departments;
  final List<dynamic> agents;
  final List<Tags> tags;
  final String department;
  String title;
  bool checkKindSend;
  List<XFile> images;
  List<XFile> files;
  List<String> onTapCategory;
  int tabLevel = 1;
  List<dynamic> searchedCategories;
  Map<String, dynamic> dataMic;

  List<String> micros = [
    "Báo giá",
    "CSKH",
    "Gọi điện",
    "Thông báo",
  ];
  List<Map<String, dynamic>> micros2 = [
    {
      "action": {"type": "public_reply_template", "value": "Báo giá"}
    },
    {
      "action": {"type": "public_reply", "value": "CSKH"}
    },
    {
      "action": {"type": "public_reply", "value": "Gọi điện"}
    },
    {
      "action": {"type": "public_reply", "value": "Thông báo"}
    }
  ];
  TicketNewState(
      {this.state = StateStatus.init,
      this.searchedCategories = const [],
      this.images = const [],
      this.tags = const [],
      this.onTapCategory = const [],
      this.checkKindSend = false,
      this.isSend = false,
      this.loadingCategory = false,
      this.private = 0,
      this.tabLevel = 1,
      this.files = const [],
      this.contacts = const Contacts.empty(),
      this.labels = const [],
      this.departments = const [],
      this.phone = "",
      this.email = "",
      this.title = "1",
      this.dataMic = const {
        "action": {"type": "public_reply_template", "value": "Báo giá"}
      },
      this.colorTag = "",
      this.request = "Requester",
      this.dbPriority = "",
      this.tag = "",
      this.idPriority = 0,
      this.idCategory = '',
      this.idLabel = '',
      this.idTag = '',
      this.department = "",
      this.idAgent = -1,
      this.idRequester = -1,
      this.label = "",
      this.category = "",
      this.category1 = "",
      this.categorys = const [],
      this.agents = const [],
      this.message = ''});

  TicketNewState copyWith(
      {StateStatus? state,
      List<XFile>? files,
      List<XFile>? images,
      List<String>? onTapCategory,
      bool? isSend,
      int? private,
      int? tabLevel,
      bool? checkKindSend,
      bool? loadingCategory,
      Contacts? contacts,
      Map<String, dynamic>? dataMic,
      String? message,
      String? dbPriority,
      int? dbPriorityNumber,
      String? department,
      String? title,
      String? label,
      List<NestedMenuItem>? labels,
      String? tag,
      String? colorTag,
      int? idAgent,
      int? idRequester,
      String? idCategory,
      String? idTag,
      String? idLabel,
      String? category,
      String? category1,
      String? request,
      String? phone,
      String? email,
      List<dynamic>? searchedCategories,
      List<dynamic>? departments,
      List<dynamic>? departments2,
      List<dynamic>? agents,
      List<Tags>? tags,
      List<NestedCategoryItem>? categorys}) {
    return TicketNewState(
        state: state ?? this.state,
        images: images ?? this.images,
        searchedCategories: searchedCategories ?? this.searchedCategories,
        loadingCategory: loadingCategory ?? this.loadingCategory,
        files: files ?? this.files,
        title: title ?? this.title,
        tabLevel: tabLevel ?? this.tabLevel,
        dataMic: dataMic ?? this.dataMic,
        isSend: isSend ?? this.isSend,
        onTapCategory: onTapCategory ?? this.onTapCategory,
        checkKindSend: checkKindSend ?? this.checkKindSend,
        idCategory: idCategory ?? this.idCategory,
        idLabel: idLabel ?? this.idLabel,
        colorTag: colorTag ?? this.colorTag,
        idTag: idTag ?? this.idTag,
        dbPriority: dbPriority ?? this.dbPriority,
        categorys: categorys ?? this.categorys,
        category1: category1 ?? this.category1,
        private: private ?? this.private,
        category: category ?? this.category,
        request: request ?? this.request,
        idRequester: idRequester ?? this.idRequester,
        idAgent: idAgent ?? this.idAgent,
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
    return 'TicketNewState(state: $state, message: $message, request: $request, categorys: $categorys, category: $category, phone: $phone, contacts: $contacts, dbPriority: $dbPriority, idPriority: $idPriority, tag: $tag, label: $label, idCategory: $idCategory, idLabel: $idLabel, idTag: $idTag, idAgent: $idAgent, labels: $labels, departments: $departments, agents: $agents, department: $department)';
  }
}
