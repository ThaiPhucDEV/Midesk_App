class TicketDetail {
  bool? status;
  String? message;
  Data? data;

  TicketDetail({this.status, this.message, this.data});

  TicketDetail.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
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
  int? eventId;
  int? priority;
  String? status;
  int? assignAgent;
  int? assignTeam;
  int? category;
  String? tag;
  int? label;
  String? channel;
  int? labelCreby;
  int? requester;
  String? requesterType;
  int? datecreate;
  int? dateupdate;
  RequesterInfo? requesterInfo;
  List<Tags>? tags;
  List<GetTicketsDetail>? getTicketsDetail;
  GetTicketAssign? getTicketAssign;
  GetTicketCategory? getTicketCategory;
  Tags? getTicketLabel;
  // List<Null>? getTicketsEvent;

  Data({
    this.id,
    this.ticketId,
    this.title,
    this.eventId,
    this.priority,
    this.status,
    this.assignAgent,
    this.assignTeam,
    this.category,
    this.tag,
    this.label,
    this.channel,
    this.labelCreby,
    this.requester,
    this.requesterType,
    this.datecreate,
    this.dateupdate,
    this.requesterInfo,
    this.tags,
    this.getTicketsDetail,
    this.getTicketAssign,
    this.getTicketCategory,
    this.getTicketLabel,
    // this.getTicketsEvent
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketId = json['ticket_id'];
    title = json['title'];
    eventId = json['event_id'];
    priority = json['priority'];
    status = json['status'];
    assignAgent = json['assign_agent'];
    assignTeam = json['assign_team'];
    category = json['category'];
    tag = json['tag'];
    label = json['label'];
    channel = json['channel'];
    labelCreby = json['label_creby'];
    requester = json['requester'];
    requesterType = json['requester_type'];
    datecreate = json['datecreate'];
    dateupdate = json['dateupdate'];
    requesterInfo = json['requester_info'] != null
        ? RequesterInfo.fromJson(json['requester_info'])
        : null;
    if (tag == "" || tag == null) {
      tags = [];
    } else if (json['tag'] != "") {
      tags = <Tags>[];
      (json['tags'] as List).map((v) {
        tags!.add(Tags.fromJson(v));
      }).toList();
    }
    if (json['get_tickets_detail'] != null) {
      getTicketsDetail = <GetTicketsDetail>[];
      json['get_tickets_detail'].forEach((v) {
        getTicketsDetail!.add(GetTicketsDetail.fromJson(v));
      });
    }
    getTicketCategory = json['get_ticket_category'] != null
        ? GetTicketCategory.fromJson(json['get_ticket_category'])
        : null;

    getTicketAssign = json['get_ticket_assign'] != null
        ? GetTicketAssign.fromJson(json['get_ticket_assign'])
        : null;

    getTicketLabel = json['get_ticket_label'] != null
        ? Tags.fromJson(json['get_ticket_label'])
        : null;
    // if (json['get_tickets_event'] != null) {
    //   getTicketsEvent = <Null>[];
    //   json['get_tickets_event'].forEach((v) {
    //     getTicketsEvent!.add(  Null.fromJson(v));
    //   });
    // }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_id'] = this.ticketId;
    data['title'] = this.title;
    data['event_id'] = this.eventId;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['assign_agent'] = this.assignAgent;
    data['assign_team'] = this.assignTeam;
    data['category'] = this.category;
    data['tag'] = this.tag;
    data['label'] = this.label;
    data['channel'] = this.channel;
    data['label_creby'] = this.labelCreby;
    data['requester'] = this.requester;
    data['requester_type'] = this.requesterType;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;
    if (this.requesterInfo != null) {
      data['requester_info'] = this.requesterInfo!.toJson();
    }
    if (this.tags != null) {
      data['tags'] = this.tags!.map((v) => v.toJson()).toList();
    }
    if (this.getTicketsDetail != null) {
      data['get_tickets_detail'] =
          this.getTicketsDetail!.map((v) => v.toJson()).toList();
    }
    if (this.getTicketAssign != null) {
      data['get_ticket_assign'] = this.getTicketAssign!.toJson();
    }
    if (this.getTicketCategory != null) {
      data['get_ticket_category'] = this.getTicketCategory!.toJson();
    }
    if (this.getTicketLabel != null) {
      data['get_ticket_label'] = this.getTicketLabel!.toJson();
    }
    // if (this.getTicketsEvent != null) {
    //   data['get_tickets_event'] =
    //       this.getTicketsEvent!.map((v) => v.toJson()).toList();
    // }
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
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    return data;
  }
}

class GetTicketCategory {
  ChildrenLevel? childrenLevel1;
  ChildrenLevel? childrenLevel2;
  ChildrenLevel? childrenLevel3;

  GetTicketCategory(
      {this.childrenLevel1, this.childrenLevel2, this.childrenLevel3});

  GetTicketCategory.fromJson(Map<String, dynamic> json) {
    childrenLevel1 = json['children_level_1'] != null
        ? ChildrenLevel.fromJson(json['children_level_1'])
        : null;
    childrenLevel2 = json['children_level_2'] != null
        ? ChildrenLevel.fromJson(json['children_level_2'])
        : null;
    childrenLevel3 = json['children_level_3'] != null
        ? ChildrenLevel.fromJson(json['children_level_3'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.childrenLevel1 != null) {
      data['children_level_1'] = this.childrenLevel1!.toJson();
    }
    if (this.childrenLevel2 != null) {
      data['children_level_2'] = this.childrenLevel2!.toJson();
    }
    if (this.childrenLevel3 != null) {
      data['children_level_3'] = this.childrenLevel3!.toJson();
    }
    return data;
  }
}

class ChildrenLevel {
  int? id;
  String? name;
  int? parent;

  ChildrenLevel({this.id, this.name, this.parent});

  ChildrenLevel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    parent = json['parent'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['parent'] = this.parent;
    return data;
  }
}

class Tags {
  int? id;
  String? name;

  Tags({this.id, this.name});

  Tags.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    return data;
  }
}

class GetTicketsDetail {
  late int? id;
  String? content;
  String? type;
  List<Attaments>? attaments;
  late int private;
  GetTicketsCreator? getTicketCreator;

  GetTicketsDetail(
      {this.id,
      required this.private,
      this.content,
      this.type,
      this.attaments,
      this.getTicketCreator});

  GetTicketsDetail.fromJson(Map<String, dynamic> json) {
    private = json['private'];
    id = json['id'];
    content = json['content'];
    type = json['type'];
    if (json['attaments'] != null || json['attaments'] != []) {
      attaments = <Attaments>[];
      json['attaments'].forEach((v) {
        attaments!.add(Attaments.fromJson(v));
      });
    }
    getTicketCreator = json['get_tickets_creator'] != ""
        ? GetTicketsCreator.fromJson(json['get_tickets_creator'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['private'] = this.private;
    data['content'] = this.content;
    data['type'] = this.type;
    if (this.attaments != null) {
      data['attaments'] = this.attaments!.map((v) => v.toJson()).toList();
    }
    if (this.getTicketCreator != null) {
      data['get_tickets_creator'] = this.getTicketCreator!.toJson();
    }
    return data;
  }
}

class Attaments {
  dynamic fileSize;
  String? fileExtension;
  String? fileName;
  String? fileOriginal;
  String? link;

  Attaments(
      {this.fileSize, this.fileExtension, this.fileName, this.fileOriginal});

  Attaments.fromJson(Map<String, dynamic> json) {
    fileSize = json['file_size'];
    fileExtension = json['file_extension'];
    fileName = json['file_name'];
    fileOriginal = json['file_original'];
    link = json['link'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['file_size'] = this.fileSize;
    data['file_extension'] = this.fileExtension;
    data['file_name'] = this.fileName;
    data['link'] = this.link;
    data['file_original'] = this.fileOriginal;
    return data;
  }

  @override
  String toString() {
    return 'Attaments(fileSize: $fileSize, fileExtension: $fileExtension, fileName: $fileName, fileOriginal: $fileOriginal)';
  }
}

class GetTicketsCreator {
  int? id;
  String? fullname;
  String? path;
  String? level;

  GetTicketsCreator({this.id, this.fullname, this.path, this.level});

  GetTicketsCreator.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
    path = json['path'];
    level = json['level'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    data['path'] = this.path;
    data['level'] = this.level;
    return data;
  }
}

class GetTicketAssign {
  int? id;
  String? fullname;

  GetTicketAssign({this.id, this.fullname});

  GetTicketAssign.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    return data;
  }
}
