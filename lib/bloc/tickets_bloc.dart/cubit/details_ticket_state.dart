part of 'details_ticket_cubit.dart';

abstract class DetailsTicketDartState extends Equatable {
  const DetailsTicketDartState();

  @override
  List<Object> get props => [];
}

class DetailsTicketInitial extends DetailsTicketDartState {
  @override
  List<Object> get props => [];
}

class DetailsTicketLoading extends DetailsTicketDartState {
  @override
  List<Object> get props => [];
}

class DetailsTicketLoaded extends DetailsTicketDartState {
  final Tickets ticket;

  DetailsTicketLoaded(this.ticket);
  @override
  List<Object> get props => [];
}

class DetailsTicketLoadError extends DetailsTicketDartState {
  @override
  List<Object> get props => [];
}
