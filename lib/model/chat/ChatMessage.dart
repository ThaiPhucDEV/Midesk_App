import 'dart:convert';

import 'package:isar/isar.dart';

import 'package:midesk/model/chat/MessageDetail.dart';
import 'package:midesk/service/isar_service/isar_service.dart';

import '../home/ticket/ticket/tags.dart';

part 'ChatMessage.g.dart';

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

@collection
class TimeStampChat {
  int timestamp;
  final Id id;
  TimeStampChat({this.timestamp = 0, this.id = -1});
  TimeStampChat.empty({this.timestamp = 0, this.id = -1});

  factory TimeStampChat.fromRawJson(Map<String, dynamic> jsonData) {
    return TimeStampChat(timestamp: jsonData['lasted_timestamp'] ?? 0);
  }

  @override
  String toString() => 'TimeStampChat(timestamp: $timestamp, id: $id)';
}

@collection
class ChatMessage {
  final bool seen;
  final Id id;
  // final List<Tags> tag;
  final int groupid;
  final String name;
  final String message;
  final int datecreate;
  final String phone;
  // final List<Tags> tag;
  final tag = IsarLinks<Tags>();
  final String type;
  final String email;
  final String channel;
  final String id_channel;
  final String id_page;
  final String id_key;
  final String avatar;
  final String assign_name;
  final int flag;
  ChatMessage.empty(
      {this.id = -1,
      this.seen = false,
      this.flag = -1,
      this.groupid = 0,
      this.name = '',
      this.message = '',
      this.datecreate = 0,
      this.phone = '',
      this.type = '',
      this.email = '',
      this.channel = '',
      this.id_channel = '',
      this.id_page = '',
      this.id_key = '',
      this.avatar = '',
      this.assign_name = ''});
  ChatMessage(
      {this.id = -1,
      this.seen = false,
      this.flag = -1,
      this.groupid = 0,
      this.name = '',
      this.message = '',
      this.datecreate = 0,
      this.phone = '',
      this.type = '',
      this.email = '',
      this.channel = '',
      this.id_channel = '',
      this.id_page = '',
      this.id_key = '',
      this.avatar = '',
      this.assign_name = ''});

  factory ChatMessage.fromRawJson(Map<String, dynamic> jsonData) {
    final chatMessage = ChatMessage(
        id: jsonData['id'] ?? 0,
        seen: jsonData['seen'] ?? false,
        groupid: jsonData['groupid'] ?? 0,
        name: jsonData['name'] ?? "",
        flag: jsonData['flag'] ?? -1,
        message: jsonData['message'] ?? "",
        datecreate: jsonData['datecreate'] ?? 0,
        phone: jsonData['phone'] ?? "",
        // tag: (jsonData['get_all_tag'] == null)
        //     ? []
        //     : (jsonData['get_all_tag'] as List)
        //         .map((e) => Tags.fromJson(e))
        //         .toList(),
        type: jsonData['type'] == null ? "" : (jsonData['type']),
        email: jsonData['email'] ?? "",
        channel: jsonData['channel'] ?? "",
        id_channel: jsonData['id_channel'] ?? "",
        id_page: jsonData['id_page'] ?? "",
        id_key: jsonData['key_id'] ?? jsonData['id_key'] ?? '',
        avatar: jsonData['link'] ?? "assets/images/userunknow.png",
        assign_name:
            jsonData['assign_name'] == null ? "" : (jsonData['assign_name']));

    final tags = (jsonData['get_all_tag'] == null)
        ? <Tags>[]
        : (jsonData['get_all_tag'] as List)
            .map((e) => Tags.fromJson(e))
            .toList();
    chatMessage.tag.addAll(tags);
    IsarService().saveAllChatMessage(tags, chatMessage);
    // IsarService().openDB().then((value) {
    //   value.writeTxnSync(() {
    //     value.tags.putAllSync(tags);
    //     value.chatMessages.putSync(chatMessage);
    //   });
    // });

    print(tags);

    return chatMessage;
  }
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "name": name,
      "message": message,
      "datecreate": datecreate,
      "phone": phone,
      "seen": seen,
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
