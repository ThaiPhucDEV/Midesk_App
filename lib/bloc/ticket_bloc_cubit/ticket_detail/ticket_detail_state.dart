part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus {
  init,
  loading,
  success,
  failure,
  loadingImage,
}

enum ClassifyComment {
  public,
  internal;

  String get classify {
    switch (this) {
      case ClassifyComment.public:
        return 'Public Reply';
      case ClassifyComment.internal:
        return 'Internal Note';
      default:
        return 'data error comment calssify';
    }
  }
}

class TicketDetailState {
  bool isSend;
  bool isVisible;
  bool isComment;
  bool isSendFile;
  bool isUpdateTitle;
  final Ticketdetail ticket;
  final String mess;
  final String department;
  final String agent;
  List<XFile> images;
  final List<XFile> files;
  final TicketDetailStatus ticketstatus;
  final List<dynamic> departments;
  final List<dynamic> agents;
  final List<dynamic> tags;
  final List<dynamic> labels;
  final List<dynamic> categorys;
  final bool isShowOption;
  final ClassifyComment classify;
  final String category;
  final Contacts contacts;
  int idAgent;
  int idRequester;

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.isSend = false,
      this.isComment = false,
      this.isSendFile = false,
      this.isUpdateTitle = false,
      this.isVisible = false,
      this.images = const [],
      this.contacts = const Contacts.empty(),
      this.files = const [],
      this.classify = ClassifyComment.internal,
      this.department = '',
      this.agent = '',
      this.idAgent = 1,
      this.idRequester = 1,
      this.isShowOption = false,
      this.labels = const [],
      this.category = '-',
      this.categorys = const [],
      this.tags = const [],
      this.departments = const [],
      this.agents = const [],
      this.ticket = const Ticketdetail.empty()});

  TicketDetailState copyWith(
      {Ticketdetail? ticket,
      TicketDetailStatus? ticketstatus,
      String? mess,
      bool? isVisible,
      bool? isComment,
      bool? isSendFile,
      bool? isUpdateTitle,
      ClassifyComment? classify,
      List<XFile>? images,
      bool? isSend,
      Contacts? contacts,
      List<XFile>? files,
      String? department,
      String? agent,
      int? idAgent,
      int? idRequester,
      List<dynamic>? departments,
      List<dynamic>? agents,
      bool? isShowOption,
      List<dynamic>? tags,
      List<dynamic>? labels,
      List<dynamic>? categorys,
      String? tag,
      String? category,
      String? label}) {
    return TicketDetailState(
        ticket: ticket ?? this.ticket,
        idAgent: idAgent ?? this.idAgent,
        isShowOption: isShowOption ?? this.isShowOption,
        contacts: contacts ?? this.contacts,
        isVisible: isVisible ?? this.isVisible,
        mess: mess ?? this.mess,
        isSend: isSend ?? this.isSend,
        images: images ?? this.images,
        files: files ?? this.files,
        classify: classify ?? this.classify,
        labels: labels ?? this.labels,
        categorys: categorys ?? this.categorys,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        isComment: isComment ?? this.isComment,
        isSendFile: isSendFile ?? this.isSendFile,
        isUpdateTitle: isUpdateTitle ?? this.isUpdateTitle,
        department: department ?? this.department,
        agent: agent ?? this.agent,
        idRequester: idRequester ?? this.idRequester,
        departments: departments ?? this.departments,
        agents: agents ?? this.agents,
        ticketstatus: ticketstatus ?? this.ticketstatus);
  }

  @override
  String toString() {
    return 'TicketDetailState(ticket: $ticket  )';
  }
}
