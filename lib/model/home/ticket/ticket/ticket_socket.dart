class Content {
  final Createby createby;
  // final  Creator creator;
  const Content.empty({this.createby = const Createby.empty()});
  Content({required this.createby});

  factory Content.fromJson(Map<String, dynamic> json) {
    return Content(createby: json['createby'] != null ? Createby.fromJson(json['createby']) : const Createby.empty());
  }

  @override
  String toString() => 'Content(createby: $createby)';
}

class ContentCall {
  final CreatebyCall createby;
  const ContentCall.empty({this.createby = const CreatebyCall.empty()});
  ContentCall({required this.createby});

  factory ContentCall.fromJson(Map<String, dynamic> json) {
    return ContentCall(createby: json['createby'] != null ? CreatebyCall.fromJson(json['createby']) : const CreatebyCall.empty());
  }

  @override
  String toString() => 'Content(createby: $createby)';
}

class SocketModel {
  final int id;
  final int groupid;
  final int idTicket;
  final Content content;
  SocketModel({required this.id, required this.groupid, required this.idTicket, required this.content});
  const SocketModel.empty({this.id = 0, this.groupid = 0, this.idTicket = 0, this.content = const Content.empty()});
  factory SocketModel.fromJson(Map<String, dynamic> json) {
    return SocketModel(
        id: json['id'] ?? 0,
        groupid: json['groupid'] ?? 0,
        content: (json['content'] != null) ? Content.fromJson(json) : const Content.empty(),
        idTicket: json['ticket_id'] ?? 0);
  }

  @override
  String toString() {
    return 'SocketModel(id: $id, groupid: $groupid, idTicket: $idTicket, content: $content)';
  }
}

class Createby {
  final String id;
  final String name;
  const Createby.empty({this.id = '', this.name = ''});
  Createby({required this.id, required this.name});
  factory Createby.fromJson(Map<String, dynamic> json) {
    return Createby(id: (json["id"] ?? ''), name: json['name'] ?? "");
  }

  @override
  String toString() => 'Createby(id: $id, name: $name)';
}

class CreatebyCall {
  final int id;
  final String name;
  const CreatebyCall.empty({this.id = 0, this.name = ''});
  CreatebyCall({required this.id, required this.name});
  factory CreatebyCall.fromJson(Map<String, dynamic> json) {
    return CreatebyCall(id: (json["id"] ?? 0), name: json['name'] ?? "");
  }

  @override
  String toString() => 'CreatebyCall(id: $id, name: $name)';
}
