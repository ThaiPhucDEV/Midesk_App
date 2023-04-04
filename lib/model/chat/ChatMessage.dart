import 'dart:convert';

import 'package:midesk/model/chat/MessageDetail.dart';

class DataMessage {
  final int current_page;
  final List<ChatMessage> data;

  const DataMessage({
    required this.current_page,
    required this.data,
  });

  DataMessage copyWith({
    int? current_page,
    List<ChatMessage>? data,
  }) {
    return DataMessage(
      current_page: current_page ?? this.current_page,
      data: data ?? this.data,
    );
  }

  factory DataMessage.init() {
    return const DataMessage(current_page: 1, data: []);
  }

  set data(List<ChatMessage> newData) {
    data.addAll(newData);
  }

  factory DataMessage.fromRawJson(Map<String, dynamic> jsonData) {
    return DataMessage(
        current_page: jsonData['current_page'],
        data: (jsonData['data'] as List<dynamic>)
            .map((e) => ChatMessage.fromRawJson(e))
            .toList());
  }
  Map<String, dynamic> toJson() {
    return {
      "current_page": current_page,
      "data": data,
    };
  }
}

class ChatMessage {
  final int? id;
  final int? groupid;
  final String? name;
  final String? message;
  final int? datecreate;
  final String? phone;
  final List<dynamic>? tag;
  final String? type;
  final String? email;
  final String? channel;
  final String? id_channel;
  final String? id_page;
  final String id_key;
  final String? avatar;
  final String? assign_name;

  ChatMessage(
      {this.id,
      this.groupid,
      this.name,
      this.message,
      this.datecreate,
      this.phone,
      this.tag,
      this.type,
      this.email,
      this.channel,
      this.id_channel,
      this.id_page,
      this.id_key = '',
      this.avatar,
      this.assign_name});

  factory ChatMessage.fromRawJson(Map<String, dynamic> jsonData) {
    return ChatMessage(
        id: jsonData['id'],
        groupid: jsonData['groupid'],
        name: jsonData['name'],
        message: jsonData['message'],
        datecreate: jsonData['datecreate'],
        phone: jsonData['phone'],
        tag: jsonData['tag'] == null ? [] : (jsonData['tag']),
        type: jsonData['type'] == null ? "" : (jsonData['type']),
        email: jsonData['email'],
        channel: jsonData['channel'],
        id_channel: jsonData['id_channel'],
        id_page: jsonData['id_page'],
        id_key: jsonData['key_id'] ?? jsonData['id_key'] ?? '',
        avatar: jsonData['avatar'] == null
            ? "https://dev2022.midesk.vn/upload/images/userthumb/no_user_photo-v1.jpg"
            : (jsonData['avatar']),
        assign_name:
            jsonData['assign_name'] == null ? "" : (jsonData['assign_name']));
  }
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "name": name,
      "message": message,
      "datecreate": datecreate,
      "phone": phone,
      "tag": tag,
      "type": type,
      "email": email,
      "channel": channel,
      "id_channel": id_channel,
      "id_page": id_page,
      "id_key": id_key,
      "avatar": avatar,
      "assign_name": assign_name
    };
  }

  @override
  String toString() {
    return 'ChatMessage(id: $id, groupid: $groupid, name: $name, message: $message, datecreate: $datecreate, phone: $phone, tag: $tag, type: $type, email: $email, channel: $channel, id_channel: $id_channel, id_page: $id_page, id_key: $id_key, avatar: $avatar, assign_name: $assign_name)';
  }
}
