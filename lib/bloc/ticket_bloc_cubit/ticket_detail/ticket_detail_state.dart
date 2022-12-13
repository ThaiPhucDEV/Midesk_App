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

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.department = '',
      this.agent = '',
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
      bool? isEdit}) {
    return TicketDetailState(
        ticket: ticket ?? this.ticket,
        mess: mess ?? this.mess,
        department: department ?? this.department,
        agent: agent ?? this.agent,
        departments: departments ?? this.departments,
        agents: agents ?? this.agents,
        ticketstatus: ticketstatus ?? this.ticketstatus);
  }
}
