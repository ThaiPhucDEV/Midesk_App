part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure, loadingImage }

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
  bool isChangeValue;
  bool isVisible;
  bool checkAction;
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
  final List<dynamic> categorylv2;
  final List<dynamic> categorylv3;
  final bool isShowOption;
  final ClassifyComment classify;
  final String category;
  final Contacts contacts;
  int idAgent;
  int idRequester;

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.isChangeValue = false,
      this.isVisible = false,
      this.checkAction = false,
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
      this.categorylv2 = const [],
      this.categorylv3 = const [],
      this.tags = const [],
      this.departments = const [],
      this.agents = const [],
      this.ticket = const Ticketdetail.empty()});

  TicketDetailState copyWith(
      {Ticketdetail? ticket,
      TicketDetailStatus? ticketstatus,
      String? mess,
      bool? checkAction,
      bool? isVisible,
      ClassifyComment? classify,
      List<XFile>? images,
      bool? checkChangeValue,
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
      List<dynamic>? categorylv2,
      List<dynamic>? categorylv3,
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
        isChangeValue: checkChangeValue ?? this.isChangeValue,
        images: images ?? this.images,
        files: files ?? this.files,
        checkAction: checkAction ?? this.checkAction,
        classify: classify ?? this.classify,
        labels: labels ?? this.labels,
        categorys: categorys ?? this.categorys,
        categorylv2: categorylv2 ?? this.categorylv2,
        categorylv3: categorylv3 ?? this.categorylv3,
        category: category ?? this.category,
        tags: tags ?? this.tags,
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
