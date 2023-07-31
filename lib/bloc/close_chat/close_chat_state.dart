part of 'close_chat_cubit.dart';

enum StatusClose {
  init,
  loading,
  failure,
  success,
  createFailed,
  exists,
  closeSuccess
}

class CloseChatState {
  List<String> idTags;
  StatusClose stateStatus;
  String subject;
  Contacts request;
  String messenger;
  String idCate;
  List<Tags> tags;
  List<dynamic> departments;
  List<dynamic> agents;
  List<String> onTapCategory;
  List<String> onTapCategoryId;
  Ticketdetail ticket;
  List<NestedCategoryItem> categorys;
  String assign;
  String category;
  String status;
  String nameStatus;
  String nameTag;
  String colorTag;
  String idTag;
  bool loading = false;
  int idRequester;
  int idAgent;
  String titleSubjectFirst;
  CloseChatState(
      {this.subject = '',
      this.stateStatus = StatusClose.init,
      this.request = const Contacts.empty(),
      this.assign = '',
      this.idCate = '',
      this.nameStatus = '',
      this.messenger = '',
      this.colorTag = '',
      this.onTapCategoryId = const [],
      this.tags = const [],
      this.idTags = const [],
      this.agents = const [],
      this.categorys = const [],
      this.departments = const [],
      this.onTapCategory = const [],
      this.category = '',
      this.ticket = const Ticketdetail.empty(),
      this.titleSubjectFirst = '',
      this.status = '',
      this.nameTag = '',
      this.idTag = '',
      this.idAgent = 0,
      this.loading = false,
      this.idRequester = 0});

  @override
  String toString() {
    return 'CloseChatState(subject: $subject, request: $request, assign: $assign , category: $category, status: $status, tag: $nameTag)';
  }

  CloseChatState copyWith(
      {String? subject,
      Contacts? request,
      Ticketdetail? ticket,
      String? colorTag,
      String? messenger,
      List<Tags>? tags,
      List<NestedCategoryItem>? categorys,
      List<dynamic>? agents,
      List<dynamic>? departments,
      List<String>? onTapCategory,
      List<String>? onTapCategoryId,
      String? idTag,
      StatusClose? stateStatus,
      String? category,
      String? titleSubjectFirst,
      String? status,
      String? assign,
      String? nameStatus,
      String? nameTag,
      int? idAgent,
      String? idCate,
      List<String>? idTags,
      int? idRequester,
      bool? loading}) {
    return CloseChatState(
      colorTag: colorTag ?? this.colorTag,
      ticket: ticket ?? this.ticket,
      subject: subject ?? this.subject,
      messenger: messenger ?? this.messenger,
      tags: tags ?? this.tags,
      onTapCategory: onTapCategory ?? this.onTapCategory,
      departments: departments ?? this.departments,
      idTag: idTag ?? this.idTag,
      categorys: categorys ?? this.categorys,
      onTapCategoryId: onTapCategoryId ?? this.onTapCategoryId,
      agents: agents ?? this.agents,
      titleSubjectFirst: titleSubjectFirst ?? this.titleSubjectFirst,
      idAgent: idAgent ?? this.idAgent,
      request: request ?? this.request,
      stateStatus: stateStatus ?? this.stateStatus,
      assign: assign ?? this.assign,
      idCate: idCate ?? this.idCate,
      category: category ?? this.category,
      status: status ?? this.status,
      idTags: idTags ?? this.idTags,
      nameTag: nameTag ?? this.nameTag,
      nameStatus: nameStatus ?? this.nameStatus,
      loading: loading ?? this.loading,
      idRequester: idRequester ?? this.idRequester,
    );
  }
}
