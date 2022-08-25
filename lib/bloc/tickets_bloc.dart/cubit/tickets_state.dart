part of 'tickets_cubit.dart';

abstract class TicketsState extends Equatable {
  const TicketsState();

  @override
  List<Object> get props => [];
}

class TicketsInitial extends TicketsState {
  @override
  List<Object> get props => [];
}

class TicketsLoading extends TicketsState {
  @override
  List<Object> get props => [];
}

class TicketsLoaded extends TicketsState {
  final Future<ListTicket> tickets;
  TicketsLoaded({
    required this.tickets,
  });
  @override
  List<Object> get props => [];
}

class TicketsLoadError extends TicketsState {
  String? message;
  TicketsLoadError({
    this.message,
  });
  @override
  List<Object> get props => [];
}
