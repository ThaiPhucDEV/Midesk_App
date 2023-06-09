

class Content {
  final Createby createby;
  const Content.empty({this.createby = const Createby.empty()});
  Content({required this.createby});

  factory Content.fromJson(Map<String, dynamic> json) {
    return Content(
        createby: json['createby'] != null
            ? Createby.fromJson(json['createby'])
            : const Createby.empty());
  }

  @override
  String toString() => 'Content(createby: $createby)';
}

class SocketModel {
  final int id;
  final int groupid;
  final int idTicket;
  final Content content;
  SocketModel(
      {required this.id,
      required this.groupid,
      required this.idTicket,
      required this.content});
  const SocketModel.empty(
      {this.id = 0,
      this.groupid = 0,
      this.idTicket = 0,
      this.content = const Content.empty()});
  factory SocketModel.fromJson(Map<String, dynamic> json) {
    return SocketModel(
        id: json['id'] ?? 0,
        groupid: json['groupid'] ?? 0,
        content: (json['content'] != null)
            ? Content.fromJson(json)
            : const Content.empty(),
        idTicket: json['ticket_id'] ?? 0);
  }

  @override
  String toString() {
    return 'SocketModel(id: $id, groupid: $groupid, idTicket: $idTicket, content: $content)';
  }
}

class Createby {
  final dynamic id;
  final String name;
  const Createby.empty({this.id = '', this.name = ''});
  Createby({required this.id, required this.name});
  factory Createby.fromJson(Map<String, dynamic> json) {
    return Createby(id: (json["id"] ?? ""), name: json['name'] ?? "");
  }

  @override
  String toString() => 'Createby(id: $id, name: $name)';
}
