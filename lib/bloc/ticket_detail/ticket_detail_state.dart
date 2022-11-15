part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure }

class TicketDetailState {
  final Data ticket;
  final String mess;
  final TicketDetailStatus ticketstatus;

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.ticket = const Data.emprty()});

  TicketDetailState copyWith(
      {Data? ticket, TicketDetailStatus? ticketstatus, String? mess}) {
    return TicketDetailState(
        ticket: ticket ?? this.ticket,
        mess: mess ?? this.mess,
        ticketstatus: ticketstatus ?? this.ticketstatus);
  }
}
