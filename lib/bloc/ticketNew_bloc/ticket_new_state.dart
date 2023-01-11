part of 'ticket_new_cubit.dart';

enum StateStatus { init, loading, success, failure }

class TicketNewState {
  final StateStatus state;
  final String message;
  final String request;
  final List<dynamic> categorys;
  final String category;
  final String phone;
  final Contacts contacts;
  final String dbPriority;
  final String idPriority;
  final String tag;
  final String label;
  final String idCategory;
  final String idLabel;
  final String idTag;
  final int idAgent;
  final List<dynamic> labels;
  final List<dynamic> departments;
  final List<dynamic> agents;
  final String department;

  TicketNewState(
      {this.state = StateStatus.init,
      this.contacts = const Contacts.empty(),
      this.labels = const [],
      this.departments = const [],
      this.phone = "",
      this.request = "Requester",
      this.dbPriority = "",
      this.tag = "",
      this.idPriority = '',
      this.idCategory = '',
      this.idLabel = '',
      this.idTag = '385',
      this.department = "",
      this.idAgent = -1,
      this.label = "",
      this.category = "",
      this.categorys = const [],
      this.agents = const [],
      this.message = ''});

  TicketNewState copyWith(
      {StateStatus? state,
      Contacts? contacts,
      String? mess,
      String? dbPriority,
      String? dbPriorityNumber,
      String? department,
      String? label,
      List<dynamic>? labels,
      String? tag,
      int? idAgent,
      String? idCategory,
      String? idTag,
      String? idLabel,
      String? category,
      String? request,
      String? phone,
      List<dynamic>? departments,
      List<dynamic>? agents,
      List<dynamic>? categorys}) {
    return TicketNewState(
        state: state ?? this.state,
        idCategory: idCategory ?? this.idCategory,
        idLabel: idLabel ?? this.idLabel,
        idTag: idTag ?? this.idTag,
        dbPriority: dbPriority ?? this.dbPriority,
        categorys: categorys ?? this.categorys,
        category: category ?? this.category,
        request: request ?? this.request,
        idAgent: idAgent ?? this.idAgent,
        idPriority: dbPriorityNumber ?? this.idPriority,
        departments: departments ?? this.departments,
        label: label ?? this.label,
        labels: labels ?? this.labels,
        department: department ?? this.department,
        agents: agents ?? this.agents,
        tag: tag ?? this.tag,
        contacts: contacts ?? this.contacts,
        phone: phone ?? this.phone,
        message: message);
  }
}
