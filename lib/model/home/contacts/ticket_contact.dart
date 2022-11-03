class TicketsContact {
  final Datas1 data;

  TicketsContact({required this.data});

  const TicketsContact.emprty({this.data = const Datas1.emprty()});

  factory TicketsContact.fromJson(Map<String, dynamic> json) {
    return TicketsContact(
        data: json['data'] != null
            ? Datas1.fromJson(json['data'])
            : const Datas1.emprty());
  }

  // Map<String, dynamic> toJson() {
  //   final Map<String, dynamic> data = new Map<String, dynamic>();
  //   if (this.data != null) {
  //     data['data'] = this.data.map((v) => v.toJson()).toList();
  //   }
  //   return data;
  // }

  @override
  String toString() => 'TicketsContact(data: $data)';
}

class Datas1 {
  final List<Datas2> data;

  Datas1({required this.data});

  const Datas1.emprty({this.data = const []});
  factory Datas1.fromJson(Map<String, dynamic> json) {
    return Datas1(
        data: json['data'] != null
            ? (json['data'] as List).map((e) => Datas2.fromJson(e)).toList()
            : []);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GetTicketCreator {
  final int id;
  final String fullname;

  GetTicketCreator({required this.id, required this.fullname});
  const GetTicketCreator.emprty({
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
  const GetTicketAssignContact.emprty({this.id = -1, this.fullname = ''});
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

class Datas2 {
  final int id;
  final int ticketId;
  final String title;
  final int priority;
  final String status;
  final int assignAgent;
  final String channel;
  final String type;
  final int datecreate;
  final int dateupdate;
  final int requester;
  final List<GetTicketsDetail> getTicketsDetail;
  final GetTicketAssignContact getTicketAssigncontact;
  final GetTicketCreator getTicketCreator;

  Datas2(
      {required this.id,
      required this.getTicketAssigncontact,
      required this.getTicketCreator,
      required this.getTicketsDetail,
      required this.ticketId,
      required this.title,
      required this.priority,
      required this.status,
      required this.assignAgent,
      required this.channel,
      required this.type,
      required this.datecreate,
      required this.dateupdate,
      required this.requester});

  const Datas2.emprty(
      {this.id = 0,
      this.getTicketsDetail = const [],
      this.getTicketAssigncontact = const GetTicketAssignContact.emprty(),
      this.getTicketCreator = const GetTicketCreator.emprty(),
      this.ticketId = 0,
      this.title = "",
      this.priority = -1,
      this.status = "",
      this.assignAgent = -1,
      this.channel = "",
      this.type = "",
      this.datecreate = -1,
      this.dateupdate = -1,
      this.requester = -1});

  factory Datas2.fromJson(Map<String, dynamic> json) {
    return Datas2(
        id: json['id'] ?? 0,
        ticketId: json['ticket_id'] ?? 0,
        title: json['title'] ?? "",
        priority: json['priority'] ?? 0,
        status: json['status'] ?? "",
        assignAgent: json['assign_agent'] ?? 0,
        channel: json['channel'] ?? "",
        type: json['type'] ?? "",
        datecreate: json['datecreate'] ?? 0,
        dateupdate: json['dateupdate'] ?? 0,
        requester: json['requester'] ?? 0,
        getTicketCreator: json['get_ticket_creator'] != null
            ? GetTicketCreator.fromJson(json['get_ticket_creator'])
            : GetTicketCreator.emprty(),
        getTicketAssigncontact: json['get_ticket_assign'] != null
            ? GetTicketAssignContact.fromJson(json['get_ticket_assign'])
            : GetTicketAssignContact.emprty(),
        getTicketsDetail: json['get_tickets_detail'] != null
            ? (json['get_tickets_detail'] as List)
                .map((e) => GetTicketsDetail.fromJson(e))
                .toList()
            : []);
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
      data['get_tickets_detail'] =
          getTicketsDetail.map((v) => v.toJson()).toList();
    }
    return data;
  }

  @override
  String toString() {
    return 'Data(id: $id, ticketId: $ticketId, title: $title, priority: $priority, status: $status, assignAgent: $assignAgent, channel: $channel, type: $type, datecreate: $datecreate, dateupdate: $dateupdate, requester: $requester, getTicketsDetail: $getTicketsDetail)';
  }
}

class GetTicketsContent {
  int? ticketId;
  Null? content;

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

  GetTicketsDetail.emprty(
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
