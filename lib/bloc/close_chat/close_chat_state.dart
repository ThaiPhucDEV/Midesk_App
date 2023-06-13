part of 'close_chat_cubit.dart';

enum StatusClose { init, loading, success, failure }

class CloseChatState {
  StatusClose stateStatus;
  String subject;
  Contacts request;
  String nameRequester;
  String messenger;
  String nameAssign;
  List<Tags> tags;
  List<dynamic> departments;
  List<dynamic> agents;
  List<String> onTapCategory;
  Ticketdetail ticket;
  List<dynamic> categorys;
  String assign;
  String category;
  String status;
  String namePri;
  String nameStatus;
  String nameTag;
  String colorTag;
  String idTag;
  bool loading = false;
  int idRequester;
  CloseChatState(
      {this.subject = '',
      this.stateStatus = StatusClose.init,
      this.request = const Contacts.empty(),
      this.assign = '',
      this.nameStatus = '',
      this.messenger = '',
      this.namePri = '',
      this.nameAssign = '',
      this.colorTag = '',
      this.tags = const [],
      this.agents = const [],
      this.categorys = const [],
      this.departments = const [],
      this.onTapCategory = const [],
      this.category = '',
      this.ticket = const Ticketdetail.empty(),
      this.nameRequester = '',
      this.status = '',
      this.nameTag = '',
      this.idTag = '',
      this.loading = false,
      this.idRequester = 0});

  @override
  String toString() {
    return 'CloseChatState(subject: $subject, request: $request, assign: $assign , category: $category, status: $status, tag: $nameTag)';
  }

  CloseChatState copyWith(
      {String? subject,
      Contacts? request,
      String? nameRequester,
      Ticketdetail? ticket,
      String? colorTag,
      String? messenger,
      String? namePri,
      String? nameAssign,
      List<Tags>? tags,
      List<dynamic>? categorys,
      List<dynamic>? agents,
      List<dynamic>? departments,
      List<String>? onTapCategory,
      String? assign,
      String? idTag,
      String? nameStatus,
      StatusClose? stateStatus,
      String? category,
      String? status,
      String? nameTag,
      int? idRequester,
      bool? loading}) {
    return CloseChatState(
      colorTag: colorTag ?? this.colorTag,
      ticket: ticket ?? this.ticket,
      subject: subject ?? this.subject,
      messenger: messenger ?? this.messenger,
      tags: tags ?? this.tags,
      nameAssign: nameAssign ?? this.nameAssign,
      onTapCategory: onTapCategory ?? this.onTapCategory,
      departments: departments ?? this.departments,
      idTag: idTag ?? this.idTag,
      categorys: categorys ?? this.categorys,
      agents: agents ?? this.agents,
      request: request ?? this.request,
      stateStatus: stateStatus ?? this.stateStatus,
      assign: assign ?? this.assign,
      nameRequester: nameRequester ?? this.nameRequester,
      category: category ?? this.category,
      status: status ?? this.status,
      nameTag: nameTag ?? this.nameTag,
      nameStatus: nameStatus ?? this.nameStatus,
      namePri: namePri ?? this.namePri,
      loading: loading ?? this.loading,
      idRequester: idRequester ?? this.idRequester,
    );
  }
}
