part of 'ticket_seemore_cubit.dart';

enum StateStatus { init, loading, success, failure }

class TicketSeemoreState {
  final List<dynamic> ticketdetail;
  final StateStatus status;
  final String mess;
  final List<Tags> tags;
  TicketSeemoreState(
      {this.ticketdetail = const [],
      this.mess = '',
      this.tags = const [],
      this.status = StateStatus.init});

  TicketSeemoreState copyWith(
      {List<dynamic>? ticketdetail,
      StateStatus? status,
      String? mess,
      List<Tags>? tags}) {
    return TicketSeemoreState(
        ticketdetail: ticketdetail ?? this.ticketdetail,
        status: status ?? this.status,
        mess: mess ?? this.mess,
        tags: tags ?? this.tags);
  }
}
