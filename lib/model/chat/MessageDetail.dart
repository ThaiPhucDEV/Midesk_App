// ignore_for_file: avoid_init_to_null

import 'dart:convert';

import 'package:flutter/foundation.dart';

class ResponseMessage {
  Data data;

  ResponseMessage({required this.data});

  // ResponseMessage.empty({this.data = const Data.empty()});

  factory ResponseMessage.fromJson(Map<String, dynamic> jsonData) {
    return ResponseMessage(data: Data.fromRawJson(jsonData['data']));
  }
  Map<String, dynamic> toJson() {
    return {
      "data": data,
    };
  }
}

//class parent
abstract class BaseMessenger {
  final String channel;
  final String message;
  final int groupid;
  final String pageId;
  final String keyId;
  final String idKey;
  final int userId;
  final String createdBy;
  final int id;
  final int reply;
  final dynamic name;
  final String item;
  final int datecreate;
  final String avatar;
  final String sender;
  const BaseMessenger.empty(
      {this.channel = '',
      this.message = '',
      this.item = '',
      this.avatar = '',
      this.datecreate = 0,
      this.idKey = '',
      this.groupid = 0,
      this.reply = 0,
      this.id = 0,
      this.name = 0,
      this.pageId = '',
      this.sender = '',
      this.keyId = '',
      this.userId = 0,
      this.createdBy = ''});
  BaseMessenger({
    required this.id,
    required this.idKey,
    required this.avatar,
    required this.reply,
    required this.datecreate,
    required this.item,
    required this.channel,
    required this.message,
    required this.groupid,
    required this.sender,
    required this.name,
    required this.pageId,
    required this.keyId,
    required this.userId,
    required this.createdBy,
  });

  factory BaseMessenger.fromJson(dynamic json) {
    if (json['channel'] == 'zalo')
      return ZaloMessenger.fromJson(json);
    else
      return FacebookMessenger.fromJson(json);
  }

  @override
  String toString() {
    return 'BaseMessenger(channel: $channel, message: $message, groupid: $groupid, pageId: $pageId, keyId: $keyId, userId: $userId, createdBy: $createdBy)';
  }
}

//send zalo
class ZaloMessenger extends BaseMessenger {
  ZaloMessenger({
    required super.avatar,
    required super.datecreate,
    required super.channel,
    required super.item,
    required super.name,
    required super.reply,
    required super.sender,
    required super.message,
    required super.groupid,
    required super.pageId,
    required super.id,
    required super.idKey,
    required super.keyId,
    required super.userId,
    required super.createdBy,
  });
  factory ZaloMessenger.fromJson(Map<String, dynamic> json) {
    return ZaloMessenger(
        datecreate: json['datecreate'] is int
            ? json['datecreate']
            : DateTime.tryParse(json['datecreate'])?.millisecondsSinceEpoch ??
                DateTime.now().millisecondsSinceEpoch,
        item: json['item'] ?? 'text',
        sender: json['sender'] ?? '',
        avatar: json['avatar'] ?? '',
        channel: json['channel'] ?? '',
        message: json['message'] ?? '',
        reply: json['reply'] ?? 0,
        name: json['name'] ?? '',
        id: json['id'] ?? 0,
        idKey: json['id_key'] ?? "",
        groupid: json['group_id'] ?? 0,
        pageId: json['page_id'] ?? '',
        keyId: json['key_id'] ?? "",
        userId: int.tryParse(json['user_id']) ?? 0, //??
        createdBy: json['created_by'] ?? "");
  }
}

//send fb
class FacebookMessenger extends BaseMessenger {
  final List<LinkImages> linkImages;
  FacebookMessenger({
    required super.item,
    required super.avatar,
    required super.sender,
    required super.datecreate,
    required super.channel,
    required super.name,
    required super.id,
    required super.idKey,
    required super.reply,
    required super.message,
    required super.groupid,
    required super.pageId,
    required super.keyId,
    required super.userId,
    required super.createdBy,
    required this.linkImages,
  });

  factory FacebookMessenger.fromJson(Map<String, dynamic> json) {
    return FacebookMessenger(
      item: json['item'] ?? '',
      idKey: json['id_key'] ?? '',
      avatar: json['avatar'] ?? '',
      sender: json['sender'] ?? '',
      datecreate: json['datecreate'] is int
          ? json['datecreate']
          : DateTime.tryParse(json['datecreate'])?.millisecondsSinceEpoch ??
              DateTime.now().millisecondsSinceEpoch,
      channel: json['channel'] ?? '',
      name: json['name'] ?? 0,
      id: json['id'] ?? 0,
      reply: json['reply'] ?? 0,
      message: json['message'] ?? "",
      groupid: json['group_id'] ?? 0,
      pageId: json['page_id'] ?? "",
      keyId: json['key_id'] ?? "",
      userId: int.tryParse(json['user_id']) ?? 0,
      createdBy: json['created_by'] ?? "",
      linkImages: (json['link_images'] != null)
          ? (json['link_images'] as List)
              .map((e) => LinkImages.fromJson(e))
              .toList()
          : [],
    );
  }

  @override
  String toString() => 'FacebookMessenger(linkImages: $linkImages)';
}

class LinkImages {
  final String urlImage;

  LinkImages({required this.urlImage});
  LinkImages.emprty({this.urlImage = ''});
  factory LinkImages.fromJson(Map<String, dynamic> json) {
    return LinkImages(urlImage: json['urlImage']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['urlImage'] = this.urlImage;
    return data;
  }
}

class Data {
  //// ChatContact? chatContact;
  ChatData? chatData;

  Data({this.chatData}); ////this.chatContact

  factory Data.fromRawJson(Map<String, dynamic> jsonData) {
    print(jsonData['chat_data']);

    return Data(
        //// chatContact: jsonData['chat_contact'] != null
        ////     ? ChatContact.fromRawJson(jsonData['chat_contact'])
        ////     : const ChatContact.empty(),
        chatData: ChatData.fromRawJson(jsonData['chat_data']));
  }
  Map<String, dynamic> toJson() {
    return {
      //// "chat_contact": chatContact,
      "chat_data": chatData,
    };
  }
}

class ChatContact {
  final int id;
  final int groupid;
  final String contact_id;
  final String firstname;
  final String lastname;
  final String fullname;
  final String relation_title;
  final String gender;
  final String avatar;
  final List<dynamic> phone;
  final String position;
  final String email;
  final String address;
  final String birthday;
  final String facebook_name;
  final String zalo_name;
  final String zalo_avatar;
  final Group group;
  final List<Company> company;
  final List<Relationship> relation;
  final List<Tag> tag_list;
  final List<Owner> owner;

  const ChatContact.empty({
    this.id = 0,
    this.groupid = 0,
    this.contact_id = '',
    this.firstname = '',
    this.lastname = '',
    this.fullname = '',
    this.relation_title = '',
    this.gender = '',
    this.avatar = '',
    this.phone = const [],
    this.position = '',
    this.email = '',
    this.address = '',
    this.birthday = '',
    this.facebook_name = '',
    this.zalo_name = '',
    this.zalo_avatar = '',
    this.group = const Group.empty(),
    this.company = const [],
    this.relation = const [],
    this.tag_list = const [],
    this.owner = const [],
  });
  ChatContact(
      {required this.id,
      required this.groupid,
      required this.contact_id,
      required this.firstname,
      required this.lastname,
      required this.fullname,
      required this.relation_title,
      required this.gender,
      required this.avatar,
      required this.phone,
      required this.position,
      required this.email,
      required this.address,
      required this.birthday,
      required this.facebook_name,
      required this.zalo_name,
      required this.zalo_avatar,
      required this.group,
      required this.company,
      required this.relation,
      required this.tag_list,
      required this.owner});
  factory ChatContact.fromRawJson(Map<String, dynamic> jsonData) {
    return ChatContact(
        id: jsonData['id'] == null ? 0 : (jsonData['id']),
        groupid: jsonData['groupid'] == null ? 0 : (jsonData['groupid']),
        contact_id:
            jsonData['contact_id'] == null ? "" : (jsonData['contact_id']),
        firstname: jsonData['firstname'] == null ? "" : (jsonData['firstname']),
        lastname: jsonData['lastname'] == null ? "" : (jsonData['lastname']),
        fullname: jsonData['fullname'] == null ? "" : (jsonData['fullname']),
        relation_title: jsonData['relation_title'] == null
            ? ""
            : (jsonData['relation_title']),
        gender: jsonData['gender'] == null ? "" : (jsonData['gender']),
        avatar: jsonData['avatar'] == null ? "" : (jsonData['avatar']),
        phone: jsonData['phone'] == null ? [] : (jsonData['phone']),
        position: jsonData['position'] == null ? "" : (jsonData['position']),
        email: jsonData['email'] == null ? "" : (jsonData['email']),
        address: jsonData['address'] == null ? "" : (jsonData['address']),
        birthday: jsonData['birthday'] == null ? "" : (jsonData['birthday']),
        facebook_name: jsonData['facebook_name'] == null
            ? ""
            : (jsonData['facebook_name']),
        zalo_name: jsonData['zalo_name'] == null ? "" : (jsonData['zalo_name']),
        zalo_avatar:
            jsonData['zalo_avatar'] == null ? "" : (jsonData['zalo_avatar']),
        group: Group.fromRawJson((jsonData['group'] ?? "")),
        company: (jsonData['company'] as List<dynamic>)
            .map((e) => Company.fromRawJson(e))
            .toList(),
        relation: (jsonData['relation'] as List<dynamic>)
            .map((e) => Relationship.fromRawJson(e))
            .toList(),
        tag_list: (jsonData['tag_list'] as List<dynamic>)
            .map((e) => Tag.fromRawJson(e))
            .toList(),
        owner: (jsonData['owner'] as List<dynamic>)
            .map((e) => Owner.fromRawJson(e))
            .toList());
  }
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "contact_id": contact_id,
      "firstname": firstname,
      "lastname": lastname,
      "fullname": fullname,
      "relation_title": relation_title,
      "gender": gender,
      "avatar": avatar,
      "phone": phone,
      "position": position,
      "email": email,
      "address": address,
      "birthday": birthday,
      "facebook_name": facebook_name,
      "zalo_name": zalo_name,
      "zalo_avatar": zalo_avatar,
      "group": group,
      "company": company,
      "relation": relation,
      "tag_list": tag_list,
      "owner": owner
    };
  }
}

class ChatData {
  final List<BaseMessenger> data;

  const ChatData({
    required this.data,
  });

  ChatData copyWith({
    List<BaseMessenger>? data,
  }) {
    return ChatData(
      data: data ?? this.data,
    );
  }

  factory ChatData.init() {
    return const ChatData(data: []);
  }

  set data(List<BaseMessenger> newData) {
    data.addAll(newData);
  }

  factory ChatData.fromRawJson(dynamic jsonData) {
    //List<List> jsonData
    jsonData as List<dynamic>;
    List<BaseMessenger> data = [];

    jsonData.forEach((e) {
      e as List;
      print('chat data from json');
      print(e);
      final messages = e.map((data) => BaseMessenger.fromJson(data)).toList();

      data.addAll(messages);
    });

    return ChatData(data: data);
  }
  Map<String, dynamic> toJson() {
    return {
      "data": data,
    };
  }
}

// ===================================================
class Users {
  final String? fullname;
  final int? groupid;
  final int? datecreate;
  final String? picture;

  Users({
    this.fullname,
    this.groupid,
    this.datecreate,
    this.picture,
  });

  factory Users.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Users(
        fullname: jsonData['fullname'],
        groupid: jsonData['groupid'],
        datecreate: jsonData['datecreate'],
        picture: jsonData['picture']);
  }

  Map<String, dynamic> toJson() {
    return {
      "fullname": fullname,
      "groupid": groupid,
      "datecreate": datecreate,
      "picture": picture,
    };
  }
}

class Group {
  final int id;
  final String group_name;
  final int group_type;

  Group({this.id = 0, this.group_name = '', this.group_type = 0});
  const Group.empty({this.id = 0, this.group_name = '', this.group_type = 0});
  factory Group.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Group(
        id: jsonData['id'],
        group_name: jsonData['group_name'],
        group_type: jsonData['group_type']);
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "group_name": group_name,
      "group_type": group_type,
    };
  }
}

class Company {
  final String fullname;
  final String phone;
  final String email;

  Company({required this.fullname, required this.phone, required this.email});

  factory Company.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Company(
        fullname: jsonData['fullname'],
        phone: jsonData['phone'],
        email: jsonData['email']);
  }

  Map<String, dynamic> toJson() {
    return {
      "fullname": fullname,
      "phone": phone,
      "email": email,
    };
  }
}

class Relationship {
  final int id;
  final String relation_title;
  final String relation_color;

  Relationship(
      {required this.id,
      required this.relation_title,
      required this.relation_color});

  factory Relationship.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Relationship(
        id: jsonData['id'],
        relation_title: jsonData['relation_title'],
        relation_color: jsonData['relation_color']);
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "relation_title": relation_title,
      "relation_color": relation_color,
    };
  }
}

class Tag {
  final int id;
  final String name;
  final String color;

  Tag({required this.id, required this.name, required this.color});

  factory Tag.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Tag(
        id: jsonData['id'], name: jsonData['name'], color: jsonData['color']);
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "color": color,
    };
  }
}

class Owner {
  final int id;
  final int groupid;
  final String agent_name;

  Owner({required this.id, required this.groupid, required this.agent_name});

  factory Owner.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Owner(
        id: jsonData['id'],
        groupid: jsonData['groupid'],
        agent_name: jsonData['agent_name']);
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "agent_name": agent_name,
    };
  }
}
