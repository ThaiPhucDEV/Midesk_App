part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure }

abstract class TicketDetailState extends Equatable {
  const TicketDetailState();
  @override
  // TODO: implement props
  List<Object?> get props => [];
  // const TicketDetailState(
  //     {this.status = TicketDetailStatus.init,
  //     required this.ticket,
  //     this.error = ''});

  // final Data ticket;
  // final TicketDetailStatus status;
  // final String error;
  // @override
  // List<Object> get props => [status];

  // TicketDetailState copyWith({
  //   Data? ticket,
  //   TicketDetailStatus? status,
  //   String? error,
  // }) {
  //   return TicketDetailState(
  //     ticket: ticket ?? this.ticket,
  //     status: status ?? this.status,
  //     error: error ?? this.error,
  //   );
  // }
}

class TicketDetailInitial extends TicketDetailState {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class TicketDetailLoading extends TicketDetailState {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class TicketDetailLoaded extends TicketDetailState {
  final Data ticket;

  TicketDetailLoaded(this.ticket);
  @override
  // TODO: implement props
  List<Object?> get props => [ticket];

  TicketDetailLoaded copyWith({
    Data? ticket,
  }) {
    return TicketDetailLoaded(
      ticket ?? this.ticket,
    );
  }
}

class TicketDetailLoadError extends TicketDetailState {
  String mess;
  TicketDetailLoadError({
    required this.mess,
  });
  @override
  // TODO: implement props
  List<Object?> get props => [];
}
