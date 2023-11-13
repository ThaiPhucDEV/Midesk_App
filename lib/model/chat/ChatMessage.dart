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
class ChatMessage {
  bool seen;
  int id;
  int groupid;
  String name;
  String message;
  int datecreate;
  String phone;
  //   List<Tags> tag;
  List<Tags> tags;
  String type;
  String typeChat;
  String email;
  String channel;
  String id_channel;
  String id_page;
  String id_key;
  Id get hashedKey => fastHash(id_key);
  String avatar;
  String assign_name;
  int flag;
  int reply;
  int countNew;
  ChatMessage.empty(
      {this.id = -1,
      this.seen = false,
      this.flag = 0,
      this.groupid = 0,
      this.name = '',
      this.message = '',
      this.tags = const [],
      this.datecreate = 0,
      this.phone = '',
      this.type = '',
      this.email = '',
      this.reply = -1,
      this.countNew = -1,
      this.typeChat = '',
      this.channel = '',
      this.id_channel = '',
      this.id_page = '',
      this.id_key = '',
      this.avatar = '',
      this.assign_name = ''});
  ChatMessage(
      {this.id = -1,
      this.seen = false,
      this.flag = 0,
      this.groupid = 0,
      this.reply = -1,
      this.name = '',
      this.typeChat = '',
      this.message = '',
      this.datecreate = 0,
      this.countNew = 0,
      this.phone = '',
      this.type = '',
      this.email = '',
      this.channel = '',
      this.id_channel = '',
      this.id_page = '',
      this.id_key = '',
      this.avatar = '',
      this.tags = const [],
      this.assign_name = ''});
  int fastHash(String string) {
    var hash = 0xcbf29ce484222325;
    var i = 0;
    while (i < string.length) {
      final codeUnit = string.codeUnitAt(i++);
      hash ^= codeUnit >> 8;
      hash *= 0x100000001b3;
      hash ^= codeUnit & 0xFF;
      hash *= 0x100000001b3;
    }

    return hash;
  }

  static String encode(List<ChatMessage> musics) => json.encode(
        musics.map<Map<String, dynamic>>((e) => ChatMessage.toMap(e)).toList(),
      );

  static List<ChatMessage> decode(String data) =>
      (json.decode(data) as List<dynamic>)
          .map<ChatMessage>((item) => ChatMessage.fromRawJson(item))
          .toList();

  static Map<String, dynamic> toMap(ChatMessage e) {
    return {
      'seen': e.seen,
      'id': e.id,
      'groupid': e.groupid,
      'name': e.name,
      'message': e.message,
      'datecreate': e.datecreate,
      'phone': e.phone,
      'tags': e.tags.map((x) => x.toJson()).toList(),
      'type': e.type,
      'typeChat': e.typeChat,
      'email': e.email,
      'channel': e.channel,
      'id_channel': e.id_channel,
      'id_page': e.id_page,
      'id_key': e.id_key,
      'avatar': e.avatar,
      'assign_name': e.assign_name,
      'flag': e.flag,
      'reply': e.reply,
      'countNew': e.countNew,
    };
  }

  factory ChatMessage.fromRawJson(Map<String, dynamic> jsonData) {
    String input = jsonData['channel'];
    String result = '';
    String dataInit = jsonData['name'];
    switch (input) {
      case "zalo":
        result = jsonData['zalo_name'] ?? dataInit;
      case "chat":
        result = jsonData['chat_name'] ?? dataInit;
      case "facebook" || "youtube" || "videocall":
        result = jsonData['fb_name'] ?? dataInit;
      default:
        result = dataInit;
    }
    final chatMessage = ChatMessage(
        id: jsonData['id'] ?? 0,
        seen: jsonData['seen'] ?? false,
        groupid: jsonData['groupid'] ?? 0,
        name: result,
        flag: jsonData['flag'] ?? 0,
        reply: jsonData['reply'] ?? -1,
        typeChat: jsonData['type_chat'] ?? '',
        message: jsonData['message'] ?? "",
        datecreate: jsonData['datecreate'] ?? 0,
        phone: jsonData['phone'] ?? "",
        type: jsonData['type'] == null ? "" : (jsonData['type']),
        email: jsonData['email'] ?? "",
        channel: jsonData['channel'] ?? "",
        id_channel: jsonData['id_channel'] ?? jsonData['key_id'] ?? "",
        id_page: jsonData['id_page'] ?? "",
        countNew: jsonData['unread_count'] ?? 0,
        id_key: jsonData['type'] != 'comment'
            ? jsonData['key_id'] ??
                jsonData['id_key'] ??
                jsonData['id_channel'] ??
                ""
            : jsonData['id'].toString(),
        tags: (jsonData['get_all_tag'] == null)
            ? <Tags>[]
            : (jsonData['get_all_tag'] as List)
                .map((e) => Tags.fromJson(e))
                .toList(),
        avatar: jsonData['zalo_avatar'] ??
            jsonData['link'] ??
            jsonData['zalo_avatar_page'] ??
            "",
        assign_name:
            jsonData['assign_name'] == null ? "" : (jsonData['assign_name']));

    // final tags = (jsonData['get_all_tag'] == null)
    //     ? <Tags>[]
    //     : (jsonData['get_all_tag'] as List)
    //         .map((e) => Tags.fromJson(e))
    //         .toList();
    // tags.addAll(tags);
    IsarService().checkDataExists(chatMessage);
    // IsarService().saveAllTags(tags);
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
      "tag": tags,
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
    return 'ChatMessage( tag:$tags seen: $seen, id: $id, groupid: $groupid, name: $name, message: $message, datecreate: $datecreate, phone: $phone, type: $type, typeChat: $typeChat, email: $email, channel: $channel, id_channel: $id_channel, id_page: $id_page, id_key: $id_key, avatar: $avatar, assign_name: $assign_name, flag: $flag, reply: $reply)';
  }

  ChatMessage copyWith({
    bool? seen,
    int? id,
    int? groupid,
    String? name,
    String? message,
    int? datecreate,
    String? phone,
    List<Tags>? tags,
    String? type,
    String? typeChat,
    String? email,
    String? channel,
    String? id_channel,
    String? id_page,
    String? id_key,
    String? avatar,
    String? assign_name,
    int? flag,
    int? reply,
    int? countNew,
  }) {
    return ChatMessage(
      seen: seen ?? this.seen,
      id: id ?? this.id,
      groupid: groupid ?? this.groupid,
      name: name ?? this.name,
      message: message ?? this.message,
      datecreate: datecreate ?? this.datecreate,
      phone: phone ?? this.phone,
      tags: tags ?? this.tags,
      type: type ?? this.type,
      typeChat: typeChat ?? this.typeChat,
      email: email ?? this.email,
      channel: channel ?? this.channel,
      id_channel: id_channel ?? this.id_channel,
      id_page: id_page ?? this.id_page,
      id_key: id_key ?? this.id_key,
      avatar: avatar ?? this.avatar,
      assign_name: assign_name ?? this.assign_name,
      flag: flag ?? this.flag,
      reply: reply ?? this.reply,
      countNew: countNew ?? this.countNew,
    );
  }
}
