part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure }

class TicketDetailState extends Equatable {
  const TicketDetailState(
      {this.status = TicketDetailStatus.init,
      required this.ticket,
      this.error = ''});

  final Data ticket;
  final TicketDetailStatus status;
  final String error;
  @override
  List<Object> get props => [status];

  TicketDetailState copyWith({
    Data? ticket,
    TicketDetailStatus? status,
    String? error,
  }) {
    return TicketDetailState(
      ticket: ticket ?? this.ticket,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }
}
