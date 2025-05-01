class DataEvent {
  final List<EventTicket> eventTicket;
  final TotalEvent totalEvent;
  DataEvent(
      {this.eventTicket = const [],
      this.totalEvent = const TotalEvent.empty()});
  const DataEvent.empty(
      {this.eventTicket = const [],
      this.totalEvent = const TotalEvent.empty()});
  factory DataEvent.fromJson(Map<String, dynamic> json) {
    return DataEvent(
        eventTicket: (json['events'] as List)
            .map((e) => EventTicket.fromJson(e))
            .toList(),
        totalEvent: TotalEvent.fromJson(json['total']));
  }
}

class TotalEvent {
  final String total;
  final String totalOpen;
  final String totalClose;
  const TotalEvent.empty(
      {this.total = '0', this.totalOpen = '0', this.totalClose = '0'});
  TotalEvent({this.total = '0', this.totalOpen = '0', this.totalClose = '0'});
  factory TotalEvent.fromJson(Map<String, dynamic> json) {
    return TotalEvent(
      total: json['total'] ?? "",
      totalOpen: json['total_publish'] ?? "",
      totalClose: json['total_disabled'] ?? "",
    );
  }
}

class EventTicket {
  final int id;
  final int ticketId;
  final int isNotiIpcc;
  final int groupid;
  final int eventAssignAgent;
  final int eventAssignTeam;

  final int actCreateTicket;
  final String eventTitle;
  final String eventName;
  final String eventSourceId;
  final String eventStatus;
  final String remindTime;
  final String remindType;
  final String eventType;
  final String eventLocation;
  final String daysNotiBeforeType;
  final String note;
  final String createdAt;
  final String createdBy;
  final String updatedAt;
  EventTicket({
    this.id = -1,
    this.actCreateTicket = -1,
    this.eventTitle = '',
    this.eventName = '',
    this.eventSourceId = '',
    this.ticketId = -1,
    this.eventAssignAgent = -1,
    this.eventAssignTeam = -1,
    this.eventStatus = '',
    this.remindTime = '',
    this.remindType = '',
    this.eventType = '',
    this.eventLocation = '',
    this.daysNotiBeforeType = '',
    this.isNotiIpcc = -1,
    this.note = '',
    this.createdAt = '',
    this.createdBy = '',
    this.updatedAt = '',
    this.groupid = -1,
  });

  const EventTicket.empty({
    this.id = -1,
    this.actCreateTicket = -1,
    this.eventTitle = '',
    this.eventName = '',
    this.eventSourceId = '',
    this.ticketId = -1,
    this.eventAssignAgent = -1,
    this.eventAssignTeam = -1,
    this.eventStatus = '',
    this.remindTime = '',
    this.remindType = '',
    this.eventType = '',
    this.eventLocation = '',
    this.daysNotiBeforeType = '',
    this.isNotiIpcc = -1,
    this.note = '',
    this.createdAt = '',
    this.createdBy = '',
    this.updatedAt = '',
    this.groupid = -1,
  });

  factory EventTicket.fromJson(Map<String, dynamic> json) => EventTicket(
        id: json["id"] ?? -1,
        actCreateTicket: json["act_create_ticket"] ?? -1,
        eventTitle: json["event_title"] ?? "",
        eventName: json["etype_name"] ?? "",
        eventSourceId: json["event_source_id"] ?? "",
        ticketId: json["ticket_id"] ?? -1,
        eventAssignAgent: json["event_assign_agent"] ?? -1,
        eventAssignTeam: json["event_assign_team"] ?? -1,
        eventStatus: json["event_status"] ?? "",
        remindTime: json["remind_time"] ?? "",
        remindType: json["remind_type"] ?? "",
        eventType: json["event_type"] ?? "",
        eventLocation: json["event_location"] ?? "",
        daysNotiBeforeType: json["days_noti_before_type"] ?? "",
        isNotiIpcc: json["is_noti_ipcc"] ?? -1,
        note: json["note"] ?? "",
        createdAt: json["created_at"] ?? "",
        createdBy: json["created_by"] ?? "",
        updatedAt: json["updated_at"] ?? "",
        groupid: json["groupid"] ?? -1,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "act_create_ticket": actCreateTicket,
        "event_title": eventTitle,
        "event_source": eventName,
        "event_source_id": eventSourceId,
        "ticket_id": ticketId,
        "event_assign_agent": eventAssignAgent,
        "event_assign_team": eventAssignTeam,
        "event_status": eventStatus,
        "remind_time": remindTime,
        "remind_type": remindType,
        "event_type": eventType,
        "event_location": eventLocation,
        "days_noti_before_type": daysNotiBeforeType,
        "is_noti_ipcc": isNotiIpcc,
        "note": note,
        "created_at": createdAt,
        "created_by": createdBy,
        "updated_at": updatedAt,
        "groupid": groupid,
      };

  @override
  String toString() {
    return 'EventTicket(id: $id, ticketId: $ticketId, isNotiIpcc: $isNotiIpcc, groupid: $groupid, eventAssignAgent: $eventAssignAgent, eventAssignTeam: $eventAssignTeam, actCreateTicket: $actCreateTicket, eventTitle: $eventTitle, eventName: $eventName, eventSourceId: $eventSourceId, eventStatus: $eventStatus, remindTime: $remindTime, remindType: $remindType, eventType: $eventType, eventLocation: $eventLocation, daysNotiBeforeType: $daysNotiBeforeType, note: $note, createdAt: $createdAt, createdBy: $createdBy, updatedAt: $updatedAt)';
  }
}
