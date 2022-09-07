import 'dart:convert';

class ResponseDataMessage {
  final int current_page;
  final List<Message> data;

  const ResponseDataMessage({
    required this.current_page,
    required this.data,
  });

  ResponseDataMessage copyWith({
    int? current_page,
    List<Message>? data,
  }) {
    return ResponseDataMessage(
      current_page: current_page ?? this.current_page,
      data: data ?? this.data,
    );
  }

  factory ResponseDataMessage.init() {
    return const ResponseDataMessage(current_page: 1, data: []);
  }

  set data(List<Message> newData) {
    data.addAll(newData);
  }

  factory ResponseDataMessage.fromRawJson(Map<String, dynamic> jsonData) {
    return ResponseDataMessage(
        current_page:
            jsonData['current_page'] == null ? 0 : (jsonData['current_page']),
        data: ((jsonData['data'] ?? []) as List<dynamic>)
            .map((e) => Message.fromRawJson(e))
            .toList());
  }
  Map<String, dynamic> toJson() {
    return {
      "current_page": current_page,
      "data": data,
    };
  }
}

class Message {
  final int? id;
  final int? groupid;
  final String? channel;
  final String? name;
  final String? item;
  final String? message;
  final int? datecreate;
  final String? type;
  final String? status;
  final int? reply;
  final String? url;

  Message({
    this.id,
    this.groupid,
    this.channel,
    this.name,
    this.item,
    this.message,
    this.datecreate,
    this.type,
    this.status,
    this.reply,
    this.url,
  });

  Message copyWith({
    int? id,
    int? groupid,
    String? channel,
    String? name,
    String? item,
    String? message,
    int? datecreate,
    String? type,
    String? status,
    int? reply,
    String? url,
  }) {
    return Message(
      id: this.id,
      groupid: this.groupid,
      channel: this.channel,
      name: this.name,
      item: this.item,
      message: this.message,
      datecreate: this.datecreate,
      type: this.type,
      status: this.status,
      reply: this.reply,
    );
  }

  factory Message.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Message(
        id: jsonData['id'],
        groupid: jsonData['groupid'],
        channel: jsonData['channel'],
        name: jsonData['name'],
        item: jsonData['item'],
        message: jsonData['message'],
        datecreate: jsonData['datecreate'],
        type: jsonData['type'],
        status: jsonData['status'],
        reply: jsonData['reply'],
        url: jsonData['url'] == null ? '' : (jsonData['url']));
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "channel": channel,
      "name": name,
      "item": item,
      "message": message,
      "datecreate": datecreate,
      "type": type,
      "status": status,
      "reply": reply,
      "url": url,
    };
  }

  toList() {}
}
