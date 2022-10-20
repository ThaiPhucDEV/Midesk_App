import 'package:midesk/model/chat/Message.dart';

class TicketDetail {
  final bool status;
  final String message;
  final Data data;

  TicketDetail(
      {required this.status, required this.message, required this.data});

  factory TicketDetail.fromJson(Map<String, dynamic> json) {
    return TicketDetail(
        status: json['status'],
        message: json['message'],
        data:
            json['data'] != null ? Data.fromJson(json['data']) : Data.emprty());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data.toJson();
    }
    return data;
  }
}

class Data {
  final int id;
  final String ticketId;
  final String title;
  final int eventId;
  final int priority;
  final String status;
  final int assignAgent;
  final int assignTeam;
  final int category;
  final int label;
  final String channel;
  final int labelCreby;
  final int requester;
  final String requesterType;
  final int datecreate;
  final int dateupdate;
  final RequesterInfo requesterInfo;
  final List<Tags> tags;
  final List<GetTicketsDetail> getTicketsDetail;
  final GetTicketAssign getTicketAssign;
  final GetTicketCategory getTicketCategory;
  final Tags getTicketLabel;
  // List<Null>? getTicketsEvent;

  Data({
    required this.id,
    required this.ticketId,
    required this.title,
    required this.eventId,
    required this.priority,
    required this.status,
    required this.assignAgent,
    required this.assignTeam,
    required this.category,
    required this.label,
    required this.channel,
    required this.labelCreby,
    required this.requester,
    required this.requesterType,
    required this.datecreate,
    required this.dateupdate,
    required this.requesterInfo,
    required this.tags,
    required this.getTicketsDetail,
    required this.getTicketAssign,
    required this.getTicketCategory,
    required this.getTicketLabel,
    // this.getTicketsEvent
  });
  const Data.emprty(
      {this.id = -1,
      this.ticketId = '',
      this.title = '',
      this.eventId = -1,
      this.priority = -1,
      this.status = '',
      this.assignAgent = -1,
      this.assignTeam = -1,
      this.category = -1,
      this.label = -1,
      this.channel = '',
      this.labelCreby = -1,
      this.requester = -1,
      this.requesterType = '',
      this.datecreate = -1,
      this.dateupdate = -1,
      this.requesterInfo = const RequesterInfo.emprty(),
      this.tags = const [],
      this.getTicketsDetail = const [],
      this.getTicketAssign = const GetTicketAssign.emprty(),
      this.getTicketCategory = const GetTicketCategory.emprty(),
      this.getTicketLabel = const Tags.emprty()});
  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
        id: json['id'] ?? -1,
        ticketId: json['ticket_id'] ?? "",
        title: json['title'] ?? "",
        eventId: json['event_id'] ?? -1,
        priority: json['priority'] ?? -1,
        status: json['status'] ?? "",
        assignAgent: json['assign_agent'] ?? -1,
        assignTeam: json['assign_team'] ?? -1,
        category: json['category'] ?? -1,
        label: json['label'] ?? -1,
        channel: json['channel'] ?? "",
        labelCreby: json['label_creby'] ??= 1,
        requester: json['requester'] ?? -1,
        requesterType: json['requester_type'] ?? "",
        datecreate: json['datecreate'] ?? -1,
        dateupdate: json['dateupdate'] ?? -1,
        requesterInfo: json['requester_info'] = RequesterInfo.fromJson(
            json['requester_info'] ?? const RequesterInfo.emprty()),
        getTicketsDetail: (json['get_tickets_detail'] != null)
            ? (json['get_tickets_detail'] as List)
                .map((e) => GetTicketsDetail.fromJson(e))
                .toList()
            : [],
        tags: (json['tags']) != []
            ? (json['tags'] as List).map((e) => Tags.fromJson(e)).toList()
            : [],
        getTicketCategory: json['get_ticket_category'] != null
            ? GetTicketCategory.fromJson(json['get_ticket_category'])
            : GetTicketCategory.emprty(),
        getTicketAssign: json['get_ticket_assign'] != null
            ? GetTicketAssign.fromJson(json['get_ticket_assign'])
            : GetTicketAssign.emprty(),
        getTicketLabel: json['get_ticket_label'] != null
            ? Tags.fromJson(json['get_ticket_label'])
            : Tags.emprty());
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

    data['label'] = this.label;
    data['channel'] = this.channel;
    data['label_creby'] = this.labelCreby;
    data['requester'] = this.requester;
    data['requester_type'] = this.requesterType;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;
    if (this.requesterInfo != null) {
      data['requester_info'] = this.requesterInfo.toJson();
    }
    if (this.tags != null) {
      data['tags'] = this.tags.map((v) => v.toJson()).toList();
    }
    if (this.getTicketsDetail != null) {
      data['get_tickets_detail'] =
          this.getTicketsDetail.map((v) => v.toJson()).toList();
    }
    if (this.getTicketAssign != null) {
      data['get_ticket_assign'] = this.getTicketAssign.toJson();
    }
    if (this.getTicketCategory != null) {
      data['get_ticket_category'] = this.getTicketCategory.toJson();
    }
    if (this.getTicketLabel != null) {
      data['get_ticket_label'] = this.getTicketLabel.toJson();
    }
    // if (this.getTicketsEvent != null) {
    //   data['get_tickets_event'] =
    //       this.getTicketsEvent!.map((v) => v.toJson()).toList();
    // }
    return data;
  }
}

class RequesterInfo {
  final String fullname;
  final String phone;

  RequesterInfo({required this.fullname, required this.phone});
  const RequesterInfo.emprty({this.fullname = '', this.phone = ''});
  factory RequesterInfo.fromJson(Map<String, dynamic> json) {
    return RequesterInfo(
        fullname: json['fullname'] ?? "", phone: json['phone'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    return data;
  }
}

class GetTicketCategory {
  final ChildrenLevel childrenLevel1;
  final ChildrenLevel childrenLevel2;
  final ChildrenLevel childrenLevel3;
  const GetTicketCategory.emprty(
      {this.childrenLevel1 = const ChildrenLevel.emprty(),
      this.childrenLevel2 = const ChildrenLevel.emprty(),
      this.childrenLevel3 = const ChildrenLevel.emprty()});
  GetTicketCategory(
      {required this.childrenLevel1,
      required this.childrenLevel2,
      required this.childrenLevel3});

  factory GetTicketCategory.fromJson(Map<String, dynamic> json) {
    return GetTicketCategory(
        childrenLevel1: json['children_level_1'] != null
            ? ChildrenLevel.fromJson(json['children_level_1'])
            : ChildrenLevel.emprty(),
        childrenLevel2: json['children_level_2'] != null
            ? ChildrenLevel.fromJson(json['children_level_2'])
            : ChildrenLevel.emprty(),
        childrenLevel3: json['children_level_3'] != null
            ? ChildrenLevel.fromJson(json['children_level_3'])
            : ChildrenLevel.emprty());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.childrenLevel1 != null) {
      data['children_level_1'] = this.childrenLevel1.toJson();
    }
    if (this.childrenLevel2 != null) {
      data['children_level_2'] = this.childrenLevel2.toJson();
    }
    if (this.childrenLevel3 != null) {
      data['children_level_3'] = this.childrenLevel3.toJson();
    }
    return data;
  }
}

class ChildrenLevel {
  final int id;
  final String name;
  final int parent;

  ChildrenLevel({required this.id, required this.name, required this.parent});
  const ChildrenLevel.emprty({this.id = -1, this.name = '-', this.parent = -1});
  factory ChildrenLevel.fromJson(Map<String, dynamic> json) {
    return ChildrenLevel(
        id: json['id'] ?? 0,
        name: json['name'] ?? "",
        parent: json['parent'] ?? -1);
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
  final int id;
  final String name;
  const Tags.emprty({this.id = -1, this.name = ""});
  Tags({required this.id, required this.name});

  factory Tags.fromJson(Map<String, dynamic> json) {
    return Tags(id: json['id'] ?? -1, name: json['name'] ?? "");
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
  final int id;
  final String fullname;
  const GetTicketAssign.emprty({this.id = -1, this.fullname = ''});
  GetTicketAssign({required this.id, required this.fullname});

  factory GetTicketAssign.fromJson(Map<String, dynamic> json) {
    return GetTicketAssign(id: json['id'], fullname: json['fullname']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    return data;
  }
}
