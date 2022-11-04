part of 'ticket_detail_cubit.dart';

enum TicketDetailStatus { init, loading, success, failure }

abstract class TicketDetailState extends Equatable {
  const TicketDetailState();
  @override
  List<Object?> get props => [];
}

class TicketDetailInitial extends TicketDetailState {
  @override
  List<Object?> get props => [];
}

class TicketDetailLoading extends TicketDetailState {
  @override
  List<Object?> get props => [];
}

class TicketDetailLoaded extends TicketDetailState {
  final Data ticket;
  const TicketDetailLoaded({required this.ticket});
  @override
  List<Object?> get props => [ticket];

  TicketDetailLoaded copyWith({
    Data? ticket,
  }) {
    return TicketDetailLoaded(
      ticket: ticket ?? this.ticket,
    );
  }
}

class TicketDetailLoadError extends TicketDetailState {
  String mess;
  TicketDetailLoadError({
    required this.mess,
  });
  @override
  List<Object?> get props => [];
}
