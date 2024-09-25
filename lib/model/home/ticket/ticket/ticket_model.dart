import 'package:isar/isar.dart';

import '../../contacts/ticket_contact.dart';
import 'TicketLink.dart';
import 'tags.dart';
import 'tickets.dart';

part 'ticket_model.g.dart';

class TicketDetails {
  final String message;
  final Ticketdetail ticketdetail;

  TicketDetails({required this.message, required this.ticketdetail});

  factory TicketDetails.fromJson(Map<String, dynamic> json) {
    return TicketDetails(
        message: json['message'], ticketdetail: (json['data'] != null) ? Ticketdetail.fromJson(json['data']) : const Ticketdetail.empty());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = this.message;
    if (this.ticketdetail != null) {
      data['data'] = this.ticketdetail.toJson();
    }
    return data;
  }
}

@collection
class Ticketdetail {
  final Id id;
  final List<String> types;
  final String ticketId;
  final String title;
  final int eventId;
  final int priority;
  final String status;
  final int assignAgent;
  final int assignTeam;
  final int category;
  final int label;
  final int isDeleted;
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
  final TicketLink ticketLink;
  final bool isChild;

  // List<Null>? getTicketsEvent;

  Ticketdetail(
      {this.id = -1,
      this.ticketId = '',
      this.title = '',
      this.isDeleted = 0,
      this.eventId = -1,
      this.priority = -1,
      this.types = const [],
      this.status = '',
      this.assignAgent = 0,
      this.assignTeam = -1,
      this.category = 0,
      this.label = -1,
      this.channel = '',
      this.labelCreby = -1,
      this.requester = 0,
      this.requesterType = '',
      this.datecreate = -1,
      this.dateupdate = -1,
      this.isChild = false,
      this.requesterInfo = const RequesterInfo.empty(),
      this.tags = const [],
      this.ticketLink = const TicketLink.empty(),
      this.getTicketsDetail = const [],
      this.getTicketAssign = const GetTicketAssign.empty(),
      this.getTicketCategory = const GetTicketCategory.empty(),
      this.getTicketLabel = const Tags.empty()});

  const Ticketdetail.empty(
      {this.id = -1,
      this.ticketId = '',
      this.isChild = false,
      this.types = const [],
      this.title = '',
      this.isDeleted = 0,
      this.eventId = -1,
      this.priority = -1,
      this.status = '',
      this.assignAgent = 0,
      this.assignTeam = -1,
      this.category = 0,
      this.label = -1,
      this.channel = '',
      this.labelCreby = -1,
      this.requester = 0,
      this.requesterType = '',
      this.datecreate = -1,
      this.dateupdate = -1,
      this.requesterInfo = const RequesterInfo.empty(),
      this.tags = const [],
      this.ticketLink = const TicketLink.empty(),
      this.getTicketsDetail = const [],
      this.getTicketAssign = const GetTicketAssign.empty(),
      this.getTicketCategory = const GetTicketCategory.empty(),
      this.getTicketLabel = const Tags.empty()});

  factory Ticketdetail.fromJson(Map<String, dynamic> json) {
    return Ticketdetail(
        id: json['id'] ?? -1,
        isChild: json['isChild'] ?? false,
        types: json['typeList'] != null ? (json['typeList'] as List).map((e) => e.toString()).toList() : const [],
        isDeleted: json['is_delete'] ?? -1,
        ticketId: json['ticket_id'] ?? "",
        title: json['title'] ?? "",
        eventId: json['event_id'] ?? -1,
        priority: json['priority'] ?? -1,
        status: json['status'] ?? "",
        ticketLink: TicketLink.fromJson(json),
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
        requesterInfo: json['requester_info'] != null ? RequesterInfo.fromJson(json['requester_info']) : const RequesterInfo.empty(),
        getTicketsDetail:
            (json['get_tickets_detail'] != null) ? (json['get_tickets_detail'] as List).map((e) => GetTicketsDetail.fromJson(e)).toList() : [],
        tags: (json['tags']) != null //|| (json['tags']) != []
            ? (json['tags'] as List).map((e) => Tags.fromJson(e)).toList()
            : [],
        getTicketCategory:
            json['get_ticket_category'] != null ? GetTicketCategory.fromJson(json['get_ticket_category']) : const GetTicketCategory.empty(),
        getTicketAssign: json['get_ticket_assign'] != null ? GetTicketAssign.fromJson(json['get_ticket_assign']) : const GetTicketAssign.empty(),
        getTicketLabel: json['get_ticket_label'] != null ? Tags.fromJson(json['get_ticket_label']) : const Tags.empty());
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['isChild'] = isChild;
    data['ticket_id'] = ticketId;
    data['title'] = title;
    data['event_id'] = eventId;
    data['priority'] = priority;
    data['status'] = status;
    data['assign_agent'] = assignAgent;
    data['assign_team'] = assignTeam;
    data['category'] = category;
    data['label'] = label;
    data['channel'] = channel;
    data['label_creby'] = labelCreby;
    data['requester'] = requester;
    data['requester_type'] = requesterType;
    data['datecreate'] = datecreate;
    data['dateupdate'] = dateupdate;
    if (requesterInfo != null) {
      data['requester_info'] = requesterInfo.toJson();
    }
    if (tags.isNotEmpty) {
      data['tags'] = tags.map((v) => v.toJson()).toList();
    }
    if (getTicketsDetail.isNotEmpty) {
      data['get_tickets_detail'] = getTicketsDetail.map((v) => v.toJson()).toList();
    }
    if (getTicketAssign != null) {
      data['get_ticket_assign'] = getTicketAssign.toJson();
    }
    if (getTicketCategory != null) {
      data['get_ticket_category'] = getTicketCategory.toJson();
    }
    if (getTicketLabel != null) {
      data['get_ticket_label'] = getTicketLabel.toJson();
    }
    return data;
  }

  static Datas2 convertToTicketDetail(Ticketdetail data) {
    return Datas2(
      assignAgent: data.assignAgent,
      channel: data.channel,
      datecreate: data.datecreate,
      dateupdate: data.dateupdate, //isChild:data.isChild
      id: data.id,
      ticketId: int.parse(data.ticketId),
    );
  }

  Ticketdetail copyWith({
    int? id,
    String? ticketId,
    String? title,
    int? eventId,
    int? priority,
    String? status,
    List<String>? types,
    int? assignAgent,
    int? assignTeam,
    int? category,
    int? label,
    String? channel,
    int? labelCreby,
    int? requester,
    bool? isChild,
    String? requesterType,
    int? datecreate,
    TicketLink? ticketLink,
    int? dateupdate,
    RequesterInfo? requesterInfo,
    List<Tags>? tags,
    List<GetTicketsDetail>? getTicketsDetail,
    int? isDeleted,
    GetTicketAssign? getTicketAssign,
    GetTicketCategory? getTicketCategory,
    Tags? getTicketLabel,
  }) {
    return Ticketdetail(
      id: id ?? this.id,
      isChild: isChild ?? this.isChild,
      isDeleted: isDeleted ?? this.isDeleted,
      types: types ?? this.types,
      ticketId: ticketId ?? this.ticketId,
      title: title ?? this.title,
      eventId: eventId ?? this.eventId,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignAgent: assignAgent ?? this.assignAgent,
      assignTeam: assignTeam ?? this.assignTeam,
      category: category ?? this.category,
      ticketLink: ticketLink ?? this.ticketLink,
      label: label ?? this.label,
      channel: channel ?? this.channel,
      labelCreby: labelCreby ?? this.labelCreby,
      requester: requester ?? this.requester,
      requesterType: requesterType ?? this.requesterType,
      datecreate: datecreate ?? this.datecreate,
      dateupdate: dateupdate ?? this.dateupdate,
      requesterInfo: requesterInfo ?? this.requesterInfo,
      tags: tags ?? this.tags,
      getTicketsDetail: getTicketsDetail ?? this.getTicketsDetail,
      getTicketAssign: getTicketAssign ?? this.getTicketAssign,
      getTicketCategory: getTicketCategory ?? this.getTicketCategory,
      getTicketLabel: getTicketLabel ?? this.getTicketLabel,
    );
  }

  @override
  String toString() {
    return 'Ticketdetail{id: $id,isChild:$isChild, types: $types, ticketId: $ticketId, title: $title, eventId: $eventId, priority: $priority, status: $status, assignAgent: $assignAgent, assignTeam: $assignTeam, category: $category, label: $label, isDeleted: $isDeleted, channel: $channel, labelCreby: $labelCreby, requester: $requester, requesterType: $requesterType, datecreate: $datecreate, dateupdate: $dateupdate, requesterInfo: $requesterInfo, tags: $tags, getTicketsDetail: $getTicketsDetail, getTicketAssign: $getTicketAssign, getTicketCategory: $getTicketCategory, getTicketLabel: $getTicketLabel, ticketLink: $ticketLink}';
  }
}

@embedded
class GetTicketCategory {
  final ChildrenLevel childrenLevel1;
  final ChildrenLevel childrenLevel2;
  final ChildrenLevel childrenLevel3;

  const GetTicketCategory.empty(
      {this.childrenLevel1 = const ChildrenLevel.empty(),
      this.childrenLevel2 = const ChildrenLevel.empty(),
      this.childrenLevel3 = const ChildrenLevel.empty()});

  GetTicketCategory(
      {this.childrenLevel1 = const ChildrenLevel.empty(),
      this.childrenLevel2 = const ChildrenLevel.empty(),
      this.childrenLevel3 = const ChildrenLevel.empty()});

  factory GetTicketCategory.fromJson(Map<String, dynamic> json) {
    return GetTicketCategory(
        childrenLevel1: json['children_level_1'] != null ? ChildrenLevel.fromJson(json['children_level_1']) : const ChildrenLevel.empty(),
        childrenLevel2: json['children_level_2'] != null ? ChildrenLevel.fromJson(json['children_level_2']) : const ChildrenLevel.empty(),
        childrenLevel3: json['children_level_3'] != null ? ChildrenLevel.fromJson(json['children_level_3']) : const ChildrenLevel.empty());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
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

  GetTicketCategory copyWith({
    ChildrenLevel? childrenLevel1,
    ChildrenLevel? childrenLevel2,
    ChildrenLevel? childrenLevel3,
  }) {
    return GetTicketCategory(
      childrenLevel1: childrenLevel1 ?? this.childrenLevel1,
      childrenLevel2: childrenLevel2 ?? this.childrenLevel2,
      childrenLevel3: childrenLevel3 ?? this.childrenLevel3,
    );
  }
}

@embedded
class ChildrenLevel {
  final int id;
  final String name;
  final int parent;

  ChildrenLevel({this.id = -1, this.name = '', this.parent = -1});

  const ChildrenLevel.empty({this.id = -1, this.name = '', this.parent = -1});

  factory ChildrenLevel.fromJson(Map<String, dynamic> json) {
    return ChildrenLevel(id: json['id'] ?? 0, name: json['name'] ?? "", parent: json['parent'] ?? -1);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['name'] = this.name;
    data['parent'] = this.parent;
    return data;
  }

  ChildrenLevel copyWith({
    int? id,
    String? name,
    int? parent,
  }) {
    return ChildrenLevel(
      id: id ?? this.id,
      name: name ?? this.name,
      parent: parent ?? this.parent,
    );
  }
}

@embedded
class GetTicketsDetail {
  final int id;
  final String content;
  final String type;
  final int dateCreate;
  final String audio;
  @ignore
  final List<dynamic> tag_content;
  final List<Attaments> attaments;
  final int private;
  final GetTicketsCreator getTicketCreator;

  const GetTicketsDetail.empty(
      {this.id = -1,
      this.content = "",
      this.type = "",
      this.dateCreate = -1,
      this.audio = "",
      this.tag_content = const [],
      this.attaments = const [],
      this.private = -1,
      this.getTicketCreator = const GetTicketsCreator.empty()});
  GetTicketsDetail copyWith(
      {int? id,
      String? content,
      String? type,
      int? dateCreate,
      String? audio,
      List<dynamic>? tag_content,
      List<Attaments>? attaments,
      int? private,
      GetTicketsCreator? getTicketsCreator}) {
    return GetTicketsDetail(
        id: id ?? this.id,
        content: content ?? this.content,
        type: type ?? this.type,
        dateCreate: dateCreate ?? this.dateCreate,
        audio: audio ?? this.audio,
        tag_content: tag_content ?? this.tag_content,
        attaments: attaments ?? this.attaments,
        private: private ?? this.private,
        getTicketCreator: getTicketCreator ?? this.getTicketCreator);
  }

  GetTicketsDetail(
      {this.id = -1,
      this.content = "",
      this.type = "",
      this.dateCreate = -1,
      this.audio = "",
      this.tag_content = const [],
      this.attaments = const [],
      this.private = -1,
      this.getTicketCreator = const GetTicketsCreator.empty()});

  factory GetTicketsDetail.fromJson(Map<String, dynamic> json) {
    return GetTicketsDetail(
        private: json['private'] ?? -1,
        id: json['id'] ?? 0,
        content: json['content'] ?? "",
        audio: json['audio'] ?? "null",
        tag_content: json['tag_content'] ?? [],
        type: json['type'] ?? "",
        dateCreate: json['datecreate'] ?? -1,
        attaments: json['attaments'] != null ? (json['attaments'] as List).map((e) => Attaments.fromJson(e)).toList() : [],
        getTicketCreator:
            json['get_tickets_creator'] != "" ? GetTicketsCreator.fromJson(json['get_tickets_creator']) : const GetTicketsCreator.empty());
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['private'] = this.private;
    data['content'] = this.content;
    data['audio'] = this.audio;
    data['tag_content'] = this.tag_content;
    data['type'] = this.type;
    if (this.attaments != null) {
      data['attaments'] = this.attaments.map((v) => v.toJson()).toList();
    }
    if (this.getTicketCreator != null) {
      data['get_tickets_creator'] = this.getTicketCreator.toJson();
    }
    return data;
  }

  @override
  String toString() {
    return 'GetTicketsDetail(id: $id, content: $content, type: $type, dateCreate: $dateCreate, audio: $audio, tag_content: $tag_content, attaments: $attaments, private: $private, getTicketCreator: $getTicketCreator)';
  }
}

@embedded
class Attaments {
  @override
  String toString() {
    return 'Attaments{fileSize: $fileSize, fileExtension: $fileExtension, fileName: $fileName, fileOriginal: $fileOriginal, link: $link}';
  }

  @ignore
  final dynamic fileSize;
  final String fileExtension;
  final String fileName;
  final String fileOriginal;
  final String link;

  Attaments({this.fileSize = '', this.fileExtension = '', this.fileName = '', this.fileOriginal = '', this.link = ''});
  Attaments copyWith({
    String? fileExtension,
    String? fileName,
    String? fileOriginal,
    String? link,
  }) {
    return Attaments(
      fileExtension: fileExtension ?? this.fileExtension,
      fileName: fileName ?? this.fileName,
      fileOriginal: fileOriginal ?? this.fileOriginal,
      link: link ?? this.link,
    );
  }

  const Attaments.empty({this.fileSize = '', this.fileExtension = '', this.fileName = '', this.fileOriginal = '', this.link = ''});

  factory Attaments.fromJson(Map<String, dynamic> json) {
    return Attaments(
        fileSize: json['file_size'] ?? "",
        fileExtension: json['file_extension'] ?? "",
        fileName: json['file_name'] ?? "",
        fileOriginal: json['file_original'] ?? "",
        link: json['link'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['file_size'] = this.fileSize;
    data['file_extension'] = this.fileExtension;
    data['file_name'] = this.fileName;
    data['link'] = this.link;
    data['file_original'] = this.fileOriginal;
    return data;
  }
}

@embedded
class GetTicketsCreator {
  final int id;
  final String fullname;
  final String path;
  final String level;

  GetTicketsCreator({this.id = 0, this.fullname = 'Unknow', this.path = '', this.level = ''});
  GetTicketsCreator copyWith({int? id, String? fullname, String? path, String? level}) {
    return GetTicketsCreator(id: id ?? this.id, fullname: fullname ?? this.fullname, level: level ?? this.level, path: path ?? this.path);
  }

  const GetTicketsCreator.empty({this.id = 0, this.fullname = 'Unknow', this.path = '', this.level = ''});

  factory GetTicketsCreator.fromJson(Map<String, dynamic> json) {
    return GetTicketsCreator(id: json['id'] ?? 0, fullname: json['fullname'] ?? '', path: json['path'] ?? '', level: json['level'] ?? '');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    data['path'] = this.path;
    data['level'] = this.level;
    return data;
  }
}

@embedded
class GetTicketAssign {
  final int id;
  final String fullname;

  const GetTicketAssign.empty({this.id = -1, this.fullname = 'Unknow'});

  GetTicketAssign({this.id = -1, this.fullname = ''});

  factory GetTicketAssign.fromJson(Map<String, dynamic> json) {
    return GetTicketAssign(id: json['id'] ?? -1, fullname: json['fullname'] ?? "Unknow");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    return data;
  }

  GetTicketAssign copyWith({
    int? id,
    String? fullname,
  }) {
    return GetTicketAssign(
      id: id ?? this.id,
      fullname: fullname ?? this.fullname,
    );
  }

  @override
  String toString() {
    return 'GetTicketAssign{id: $id, fullname: $fullname}';
  }
}

@embedded
class TicketLink {
  TicketLink({this.getListTicketLink = const []});
  final List<GetListTicketLink> getListTicketLink;
  const TicketLink.empty({this.getListTicketLink = const []});
  factory TicketLink.fromJson(Map<String, dynamic> json) {
    return TicketLink(
        getListTicketLink:
            (json['get_list_ticket_link'] is List) ? (json['get_list_ticket_link'] as List).map((e) => GetListTicketLink.fromJson(e)).toList() : []);
  }

  TicketLink copyWith({
    List<GetListTicketLink>? getListTicketLink,
  }) =>
      TicketLink(
        getListTicketLink: getListTicketLink ?? this.getListTicketLink,
      );
  static convertToTickets(GetListTicketLink data) {
    String id = data.ticketId.toString().replaceAll('#', '');
    Tickets data2 = Tickets(
        title: data.title,
        priority: data.priority,
        datecreate: data.datecreate,
        channel: data.channel,
        assignAgent: data.assignAgent,
        id: data.id,
        requesterInfo: data.requesterInfo,
        ticketId: id,
        status: data.status);
    return data2;
  }
}

@embedded
class Assignee {
  final int id;
  final String nameAssign;
  Assignee({this.id = -1, this.nameAssign = ''});
  const Assignee.empty({this.id = -1, this.nameAssign = ''});
  factory Assignee.fromJson(Map<String, dynamic> json) {
    return Assignee(id: json['id'] ?? -1, nameAssign: json['fullname'] ?? "");
  }
}

@embedded
class GetListTicketLink {
  final int id;
  final String ticketId;
  final String title;
  final String status;
  final String channel;
  final int priority;
  final String stringCategory;
  final int assignAgent;
  final int datecreate;
  final Assignee assignee;
  final GetTicketsComment getTicketsComment;
  final RequesterInfo requesterInfo;
  final List<String> types;
  const GetListTicketLink.empty({
    this.id = 0,
    this.priority = -1,
    this.ticketId = '',
    this.channel = '',
    this.assignee = const Assignee.empty(),
    this.requesterInfo = const RequesterInfo.empty(),
    this.getTicketsComment = const GetTicketsComment.empty(),
    this.stringCategory = '',
    this.title = '',
    this.status = '',
    this.types = const [],
    this.assignAgent = 0,
    this.datecreate = 0,
  });
  GetListTicketLink({
    this.id = 0,
    this.priority = -1,
    this.stringCategory = '',
    this.types = const [],
    this.channel = '',
    this.ticketId = '',
    this.requesterInfo = const RequesterInfo.empty(),
    this.assignee = const Assignee.empty(),
    this.getTicketsComment = const GetTicketsComment.empty(),
    this.title = '',
    this.status = '',
    this.assignAgent = 0,
    this.datecreate = 0,
  });

  factory GetListTicketLink.fromJson(dynamic json) {
    return GetListTicketLink(
        channel: json['channel'] ?? "",
        id: json['id'] ?? -1,
        ticketId: json['ticket_id'] ?? '',
        title: json['title'] ?? "",
        priority: json['priority'] ?? -1,
        types: json['typeList'] != null ? (json['typeList'] as List).map((e) => e.toString()).toList() : const [],
        stringCategory: json['category_string'] ?? "",
        requesterInfo: (json['requester_info'] != null && json['requester_info'] != '')
            ? RequesterInfo.fromJson(json['requester_info'])
            : const RequesterInfo.empty(),
        getTicketsComment:
            (json['get_tickets_comment']) != null ? GetTicketsComment.fromJson(json['get_tickets_comment']) : const GetTicketsComment.empty(),
        status: json['status'] ?? '',
        assignee: json['ticket_assign'] != null ? Assignee.fromJson(json['ticket_assign']) : Assignee.empty(),
        assignAgent: json['assign_agent'] ?? -1,
        datecreate: json['datecreate'] ?? -1);
  }

  GetListTicketLink copyWith({
    int? id,
    String? channel,
    String? ticketId,
    String? title,
    String? status,
    int? assignAgent,
    int? datecreate,
  }) =>
      GetListTicketLink(
        id: id ?? this.id,
        channel: channel ?? this.channel,
        ticketId: ticketId ?? this.ticketId,
        title: title ?? this.title,
        status: status ?? this.status,
        assignAgent: assignAgent ?? this.assignAgent,
        datecreate: datecreate ?? this.datecreate,
      );
}
