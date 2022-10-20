import 'dart:convert';

class ResponseMessage {
  Data data;

  ResponseMessage({required this.data});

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
  Users? users;
  ChatContact? chatContact;
  ResponseDataMessage? responseDataMessage;

  Data({this.users, this.chatContact, this.responseDataMessage});

  factory Data.fromRawJson(Map<String, dynamic> jsonData) {
    return Data(
        users: jsonData['user'] == null
            ? null
            : (Users.fromRawJson(jsonData['user'])),
        chatContact: jsonData['chat_contact'] != null
            ? ChatContact.fromRawJson(jsonData['chat_contact'])
            : null,
        responseDataMessage: jsonData['chat_data'] == null
            ? null
            : (ResponseDataMessage.fromRawJson(jsonData['chat_data'])));
  }
  Map<String, dynamic> toJson() {
    return {
      "user": users,
      "chat_contact": chatContact,
      "chat_data": responseDataMessage,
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
  final String gender;
  final String avatar;
  final String phone;
  final String email;
  final String address;
  final String birthday;
  final String facebook_name;
  final String zalo_name;
  final String zalo_avatar;

  ChatContact({
    required this.id,
    required this.groupid,
    required this.contact_id,
    required this.firstname,
    required this.lastname,
    required this.fullname,
    required this.gender,
    required this.avatar,
    required this.phone,
    required this.email,
    required this.address,
    required this.birthday,
    required this.facebook_name,
    required this.zalo_name,
    required this.zalo_avatar,
  });

  factory ChatContact.fromRawJson(Map<String, dynamic> jsonData) {
    return ChatContact(
        id: jsonData['id'] == null ? 0 : (jsonData['id']),
        groupid: jsonData['groupid'] == null ? 0 : (jsonData['groupid']),
        contact_id:
            jsonData['contact_id'] == null ? "" : (jsonData['contact_id']),
        firstname: jsonData['firstname'] == null ? "" : (jsonData['firstname']),
        lastname: jsonData['lastname'] == null ? "" : (jsonData['lastname']),
        fullname: jsonData['fullname'] == null ? "" : (jsonData['fullname']),
        gender: jsonData['gender'] == null ? "" : (jsonData['gender']),
        avatar: jsonData['avatar'] == null ? "" : (jsonData['avatar']),
        phone: jsonData['phone'] == null ? "" : (jsonData['phone']),
        email: jsonData['email'] == null ? "" : (jsonData['email']),
        address: jsonData['address'] == null ? "" : (jsonData['address']),
        birthday: jsonData['birthday'] == null ? "" : (jsonData['birthday']),
        facebook_name: jsonData['facebook_name'] == null
            ? ""
            : (jsonData['facebook_name']),
        zalo_name: jsonData['zalo_name'] == null ? "" : (jsonData['zalo_name']),
        zalo_avatar:
            jsonData['zalo_avatar'] == null ? "" : (jsonData['zalo_avatar']));
  }
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "contact_id": contact_id,
      "firstname": firstname,
      "lastname": lastname,
      "fullname": fullname,
      "gender": gender,
      "avatar": avatar,
      "phone": phone,
      "email": email,
      "address": address,
      "birthday": birthday,
      "facebook_name": facebook_name,
      "zalo_name": zalo_name,
      "zalo_avatar": zalo_avatar,
    };
  }
}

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
        data:
            ((jsonData['data'] == [] ? [] : jsonData['data']) as List<dynamic>)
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

// import 'dart:convert';

// class ResponseDataMessage {
//   final int current_page;
//   final List<Message> data;

//   const ResponseDataMessage({
//     required this.current_page,
//     required this.data,
//   });

//   ResponseDataMessage copyWith({
//     int? current_page,
//     List<Message>? data,
//   }) {
//     return ResponseDataMessage(
//       current_page: current_page ?? this.current_page,
//       data: data ?? this.data,
//     );
//   }

//   factory ResponseDataMessage.init() {
//     return const ResponseDataMessage(current_page: 1, data: []);
//   }

//   set data(List<Message> newData) {
//     data.addAll(newData);
//   }

//   factory ResponseDataMessage.fromRawJson(Map<String, dynamic> jsonData) {
//     return ResponseDataMessage(
//         current_page:
//             jsonData['current_page'] == null ? 0 : (jsonData['current_page']),
//         data: ((jsonData['data'] ?? []) as List<dynamic>)
//             .map((e) => Message.fromRawJson(e))
//             .toList());
//   }
//   Map<String, dynamic> toJson() {
//     return {
//       "current_page": current_page,
//       "data": data,
//     };
//   }
// }

// class Message {
//   final int? id;
//   final int? groupid;
//   final String? channel;
//   final String? name;
//   final String? item;
//   final String? message;
//   final int? datecreate;
//   final String? type;
//   final String? status;
//   final int? reply;
//   final String? url;

//   Message({
//     this.id,
//     this.groupid,
//     this.channel,
//     this.name,
//     this.item,
//     this.message,
//     this.datecreate,
//     this.type,
//     this.status,
//     this.reply,
//     this.url,
//   });

//   Message copyWith({
//     int? id,
//     int? groupid,
//     String? channel,
//     String? name,
//     String? item,
//     String? message,
//     int? datecreate,
//     String? type,
//     String? status,
//     int? reply,
//     String? url,
//   }) {
//     return Message(
//       id: this.id,
//       groupid: this.groupid,
//       channel: this.channel,
//       name: this.name,
//       item: this.item,
//       message: this.message,
//       datecreate: this.datecreate,
//       type: this.type,
//       status: this.status,
//       reply: this.reply,
//     );
//   }

//   factory Message.fromRawJson(Map<dynamic, dynamic> jsonData) {
//     return Message(
//         id: jsonData['id'],
//         groupid: jsonData['groupid'],
//         channel: jsonData['channel'],
//         name: jsonData['name'],
//         item: jsonData['item'],
//         message: jsonData['message'],
//         datecreate: jsonData['datecreate'],
//         type: jsonData['type'],
//         status: jsonData['status'],
//         reply: jsonData['reply'],
//         url: jsonData['url'] == null ? '' : (jsonData['url']));
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       "id": id,
//       "groupid": groupid,
//       "channel": channel,
//       "name": name,
//       "item": item,
//       "message": message,
//       "datecreate": datecreate,
//       "type": type,
//       "status": status,
//       "reply": reply,
//       "url": url,
//     };
//   }

//   toList() {}
// }
