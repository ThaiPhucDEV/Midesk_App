// To parse this JSON data, do
//
//     final topLevel = topLevelFromJson(jsonString);

class Content {
  String message;
  String item;
  List<String?> url;
  String? title;
  String midId;
  String? photo;
  dynamic photos;
  String? link;
  dynamic photoIds;

  Content({
    this.message = '',
    this.item = '',
    this.url = const [],
    this.title = '',
    this.midId = '',
    this.photo = '',
    this.photos = '',
    this.link = '',
    this.photoIds = '',
  });

  factory Content.fromJson(Map<String, dynamic> json) => Content(
        message: json["message"] ?? "",
        item: json["item"] ?? "",
        url: json['url'] is String ? [''] : List<String?>.from(json["url"].map((x) => x)),
        title: json["title"] ?? "",
        midId: json["mid_id"],
        photo: json["photo"],
        photos: json["photos"],
        link: json["link"],
        photoIds: json["photo_ids"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "item": item,
        "url": List<dynamic>.from(url.map((x) => x)),
        "title": title,
        "mid_id": midId,
        "photo": photo,
        "photos": photos,
        "link": link,
        "photo_ids": photoIds,
      };
}

class PinMess {
  int id;
  int groupid;
  String keyId;
  Content content;
  int messageId;
  String createdAt;
  int createdBy;
  String createdName;
  int messageIndex;

  PinMess({
    required this.id,
    required this.groupid,
    required this.keyId,
    required this.content,
    required this.messageId,
    required this.createdAt,
    required this.createdBy,
    required this.createdName,
    required this.messageIndex,
  });
  @override
  String toString() {
    return 'PinMess{id: $id, groupid: $groupid, keyId: $keyId, content: $content, messageId: $messageId, createdAt: $createdAt, createdBy: $createdBy, createdName: $createdName, messageIndex: $messageIndex}';
  }

  factory PinMess.fromJson(Map<String, dynamic> json) {
    return PinMess(
      id: json["id"] ?? -1,
      groupid: json["groupid"] ?? -1,
      keyId: json["key_id"] ?? "",
      content: json["content"] != null ? Content.fromJson(json["content"]) : Content(),
      messageId: json["message_id"] ?? -1,
      createdAt: json["created_at"] ?? "",
      createdBy: json["created_by"] ?? -1,
      createdName: json["created_name"] ?? "",
      messageIndex: json["message_index"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "groupid": groupid,
        "key_id": keyId,
        "content": content,
        "message_id": messageId,
        "created_at": createdAt,
        "created_by": createdBy,
        "created_name": createdName,
        "message_index": messageIndex,
      };
}
