import 'package:isar/isar.dart';

import '../../chat/MessageDetail.dart';
import '../ticket/ticket/tags.dart';
part 'contact.g.dart';

class Contact {
  final int id;
  final String firstname;
  final String lastname;
  final String fullname;
  final List<String> phone;
  final List<String> email;
  final String address;
  final String birthday;
  final String facebookName;
  final String zaloName;
  final String position;
  final String relationTitle;
  final String relationColor;
  final String groupTitle;
  final String groupColor;
  final List<GetAssginAgent> getAssginAgent;
  final List<GetCustomer> getCustomer;
  final List<TagsContact> getAllTag;
  final int dateCreate;
  final String createByUpdate;
  static List<String> mapp = ['data1', 'data2', 'data3'];
//ham rong
  const Contact.empty(
      {this.firstname = '',
      this.id = 0,
      this.dateCreate = 0,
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
      this.dateCreate = 0,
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

  factory Contact.fromJson(Map<dynamic, dynamic> json) {
    List<String> phoneData = json['phone'] == null
        ? const []
        : (json['phone'] as List).map((e) => e.toString()).toList();
    List<String> emailData = json['email'] == null
        ? const []
        : (json['email'] as List).map((e) => e.toString()).toList();

    var data = Contact(
        firstname: json['firstname'] ?? "",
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
        position: json['position'] ?? "",
        relationTitle: json['relation_title'] ?? "",
        relationColor: json['relation_color'] ?? "",
        groupTitle: json['group_title'] ?? "",
        groupColor: json['group_color'] ?? "",
        getAssginAgent: (json['get_assgin_agent'] != null)
            ? (json['get_assgin_agent'] as List)
                .map((e) => GetAssginAgent.fromJson(e))
                .toList()
            : [],
        getCustomer: (json['get_customer'] != null)
            ? (json['get_customer'] as List)
                .map((e) => GetCustomer.fromJson(e))
                .toList()
            : [],
        getAllTag: (json['get_all_tag'] != null)
            ? (json['get_all_tag'] as List)
                .map((e) => TagsContact.fromJson(e))
                .toList()
            : []);
    return data;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['address'] = this.address;
    data['birthday'] = this.birthday;
    data['facebook_name'] = this.facebookName;
    data['zalo_name'] = this.zaloName;
    data['position'] = this.position;
    data['relation_title'] = this.relationTitle;
    data['relation_color'] = this.relationColor;
    data['group_title'] = this.groupTitle;
    data['group_color'] = this.groupColor;
    data['get_assgin_agent'] =
        this.getAssginAgent.map((v) => v.toJson()).toList();

    data['get_customer'] = this.getCustomer.map((v) => v.toJson()).toList();

    data['get_all_tag'] = this.getAllTag.map((v) => v.toJson()).toList();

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
    String? birthday,
    String? facebookName,
    String? zaloName,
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
      lastname: lastname ?? this.lastname,
      fullname: fullname ?? this.fullname,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      birthday: birthday ?? this.birthday,
      facebookName: facebookName ?? this.facebookName,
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
