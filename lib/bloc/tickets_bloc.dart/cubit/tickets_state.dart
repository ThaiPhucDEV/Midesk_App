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
  // expired,
  follow,
  created,
  closed,
  deleted;

  String get name {
    switch (this) {
      case TicketsFilter.yourUnresolved:
        return 'My unsolved tickets';

      case TicketsFilter.unresolvedDepartment:
        return 'Unsolved tickets in team';

      case TicketsFilter.unassigned:
        return 'Unassigned request';

      case TicketsFilter.pending:
        return 'Pending request';

      case TicketsFilter.processed:
        return 'Solved tickets';

      // case TicketsFilter.expired:
      //   return 'Overdue tickets';
      case TicketsFilter.follow:
        return 'My followed tickets';
      case TicketsFilter.created:
        return 'My created tickets';
      case TicketsFilter.closed:
        return 'Closed tickets';
      case TicketsFilter.deleted:
        return 'Deleted tickets';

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

  final TicketsContact contacts;
  const TicketsState(
      {this.status = StateStatus.init,
      this.contacts = const TicketsContact.emprty(),
      this.filter = TicketsFilter.yourUnresolved,
      this.message = '',
      this.tickets = const ListTicket.empty()});

  TicketsState copyWith({
    StateStatus? status,
    TicketsFilter? filter,
    String? message,
    ListTicket? tickets,
    TicketsContact? contacts,
  }) {
    return TicketsState(
      status: status ?? this.status,
      contacts: contacts ?? this.contacts,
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
