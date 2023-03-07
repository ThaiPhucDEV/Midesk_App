// ignore_for_file: avoid_init_to_null

import 'dart:convert';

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

class Data {
  //Users? users;
  ChatContact? chatContact;
  ChatData? chatData;

  //const Data.empty({this.users = const []});

  Data({this.chatContact, this.chatData});
  // const Data.empty(
  //     {this.chatContact = const ChatContact.empty(),
  //     this.responseDataMessage = const ResponseDataMessage.empty()});

  factory Data.fromRawJson(Map<String, dynamic> jsonData) {
    print(jsonData['chat_data']);
    // List<List<dynamic>> chatDat = jsonData['chat_data'] == null
    //     ? []
    //     : jsonData['chat_data'] as List<List>;

    // print(chatDat);

    // var chatDatResult = chatDat.reduce((value, element) {
    //   value.addAll(element);
    //   return value;
    // });

    return Data(
        // users: jsonData['user'] == []
        //     ? null
        //     : (Users.fromRawJson(jsonData['user'])),
        chatContact: jsonData['chat_contact'] != null
            ? ChatContact.fromRawJson(jsonData['chat_contact'])
            : null,
        chatData: ChatData.fromRawJson(jsonData['chat_data']));
  }
  Map<String, dynamic> toJson() {
    return {
      //"user": users,
      "chat_contact": chatContact,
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
  // const ChatContact.empty(
  //     {this.chatContact = const ChatContact.empty(),
  //     this.responseDataMessage = const ResponseDataMessage.empty()});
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
  final int current_page;
  final List<MessageDetail> data;

  const ChatData({
    required this.current_page,
    required this.data,
  });

  ChatData copyWith({
    int? current_page,
    List<MessageDetail>? data,
  }) {
    return ChatData(
      current_page: current_page ?? this.current_page,
      data: data ?? this.data,
    );
  }

  factory ChatData.init() {
    return const ChatData(current_page: 1, data: []);
  }

  set data(List<MessageDetail> newData) {
    data.addAll(newData);
  }

  factory ChatData.fromRawJson(dynamic jsonData) {
    //List<List> jsonData
    jsonData as List<dynamic>;
    List<MessageDetail> data = [];

    jsonData.forEach((e) {
      e as List;
      print(e);
      final messages =
          e.map((data) => MessageDetail.fromRawJson(data)).toList();

      data.addAll(messages);
    });

    return ChatData(current_page: 0, data: data);
  }
  Map<String, dynamic> toJson() {
    return {
      "current_page": current_page,
      "data": data,
    };
  }
}

class MessageDetail {
  final int? id;
  final int? groupid;
  final String? channel;
  final String? name;
  final String? item;
  final String? message;
  final int datecreate;
  final String? type;
  final String? status;
  final int? reply;
  final String? url;

  MessageDetail({
    this.id,
    this.groupid,
    this.channel,
    this.name,
    this.item,
    this.message,
    this.datecreate = 0,
    this.type,
    this.status,
    this.reply,
    this.url,
  });

  MessageDetail copyWith({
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
    return MessageDetail(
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

  factory MessageDetail.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return MessageDetail(
        id: jsonData['id'],
        groupid: jsonData['groupid'],
        channel: jsonData['channel'],
        name: jsonData['name'],
        item: jsonData['item'],
        message: jsonData['message'],
        datecreate: DateTime.tryParse(jsonData['datecreate'] ?? '')
                ?.microsecondsSinceEpoch ??
            8640000000000000 - 100,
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
  final int? id;
  final String? group_name;
  final int? group_type;

  Group({this.id, this.group_name, this.group_type});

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
