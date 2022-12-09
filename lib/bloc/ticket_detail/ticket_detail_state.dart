part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure }

class TicketDetailState {
  final Ticketdetail ticket;
  final String mess;
  final TicketDetailStatus ticketstatus;

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.ticket = const Ticketdetail.emprty()});

  TicketDetailState copyWith(
      {Ticketdetail? ticket,
      TicketDetailStatus? ticketstatus,
      String? mess,
      bool? isEdit}) {
    return TicketDetailState(
        ticket: ticket ?? this.ticket,
        mess: mess ?? this.mess,
        ticketstatus: ticketstatus ?? this.ticketstatus);
  }
}
