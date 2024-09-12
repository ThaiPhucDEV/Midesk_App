import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';

import '../../../screen/home_screen/bottomNav/customer/item_customer/item_sms.dart';
import '../../chat/MessageDetail.dart';
import '../ticket/ticket/tags.dart';

part 'contact.g.dart';

class ZaloConfig {
  late String page, avatar, zalo_oa, prefix, zaloId;
  ZaloConfig({this.page = '', this.avatar = '', this.zalo_oa = '', this.zaloId = '', this.prefix = ''});
  factory ZaloConfig.fromJson(Map<String, dynamic> json) {
    return ZaloConfig(
      prefix: json['prefix'] ?? "",
      zaloId: json['abc'] ?? "",
      page: json['page'] ?? "",
      avatar: json['avatar'] ?? "",
      zalo_oa: json['zalo_oa'] ?? "",
    );
  }
  // const ZaloConfig.empty({this.zaloId = '',this.page = '', this.avatar = '', this.zalo_oa = '', this.prefix = ''});

  ZaloConfig copyWith({
    String? page,
    String? avatar,
    String? zalo_oa,
    String? prefix,
    String? zaloId,
  }) {
    return ZaloConfig(
      page: page ?? this.page,
      avatar: avatar ?? this.avatar,
      zalo_oa: zalo_oa ?? this.zalo_oa,
      prefix: prefix ?? this.prefix,
      zaloId: zaloId ?? this.zaloId,
    );
  }

  @override
  String toString() {
    return 'ZaloConfig{page: $page, avatar: $avatar, zalo_oa: $zalo_oa, prefix: $prefix, zaloId: $zaloId}';
  }
}

class Contact {
  final int id;
  final String firstname;
  final String lastname;
  final String fullname;
  final String contactId;
  final List<String> phone;
  final List<String> email;
  final String address;
  final String birthday;
  final String facebookName;
  final String zaloName;
  final String zaloId;
  final String position;
  final String relationTitle;
  final String relationColor;
  final String groupTitle;
  final String groupColor;
  final List<GetAssginAgent> getAssginAgent;
  final List<GetCustomer> getCustomer;
  final List<TagsContact> getAllTag;
  final int dateCreate;
  final List<ZaloConfig> zaloConfig;
  final String createByUpdate;
  static List<String> mapp = ['data1', 'data2', 'data3'];
//ham rong
  const Contact.empty(
      {this.firstname = '',
      this.id = 0,
      this.dateCreate = 0,
      this.contactId = '',
      this.zaloConfig = const [],
      this.zaloId = '',
      this.createByUpdate = '',
      this.lastname = '',
      this.fullname = '',
      this.phone = const [],
      this.email = const [],
      this.address = '',
      this.birthday = '',
      this.facebookName = '',
      this.zaloName = '',
      this.position = '',
      this.relationTitle = '',
      this.relationColor = '',
      this.groupTitle = '',
      this.groupColor = '',
      this.getAssginAgent = const [],
      this.getCustomer = const [],
      this.getAllTag = const []});
//hàm nạp full không dc rỗng
  Contact(
      {this.firstname = '',
      this.id = 0,
      this.zaloConfig = const [],
      this.dateCreate = 0,
      this.createByUpdate = '',
      this.contactId = '',
      this.zaloId = '',
      this.lastname = '',
      this.fullname = '',
      this.phone = const [],
      this.email = const [],
      this.address = '',
      this.birthday = '',
      this.facebookName = '',
      this.zaloName = '',
      this.position = '',
      this.relationTitle = '',
      this.relationColor = '',
      this.groupTitle = '',
      this.groupColor = '',
      this.getAssginAgent = const [],
      this.getCustomer = const [],
      this.getAllTag = const []});

  factory Contact.fromJson(Map<dynamic, dynamic> json) {
    List<String> phoneData = json['phone'] == null ? const [] : (json['phone'] as List).map((e) => e.toString()).toList();
    List<String> emailData = json['email'] == null ? const [] : (json['email'] as List).map((e) => e.toString()).toList();

    var data = Contact(
        firstname: json['firstname'] ?? "",
        contactId: json['contact_id'] ?? "",
        zaloConfig: json['zalo_config'] != null ? (json['zalo_config'] as List).map((e) => ZaloConfig.fromJson(e)).toList() : [],
        lastname: json['lastname'] ?? "",
        id: json['id'] ?? 0,
        createByUpdate: json['creby_update'] ?? '',
        dateCreate: json['datecreate'] ?? 0,
        fullname: json['fullname'] ?? "",
        phone: phoneData,
        email: emailData,
        address: json['address'] ?? "",
        birthday: json['birthday'] ?? "",
        facebookName: json['facebook_name'] ?? "",
        zaloName: json['zalo_name'] ?? "",
        zaloId: json['zalo_id'] ?? "",
        position: json['position'] ?? "",
        relationTitle: json['relation_title'] ?? "",
        relationColor: json['relation_color'] ?? "",
        groupTitle: json['group_title'] ?? "",
        groupColor: json['group_color'] ?? "",
        getAssginAgent: (json['get_assgin_agent'] != null) ? (json['get_assgin_agent'] as List).map((e) => GetAssginAgent.fromJson(e)).toList() : [],
        getCustomer: (json['get_customer'] != null) ? (json['get_customer'] as List).map((e) => GetCustomer.fromJson(e)).toList() : [],
        getAllTag: (json['get_all_tag'] != null) ? (json['get_all_tag'] as List).map((e) => TagsContact.fromJson(e)).toList() : []);
    return data;
  }

  @override
  String toString() {
    return 'Contact(firstname: $firstname, lastname: $lastname, fullname: $fullname, phone: $phone, email: $email, address: $address, birthday: $birthday, facebookName: $facebookName, zaloName: $zaloName, position: $position, relationTitle: $relationTitle, relationColor: $relationColor, groupTitle: $groupTitle, groupColor: $groupColor, getAssginAgent: $getAssginAgent, getCustomer: $getCustomer, getAllTag: $getAllTag)';
  }

  Contact copyWith({
    int? id,
    String? firstname,
    String? lastname,
    String? fullname,
    List<String>? phone,
    List<String>? email,
    String? address,
    String? contactId,
    String? birthday,
    String? facebookName,
    String? zaloName,
    String? zaloId,
    String? position,
    String? relationTitle,
    String? relationColor,
    String? groupTitle,
    String? groupColor,
    List<GetAssginAgent>? getAssginAgent,
    List<GetCustomer>? getCustomer,
    List<TagsContact>? getAllTag,
    int? dateCreate,
    String? createByUpdate,
  }) {
    return Contact(
      id: id ?? this.id,
      firstname: firstname ?? this.firstname,
      contactId: contactId ?? this.contactId,
      lastname: lastname ?? this.lastname,
      fullname: fullname ?? this.fullname,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      birthday: birthday ?? this.birthday,
      facebookName: facebookName ?? this.facebookName,
      zaloId: zaloId ?? this.zaloId,
      zaloName: zaloName ?? this.zaloName,
      position: position ?? this.position,
      relationTitle: relationTitle ?? this.relationTitle,
      relationColor: relationColor ?? this.relationColor,
      groupTitle: groupTitle ?? this.groupTitle,
      groupColor: groupColor ?? this.groupColor,
      getAssginAgent: getAssginAgent ?? this.getAssginAgent,
      getCustomer: getCustomer ?? this.getCustomer,
      getAllTag: getAllTag ?? this.getAllTag,
      dateCreate: dateCreate ?? this.dateCreate,
      createByUpdate: createByUpdate ?? this.createByUpdate,
    );
  }
}

@embedded
class GetAssginAgent {
  String fullname;
  int id;

  GetAssginAgent({this.fullname = '', this.id = -1});

  factory GetAssginAgent.fromJson(Map<String, dynamic> json) {
    return GetAssginAgent(
      fullname: json['fullname'] ?? "",
      id: json['id'] ?? -1,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullname'] = this.fullname;
    return data;
  }
}

class GetCustomer {
  String fullname;
  int id;

  GetCustomer({this.fullname = '', this.id = -1});

  factory GetCustomer.fromJson(Map<String, dynamic> json) {
    return GetCustomer(fullname: json['fullname'] ?? "", id: json['id'] ?? -1);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullname'] = this.fullname;
    data['id'] = this.id;
    return data;
  }

  GetCustomer copyWith({String? fullname, int? id}) {
    return GetCustomer(
      fullname: fullname ?? this.fullname,
      id: id ?? this.id,
    );
  }

  @override
  String toString() => 'GetCustomer(fullname: $fullname)';
}

class GetAllTag {
  final String name;
  final String color;

  GetAllTag({required this.name, required this.color});
  const GetAllTag.empty({this.name = "", this.color = ""});
  factory GetAllTag.fromJson(Map<String, dynamic> json) {
    // name = json['name'] ?? "";
    // color = json['color'] ?? "";
    return GetAllTag(name: json['name'] ?? "", color: json['color'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = this.name;
    data['color'] = this.color;
    return data;
  }
}

class TypeSend {
  final String name;
  final String id;
  TypeSend({this.name = '', this.id = ''});
  const TypeSend.empty({this.name = '', this.id = ''});
  factory TypeSend.fromJson(Map<String, dynamic> json) {
    return TypeSend(id: json['id'] ?? "", name: json['name'] ?? "");
  }
}

class MainSMS {
  final List<BranchSMS> branchs;
  final List<SMS> sms;
  final List<TypeSend> typeSends;
  MainSMS({this.branchs = const [], this.sms = const [], this.typeSends = const []});
  const MainSMS.empty({this.branchs = const [], this.sms = const [], this.typeSends = const []});
  factory MainSMS.fromJson(Map<String, dynamic> json) {
    return MainSMS(
        typeSends: (json['type_send'] as List).map((e) => TypeSend.fromJson(e)).toList(),
        branchs: (json['brand'] as List).map((e) => BranchSMS.fromJson(e)).toList(),
        sms: (json['template'] as List).map((e) => SMS.fromJson(e)).toList());
  }

  @override
  String toString() => 'MainSMS(branchs: $branchs, sms: $sms ,typeSend $typeSends)';
}

class BranchSMS {
  final String branchName;
  final String branchType;
  const BranchSMS.empty({this.branchName = '', this.branchType = ''});
  BranchSMS({this.branchName = '', this.branchType = ''});
  factory BranchSMS.fromJson(Map<String, dynamic> json) {
    return BranchSMS(branchName: json['brandname'], branchType: json['type']);
  }

  @override
  String toString() => 'BranchSMS(branchName: $branchName, branchType: $branchType)';
}

class FieldsZNS extends Equatable {
  final String title;
  final List<FieldData> listParams;
  final String content;
  final String templateId;

  const FieldsZNS.empty({this.title = '', this.listParams = const [], this.content = '', this.templateId = ''});
  const FieldsZNS({this.title = '', this.listParams = const [], this.content = '', this.templateId = ''});

  factory FieldsZNS.fromJson(Map<String, dynamic> json) {
    return FieldsZNS(
        content: json['content'] ?? "",
        templateId: json['template_id'] ?? "",
        title: json['template_name'] ?? "",
        listParams: (json['list_params'] as List).map((e) => FieldData.fromJson(e)).toList());
  }

  @override
  List<Object?> get props => [title, listParams, content, templateId];

  @override
  String toString() => 'FieldsZNS(title: $title, fields: $listParams)';
}

class FieldsOA extends Equatable {
  final List<FieldsZNS> key;
  final String title;
  final String oaId;
  FieldsOA({this.key = const [], this.title = '', this.oaId = ''});

  const FieldsOA.empty({this.key = const [], this.title = '', this.oaId = ''});
  factory FieldsOA.fromJson(Map<String, dynamic> json) {
    return FieldsOA(
      oaId: json['oa_id'] ?? "",
      key: (json['detail'] as List).map((e) => FieldsZNS.fromJson(e)).toList(),
      title: json['oa_name'] ?? "",
    );
  }

  @override
  String toString() => 'FieldZNS(key: $key, values: $title, oaID $oaId)';

  @override
  // TODO: implement props
  List<Object?> get props => [title, key, oaId];
}

class Circle {
  double radius;
  double diameter;

  Circle(this.radius) : diameter = radius * 2;
}

class FieldData extends Equatable {
  String hint;
  TextEditingController controllerText = TextEditingController();
  // FieldData({required this.hint}) {
  //   controllerText.text = '';
  //
  // }
  //technique initializer list
  FieldData({required this.hint}) : controllerText = TextEditingController(text: '');

  factory FieldData.fromJson(Map<String, dynamic> json) {
    return FieldData(hint: json['name'] ?? "");
  }

  @override
  // TODO: implement props
  List<Object?> get props => [hint];

  @override
  String toString() => 'FieldData(  hint: $hint , controller ${controllerText.text})';
}
