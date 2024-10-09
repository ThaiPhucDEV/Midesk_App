import '../home/contacts/contact.dart';

class ProfileCustomer {
  int? id;
  String? customerId;
  int? groupid;
  String? fullname;
  String? phone;
  String? email;
  dynamic groupId;
  dynamic tag;
  String? address;
  String? province;
  dynamic relationId;
  String? createby;
  String? createbyUpdate;
  int? datecreate;
  String? channel;
  int? dateupdate;
  int? isDelete;
  dynamic isDeleteDate;
  dynamic isDeleteCreby;
  List<dynamic>? getAllTags;
  dynamic getGroup;
  dynamic getRelation;
  List<GetOwner>? getOwner;
  GetUser? getUser;

  ProfileCustomer({
    this.id,
    this.customerId,
    this.groupid,
    this.fullname,
    this.phone,
    this.email,
    this.groupId,
    this.tag,
    this.address,
    this.province,
    this.relationId,
    this.createby,
    this.createbyUpdate,
    this.datecreate,
    this.channel,
    this.dateupdate,
    this.isDelete,
    this.isDeleteDate,
    this.isDeleteCreby,
    this.getAllTags,
    this.getGroup,
    this.getRelation,
    this.getOwner,
    this.getUser,
  });

  factory ProfileCustomer.fromJson(dynamic json) {
    return ProfileCustomer(
        id: json['id'],
        customerId: json['customer_id'],
        groupid: json['groupid'],
        fullname: json['fullname'],
        phone: json['phone'],
        email: json['email'],
        groupId: json['group_id'],
        tag: json['tag'],
        address: json['address'],
        province: json['province'],
        relationId: json['relation_id'],
        createby: json['createby'],
        createbyUpdate: json['createby_update'],
        datecreate: json['datecreate'],
        channel: json['channel'],
        dateupdate: json['dateupdate'],
        isDelete: json['is_delete'],
        isDeleteDate: json['is_delete_date'],
        isDeleteCreby: json['is_delete_creby'],
        // if (json['get_all_tags'] !: null) {
        //   getAllTags : [];
        //   json['get_all_tags'].forEach((v) {
        //     // getAllTags?.add(dynamic.fromJson(v));
        //   });
        // }
        getGroup: json['get_group'],
        getRelation: json['get_relation'],
        // if (json['get_owner'] != null) {
        //   getOwner = [];
        //   json['get_owner'].forEach((v) {
        //     getOwner?.add(GetOwner.fromJson(v));
        //   });
        // }
        getUser: json['get_user'] != null ? GetUser.fromJson(json['get_user']) : null);
  }
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['customer_id'] = customerId;
    map['groupid'] = groupid;
    map['fullname'] = fullname;
    map['phone'] = phone;
    map['email'] = email;
    map['group_id'] = groupId;
    map['tag'] = tag;
    map['address'] = address;
    map['province'] = province;
    map['relation_id'] = relationId;
    map['createby'] = createby;
    map['createby_update'] = createbyUpdate;
    map['datecreate'] = datecreate;
    map['channel'] = channel;
    map['dateupdate'] = dateupdate;
    map['is_delete'] = isDelete;
    map['is_delete_date'] = isDeleteDate;
    map['is_delete_creby'] = isDeleteCreby;
    if (getAllTags != null) {
      map['get_all_tags'] = getAllTags?.map((v) => v.toJson()).toList();
    }
    map['get_group'] = getGroup;
    map['get_relation'] = getRelation;
    if (getOwner != null) {
      map['get_owner'] = getOwner?.map((v) => v.toJson()).toList();
    }
    if (getUser != null) {
      map['get_user'] = getUser?.toJson();
    }
    return map;
  }

  static Contact convertChatContact(ProfileCustomer chat) {
    // List<GetCustomer> customersConvert = chat.company.map((company) {
    //   return GetCustomer(fullname: company.fullname, id: company.id);
    // }).toList();
    var data = Contact(
        zaloName: chat.channel ?? "",
        contactId: chat.customerId ?? '',
        firstname: chat.address ?? "",
        id: chat.id ?? 0,
        createByUpdate: chat.createbyUpdate ?? "",
        dateCreate: chat.datecreate ?? 0,
        lastname: chat.address ?? "",
        fullname: chat.fullname ?? "",
        phone: [chat.phone ?? ""],
        email: [chat.email ?? ""],
        address: chat.province ?? "",
        birthday: chat.address ?? "",
        facebookName: chat.address ?? "",
        position: chat.address ?? "",
        relationTitle: chat.getRelation ?? "",
        relationColor: chat.address ?? "",
        groupTitle: chat.address ?? "",
        groupColor: "#fff000",
        getAssginAgent: [],
        getCustomer: [GetCustomer(fullname: chat.fullname ?? "")],
        getAllTag: []);
    print('map to object Data to ChatData:' + data.toString());
    return data;
  }

  @override
  String toString() {
    return 'ProfileCustomer {id: $id, customerId: $customerId, groupid: $groupid, fullname: $fullname, phone: $phone, email: $email, groupId: $groupId, tag: $tag, address: $address, province: $province, relationId: $relationId, createby: $createby, createbyUpdate: $createbyUpdate, datecreate: $datecreate, channel: $channel, dateupdate: $dateupdate, isDelete: $isDelete, isDeleteDate: $isDeleteDate, isDeleteCreby: $isDeleteCreby, getAllTags: $getAllTags, getGroup: $getGroup, getRelation: $getRelation, getOwner: $getOwner, getUser: $getUser}';
  }
}

//GetOwner
class GetOwner {
  GetOwner({
    this.id,
    this.groupid,
    this.agentId,
    this.agentName,
    this.customerId,
    this.customerName,
  });

  GetOwner.fromJson(dynamic json) {
    id = json['id'];
    groupid = json['groupid'];
    agentId = json['agent_id'];
    agentName = json['agent_name'];
    customerId = json['customer_id'];
    customerName = json['customer_name'];
  }
  int? id;
  int? groupid;
  int? agentId;
  String? agentName;
  int? customerId;
  String? customerName;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['groupid'] = groupid;
    map['agent_id'] = agentId;
    map['agent_name'] = agentName;
    map['customer_id'] = customerId;
    map['customer_name'] = customerName;
    return map;
  }
}

// GetUser
class GetUser {
  GetUser({
    this.avatar,
  });

  GetUser.fromJson(dynamic json) {
    avatar = json['avatar'];
  }
  String? avatar;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['avatar'] = avatar;
    return map;
  }
}
