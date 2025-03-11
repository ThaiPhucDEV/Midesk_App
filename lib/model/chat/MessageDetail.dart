// ignore_for_file: avoid_init_to_null
import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:html/dom.dart';
import 'package:isar/isar.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import '../home/contacts/contact.dart';
import '../home/ticket/ticket/tags.dart';
import 'ChatMessage.dart';

part 'MessageDetail.g.dart';

class ResponseMessage {
  Data data;
  ResponseMessage({required this.data});
  // const ResponseMessage.empty({this.data = const Data.empty()});

  factory ResponseMessage.fromJson(Map<String, dynamic> jsonData) {
    return ResponseMessage(data: (jsonData['data'] == [] || jsonData['data'].isEmpty) ? Data() : Data.fromRawJson(jsonData['data']));
  }
  Map<String, dynamic> toJson() {
    return {"data": data};
  }

  @override
  String toString() => 'ResponseMessage(data: $data)';
}

@Collection(inheritance: false)
class BaseMessenger extends Equatable {
  int isLike;
  int isHidden;
  String commentId;
  String channel;
  String message;
  int groupid;
  String pageId;
  String keyId;
  String photo;
  String idKey;
  int userId;
  String createdBy;
  Id id;
  int reply;
  int replyby;
  String name;
  String item;
  int datecreate;
  String avatar;
  String sender;
  String link;
  String type;
  List<String> image;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      super == other &&
          other is BaseMessenger &&
          runtimeType == other.runtimeType &&
          channel == other.channel &&
          message == other.message &&
          groupid == other.groupid &&
          pageId == other.pageId &&
          keyId == other.keyId &&
          photo == other.photo &&
          idKey == other.idKey &&
          userId == other.userId &&
          createdBy == other.createdBy &&
          id == other.id &&
          reply == other.reply &&
          replyby == other.replyby &&
          name == other.name &&
          item == other.item &&
          datecreate == other.datecreate &&
          avatar == other.avatar &&
          sender == other.sender &&
          link == other.link &&
          image == other.image;

  @override
  int get hashCode =>
      super.hashCode ^
      channel.hashCode ^
      message.hashCode ^
      groupid.hashCode ^
      pageId.hashCode ^
      keyId.hashCode ^
      photo.hashCode ^
      idKey.hashCode ^
      userId.hashCode ^
      createdBy.hashCode ^
      id.hashCode ^
      reply.hashCode ^
      replyby.hashCode ^
      name.hashCode ^
      item.hashCode ^
      datecreate.hashCode ^
      avatar.hashCode ^
      sender.hashCode ^
      link.hashCode ^
      image.hashCode;

  BaseMessenger.empty(
      {this.channel = '',
      this.isLike = 0,
      this.isHidden = 0,
      this.commentId = '',
      this.type = '',
      this.link = '',
      this.message = '',
      this.item = '',
      this.photo = '',
      this.avatar = '',
      this.datecreate = 0,
      this.idKey = '',
      this.groupid = 0,
      this.reply = 0,
      this.replyby = 0,
      this.id = 0,
      this.name = '',
      this.image = const [],
      this.pageId = '',
      this.sender = '',
      this.keyId = '',
      this.userId = 0,
      this.createdBy = ''});
  BaseMessenger(
      {this.channel = '',
      this.isLike = 0,
      this.isHidden = 0,
      this.commentId = '',
      this.message = '',
      this.photo = '',
      this.image = const [],
      this.item = '',
      this.avatar = '',
      this.datecreate = 0,
      this.link = '',
      this.idKey = '',
      this.groupid = 0,
      this.reply = 0,
      this.replyby = 0,
      this.id = 0,
      this.name = '',
      this.pageId = '',
      this.sender = '',
      this.type = '',
      this.keyId = '',
      this.userId = 0,
      this.createdBy = ''});

  static BaseMessenger chatMessToBaseMess(ChatMessage data) {
    return BaseMessenger(
        type: data.type,
        avatar: data.avatar,
        channel: data.channel,
        createdBy: data.assign_name,
        datecreate: data.datecreate,
        groupid: data.groupid,
        id: data.id,
        idKey: data.id_key,
        item: data.assign_name,
        keyId: data.id_key,
        message: data.message,
        name: data.name,
        pageId: data.id_page,
        reply: data.reply,
        replyby: data.reply,
        sender: data.id_channel,
        userId: data.id);
  }

  factory BaseMessenger.fromJson(dynamic json) {
    if (json['channel'] == 'chat') {
      return LiveChat.fromJson(json);
    } else if (json['channel'] == 'zalo') {
      return ZaloMessenger.fromJson(json);
    } else if (json['channel'] == 'facebook') {
      return FacebookMessenger.fromJson(json);
    }
    return BaseMessenger.fromJson(json);
  }

  @override
  String toString() {
    return 'BaseMessenger(img&link $image ,photo:: $photo ,isLike $isLike,channel: $channel, message: $message, groupid: $groupid, pageId: $pageId, keyId: $keyId, idKey: $idKey, userId: $userId, createdBy: $createdBy, id: $id, reply: $reply, replyby: $replyby, name: $name, item: $item, datecreate: $datecreate, avatar: $avatar, sender: $sender)';
  }

  BaseMessenger copyWith({
    String? channel,
    String? message,
    int? groupid,
    String? pageId,
    List<String>? image,
    String? keyId,
    String? idKey,
    int? userId,
    int? isHidden,
    int? isLike,
    String? createdBy,
    String? link,
    Id? id,
    int? reply,
    int? replyby,
    String? name,
    String? item,
    int? datecreate,
    String? avatar,
    String? sender,
  }) {
    return BaseMessenger(
      isHidden: isHidden ?? this.isHidden,
      isLike: isLike ?? this.isLike,
      image: image ?? this.image,
      channel: channel ?? this.channel,
      message: message ?? this.message,
      groupid: groupid ?? this.groupid,
      link: link ?? this.link,
      pageId: pageId ?? this.pageId,
      keyId: keyId ?? this.keyId,
      idKey: idKey ?? this.idKey,
      userId: userId ?? this.userId,
      createdBy: createdBy ?? this.createdBy,
      id: id ?? this.id,
      reply: reply ?? this.reply,
      replyby: replyby ?? this.replyby,
      name: name ?? this.name,
      item: item ?? this.item,
      datecreate: datecreate ?? this.datecreate,
      avatar: avatar ?? this.avatar,
      sender: sender ?? this.sender,
    );
  }

  @ignore
  @override
  // TODO: implement props
  List<Object?> get props => [
        isLike,
        isHidden,
        channel,
        link,
        message,
        item,
        photo,
        avatar,
        datecreate,
        idKey,
        groupid,
        reply,
        replyby,
        id,
        name,
        image,
        pageId,
        sender,
        keyId,
        userId,
        createdBy
      ];
}

class LiveChat extends BaseMessenger {
  String idJid;
  LiveChat({
    this.idJid = '',
    super.avatar,
    super.datecreate,
    super.channel,
    super.item,
    super.name,
    super.reply,
    super.replyby,
    super.sender,
    super.message,
    super.groupid,
    super.pageId,
    super.image,
    super.photo,
    super.id,
    super.idKey,
    super.keyId,
    super.type,
    super.userId,
    super.createdBy,
  });
  factory LiveChat.fromJson(Map<String, dynamic> json) {
    String numericString = json['visitor_jid'].toString().replaceAll(RegExp(r'[^0-9]'), '');

    // Chuyển chuỗi số thành số nguyên
    int parsedInt = convert(numericString).round();
    List<String> images = [];
    if (json['images'] == null && json['link'] == null) {
      images = const [];
    } else {
      if (json['link'] != null) {
        (json['link'] as List).map((e) => images.add("$e")).toList();
      } else {
        images = (json['images'] as List).map((e) => e.toString()).toList();
        // (json['images'] as List).map((e) => images.add("$e")).toList();
      }
    }
    var data = LiveChat(
        id: parsedInt,
        name: json['name'] ?? "no name",
        idKey: json['chat_id'] ?? "",
        reply: (json['reply'] is int) ? json['reply'] : int.parse(json['reply']) ?? 0,
        message: json['body'] ?? json["message"] ?? "",
        datecreate: (json['datecreate'] is int) ? json['datecreate'] : int.parse(json['datecreate']),
        channel: json['channel'] ?? "",
        image: images,
        photo: json['photo'] ?? json['zalo_file_name'] ?? "",
        keyId: json['from'] ?? "",
        userId: (json['user_id'] != null) ? int.parse(json['user_id']) : 0, //??
        createdBy: json['created_by'] ?? "");
    return data;
    // IsarService().saveAllChatMessage(data: data);
  }
}

double convert(String hexString) {
  final String hexStringPadded = hexString.padLeft(16, '0');

  return (ByteData(8)
        ..setInt32(0, int.parse(hexStringPadded.substring(0, 8), radix: 16))
        ..setInt32(4, int.parse(hexStringPadded.substring(8, 16), radix: 16)))
      .getFloat64(0);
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
    required super.replyby,
    required super.sender,
    required super.message,
    required super.groupid,
    required super.pageId,
    required super.image,
    required super.photo,
    required super.id,
    required super.idKey,
    required super.keyId,
    required super.type,
    required super.userId,
    required super.createdBy,
  });
  factory ZaloMessenger.fromJson(Map<String, dynamic> json) {
    List<String> db = [];
    if (json['images'] == null && json['link'] == null) {
      db = const [];
    } else {
      if (json['link'] != null) {
        //|| json['link'] != '' || json['link'] != ['']
        (json['link'] as List).map((e) => db.add("$e")).toList();
      } else {
        db = (json['images'] as List).map((e) => e.toString()).toList();
        // (json['images'] as List).map((e) => db.add("$e")).toList();
      }
    }
    String imageUser = "https://uat2022.midesk.vn/upload/images/userthumb/no_user_photo-v1.jpg";
    var data = ZaloMessenger(
        datecreate: json['datecreate'] is int
            ? json['datecreate']
            : json['datecreate'] is String
                ? int.parse(json['datecreate'])
                : DateTime.tryParse(json['datecreate'])?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
        item: json['item'] ?? 'text',
        type: json['type'] ?? "",
        sender: json['sender'] ?? '',
        // avatar: json['avatar'] ??
        avatar: json['avatar'] ?? json['zalo_avatar'] ?? imageUser,
        // "" ??,
        channel: json['channel'] ?? '',
        message: json['message'] ?? json['body'] ?? '',
        image: db,
        photo: json['zalo_file_name'] ?? '',
        reply: (json['reply'] is String) ? int.parse(json['reply']) : json['reply'] ?? 0,
        replyby: json['replyby'] ?? 0,
        name: (json['name'] == null)
            ? json['name'] ?? (json['firstname'] == '' || json['lastname'] == '')
                ? 'No name'
                : json['firstname'] ?? "" + '\t'
            : json['name'] ?? "",
        id: json['id'] ?? 0,
        idKey: json['id_key'] ?? json['chat_id'] ?? "",
        groupid: json['group_id'] ?? 0,
        pageId: json['page_id'] ?? '',
        keyId: json['key_id'] ?? json['chat_id'] ?? "",
        userId: (json['user_id'] != null) ? int.parse(json['user_id']) : 0, //??
        createdBy: json['created_by'] ?? "");
    IsarService().saveDetailChats(data);
    return data;
  }
}

@embedded
class CommentInfo {
  final String? idPage;
  final String? keyComment;
  final String? keySendComment;
  final PostFaceBook postFb;
  CommentInfo({this.idPage = '', this.keyComment = '', this.keySendComment = '', this.postFb = const PostFaceBook.empty()});
  factory CommentInfo.fromJson(Map<String, dynamic> json) {
    return CommentInfo(
      idPage: json['id_page'] ?? "",
      keyComment: json['key_comment'] ?? "",
      postFb: (json['post'] != null) ? PostFaceBook.fromJson(json['post']) : const PostFaceBook.empty(),
      keySendComment: json['key_send_comment'] ?? "",
    );
  }

  const CommentInfo.empty({this.idPage = '', this.keyComment = '', this.keySendComment = '', this.postFb = const PostFaceBook.empty()});
}

@embedded
class PostFaceBook {
  final String? message;
  final String? photo;
  PostFaceBook({this.photo = '', this.message = ''});
  factory PostFaceBook.fromJson(Map<String, dynamic> json) {
    return PostFaceBook(
      message: json['message'] ?? "",
      photo: json['photo'] ?? "",
    );
  }
  const PostFaceBook.empty({
    this.message = '',
    this.photo = '',
  });
}

//send fb
class FacebookMessenger extends BaseMessenger {
  // final List<LinkImages> linkImages;
  FacebookMessenger({
    required super.type,
    required super.item,
    required super.avatar,
    required super.sender,
    required super.datecreate,
    required super.channel,
    required super.photo,
    required super.name,
    required super.id,
    required super.idKey,
    required super.reply,
    required super.replyby,
    required super.message,
    required super.groupid,
    required super.pageId,
    required super.keyId,
    required super.userId,
    required super.createdBy,
    required super.image,
    required super.isHidden,
    required super.commentId,
    required super.isLike,
    // required this.linkImages,
  });
  factory FacebookMessenger.fromJson(Map<String, dynamic> json) {
    List<String> db = [];

    if (json['photo'] != null) {
      db.add(json['photo'].toString());
    } else if (json['images'] == null && json['link'] == null) {
      db = const [];
    } else {
      if (json['link'] != null) {
        (json['link'] as List).map((e) => db.add(e.toString())).toList();
      } else {
        (json['images'] as List).map((e) => db.add(e.toString())).toList();
      }
    }
    log('images FacebookMessenger ==: $db ${json['is_hidden']}');
    var data = FacebookMessenger(
      image: db,
      commentId: json['comment_id'] ?? '',
      type: json['type'] ?? json['item'] ?? "",
      item: json['item'] ?? "",
      idKey: json['id_key'] ?? json['key_id'] ?? json['comment_id'],
      photo: json['photo'] ?? json['zalo_file_name'] ?? '',
      avatar: json['avatar'] ?? '',
      sender: json['sender'] ?? '',
      datecreate: json['datecreate'] is int
          ? json['datecreate']
          : DateTime.tryParse(json['datecreate'])?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      channel: json['channel'] ?? '',
      name: json['name'] ?? '',
      id: json['id'] ?? 0,
      reply: json['reply'] ?? 0,
      isHidden: json['is_hidden'] ?? 0,
      isLike: json['is_like'] ?? 0,
      replyby: json['replyby'] ?? 0,
      message: json['message'] ?? "",
      groupid: json['group_id'] ?? 0,
      pageId: json['page_id'] ?? json['id_page'] ?? '',
      keyId: json['key_id'] ?? json['key_comment'] ?? "",
      userId: json['user_id'] != null ? int.parse(json['user_id']) : 0,
      createdBy: json['created_by'] ?? "",
      // linkImages: (json['link_images'] != null)
      //     ? (json['link_images'] as List)
      //         .map((e) => LinkImages.fromJson(e))
      //         .toList()
      //     : [],
    );
    // IsarService().saveDetailChats(data);
    return data;
  }

  // @override
  // String toString() => 'FacebookMessenger(linkImages: $linkImages)';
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

//this is model Data , it used to Convert data from key "data" in json from Api
@Collection()
class Data {
  final ChatContact chatContact;
  final ChatData chatData;
  final CommentInfo commentInfo;
  final int to;
  final int total;
  final int idChat;
  final String idKey;
  final int idChatContact;
  Id get isarId => fastHash(idKey);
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

  const Data.empty(
      {this.chatContact = const ChatContact.empty(),
      this.to = -1,
      this.idChatContact = -1,
      this.idKey = '-1',
      this.total = -1,
      this.commentInfo = const CommentInfo.empty(),
      this.idChat = -1,
      this.chatData = const ChatData.empty()});
  Data(
      {this.chatContact = const ChatContact.empty(),
      this.idChatContact = -1,
      this.to = -1,
      this.total = -1,
      this.commentInfo = const CommentInfo.empty(),
      this.idKey = '-1',
      this.idChat = -1,
      this.chatData = const ChatData.empty()}); ////this.chatContact

  factory Data.fromRawJson(Map<String, dynamic> jsonData) {
    return Data(
        commentInfo: (jsonData['comment_info'] != null) ? CommentInfo.fromJson(jsonData['comment_info']) : CommentInfo.empty(),
        idChatContact: jsonData['chat_contact_id'] ?? -1,
        idKey: jsonData['id_key'] ?? "",
        to: jsonData['to'] ?? jsonData['total'],
        total: jsonData['total'],
        idChat: jsonData['chat_id'] ?? -1,
        chatContact: jsonData['chat_contact'] == null || jsonData['chat_contact'] == [] || jsonData['chat_contact'].isEmpty
            ? ChatContact.empty()
            : ChatContact.fromRawJson(jsonData['chat_contact']),
        chatData: jsonData['chat_data'] == null || jsonData['chat_data'] == [] || jsonData['chat_data'].isEmpty
            ? ChatData.empty()
            : ChatData.fromRawJson(jsonData['chat_data']));
  }
  Map<String, dynamic> toJson() {
    return {
      //// "chat_contact": chatContact,
      "chat_data": chatData,
    };
  }

  @override
  String toString() {
    return 'Data(chat_contact_id: $idChatContact, commentInfo $commentInfo chatContact: $chatContact, chatData: $chatData, to: $to, total: $total, "idchat" $idChat)';
  }
}

@embedded
class ChatContact {
  final int id;
  final int groupid;
  final String contactId;
  final String firstname;
  final String lastname;
  final String fullname;
  final String relationTitle;
  final String relationColor;
  final String gender;
  final String avatar;
  final List<String> phone;
  final String position;
  final List<String> email;
  final Group group;
  final String address;
  final String birthday;
  final String facebookName;
  final String zaloName;
  final String zaloAvatar;
  final List<Company> company;
  final Relationship relation;
  final List<TagsContact> tagList;
  final int dateCreate;
  final List<GetAssginAgent> owner;
  final String createByUpdate;
  const ChatContact.empty({
    this.id = 0,
    this.groupid = 0,
    this.createByUpdate = '',
    this.contactId = '',
    this.relationColor = '',
    this.firstname = '',
    this.dateCreate = -1,
    this.lastname = '',
    this.fullname = '',
    this.relationTitle = '',
    this.gender = '',
    this.avatar = '',
    this.group = const Group.empty(),
    this.phone = const [],
    this.position = '',
    this.email = const [],
    this.address = '',
    this.birthday = '',
    this.facebookName = '',
    this.zaloName = '',
    this.zaloAvatar = '',
    // this.group = const Group.empty(),
    this.company = const [],
    this.relation = const Relationship.empty(),
    this.tagList = const [],
    this.owner = const [],
  });
  ChatContact({
    this.id = 0,
    this.groupid = 0,
    this.dateCreate = -1,
    this.createByUpdate = '',
    this.contactId = '',
    this.relationColor = '',
    this.firstname = '',
    this.lastname = '',
    this.fullname = '',
    this.relationTitle = '',
    this.gender = '',
    this.avatar = '',
    this.group = const Group.empty(),
    this.phone = const [],
    this.position = '',
    this.email = const [],
    this.address = '',
    this.birthday = '',
    this.facebookName = '',
    this.zaloName = '',
    this.zaloAvatar = '',
    // this.group = const Group.empty(),
    this.company = const [],
    this.relation = const Relationship.empty(),
    this.tagList = const [],
    this.owner = const [],
  });
  factory ChatContact.fromRawJson(Map<String, dynamic> jsonData) {
    List<String> phoneData = jsonData['phone'] == null ? const [] : (jsonData['phone'] as List).map((e) => e.toString()).toList();
    List<String> emailData = jsonData['email'] == null ? const [] : (jsonData['email'] as List).map((e) => e.toString()).toList();

    var dataContact = ChatContact(
        id: jsonData['id'] == null ? 0 : (jsonData['id']),
        groupid: jsonData['groupid'] == null ? 0 : (jsonData['groupid']),
        contactId: jsonData['contact_id'] == null ? "" : (jsonData['contact_id']),
        firstname: jsonData['firstname'] == null ? "" : (jsonData['firstname']),
        lastname: jsonData['lastname'] == null ? "" : (jsonData['lastname']),
        fullname: jsonData['fullname'] == null ? "" : (jsonData['fullname']),
        relationTitle: jsonData['relation_title'] == null ? "" : (jsonData['relation_title']),
        gender: jsonData['gender'] == null ? "" : (jsonData['gender']),
        avatar: jsonData['avatar'] == null ? "" : (jsonData['avatar']),
        phone: phoneData,
        position: jsonData['position'] == null ? "" : (jsonData['position']),
        email: emailData,
        address: jsonData['address'] ?? "",
        dateCreate: jsonData['datecreate'] ?? 0,
        createByUpdate: jsonData['creby_update'] ?? "",
        relationColor: jsonData['relation_color'] ?? "",
        birthday: jsonData['birthday'] == null ? "" : (jsonData['birthday']),
        facebookName: jsonData['facebook_name'] ?? "",
        zaloName: jsonData['zalo_name'] ?? "",
        group: (jsonData['group'] != null) ? Group.fromRawJson(jsonData['group']) : const Group.empty(),
        zaloAvatar: jsonData['zalo_avatar'] ?? "",
        // group: Group.fromRawJson((jsonData['group'] ?? "")),
        company: (jsonData['get_customer'] != null || jsonData['get_customer'] != [])
            ? (jsonData['get_customer'] as List).map((e) => Company.fromRawJson(e)).toList()
            : [],
        relation: jsonData['relation'] != null ? Relationship.fromRawJson(jsonData['relation']) : const Relationship.empty(),
        tagList: (jsonData['get_all_tag'] != null) ? (jsonData['get_all_tag'] as List<dynamic>).map((e) => TagsContact.fromJson(e)).toList() : [],
        owner:
            (jsonData['get_all_tag'] != null) ? (jsonData['get_assgin_agent'] as List<dynamic>).map((e) => GetAssginAgent.fromJson(e)).toList() : []);
    return dataContact;
  }

  static Contact convertChatContact(ChatContact chat) {
    List<GetCustomer> customersConvert = chat.company.map((company) {
      return GetCustomer(fullname: company.fullname, id: company.id);
    }).toList();
    var data = Contact(
        zaloName: chat.zaloName,
        firstname: chat.firstname,
        id: chat.id,
        createByUpdate: chat.createByUpdate,
        dateCreate: chat.dateCreate,
        lastname: chat.lastname,
        fullname: chat.fullname,
        phone: chat.phone,
        email: chat.email,
        address: chat.address,
        birthday: chat.birthday,
        facebookName: chat.facebookName,
        position: chat.position,
        relationTitle: chat.relationTitle,
        relationColor: chat.relationColor,
        groupTitle: chat.group.group_name,
        groupColor: chat.group.color,
        getAssginAgent: chat.owner,
        getCustomer: customersConvert,
        getAllTag: chat.tagList);
    print('map to object Data to ChatData:' + data.toString());
    return data;
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "contact_id": contactId,
      "firstname": firstname,
      "lastname": lastname,
      "fullname": fullname,
      "relation_title": relationTitle,
      "gender": gender,
      "avatar": avatar,
      "phone": phone,
      "position": position,
      "email": email,
      "address": address,
      "birthday": birthday,
      "facebook_name": facebookName,
      "zalo_name": zaloName,
      "zalo_avatar": zaloAvatar,
      // "group": group,
      "company": company,
      "relation": relation,
      "tag_list": tagList,
      "owner": owner
    };
  }

  @override
  String toString() {
    return 'ChatContact(id: $id, groupid: $groupid, contactId: $contactId, firstname: $firstname, lastname: $lastname, fullname: $fullname, relationTitle: $relationTitle, relationColor: $relationColor, gender: $gender, avatar: $avatar, phone: $phone, position: $position, email: $email, address: $address, birthday: $birthday, facebookName: $facebookName, zaloName: $zaloName, zaloAvatar: $zaloAvatar, company: $company, relation: $relation, tagList: $tagList, owner: $owner,   createByUpdate: $createByUpdate)';
  }
}

@embedded
class ChatData {
  final List<ChatDataChild> data;

  const ChatData({this.data = const []});
  const ChatData.empty({this.data = const []});
  ChatData copyWith({
    List<ChatDataChild>? data,
  }) {
    return ChatData(
      data: data ?? this.data,
    );
  }

  factory ChatData.init() {
    return const ChatData(data: []);
  }

  // set data(List<BaseMessenger> newData) {
  //   data.addAll(newData);
  // }

  factory ChatData.fromRawJson(dynamic jsonData) {
    //List<List> jsonData
    try {
      if (jsonData == null) return ChatData(data: []);
      jsonData as List<dynamic>;
      List<ChatDataChild> data = [];
      for (var element in jsonData) {
        element as List;
        print('chat data from json');
        log(element.toString());
        // final messages =
        //     e.map((data) => ChatDataChild.fromRawJson(data)).toList();
        final messages = ChatDataChild.fromRawJson(element);
        data.add(messages);
      }
      return ChatData(data: data);
    } catch (error, st) {
      log('error $error , stacktrace $st');
    }

    return ChatData();
  }

  @override
  String toString() => 'ChatData(data: $data)';
}

@embedded
class ChatDataChild {
  @ignore
  final List<BaseMessenger> data;

  const ChatDataChild({this.data = const []});
  const ChatDataChild.empty({this.data = const []});
  ChatDataChild copyWith({List<BaseMessenger>? data}) {
    return ChatDataChild(data: data ?? this.data);
  }

  factory ChatDataChild.fromRawJson(dynamic jsonData) {
    return ChatDataChild(data: (jsonData as List).map((e) => BaseMessenger.fromJson(e)).toList());
  }

  @override
  String toString() => 'ChatDataChild(data: $data)';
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
    return Users(fullname: jsonData['fullname'], groupid: jsonData['groupid'], datecreate: jsonData['datecreate'], picture: jsonData['picture']);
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

@embedded
class Group {
  final int id;
  final String group_name;
  final String group_type;
  final String color;

  Group({this.id = 0, this.group_name = '', this.group_type = '', this.color = ''});
  const Group.empty({this.id = 0, this.group_name = '', this.group_type = '', this.color = ''});
  factory Group.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Group(color: jsonData['color'], id: jsonData['id'], group_name: jsonData['title'], group_type: jsonData['title']);
  }

  @override
  String toString() {
    return 'Group(id: $id, group_name: $group_name, group_type: $group_type, color: $color)';
  }
}

@embedded
class Company {
  String fullname;
  String phone;
  int id;

  Company({this.fullname = '', this.phone = '', this.id = 0});

  factory Company.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Company(fullname: jsonData['fullname'] ?? "", phone: jsonData['phone'] ?? "", id: jsonData['id'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {
      "fullname": fullname,
      "phone": phone,
      "id": id,
    };
  }

  @override
  String toString() => 'Company(fullname: $fullname, phone: $phone, email: $id)';
}

@embedded
class Relationship {
  final int id;
  final int groupid;
  final String title;
  final String color;
  // final String type;

  Relationship(
      {this.id = 0,
      this.color = '',
      this.title = '',
      // this.type = '',
      this.groupid = -1});
  const Relationship.empty(
      {this.id = 0,
      this.color = '',
      this.title = '',
      // this.type = '',
      this.groupid = -1});
  factory Relationship.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Relationship(
        id: jsonData['relation_id'] ?? 0,
        groupid: jsonData['groupid'] ?? 0,
        // type: jsonData['relation_type'] ?? "",
        title: jsonData['relation_title'] ?? "",
        color: jsonData['relation_color'] ?? "");
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "color": color,
      // "type": type,
      "groupid": groupid
    };
  }

  @override
  String toString() {
    return 'Relationship(id: $id, groupid: $groupid, title: $title, color: $color, type: $color)';
  }
}

class Relation {
  final int id;
  final int groupid;
  final String title;
  final String color;
  // final String type;

  Relation(
      {this.id = 0,
      this.color = '',
      this.title = '',
      // this.type = '',
      this.groupid = -1});
  const Relation.empty(
      {this.id = 0,
      this.color = '',
      this.title = '',
      // this.type = '',
      this.groupid = -1});
  factory Relation.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Relation(
        id: jsonData['id'] ?? 0,
        groupid: jsonData['groupid'] ?? 0,
        // type: jsonData['relation_type'] ?? "",
        title: jsonData['title'] ?? "",
        color: jsonData['color'] ?? "");
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "color": color,
      // "type": type,
      "groupid": groupid
    };
  }

  @override
  String toString() {
    return 'Relation(id: $id, groupid: $groupid, title: $title, color: $color, type: $color)';
  }
}

class Owner {
  final int id;
  final int groupid;
  final String agent_name;

  Owner({required this.id, required this.groupid, required this.agent_name});

  factory Owner.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return Owner(id: jsonData['id'], groupid: jsonData['groupid'], agent_name: jsonData['agent_name']);
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "groupid": groupid,
      "agent_name": agent_name,
    };
  }
}

class ListenTicket {
  ListenTicket({
    required this.content,
    required this.groupdId,
    required this.ticketId,
  });
  Content content;
  int ticketId;
  int groupdId;

  factory ListenTicket.fromJson(Map<String, dynamic> json) =>
      ListenTicket(content: Content.fromJson(json['content'] ?? ""), groupdId: json['groupid'] ?? "", ticketId: json['ticket_id'] ?? "");

  ListenTicket copyWith({
    Content? content,
    int? ticketId,
  }) {
    return ListenTicket(
      content: content ?? this.content,
      groupdId: groupdId ?? this.groupdId,
      ticketId: ticketId ?? this.ticketId,
    );
  }
}

class Content {
  Content({
    required this.title,
    required this.assignAgent,
    required this.status,
    required this.createby,
    required this.priority,
    required this.content,
    required this.private,
  });
  String title;
  AssignAgent assignAgent;
  String status;
  AssignAgent createby;
  Priority priority;
  String content;
  int private;

  factory Content.fromJson(dynamic json) {
    json = jsonDecode(json);
    print('data json content:' + json.toString());

    return Content(
      title: json["title"] ?? "",
      assignAgent: json["assign_agent"] == null
          ? AssignAgent.empty()
          : json["assign_agent"] is! List
              ? AssignAgent.fromJson(json["assign_agent"])
              : AssignAgent.empty(),
      status: json["status"] == null
          ? ""
          : json["status"] is! List
              ? json['status']
              : '',
      createby: json["createby"] == null ? AssignAgent.empty() : AssignAgent.fromJson(json["createby"]),
      priority: json['priority'] == null
          ? Priority.empty()
          : json['priority'] is! List
              ? Priority.fromJson(json["priority"])
              : Priority.empty(),
      content: json["content"] ?? "",
      private: json["private"] ?? -1,
    );
  }

  Map<String, dynamic> toJson() => {
        "title": title,
        "status": status,
        "priority": priority.toJson(),
        "content": content,
        "private": private,
      };
  @override
  String toString() {
    return 'Content listen(title: $title,  )';
  }

  Content copyWith({
    String? title,
    AssignAgent? assignAgent,
    String? status,
    AssignAgent? createby,
    Priority? priority,
    String? content,
    int? private,
  }) {
    return Content(
      title: title ?? this.title,
      assignAgent: assignAgent ?? this.assignAgent,
      status: status ?? this.status,
      createby: createby ?? this.createby,
      priority: priority ?? this.priority,
      content: content ?? this.content,
      private: private ?? this.private,
    );
  }
}

class AssignAgent {
  AssignAgent({
    required this.id,
    required this.name,
  });
  AssignAgent.empty({this.id = '', this.name = ''});
  String id;
  String name;

  factory AssignAgent.fromJson(Map<String, dynamic> json) => AssignAgent(
        id: json["id"]?.toString() ?? "",
        name: json["name"] ?? "",
      );

  AssignAgent copyWith({
    String? id,
    String? name,
  }) {
    return AssignAgent(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}

class AssignTeam {
  AssignTeam({
    required this.id,
    required this.name,
  });
  AssignTeam.empty({this.id = -1, this.name = ''});

  int id;
  String name;

  factory AssignTeam.fromJson(Map<String, dynamic> json) => AssignTeam(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

class Category {
  Category({
    this.id,
    this.name,
    this.parent2,
  });

  dynamic id;
  dynamic name;
  dynamic parent2;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["id"],
        name: json["name"],
        parent2: json["parent2"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "parent2": parent2,
      };
}

class Priority {
  Priority({
    required this.id,
    required this.name,
    required this.color,
  });

  String id;
  String name;
  String color;

  factory Priority.fromJson(Map<String, dynamic> json) => Priority(
        id: json["id"].toString() ?? '',
        name: json["name"] ?? "-",
        color: json["color"] ?? '',
      );
  Priority.empty({this.color = '', this.name = '', this.id = ''});
  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "color": color,
      };
}
