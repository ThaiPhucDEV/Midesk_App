class Message {
  final int? id;
  final int? groupid;
  final String? channel;
  final String? name; 
  final String? message;
  final String? type;
  final String? status;
  final int? userId;
  final int? reply;
  final String? item;

  const Message({
    this.id,
    this.groupid,
    this.channel,
    this.name,
    this.message,
    this.type,
    this.status,
    this.userId,
    this.reply,
    this.item,
  });

  factory Message.fromRawJson(Map<String, dynamic> jsonData) {
    print("==================== Message.fromRawJson jsonData ==================== ");
    print(jsonData);
    return Message(
        id: jsonData['id'],
        groupid: jsonData['groupid'],
        channel: jsonData['channel'],
        name: jsonData['name'],
        message: jsonData['message'],
        type: jsonData['type'],
        status: jsonData['status'],
        userId: jsonData['userId'],
        reply: jsonData['reply'], item: jsonData['item']);
  }
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "channel": channel,
      "name": name,
      "message": message,
      "type": type,
      "status": status,
      "userId": userId,
      "reply": reply,
      "item": item,
    };
  }
}
