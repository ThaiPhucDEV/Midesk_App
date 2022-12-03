part of 'tickets_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  failure,
}

enum FilterTimeTicketContact {
  home,
  week,
  month,
  year;

  // String get nameTimeTicketContact {
  //   switch (this) {
  //     case FilterTimeTicketContact.home:
  //       return 'Last update date';
  //     case FilterTimeTicketContact.week:
  //       return 'Today';
  //     case FilterTimeTicketContact.month:
  //       return 'Yesterday';
  //     case FilterTimeTicketContact.year:
  //       return '3 days ago';
  //     case FilterTimeTicketContact.year:
  //       return '7 days ago';
  //     case FilterTimeTicketContact.year:
  //       return 'Last month';
  //     case FilterTimeTicketContact.year:
  //       return 'This month';
  //     case FilterTimeTicketContact.year:
  //       return 'This week';
  //     default:
  //       return 'Lỗi filter!';
  //   }
  // }

  String get time {
    switch (this) {
      case FilterTimeTicketContact.home:
        return '';
      case FilterTimeTicketContact.week:
        return '1-week';
      case FilterTimeTicketContact.month:
        return '1-month';
      case FilterTimeTicketContact.year:
        return '1-year';
      default:
        return '';
    }
  }

  String get nameTimeTicketContact {
    switch (this) {
      case FilterTimeTicketContact.home:
        return 'Lọc theo thời gian';
      case FilterTimeTicketContact.week:
        return '1 tuần qua';
      case FilterTimeTicketContact.month:
        return '1 tháng qua';
      case FilterTimeTicketContact.year:
        return '1 năm qua';
      default:
        return 'Lỗi filter!';
    }
  }

  // String get time {
  //   switch (this) {
  //     case FilterTimeTicketContact.home:
  //       return '';
  //     case FilterTimeTicketContact.week:
  //       return '1-week';
  //     case FilterTimeTicketContact.month:
  //       return '1-month';
  //     case FilterTimeTicketContact.year:
  //       return '1-year';
  //     default:
  //       return '';
  //   }
  // }
}

enum FilterTicketStatus {
  statusDefault,
  statusNew,
  statusOpen,
  statusPending,
  statusSolved;

  String get nameStatusTicketContact {
    switch (this) {
      case FilterTicketStatus.statusDefault:
        return 'Lọc theo trạng thái';
      case FilterTicketStatus.statusNew:
        return 'New';
      case FilterTicketStatus.statusOpen:
        return 'Open';
      case FilterTicketStatus.statusPending:
        return 'Pending';
      case FilterTicketStatus.statusSolved:
        return 'Solved';
      default:
        return 'nameStatusTicketContact';
    }
  }

  String get status {
    switch (this) {
      case FilterTicketStatus.statusDefault:
        return '';
      case FilterTicketStatus.statusNew:
        return 'new';
      case FilterTicketStatus.statusOpen:
        return 'open';
      case FilterTicketStatus.statusPending:
        return 'pending';
      case FilterTicketStatus.statusSolved:
        return 'solved';
      default:
        return '';
    }
  }
}

enum TicketsFilter {
  yourUnresolved,
  unresolvedDepartment,
  unassigned,
  pending,
  processed,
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
  //--ticket--//
  final StateStatus status;
  final String message;
  final ListTicket tickets;
  final List<dynamic> dataTotal;
//--- ticket contact---//
  final FilterTimeTicketContact filterTimeTicketContact;
  final TicketsFilter filter;
  final Datas1 contacts;
  final FilterTicketStatus filterTicketStatus;
  const TicketsState(
      {this.status = StateStatus.init,
      this.dataTotal = const [],
      this.filterTimeTicketContact = FilterTimeTicketContact.home,
      this.contacts = const Datas1.emprty(),
      this.filter = TicketsFilter.yourUnresolved,
      this.message = '',
      this.filterTicketStatus = FilterTicketStatus.statusDefault,
      this.tickets = const ListTicket.empty()});

  TicketsState copyWith(
      {StateStatus? status,
      TicketsFilter? filter,
      List<dynamic>? dataTotal,
      String? message,
      FilterTimeTicketContact? filterTimeTicketContact,
      ListTicket? tickets,
      Datas1? contacts,
      FilterTicketStatus? filterTicketStatus}) {
    return TicketsState(
      filterTimeTicketContact:
          filterTimeTicketContact ?? this.filterTimeTicketContact,
      status: status ?? this.status,
      contacts: contacts ?? this.contacts,
      filter: filter ?? this.filter,
      filterTicketStatus: filterTicketStatus ?? this.filterTicketStatus,
      message: message ?? this.message,
      dataTotal: dataTotal ?? this.dataTotal,
      tickets: tickets ?? this.tickets,
    );
  }
}
