part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure }

class TicketDetailState {
  final Ticketdetail ticket;
  final String mess;
  final bool isEdit;
  final TicketDetailStatus ticketstatus;

  TicketDetailState(
      {this.ticketstatus = TicketDetailStatus.init,
      this.mess = '',
      this.isEdit = false,
      this.ticket = const Ticketdetail.emprty()});

  TicketDetailState copyWith(
      {Ticketdetail? ticket,
      TicketDetailStatus? ticketstatus,
      String? mess,
      bool? isEdit}) {
    return TicketDetailState(
        ticket: ticket ?? this.ticket,
        isEdit: isEdit ?? this.isEdit,
        mess: mess ?? this.mess,
        ticketstatus: ticketstatus ?? this.ticketstatus);
  }
}
