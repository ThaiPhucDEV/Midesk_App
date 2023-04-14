class Contact {
  final int id;
  final String firstname;
  final String lastname;
  final String fullname;
  final List<dynamic> phone;
  final List<dynamic> email;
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
  final List<GetAllTag> getAllTag;
  final int dateCreate;
  final int dateCreateby;

//ham rong
  const Contact.empty(
      {this.firstname = '',
      this.id = 0,
      this.dateCreate = 0,
      this.dateCreateby = 0,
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
  Contact({
    required this.zaloName,
    required this.firstname,
    required this.id,
    required this.dateCreateby,
    required this.dateCreate,
    required this.lastname,
    required this.fullname,
    required this.phone,
    required this.email,
    required this.address,
    required this.birthday,
    required this.facebookName,
    required this.position,
    required this.relationTitle,
    required this.relationColor,
    required this.groupTitle,
    required this.groupColor,
    required this.getAssginAgent,
    required this.getCustomer,
    required this.getAllTag,
  });

  factory Contact.fromJson(Map<dynamic, dynamic> json) {
    return Contact(
        firstname: json['firstname'] ?? "",
        lastname: json['lastname'] ?? "",
        id: json['id'] ?? 0,
        dateCreateby: json['dateupdate'] ?? 0,
        dateCreate: json['datecreate'] ?? 0,
        fullname: json['fullname'] ?? "",
        phone: json['phone'] ?? const [],
        email: json['email'] ?? const [],
        address: json['address'] ?? "",
        birthday: json['birthday'] ?? "",
        facebookName: json['facebook_name'] ?? "-",
        zaloName: json['zalo_name'] ?? "-",
        position: json['position'] ?? "-",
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
                .map((e) => GetAllTag.fromJson(e))
                .toList()
            : []);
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
    if (this.getAssginAgent != null) {
      data['get_assgin_agent'] =
          this.getAssginAgent.map((v) => v.toJson()).toList();
    }

    data['get_customer'] = this.getCustomer.map((v) => v.toJson()).toList();

    data['get_all_tag'] = this.getAllTag.map((v) => v.toJson()).toList();

    return data;
  }

  @override
  String toString() {
    return 'Contact(firstname: $firstname, lastname: $lastname, fullname: $fullname, phone: $phone, email: $email, address: $address, birthday: $birthday, facebookName: $facebookName, zaloName: $zaloName, position: $position, relationTitle: $relationTitle, relationColor: $relationColor, groupTitle: $groupTitle, groupColor: $groupColor, getAssginAgent: $getAssginAgent, getCustomer: $getCustomer, getAllTag: $getAllTag)';
  }
}

class GetAssginAgent {
  final String fullname;
  final String contactName;

  GetAssginAgent({required this.fullname, required this.contactName});

  factory GetAssginAgent.fromJson(Map<String, dynamic> json) {
    return GetAssginAgent(
        fullname: json['fullname'] ?? "",
        contactName: json['contact_name'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['agent_name'] = this.fullname;
    data['contact_name'] = this.contactName;
    return data;
  }
}

class GetCustomer {
  final String fullname;

  GetCustomer({required this.fullname});

  factory GetCustomer.fromJson(Map<String, dynamic> json) {
    return GetCustomer(fullname: json['fullname'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullname'] = this.fullname;
    return data;
  }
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
