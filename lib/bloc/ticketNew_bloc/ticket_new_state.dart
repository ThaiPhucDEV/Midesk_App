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
  bool isAnswerText;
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
  Datas dataMic;

  // List<String> micros = [
  //   "Báo giá",
  //   "CSKH",
  //   "Gọi điện",
  //   "Thông báo",
  // ];

  Map<String, dynamic> dataGiaDV = {
    "data": [
      {
        "title": "Báo giá sản phẩm #102",
        "priority": "New",
        "category": {
          "id": 46090,
          "titlecate": ["Yêu cầu 01", "Yêu cầu 02", "Yêu cầu 03"]
        },
        "answer": HtmlEditorExampleState.dataFake, //html
        "assignee": {"id": 13, "nameAssignee": "Tiến cọo"},
        "tag": {"id": 370, "color": "#bcf2c5", "name": "Midesk"},
        "label": {"id": 313, "name": "Tư vấn"},
        "action": {"type": "public_reply_template", "value": "Báo giá"}
      },
      {
        "title": "CSKH mã số 01",
        "priority": "Urgent",
        "category": {
          "id": 46090,
          "titlecate": ["CHSK1", "CHSK2", "CHSK3"]
        },
        "assignee": {"id": 13, "nameAssignee": "Chế anh"},
        "answer": "Phí chăm sóc sức khỏe ",
        "tag": {"id": 370, "color": "#69BC86", "name": "MiCXM"},
        "label": {"id": 313, "name": "hỗ trợ"},
        "action": {"type": "public_reply", "value": "CSKH"}
      },
      {
        "title": "Tư vấn dịch vụ",
        "priority": "Urgent",
        "category": {
          "id": 46090,
          "titlecate": ["Dịch vụ 1", "Dịch vụ 2", "Dịch vụ 3"]
        },
        "assignee": {"id": 13, "nameAssignee": "Chế anh"},
        "answer": "Dịch vụ micxm... ",
        "tag": {"id": 370, "color": "#69BC86", "name": "MiCXM"},
        "label": {"id": 313, "name": "Tư vấn"},
        "action": {"type": "public_reply", "value": "Tư vấn nhanh cho user"}
      },
    ]
  };

  List<Datas> macros = [];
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
      this.private = 0,
      this.tabLevel = 1,
      this.files = const [],
      this.contacts = const Contacts.empty(),
      this.labels = const [],
      this.departments = const [],
      this.phone = "",
      this.email = "",
      this.macros = const [],
      this.title = "1",
      this.dataMic = const Datas.empty(),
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
      bool? isAnswerText,
      int? private,
      int? tabLevel,
      bool? checkKindSend,
      bool? loadingCategory,
      Contacts? contacts,
      Datas? dataMic,
      String? message,
      String? dbPriority,
      int? dbPriorityNumber,
      String? department,
      String? title,
      String? label,
      List<NestedMenuItem>? labels,
      List<Datas>? micros2,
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
        macros: micros2 ?? this.macros,
        tabLevel: tabLevel ?? this.tabLevel,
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
