part of 'tickets_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  failure,
}

enum TicketsFilter {
  unassign,
  unsovled,
  pending,
  recentlySovled,
  all,
  yourUnsovled;

  // 'Unassigned tickets',
//               'All unsolved tickets(3)',
//               'Pending tickets(2)',
//               'Recently solved tickets',
//               'All Ticket',
//               'Your unsolved tickets'
  String get status {
    switch (this) {
      case TicketsFilter.all:
        return 'new';

      case TicketsFilter.unassign:
        return 'open';

      case TicketsFilter.unsovled:
        return 'pending';

      case TicketsFilter.pending:
        return 'solved';

      case TicketsFilter.recentlySovled:
        return 'new';

      case TicketsFilter.yourUnsovled:
        return 'open';

      default:
        return 'solved';
    }
  }

  dynamic get name {
    switch (this) {
      case TicketsFilter.all:
        return 'All Ticket';

      case TicketsFilter.unassign:
        return 'Unassigned tickets';

      case TicketsFilter.unsovled:
        return 'All unsolved tickets';

      case TicketsFilter.pending:
        return 'Pending tickets';

      case TicketsFilter.recentlySovled:
        return 'Recently solved Ticket';

      case TicketsFilter.yourUnsovled:
        return 'Your unsolved tickets';

      default:
        return '';
    }
  }
}

class TicketsState {
  final StateStatus status;
  final TicketsFilter filter;
  final String message;
  final ListTicket tickets;

  const TicketsState(
      {this.status = StateStatus.init,
      this.filter = TicketsFilter.all,
      this.message = '',
      this.tickets = const ListTicket.empty()});

  TicketsState copyWith({
    StateStatus? status,
    TicketsFilter? filter,
    String? message,
    ListTicket? tickets,
  }) {
    return TicketsState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      message: message ?? this.message,
      tickets: tickets ?? this.tickets,
    );
  }
}

// class TicketsInitial extends TicketsState {
//   @override
//   List<Object> get props => [];
// }

// class TicketsLoading extends TicketsState {
//   @override
//   List<Object> get props => [];
// }

// class TicketsLoaded extends TicketsState {
//   final ListTicket tickets;
//   TicketsLoaded({
//     required this.tickets,
//   });
//   @override
//   List<Object> get props => [tickets];
// }

// class TicketsLoadError extends TicketsState {
//   @override
//   List<Object> get props => [];
// }
