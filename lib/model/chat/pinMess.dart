// To parse this JSON data, do
//
//     final topLevel = topLevelFromJson(jsonString);
class PinMess {
  int id;
  int groupid;

  @override
  String toString() {
    return 'PinMess{id: $id, groupid: $groupid, keyId: $keyId, content: $content, messageId: $messageId, createdAt: $createdAt, createdBy: $createdBy, createdName: $createdName, messageIndex: $messageIndex}';
  }

  String keyId;
  String content;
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

  factory PinMess.fromJson(Map<String, dynamic> json) => PinMess(
        id: json["id"] ?? -1,
        groupid: json["groupid"] ?? -1,
        keyId: json["key_id"] ?? "",
        content: json["content"] ?? "",
        messageId: json["message_id"] ?? -1,
        createdAt: json["created_at"] ?? "",
        createdBy: json["created_by"] ?? -1,
        createdName: json["created_name"] ?? "",
        messageIndex: json["message_index"] ?? -1,
      );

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
