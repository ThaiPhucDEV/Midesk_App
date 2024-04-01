class Notification {
  final List<DataNotification> data;
  final int currentPage;
  final int countUnread;
  Notification({required this.data, required this.countUnread, required this.currentPage});

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
        countUnread: json["countUnread"] ?? 1,
        currentPage: json["current_page"] ?? 1,
        data: json['data'] != null ? (json['data'] as List).map((e) => DataNotification.fromJson(e)).toList() : []);
  }

  const Notification.empty({this.data = const [], this.countUnread = -1, this.currentPage = -1});
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data.map((v) => v.toJson()).toList();
    }
    return data;
  }

  @override
  String toString() => 'Notification(data: $data)';
}

class DataNotification {
  final int id;
  final int groupid;
  final String idUser;
  final String idTeam;
  final String title;
  final String type;
  final int ticketId;
  final String channel;
  final String custom;
  final String view;
  final int send;
  final String delAgent;
  final int createdAt;
  final int updatedAt;
  final String content;
  final bool hasView;
  const DataNotification.empty(
      {this.id = 0,
      this.groupid = 0,
      this.idUser = "",
      this.idTeam = "",
      this.title = "",
      this.type = "",
      this.hasView = false,
      this.ticketId = 0,
      this.channel = "",
      this.custom = "",
      this.view = "",
      this.send = 0,
      this.delAgent = "",
      this.createdAt = 0,
      this.updatedAt = 0,
      this.content = ""});
  DataNotification copyWith(
      {int? ticketId,
      String? channel,
      String? custom,
      String? view,
      int? send,
      String? delAgent,
      int? createdAt,
      int? updatedAt,
      String? content,
      bool? hasView}) {
    return DataNotification(
        id: id,
        groupid: groupid,
        idUser: idUser,
        idTeam: idTeam,
        title: title,
        type: type,
        hasView: hasView = false,
        ticketId: ticketId = 0,
        channel: channel = "",
        custom: custom = "",
        view: view = "",
        send: send = 0,
        delAgent: delAgent = "",
        createdAt: createdAt = 0,
        updatedAt: updatedAt = 0,
        content: content = "");
  }

  DataNotification(
      {required this.id,
      required this.groupid,
      required this.hasView,
      required this.idUser,
      required this.idTeam,
      required this.title,
      required this.type,
      required this.ticketId,
      required this.channel,
      required this.custom,
      required this.view,
      required this.send,
      required this.delAgent,
      required this.createdAt,
      required this.updatedAt,
      required this.content});

  factory DataNotification.fromJson(Map<String, dynamic> json) {
    return DataNotification(
      id: json['id'] ?? 0,
      groupid: json['groupid'] ?? 0,
      idUser: json['id_user'] ?? "",
      idTeam: json['id_team'] ?? "",
      hasView: json['hasView'] ?? false,
      title: json['title'] ?? "",
      type: json['type'] ?? "",
      ticketId: json['ticket_id'] ?? 0,
      channel: json['channel'] ?? "",
      custom: json['custom'] ?? "",
      view: json['view'] ?? "",
      send: json['send'] ?? 0,
      delAgent: json['del_agent'] ?? "",
      createdAt: json['created_at'] ?? 0,
      updatedAt: json['updated_at'] ?? 0,
      content: json['content'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['groupid'] = this.groupid;
    data['id_user'] = this.idUser;
    data['id_team'] = this.idTeam;
    data['title'] = this.title;
    data['type'] = this.type;
    data['channel'] = this.channel;
    data['ticket_id'] = this.ticketId;
    data['hasView'] = this.hasView;
    data['custom'] = this.custom;
    data['view'] = this.view;
    data['send'] = this.send;
    data['del_agent'] = this.delAgent;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['content'] = this.content;
    return data;
  }

  @override
  String toString() {
    return 'DataNotification(id: $id, groupid: $groupid, idUser: $idUser, idTeam: $idTeam, title: $title, type: $type, ticketId: $ticketId, channel: $channel, custom: $custom, view: $view, send: $send, delAgent: $delAgent, createdAt: $createdAt, updatedAt: $updatedAt, content: $content)';
  }
}
