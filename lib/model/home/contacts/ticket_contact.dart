import 'package:equatable/equatable.dart';

import '../ticket/ticket/ticket_model.dart';
import '../ticket/ticket/tickets.dart';

class Datas1 extends Equatable {
  final List<Datas2> data;
  final int total;
  final int to;
  List<Datas2> get dataLinks => data;
  Datas1({required this.data, this.to = 0, this.total = 0});

  const Datas1.empty({this.data = const [], this.to = 0, this.total = 0});

  factory Datas1.fromJson(Map<String, dynamic> json) {
    return Datas1(
        data: json['data'] != null || json['data'] is! List<dynamic> ? (json['data'] as List).map((e) => Datas2.fromJson(e)).toList() : const [],
        to: json['to'] ?? json['total'],
        total: json['total']);
  }

  @override
  String toString() => 'Datas1(data: $data, total: $total, to: $to)';

  @override
  // TODO: implement props
  List<Object?> get props => [data, total, to];

  Datas1 copyWith({
    List<Datas2>? data,
    int? total,
    int? to,
  }) {
    return Datas1(
      data: data ?? this.data,
      total: total ?? this.total,
      to: to ?? this.to,
    );
  }
}

class GetTicketCreator {
  final int id;
  final String fullname;

  GetTicketCreator({required this.id, required this.fullname});

  const GetTicketCreator.empty({
    this.id = -1,
    this.fullname = "Unknow",
  });

  factory GetTicketCreator.fromJson(Map<String, dynamic> json) {
    return GetTicketCreator(
      id: json['id'] ?? 0,
      fullname: json['fullname'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    return data;
  }
}

class GetTicketAssignContact {
  final int id;
  final String fullname;

  const GetTicketAssignContact.empty({this.id = -1, this.fullname = ''});

  GetTicketAssignContact({required this.id, required this.fullname});

  factory GetTicketAssignContact.fromJson(Map<String, dynamic> json) {
    return GetTicketAssignContact(id: json['id'], fullname: json['fullname']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    return data;
  }
}

class Datas2 extends Equatable {
  final int id;
  final dynamic ticketId;
  final String title;
  final int priority;
  final String status;
  final int assignAgent;
  final String channel;
  final String type;
  final int datecreate;
  final int dateupdate;
  final int requester;
  final int isDeleted;
  final List<String> types;
  final String categoryString;
  final RequesterInfo requesterInfo;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      super == other &&
          other is Datas2 &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          ticketId == other.ticketId &&
          title == other.title &&
          priority == other.priority &&
          status == other.status &&
          assignAgent == other.assignAgent &&
          channel == other.channel &&
          type == other.type &&
          datecreate == other.datecreate &&
          dateupdate == other.dateupdate &&
          requester == other.requester &&
          isDeleted == other.isDeleted &&
          requesterInfo == other.requesterInfo &&
          getTicketsDetail == other.getTicketsDetail &&
          getTicketAssigncontact == other.getTicketAssigncontact &&
          getTicketCreator == other.getTicketCreator;

  @override
  int get hashCode =>
      super.hashCode ^
      id.hashCode ^
      ticketId.hashCode ^
      title.hashCode ^
      priority.hashCode ^
      status.hashCode ^
      assignAgent.hashCode ^
      channel.hashCode ^
      type.hashCode ^
      datecreate.hashCode ^
      dateupdate.hashCode ^
      requester.hashCode ^
      isDeleted.hashCode ^
      requesterInfo.hashCode ^
      getTicketsDetail.hashCode ^
      getTicketAssigncontact.hashCode ^
      getTicketCreator.hashCode;
  final List<GetTicketsDetail> getTicketsDetail;
  final GetTicketAssignContact getTicketAssigncontact;
  final GetTicketCreator getTicketCreator;

  Datas2(
      {this.id = 0,
      this.getTicketsDetail = const [],
      this.types = const [],
      this.getTicketAssigncontact = const GetTicketAssignContact.empty(),
      this.requesterInfo = const RequesterInfo.empty(),
      this.getTicketCreator = const GetTicketCreator.empty(),
      this.ticketId,
      this.isDeleted = 0,
      this.categoryString = "",
      this.title = "",
      this.priority = -1,
      this.status = "",
      this.assignAgent = -1,
      this.channel = "",
      this.type = "",
      this.datecreate = -1,
      this.dateupdate = -1,
      this.requester = -1});

  const Datas2.empty(
      {this.id = 0,
      this.types = const [],
      this.getTicketsDetail = const [],
      this.getTicketAssigncontact = const GetTicketAssignContact.empty(),
      this.requesterInfo = const RequesterInfo.empty(),
      this.getTicketCreator = const GetTicketCreator.empty(),
      this.ticketId,
      this.isDeleted = 0,
      this.title = "",
      this.priority = -1,
      this.status = "",
      this.assignAgent = -1,
      this.channel = "",
      this.categoryString = "",
      this.type = "",
      this.datecreate = -1,
      this.dateupdate = -1,
      this.requester = -1});

  factory Datas2.fromJson(Map<String, dynamic> json) {
    String idTicket = json['ticket_id'] != null || json['ticket_id'] != '' ? json['ticket_id'].toString().replaceAll('#', '') : '';
    return Datas2(
        id: json['id'] ?? 0,
        types: json['typeList'] != null ? (json['typeList'] as List).map((e) => e.toString()).toList() : const [],
        categoryString: json['category_string'] ?? '',
        ticketId: json['ticket_id'] is int ? json['ticket_id'] : int.parse(idTicket),
        isDeleted: json['is_delete'] ?? 0,
        title: json['title'] ?? "",
        priority: json['priority'] ?? 0,
        requesterInfo:
            json['requester_info'] == null || json['requester_info'] == [] ? RequesterInfo.empty() : RequesterInfo.fromJson(json['requester_info']),
        status: json['status'] ?? "",
        assignAgent: json['assign_agent'] ?? 0,
        channel: json['channel'] ?? "",
        type: json['type'] ?? "",
        datecreate: json['datecreate'] ?? 0,
        dateupdate: json['dateupdate'] ?? 0,
        requester: json['requester'] ?? 0,
        getTicketCreator: json['get_ticket_creator'] != null ? GetTicketCreator.fromJson(json['get_ticket_creator']) : const GetTicketCreator.empty(),
        getTicketAssigncontact:
            json['get_ticket_assign'] != null ? GetTicketAssignContact.fromJson(json['get_ticket_assign']) : const GetTicketAssignContact.empty(),
        getTicketsDetail:
            json['get_tickets_detail'] != null ? (json['get_tickets_detail'] as List).map((e) => GetTicketsDetail.fromJson(e)).toList() : []);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['ticket_id'] = ticketId;
    data['title'] = title;
    data['priority'] = priority;
    data['status'] = status;
    data['assign_agent'] = assignAgent;
    data['channel'] = channel;
    data['type'] = type;
    if (getTicketCreator != null) {
      data['get_ticket_assign'] = getTicketCreator.toJson();
    }
    if (getTicketAssigncontact != null) {
      data['get_ticket_assign'] = getTicketAssigncontact.toJson();
    }
    data['datecreate'] = datecreate;
    data['dateupdate'] = dateupdate;
    data['requester'] = requester;
    if (getTicketsDetail != null) {
      data['get_tickets_detail'] = getTicketsDetail.map((v) => v.toJson()).toList();
    }
    return data;
  }

  @override
  String toString() {
    return 'Data(id: $id, ticketId: $ticketId, title: $title, priority: $priority, status: $status, assignAgent: $assignAgent, channel: $channel, type: $type, datecreate: $datecreate, dateupdate: $dateupdate, requester: $requester, getTicketsDetail: $getTicketsDetail)';
  }

  static Datas2 convertTicketToData(Tickets ticket) {
    String id = ticket.ticketId.toString().replaceAll('#', '');
    Datas2 data = Datas2(
        title: ticket.title,
        priority: ticket.priority,
        dateupdate: ticket.dateupdate,
        datecreate: ticket.datecreate,
        channel: ticket.channel,
        assignAgent: ticket.assignAgent,
        id: ticket.id,
        requesterInfo: ticket.requesterInfo,
        ticketId: int.parse(id),
        status: ticket.status);
    return data;
  }

  static Tickets convertDataToTicket(Datas2 ticket) {
    String id = ticket.ticketId.toString().replaceAll('#', '');
    var gg = GetTicketsAssign(fullname: ticket.getTicketAssigncontact.fullname);
    Tickets data = Tickets(
        title: ticket.title,
        priority: ticket.priority,
        dateupdate: ticket.dateupdate,
        datecreate: ticket.datecreate,
        channel: ticket.channel,
        getTicketsAssign: gg,
        assignAgent: ticket.assignAgent,
        id: ticket.id,
        requesterInfo: ticket.requesterInfo,
        ticketId: id,
        status: ticket.status);
    return data;
  }

  @override
  // TODO: implement props
  List<Object?> get props => [
        id,
        getTicketsDetail,
        getTicketAssigncontact,
        requesterInfo,
        getTicketCreator,
        ticketId,
        isDeleted,
        title,
        priority,
        status,
        assignAgent,
        channel,
        type,
        datecreate,
        dateupdate,
        requester
      ];
}

class GetTicketsContent {
  int? ticketId;
  Null content;

  GetTicketsContent({this.ticketId, this.content});

  GetTicketsContent.fromJson(Map<String, dynamic> json) {
    ticketId = json['ticket_id'];
    content = json['content'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ticket_id'] = this.ticketId;
    data['content'] = this.content;
    return data;
  }
}

class GetTicketsDetail {
  int id;
  int ticketId;
  String title;
  String content;
  String contentSystem;
  String type;
  int datecreate;
  String createby;

  GetTicketsDetail(
      {required this.id,
      required this.ticketId,
      required this.title,
      required this.content,
      required this.contentSystem,
      required this.type,
      required this.datecreate,
      required this.createby});

  GetTicketsDetail.empty(
      {this.id = 0,
      this.ticketId = 0,
      this.title = "",
      this.content = "",
      this.contentSystem = "",
      this.type = "",
      this.datecreate = 0,
      this.createby = ""});

  factory GetTicketsDetail.fromJson(Map<String, dynamic> json) {
    return GetTicketsDetail(
        id: json['id'] ?? -1,
        ticketId: json['ticket_id'] ?? -1,
        title: json['title'] ?? "",
        content: json['content'] ?? "",
        contentSystem: json['content_system'] ?? "",
        type: json['type'] ?? "",
        datecreate: json['datecreate'] ?? 0,
        createby: json['createby'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_id'] = this.ticketId;
    data['title'] = this.title;
    data['content'] = this.content;
    data['content_system'] = this.contentSystem;
    data['type'] = this.type;
    data['datecreate'] = this.datecreate;
    data['createby'] = this.createby;
    return data;
  }

  GetTicketsDetail copyWith({
    int? id,
    int? ticketId,
    String? title,
    String? content,
    String? contentSystem,
    String? type,
    int? datecreate,
    String? createby,
  }) {
    return GetTicketsDetail(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      title: title ?? this.title,
      content: content ?? this.content,
      contentSystem: contentSystem ?? this.contentSystem,
      type: type ?? this.type,
      datecreate: datecreate ?? this.datecreate,
      createby: createby ?? this.createby,
    );
  }
}

class GetTicketPriority {
  int? id;
  String? name;
  String? nameEn;
  String? color;
  int? sort;

  GetTicketPriority({this.id, this.name, this.nameEn, this.color, this.sort});

  GetTicketPriority.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    nameEn = json['name_en'];
    color = json['color'];
    sort = json['sort'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['name_en'] = this.nameEn;
    data['color'] = this.color;
    data['sort'] = this.sort;
    return data;
  }
}
