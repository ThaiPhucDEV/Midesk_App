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
        return 'Internal Reply';
      default:
        return 'data error comment calssify';
    }
  }
}

class TicketDetailState {
  final Ticketdetail ticket;
  final String mess;
  final String department;
  final String agent;
  final List<XFile> images;
  final List<String> files;
  final TicketDetailStatus ticketstatus;
  final List<dynamic> departments;
  final List<dynamic> agents;
  final List<dynamic> tags;
  final List<dynamic> labels;
  final List<dynamic> categorys;
  final bool isShowOption;
  final ClassifyComment classify;
  final String category;

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.images = const [],
      this.files = const [],
      this.classify = ClassifyComment.internal,
      this.department = '',
      this.agent = '',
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
      ClassifyComment? classify,
      List<XFile>? images,
      List<String>? files,
      String? department,
      String? agent,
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
        isShowOption: isShowOption ?? this.isShowOption,
        mess: mess ?? this.mess,
        images: images ?? this.images,
        files: files ?? this.files,
        classify: classify ?? this.classify,
        labels: labels ?? this.labels,
        categorys: categorys ?? this.categorys,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        department: department ?? this.department,
        agent: agent ?? this.agent,
        departments: departments ?? this.departments,
        agents: agents ?? this.agents,
        ticketstatus: ticketstatus ?? this.ticketstatus);
  }
}
