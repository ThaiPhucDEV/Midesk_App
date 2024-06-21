import 'package:isar/isar.dart';

import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';

part 'tickets.g.dart';

class Total {
  final List<DataTotal> data;

  Total({required this.data});
  const Total.empty({this.data = const []});

  factory Total.fromJson(Map<String, dynamic> json) {
    return Total(data: json['data2'] != null ? (json['data2'] as List).map((e) => DataTotal.fromJson(e)).toList() : const []);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data.map((v) => v.toJson()).toList();
    }
    return data;
  }

  @override
  String toString() => 'Total(data: ${data})';
}

class DataTotal {
  final int myUnsolved;
  final int unsolvedTeam;
  final int ticketUnassinged;
  final int pendingTickets;
  final int ticketSolved;
  final int followTickets;
  final int createdTickets;
  final int closedTickets;
  final int deletedTickets;

  DataTotal(
      {required this.myUnsolved,
      required this.unsolvedTeam,
      required this.ticketUnassinged,
      required this.pendingTickets,
      required this.ticketSolved,
      required this.followTickets,
      required this.createdTickets,
      required this.closedTickets,
      required this.deletedTickets});
  const DataTotal.empty(
      {this.myUnsolved = -1,
      this.unsolvedTeam = -1,
      this.ticketUnassinged = -1,
      this.pendingTickets = -1,
      this.ticketSolved = -1,
      this.followTickets = -1,
      this.createdTickets = -1,
      this.closedTickets = -1,
      this.deletedTickets = -1});
  factory DataTotal.fromJson(Map<String, dynamic> json) {
    return DataTotal(
        myUnsolved: json['MyUnsolved'] ?? -1,
        unsolvedTeam: json['UnsolvedTeam'] ?? -1,
        ticketUnassinged: json['ticketUnassinged'] ?? -1,
        pendingTickets: json['PendingTickets'] ?? -1,
        ticketSolved: json['ticketSolved'] ?? -1,
        followTickets: json['FollowTickets'] ?? -1,
        createdTickets: json['CreatedTickets'] ?? -1,
        closedTickets: json['ClosedTickets'] ?? -1,
        deletedTickets: json['DeletedTickets'] ?? -1);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['MyUnsolved'] = this.myUnsolved;
    data['UnsolvedTeam'] = this.unsolvedTeam;
    data['ticketUnassinged'] = this.ticketUnassinged;
    data['PendingTickets'] = this.pendingTickets;
    data['ticketSolved'] = this.ticketSolved;
    data['FollowTickets'] = this.followTickets;
    data['CreatedTickets'] = this.createdTickets;
    data['ClosedTickets'] = this.closedTickets;
    data['DeletedTickets'] = this.deletedTickets;
    return data;
  }

  @override
  String toString() {
    return 'DataTotal(myUnsolved: $myUnsolved, unsolvedTeam: $unsolvedTeam, ticketUnassinged: $ticketUnassinged, pendingTickets: $pendingTickets, ticketSolved: $ticketSolved, followTickets: $followTickets, createdTickets: $createdTickets, closedTickets:  , deletedTickets: $deletedTickets)';
  }
}

class ListTicket {
  final List<Tickets> data;
  final int to;
  ListTicket({
    required this.data,
    required this.to,
  });

  const ListTicket.empty({this.data = const [], this.to = 0});

  ListTicket copyWith({
    int? to,
    List<Tickets>? data,
  }) {
    return ListTicket(
      to: to ?? this.to,
      data: data ?? this.data,
    );
  }

// factorytic
  factory ListTicket.fromRawJson(Map<String, dynamic> map) {
    return ListTicket(
        data: map['data'] != null ? (map['data'] as List).map((e) => Tickets.fromRawJson(e)).toList() : [],
        to: map['to'] != null ? map['to'] : 0);
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> map = Map<String, dynamic>();
    map['data'] = this.data;
    map['to'] = this.to;
    return map;
  }

  @override
  String toString() => 'ListTicket(data: $data)';
}

@embedded
class FirstNotify {
  final int id;
  final int ticketId;
  final String view;
  final bool hasView;
  FirstNotify({this.id = -1, this.ticketId = -1, this.view = '', this.hasView = false});
  const FirstNotify.empty({this.id = -1, this.ticketId = -1, this.view = '', this.hasView = false});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ticketId': ticketId,
      'view': view,
      'hasView': hasView,
    };
  }

  factory FirstNotify.fromMap(Map<String, dynamic> map) {
    return FirstNotify(
      id: map['id'] ?? 0,
      ticketId: map['ticketId'] ?? 0,
      view: map['view'] ?? 'null',
      hasView: map['HasView'] ?? false,
    );
  }
  @override
  String toString() {
    return 'FirstNotify(id: $id, ticketId: $ticketId, view: $view, hasView: $hasView)';
  }

  FirstNotify copyWith({
    int? id,
    int? ticketId,
    String? view,
    bool? hasView,
  }) {
    return FirstNotify(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      view: view ?? this.view,
      hasView: hasView ?? this.hasView,
    );
  }
}

class TicketList {
  List<Tickets> tickets;
  TicketList({this.tickets = const []});

  TicketList copyWith({List<Tickets>? tickets}) {
    return TicketList(tickets: tickets ?? this.tickets);
  }

  factory TicketList.fromJson(Map<String, dynamic> jsonData) {
    return TicketList(tickets: (jsonData['data'] as List).map((e) => Tickets.fromRawJson(e)).toList() ?? []);
  }

  @override
  String toString() => 'TicketList(tickets: $tickets)';
}

@collection
class Tickets {
  final Id id;
  final String type;
  final String ticketId;
  final String title;
  final int priority;
  final String status;
  final int assignAgent;
  final int assignTeam;
  final String channel;
  final String createby;
  final int isDeleteDate;
  final int datecreate;
  final int dateupdate;
  final int isDeleted;
  final RequesterInfo requesterInfo;
  final GetTicketsAssign getTicketsAssign;
  final GetTicketsComment getTicketsComment;
  final GetTicketContact getTicketContact;
  final FirstNotify firstNotify;
  final List<String> types;
  final String stringCategory;
  Tickets(
      {this.id = -1,
      this.type = '',
      this.ticketId = '',
      this.title = '',
      this.firstNotify = const FirstNotify.empty(),
      this.priority = -1,
      this.stringCategory = '',
      this.status = '',
      this.assignAgent = -1,
      this.assignTeam = -1,
      this.createby = '',
      this.isDeleteDate = -1,
      this.channel = '',
      this.datecreate = 0,
      this.requesterInfo = const RequesterInfo.empty(),
      this.dateupdate = -1,
      this.types = const [],
      this.isDeleted = -1,
      this.getTicketsAssign = const GetTicketsAssign.empty(),
      this.getTicketsComment = const GetTicketsComment.empty(),
      this.getTicketContact = const GetTicketContact.empty()});
  const Tickets.empty(
      {this.id = 1,
      this.type = '',
      this.stringCategory = '',
      this.createby = '',
      this.isDeleteDate = -1,
      this.isDeleted = 0,
      this.ticketId = '',
      this.types = const [],
      this.title = '',
      this.priority = 0,
      this.status = '',
      this.assignAgent = 0,
      this.assignTeam = 0,
      this.channel = '',
      this.firstNotify = const FirstNotify.empty(),
      this.datecreate = 0,
      this.dateupdate = 0,
      this.getTicketsAssign = const GetTicketsAssign.empty(),
      this.requesterInfo = const RequesterInfo.empty(),
      this.getTicketsComment = const GetTicketsComment.empty(),
      this.getTicketContact = const GetTicketContact.empty()});

  factory Tickets.fromRawJson(Map<String, dynamic> json) {
    return Tickets(
        firstNotify: json['first_notify'] != null ? FirstNotify.fromMap(json['first_notify']) : const FirstNotify.empty(),
        id: json['id'] ?? 0,
        isDeleted: json['is_delete'] ?? 0,
        ticketId: json['ticket_id'] ?? "",
        types: json['typeList'] != null ? (json['typeList'] as List).map((e) => e.toString()).toList() : const [],
        type: json['type'] ?? "",
        title: json['title'] ?? "",
        stringCategory: json['category_string'] ?? "",
        isDeleteDate: json['is_delete_date'] ?? -1,
        createby: json['createby'] ?? "",
        requesterInfo: (json['requester_info'] != null && json['requester_info'] != '')
            ? RequesterInfo.fromJson(json['requester_info'])
            : const RequesterInfo.empty(),
        priority: json['priority'] ?? 0,
        status: json['status'] ?? "",
        assignAgent: json['assign_agent'] ?? 0,
        assignTeam: json['assign_team'] ?? 0,
        channel: json['channel'] ?? "",
        datecreate: json['datecreate'] ?? 0,
        dateupdate: json['dateupdate'] ?? 0,
        getTicketsAssign: (json['get_ticket_assign'] != null)
            ? GetTicketsAssign.fromJson(json['get_ticket_assign'])
            : const GetTicketsAssign.empty(),
        getTicketsComment: (json['get_tickets_comment']) != null
            ? GetTicketsComment.fromJson(json['get_tickets_comment'])
            : const GetTicketsComment.empty(),
        getTicketContact: (json['get_ticket_contact']) != null
            ? GetTicketContact.fromJson(json['get_ticket_contact'])
            : const GetTicketContact.empty());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_id'] = this.ticketId;
    data['category_string'] = this.stringCategory;
    data['title'] = this.title;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['assign_agent'] = this.assignAgent;
    data['assign_team'] = this.assignTeam;
    data['createby'] = this.createby;
    data['channel'] = this.channel;
    data['type'] = this.type;
    data['typeList'] = this.types;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;
    data['is_delete_date'] = this.isDeleteDate;
    if (this.requesterInfo != null) {
      data['requester_info'] = this.requesterInfo!.toJson();
    }
    if (this.firstNotify != null) {
      data['first_notify'] = this.firstNotify!.toMap();
    }
    if (this.getTicketsComment != null) {
      data['get_tickets_comment'] = this.getTicketsComment!.toJson();
    }
    if (this.getTicketsAssign != null) {
      data['get_ticket_assign'] = this.getTicketsAssign!.toJson();
    }
    return data;
  }

  Tickets copyWith(
      {Id? id,
      int? isDeleteDate,
      String? type,
      String? ticketId,
      String? title,
      int? priority,
      String? status,
      List<String>? types,
      String? createby,
      int? assignAgent,
      int? assignTeam,
      String? stringCategory,
      String? channel,
      int? datecreate,
      int? dateupdate,
      int? isDeleted,
      RequesterInfo? requesterInfo,
      GetTicketsAssign? getTicketsAssign,
      GetTicketsComment? getTicketsComment,
      GetTicketContact? getTicketContact,
      FirstNotify? first}) {
    return Tickets(
      stringCategory: stringCategory ?? this.stringCategory,
      id: id ?? this.id,
      firstNotify: first ?? this.firstNotify,
      type: type ?? this.type,
      ticketId: ticketId ?? this.ticketId,
      types: types ?? this.types,
      createby: createby ?? this.createby,
      isDeleteDate: isDeleteDate ?? this.isDeleteDate,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignAgent: assignAgent ?? this.assignAgent,
      assignTeam: assignTeam ?? this.assignTeam,
      channel: channel ?? this.channel,
      datecreate: datecreate ?? this.datecreate,
      dateupdate: dateupdate ?? this.dateupdate,
      isDeleted: isDeleted ?? this.isDeleted,
      requesterInfo: requesterInfo ?? this.requesterInfo,
      getTicketsAssign: getTicketsAssign ?? this.getTicketsAssign,
      getTicketsComment: getTicketsComment ?? this.getTicketsComment,
      getTicketContact: getTicketContact ?? this.getTicketContact,
    );
  }

  @override
  String toString() {
    return 'Tickets{id: $id, stringCategory: $stringCategory, type: $type, ticketId: $ticketId, title: $title, priority: $priority, status: $status, assignAgent: $assignAgent, assignTeam: $assignTeam, channel: $channel, createby: $createby, isDeleteDate: $isDeleteDate, datecreate: $datecreate, dateupdate: $dateupdate, isDeleted: $isDeleted, requesterInfo: $requesterInfo, getTicketsAssign: $getTicketsAssign, getTicketsComment: $getTicketsComment, getTicketContact: $getTicketContact, firstNotify: $firstNotify, types: $types}';
  }
}

@embedded
class RequesterInfo {
  final String fullname;
  final String phone;
  final String email;

  RequesterInfo({this.fullname = '', this.phone = '', this.email = ''});
  const RequesterInfo.empty({this.fullname = "Unknow", this.phone = "", this.email = ''});
  factory RequesterInfo.fromJson(Map<String, dynamic> json) {
    return RequesterInfo(fullname: json['fullname'] ?? "Unknow", phone: json['phone'] ?? "", email: json['email'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    data['email'] = this.email;
    return data;
  }

  RequesterInfo copyWith({
    String? fullname,
    String? phone,
    String? email,
  }) {
    return RequesterInfo(
      fullname: fullname ?? this.fullname,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }

  @override
  String toString() => 'RequesterInfo(fullname: $fullname, phone: $phone)';
}

@embedded
class GetTicketsAssign {
  final int id;
  final String fullname;
  GetTicketsAssign({
    this.id = -1,
    this.fullname = '',
  });
  const GetTicketsAssign.empty({this.id = 0, this.fullname = "Unknow"});
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    return data;
  }

  factory GetTicketsAssign.fromJson(Map<String, dynamic> json) {
    return GetTicketsAssign(id: json['id'] ?? 0, fullname: json['fullname'] ?? "");
  }
}

@embedded
class GetTicketsComment {
  final int id;
  final int ticketId;
  final String title;
  final String content;
  final String contentSystem;
  final String type;
  final String fileSize;
  final String fileExtension;
  final String fileName;
  final String fileOriginal;
  final String fileMultiple;
  final int datecreate;
  final String createby;

  GetTicketsComment(
      {this.id = -1,
      this.ticketId = -1,
      this.title = "",
      this.content = "",
      this.contentSystem = "",
      this.type = "",
      this.fileSize = "",
      this.fileExtension = "",
      this.fileName = "",
      this.fileOriginal = "",
      this.fileMultiple = "",
      this.datecreate = -1,
      this.createby = ""});
  const GetTicketsComment.empty(
      {this.id = -1,
      this.ticketId = -1,
      this.title = "",
      this.content = "",
      this.contentSystem = "",
      this.type = "",
      this.fileSize = "",
      this.fileExtension = "",
      this.fileName = "",
      this.fileOriginal = "",
      this.fileMultiple = "",
      this.datecreate = -1,
      this.createby = ""});
  factory GetTicketsComment.fromJson(Map<String, dynamic> json) {
    return GetTicketsComment(
        id: json['id'] ?? 0,
        ticketId: json['ticket_id'] ?? 0,
        title: json['title'] ?? "",
        content: json['content'] ?? "",
        contentSystem: json['content_system'] ?? "",
        type: json['type'] ?? "",
        fileSize: json['file_size'] ?? "",
        fileExtension: json['file_extension'] ?? "",
        fileName: json['file_name'] ?? "",
        fileOriginal: json['file_original'] ?? "",
        fileMultiple: json['file_multiple'] ?? "",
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
    data['file_size'] = this.fileSize;
    data['file_extension'] = this.fileExtension;
    data['file_name'] = this.fileName;
    data['file_original'] = this.fileOriginal;
    data['file_multiple'] = this.fileMultiple;
    data['datecreate'] = this.datecreate;
    data['createby'] = this.createby;
    return data;
  }

  @override
  String toString() {
    return 'GetTicketsComment(id: $id, ticketId: $ticketId, title: $title, content: $content, contentSystem: $contentSystem, type: $type, fileSize: $fileSize, fileExtension: $fileExtension, fileName: $fileName, fileOriginal: $fileOriginal, fileMultiple: $fileMultiple, datecreate: $datecreate, createby: $createby)';
  }
}

@embedded
class GetTicketContact {
  final int id;
  final String contactId;
  final int groupid;
  final String firstname;
  final String lastname;
  final String fullname;
  final String phone;
  final String email;

  GetTicketContact(
      {this.id = -1,
      this.contactId = '',
      this.groupid = -1,
      this.firstname = '',
      this.lastname = '',
      this.fullname = '',
      this.phone = '',
      this.email = ''});
  const GetTicketContact.empty(
      {this.id = -1,
      this.contactId = "",
      this.groupid = 1,
      this.firstname = "",
      this.lastname = "",
      this.fullname = "Unknow",
      this.phone = "",
      this.email = ""});
  factory GetTicketContact.fromJson(Map<String, dynamic> json) {
    return GetTicketContact(
        id: json['id'] ?? 0,
        contactId: json['contact_id'] ?? "",
        groupid: json['groupid'] ?? 0,
        firstname: json['firstname'] ?? "",
        lastname: json['lastname'] ?? "",
        fullname: json['fullname'] ?? "",
        phone: json['phone'] ?? "",
        email: json['email'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contact_id'] = this.contactId;
    data['groupid'] = this.groupid;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    data['email'] = this.email;
    return data;
  }
}
