class Activities {
  Activities({this.data = const []});
  const Activities.empty({this.data = const []});
  factory Activities.fromJson(dynamic json) {
    return Activities(
        data: (json['data'] as List).map((e) => Activity.fromJson(e)).toList());
  }
  final List<Activity> data;

  @override
  String toString() {
    return 'Activities{data: $data}';
  }

  Activities copyWith({
    List<Activity>? data,
  }) =>
      Activities(data: data ?? this.data);
}

class Activity {
  int? id;
  int? contactId;
  int? groupid;
  String? channel;
  String? title;
  String? content;
  int? ticketId;
  int? createdAt;
  Activity({
    this.id,
    this.contactId,
    this.groupid,
    this.channel,
    this.title,
    this.content,
    this.ticketId,
    this.createdAt,
  });

  @override
  String toString() {
    return 'Data{id: $id, contactId: $contactId, groupid: $groupid, channel: $channel, title: $title, content: $content, ticketId: $ticketId, createdAt: $createdAt}';
  }

  Activity.fromJson(dynamic json) {
    id = json['id'] ?? 0;
    contactId = json['contact_id'] ?? 0;
    groupid = json['groupid'] ?? 0;
    channel = json['channel'] ?? '';
    title = json['title'] ?? '';
    content = json['content'] ?? '';
    ticketId = json['ticket_id'] ?? 0;
    createdAt = json['created_at'] ?? 0;
  }
  Activity copyWith(
      {int? id,
      int? contactId,
      int? groupid,
      String? channel,
      String? title,
      String? content,
      int? ticketId,
      int? createdAt}) {
    return Activity(
        id: id ?? this.id,
        contactId: contactId ?? this.contactId,
        groupid: groupid ?? this.groupid,
        channel: channel ?? this.channel,
        title: title ?? this.title,
        content: content ?? this.content,
        ticketId: ticketId ?? this.ticketId,
        createdAt: createdAt ?? this.createdAt);
  }
}
