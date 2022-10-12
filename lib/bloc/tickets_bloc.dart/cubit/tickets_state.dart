part of 'tickets_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  failure,
}

enum TicketsFilter {
  yourUnresolved,
  unresolvedDepartment,
  unassigned,
  pending,
  processed,
  expired,
  follow,
  created,
  closed,
  deleted;

  // 'Unassigned tickets',
//               'All unsolved tickets(3)',
//               'Pending tickets(2)',
//               'Recently solved tickets',
//               'All Ticket',
//               'Your unsolved tickets'

  String get name {
    switch (this) {
      case TicketsFilter.yourUnresolved:
        return 'Your unresolved request';

      case TicketsFilter.unresolvedDepartment:
        return 'Unresolved request in department';

      case TicketsFilter.unassigned:
        return 'Unassigned request';

      case TicketsFilter.pending:
        return 'Pending request';

      case TicketsFilter.processed:
        return 'Request processed';

      case TicketsFilter.expired:
        return 'Expired ticket';
      case TicketsFilter.follow:
        return 'Your ticket follow';
      case TicketsFilter.created:
        return 'Request created by you';
      case TicketsFilter.closed:
        return 'Ticket closed';
      case TicketsFilter.deleted:
        return 'Ticket deleted';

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
      this.filter = TicketsFilter.unassigned,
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
