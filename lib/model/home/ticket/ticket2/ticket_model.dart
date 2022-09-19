class TicketDetail {
  bool? status;
  String? message;
  Data? data;

  TicketDetail({this.status, this.message, this.data});

  TicketDetail.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? ticketId;
  String? title;
  int? priority;
  String? status;
  int? assignAgent;
  int? assignTeam;
  dynamic category;
  // Null? tag;
  int? label;
  Null? labelCreby;
  Null? eventId;
  String? channel;
  String? datecreate;
  String? dateupdate;
  int? requester;
  String? requesterType;
  int? isDelete;
  Null? isDeleteDate;
  RequesterInfo? requesterInfo;

  GetTicketAssign? getTicketAssign;
  List<GetTicketsDetail>? getTicketsDetail;
  List<Null>? getTicketsEvent;

  Data(
      {this.id,
      this.ticketId,
      this.title,
      this.priority,
      this.status,
      this.assignAgent,
      this.assignTeam,
      this.category,
      // this.tag,
      this.label,
      this.labelCreby,
      this.eventId,
      this.channel,
      this.datecreate,
      this.dateupdate,
      this.requester,
      this.requesterType,
      this.isDelete,
      this.isDeleteDate,
      this.requesterInfo,
      this.getTicketAssign,
      this.getTicketsDetail,
      this.getTicketsEvent});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketId = json['ticket_id'];
    title = json['title'];
    priority = json['priority'];
    status = json['status'];
    assignAgent = json['assign_agent'];
    assignTeam = json['assign_team'];
    category = json['category'];
    // tag = json['tag'];
    label = json['label'];
    labelCreby = json['label_creby'];
    eventId = json['event_id'];
    channel = json['channel'];
    datecreate = json['datecreate'];
    dateupdate = json['dateupdate'];
    requester = json['requester'];
    requesterType = json['requester_type'];
    isDelete = json['is_delete'];
    isDeleteDate = json['is_delete_date'];
    requesterInfo = json['requester_info'] != null
        ? new RequesterInfo.fromJson(json['requester_info'])
        : null;

    getTicketAssign = json['get_ticket_assign'] != null
        ? new GetTicketAssign.fromJson(json['get_ticket_assign'])
        : null;
    if (json['get_tickets_detail'] != null) {
      getTicketsDetail = <GetTicketsDetail>[];
      (json['get_tickets_detail'] as List).map((v) {
        getTicketsDetail!.add(GetTicketsDetail.fromJson(v));
        print('dataa');
        print(getTicketsDetail.toString());
      }).toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_id'] = this.ticketId;
    data['title'] = this.title;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['assign_agent'] = this.assignAgent;
    data['assign_team'] = this.assignTeam;
    data['category'] = this.category;
    // data['tag'] = this.tag;
    data['label'] = this.label;
    data['label_creby'] = this.labelCreby;
    data['event_id'] = this.eventId;
    data['channel'] = this.channel;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;
    data['requester'] = this.requester;
    data['requester_type'] = this.requesterType;
    data['is_delete'] = this.isDelete;
    data['is_delete_date'] = this.isDeleteDate;
    if (this.requesterInfo != null) {
      data['requester_info'] = this.requesterInfo!.toJson();
    }

    if (this.getTicketAssign != null) {
      data['get_ticket_assign'] = this.getTicketAssign!.toJson();
    }
    if (this.getTicketsDetail != null) {
      data['get_tickets_detail'] =
          this.getTicketsDetail!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class RequesterInfo {
  String? fullname;
  String? phone;

  RequesterInfo({this.fullname, this.phone});

  RequesterInfo.fromJson(Map<String, dynamic> json) {
    fullname = json['fullname'];
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    return data;
  }
}

class GetTicketAssign {
  int? id;

  GetTicketAssign({this.id});

  GetTicketAssign.fromJson(Map<String, dynamic> json) {
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    return data;
  }
}

class GetTicketsDetail {
  int? ticketId;
  String? title;
  String? content;
  int? groupid;
  String? type;
  String? createby;
  String? createbyLevel;
  int? datecreate;
  String? status;
  int? private;
  GetTicketCreator? getTicketCreator;

  GetTicketsDetail(
      {this.ticketId,
      this.title,
      this.content,
      this.groupid,
      this.type,
      this.createby,
      this.createbyLevel,
      this.datecreate,
      this.status,
      this.private,
      this.getTicketCreator});

  GetTicketsDetail.fromJson(Map<String, dynamic> json) {
    ticketId = json['ticket_id'] ?? '';
    title = json['title'] ?? '';
    content = json['content'] ?? '';
    groupid = json['groupid'] ?? '';
    type = json['type'] ?? '';
    createby = json['createby'] ?? '';
    createbyLevel = json['createby_level'] ?? '';
    datecreate = json['datecreate'] ?? '';
    status = json['status'] ?? '';
    private = json['private'] ?? '';
    getTicketCreator = json['get_ticket_creator'] != null
        ? new GetTicketCreator.fromJson(json['get_ticket_creator'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ticket_id'] = this.ticketId;
    data['title'] = this.title;
    data['content'] = this.content;
    data['groupid'] = this.groupid;
    data['type'] = this.type;
    data['createby'] = this.createby;
    data['createby_level'] = this.createbyLevel;
    data['datecreate'] = this.datecreate;
    data['status'] = this.status;
    data['private'] = this.private;
    if (this.getTicketCreator != null) {
      data['get_ticket_creator'] = this.getTicketCreator!.toJson();
    }
    return data;
  }

  @override
  String toString() {
    return 'List of GetTicketsDetail(ticketId: $ticketId, title: $title, content: $content, groupid: $groupid, type: $type, createby: $createby, createbyLevel: $createbyLevel, datecreate: $datecreate, status: $status, private: $private, getTicketCreator: $getTicketCreator)';
  }
}

class GetTicketCreator {
  int? id;
  String? fullname;
  String? picture;
  String? path;

  GetTicketCreator({this.id, this.fullname, this.picture, this.path});

  GetTicketCreator.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
    picture = json['picture'];
    path = json['path'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    data['picture'] = this.picture;
    data['path'] = this.path;
    return data;
  }
}
