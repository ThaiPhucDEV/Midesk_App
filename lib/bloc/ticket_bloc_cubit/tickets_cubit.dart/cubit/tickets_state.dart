part of 'tickets_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  failure,
  handleByStatusCode,
  noInternet,
  failureToken,
  searchLoading,
  onChooseAgent,
  mergeSucces,
  deleteSucces,
  mergeFailed,
  notifiSocket,
  onRemoveAgent,
  createTicketOff,
  closeDialogPinEmpty,
}

enum FilterTimeTicketContact {
  home,
  week,
  month,
  year;

  String get time {
    switch (this) {
      case FilterTimeTicketContact.home:
        return '';
      case FilterTimeTicketContact.week:
        return 'last_week'; //last_week
      case FilterTimeTicketContact.month:
        return 'last_month'; //last_month
      case FilterTimeTicketContact.year:
        return 'last_year'; //last_year
      default:
        return '';
    }
  }

  String get nameTimeTicketContact {
    switch (this) {
      case FilterTimeTicketContact.home:
        return 'Filter by time';
      case FilterTimeTicketContact.week:
        return 'Last week';
      case FilterTimeTicketContact.month:
        return 'Last month';
      case FilterTimeTicketContact.year:
        return 'Last year';
      default:
        return 'Lỗi filter!';
    }
  }
}

class TicketFilterAdvanced extends TicketsState {
  List<Ticketdetail> ticket;

  TicketFilterAdvanced(this.ticket);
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
        return 'Filter by ticket status';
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
  ticketSolved,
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
        return 'Unassigned tickets';

      case TicketsFilter.pending:
        return 'Pending tickets';

      case TicketsFilter.ticketSolved:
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

class SearchState {}

class SelectAgent extends SearchState {}

class InitState extends SearchState {}

class AgentSearchByName extends SearchState {
  List<dynamic> searchedAgents;

  AgentSearchByName(this.searchedAgents);
}

class LoadingState extends SearchState {}

class TicketsState extends Equatable {
  //--ticket--//
  final StateStatus status;
  bool addButtonCall = false;
  bool showPin = false;
  bool hideTime = false;
  final String message;
  final List<Tickets> tickets;
  final List<DataChannel> channels;
  final List<dynamic> agents;
  final String agent;
  final int idDepartment;
  int? idAgent;
  List<DataContacts> searchedAgents = [];
  final List<dynamic> dataTotal;
  final String? department;
  List<dynamic> departments;
  int? selectedDepartment;
  int isCount = 0;
  bool isHideBottom;
  bool isPin = false;
  Tickets isPinTicket;
//--- ticket contact---//
  final FilterTimeTicketContact filterTimeTicketContact;
  TicketsFilter filter;
  final Datas1 contacts;
  final FilterTicketStatus filterTicketStatus;
  final int idcontact;
  int page = 1;
  bool canLoadmore;
  //load data first
  bool firstYour = false;
  bool firstUnSTeam = false;
  bool firstPenTeam = false;
  bool firstFl = false;
  bool firstCreated = false;
  bool firstSolved = false;
  bool firstClosed = false;
  bool firstDeleted = false;
  bool firstUnassignTeam = false;
  //merge list
  List<Tickets> ticketMerges;
  bool lengthMerge;
  List<Datas2> listMerges;
  List<Datas2> mergesSelected;
  Datas2 itemSelected;
  // ticket pined local
  List<Tickets> ticketPins;
  TicketsState(
      {this.status = StateStatus.init,
      this.dataTotal = const [],
      this.listMerges = const [],
      this.ticketPins = const [],
      this.mergesSelected = const [],
      this.ticketMerges = const [],
      this.lengthMerge = false,
      this.itemSelected = const Datas2.empty(),
      this.searchedAgents = const [],
      this.channels = const [],
      this.department,
      this.addButtonCall = false,
      this.canLoadmore = false,
      this.showPin = false,
      this.isHideBottom = true,
      this.hideTime = false,
      this.isPin = false,
      this.firstPenTeam = false,
      this.firstFl = false,
      this.firstUnSTeam = false,
      this.firstYour = false,
      this.firstSolved = false,
      this.firstClosed = false,
      this.firstDeleted = false,
      this.firstUnassignTeam = false,
      this.firstCreated = false,
      this.isCount = 0,
      this.departments = const [],
      this.idDepartment = -1,
      this.idcontact = -1,
      this.selectedDepartment = -1,
      this.isPinTicket = const Tickets.empty(),
      this.idAgent = -1,
      this.page = 1,
      this.agent = "Agent",
      this.agents = const [],
      this.filterTimeTicketContact = FilterTimeTicketContact.home,
      this.contacts = const Datas1.empty(),
      this.filter = TicketsFilter.yourUnresolved,
      this.message = '',
      this.filterTicketStatus = FilterTicketStatus.statusDefault,
      this.tickets = const []});

  @override
  List<Object?> get props => [
        addButtonCall,
        ticketPins,
        status,
        dataTotal,
        listMerges,
        mergesSelected,
        ticketMerges,
        lengthMerge,
        itemSelected,
        searchedAgents,
        channels,
        department,
        canLoadmore,
        showPin,
        isHideBottom,
        hideTime,
        isPin,
        firstPenTeam,
        firstFl,
        firstUnSTeam,
        firstYour,
        firstSolved,
        firstClosed,
        firstDeleted,
        firstUnassignTeam,
        firstCreated,
        isCount,
        departments,
        idDepartment,
        idcontact,
        selectedDepartment,
        isPinTicket,
        idAgent,
        page,
        agent,
        agents,
        filterTimeTicketContact,
        contacts,
        filter,
        message,
        filterTicketStatus,
        tickets,
      ];
  TicketsState copyWith(
      {StateStatus? status,
      List<DataContacts>? searchedAgents,
      TicketsFilter? filter,
      List<dynamic>? dataTotal,
      String? department,
      List<dynamic>? departments,
      List<DataChannel>? channels,
      List<Tickets>? ticketMerges,
      List<Tickets>? ticketPins,
      bool? addButtonCall,
      bool? lengthMerge,
      String? agent,
      int? idAgent,
      Datas2? itemSelected,
      bool? hideTime,
      bool? firstFl,
      bool? isHideBottom,
      bool? firstPenTeam,
      bool? canLoadmore,
      bool? firstUnSTeam,
      bool? firstSolved,
      bool? firstClosed,
      bool? firstDeleted,
      bool? firstYour,
      bool? firstUnassignTeam,
      bool? isPin,
      bool? showPin,
      bool? firstCreated,
      int? page,
      int? idcontact,
      Tickets? isPinTicket,
      int? selectedDepartment,
      int? idDepartment,
      List<dynamic>? agents,
      String? message,
      int? isCount,
      FilterTimeTicketContact? filterTimeTicketContact,
      List<Tickets>? tickets,
      List<Datas2>? listMerges,
      List<Datas2>? mergesSelected,
      Datas1? contacts,
      FilterTicketStatus? filterTicketStatus}) {
    return TicketsState(
        addButtonCall: addButtonCall ?? this.addButtonCall,
        filterTimeTicketContact: filterTimeTicketContact ?? this.filterTimeTicketContact,
        firstFl: firstFl ?? this.firstFl,
        ticketPins: ticketPins ?? this.ticketPins,
        firstYour: firstYour ?? this.firstYour,
        channels: channels ?? this.channels,
        itemSelected: itemSelected ?? this.itemSelected,
        listMerges: listMerges ?? this.listMerges,
        mergesSelected: mergesSelected ?? this.mergesSelected,
        firstUnassignTeam: firstUnassignTeam ?? this.firstUnassignTeam,
        status: status ?? this.status,
        lengthMerge: lengthMerge ?? this.lengthMerge,
        firstSolved: firstSolved ?? this.firstSolved,
        firstDeleted: firstDeleted ?? this.firstDeleted,
        firstClosed: firstClosed ?? this.firstClosed,
        isHideBottom: isHideBottom ?? this.isHideBottom,
        hideTime: hideTime ?? this.hideTime,
        idcontact: idcontact ?? this.idcontact,
        ticketMerges: ticketMerges ?? this.ticketMerges,
        firstCreated: firstCreated ?? this.firstCreated,
        firstUnSTeam: firstUnSTeam ?? this.firstUnSTeam,
        page: page ?? this.page,
        idAgent: idAgent ?? this.idAgent,
        firstPenTeam: firstPenTeam ?? this.firstPenTeam,
        showPin: showPin ?? this.showPin,
        departments: departments ?? this.departments,
        canLoadmore: canLoadmore ?? this.canLoadmore,
        isPinTicket: isPinTicket ?? this.isPinTicket,
        contacts: contacts ?? this.contacts,
        isCount: isCount ?? this.isCount,
        agent: agent ?? this.agent,
        selectedDepartment: selectedDepartment ?? this.selectedDepartment,
        idDepartment: idDepartment ?? this.idDepartment,
        agents: agents ?? this.agents,
        filter: filter ?? this.filter,
        department: department ?? this.department,
        filterTicketStatus: filterTicketStatus ?? this.filterTicketStatus,
        message: message ?? this.message,
        dataTotal: dataTotal ?? this.dataTotal,
        isPin: isPin ?? this.isPin,
        tickets: tickets ?? this.tickets,
        searchedAgents: searchedAgents ?? this.searchedAgents);
  }

  @override
  String toString() {
    return 'TicketsState{ticketPins :$ticketPins status: $status, showPin: $showPin, hideTime: $hideTime, message: $message, tickets: $tickets, channels: $channels, agents: $agents, agent: $agent, idDepartment: $idDepartment, idAgent: $idAgent, searchedAgents: $searchedAgents, dataTotal: $dataTotal, department: $department, departments: $departments, selectedDepartment: $selectedDepartment, isCount: $isCount, isHideBottom: $isHideBottom, isPin: $isPin, isPinTicket: $isPinTicket, filterTimeTicketContact: $filterTimeTicketContact, filter: $filter, contacts: $contacts, filterTicketStatus: $filterTicketStatus, idcontact: $idcontact, page: $page, canLoadmore: $canLoadmore, firstYour: $firstYour, firstUnSTeam: $firstUnSTeam, firstPenTeam: $firstPenTeam, firstFl: $firstFl, firstCreated: $firstCreated, firstSolved: $firstSolved, firstClosed: $firstClosed, firstDeleted: $firstDeleted, firstUnassignTeam: $firstUnassignTeam, ticketMerges: $ticketMerges, lengthMerge: $lengthMerge, listMerges: $listMerges, mergesSelected: $mergesSelected, itemSelected: $itemSelected}';
  }
}
