part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure }

class TicketDetailState {
  final Ticketdetail ticket;
  final String mess;
  final String department;
  final String agent;
  final TicketDetailStatus ticketstatus;
  final List<dynamic> departments;
  final List<dynamic> agents;
  final List<dynamic> tags;
  final List<dynamic> labels;
  final List<dynamic> categorys;
  final String tag;
  final String label;
  final String category;

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.department = '',
      this.agent = '',
      this.label = '',
      this.labels = const [],
      this.category = '-',
      this.categorys = const [],
      this.tags = const [],
      this.tag = '-',
      this.departments = const [],
      this.agents = const [],
      this.ticket = const Ticketdetail.empty()});

  TicketDetailState copyWith(
      {Ticketdetail? ticket,
      TicketDetailStatus? ticketstatus,
      String? mess,
      String? department,
      String? agent,
      List<dynamic>? departments,
      List<dynamic>? agents,
      bool? isEdit,
      List<dynamic>? tags,
      List<dynamic>? labels,
      List<dynamic>? categorys,
      String? tag,
      String? category,
      String? label}) {
    return TicketDetailState(
        ticket: ticket ?? this.ticket,
        mess: mess ?? this.mess,
        tag: tag ?? this.tag,
        label: label ?? this.label,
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
