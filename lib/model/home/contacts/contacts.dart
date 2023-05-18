class Contacts {
  final List<DataContacts> data;

  Contacts({required this.data});
  const Contacts.empty({this.data = const []});

  factory Contacts.fromJson(Map<dynamic, dynamic> json) {
    return Contacts(
        data: json['data'] != null
            ? (json['data'] as List)
                .map((e) => DataContacts.fromJson(e))
                .toList()
            : []);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DataContacts2 extends DataContacts {
  DataContacts2(
      {super.id = 1,
      super.groupid = -1,
      super.contactId = '',
      super.honor = '',
      super.firstname = '',
      super.lastname = '',
      required super.fullname,
      super.avatar = '',
      required super.phone,
      required super.email,
      required super.address,
      super.datecreate = -1,
      super.dateupdate = -1});
}

class DataContacts {
  final int id;
  final int groupid;
  final String contactId;
  final String honor;
  final String firstname;
  final String lastname;
  final String fullname;
  final String avatar;
  final String phone;
  final String email;
  final String address;
  final int datecreate;
  final int dateupdate;
  const DataContacts.empty({
    this.id = -1,
    this.groupid = -1,
    this.datecreate = -1,
    this.dateupdate = -1,
    this.contactId = ' ',
    this.honor = ' ',
    this.firstname = ' ',
    this.lastname = ' ',
    this.phone = ' ',
    this.fullname = 'Requester',
    this.avatar = ' ',
    this.email = ' ',
    this.address = ' ',
  });
  DataContacts(
      {required this.id,
      required this.groupid,
      required this.contactId,
      required this.honor,
      required this.firstname,
      required this.lastname,
      required this.fullname,
      required this.avatar,
      required this.phone,
      required this.email,
      required this.address,
      required this.datecreate,
      required this.dateupdate});

  factory DataContacts.fromJson(Map<String, dynamic> json) {
    return DataContacts(
        id: json['id'] ?? -1,
        email: (json['email'] == null || json['email'] == "")
            ? "No email"
            : json['email'],
        groupid: json['groupid'] ?? -1,
        contactId: json['contact_id'] ?? "",
        honor: json['honor'] ?? "",
        firstname: json['firstname'] ?? "",
        lastname: json['lastname'] ?? "",
        fullname: (json['fullname'] == null || json['fullname'] == " ")
            ? "No name"
            : json['fullname'],
        avatar: json['avatar'] ?? "",
        address: json['address'] ?? "",
        phone: json['phone'] ?? "",
        datecreate: json['datecreate'] ?? -1,
        dateupdate: json['dateupdate'] ?? -1);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['groupid'] = this.groupid;
    data['contact_id'] = this.contactId;
    data['honor'] = this.honor;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['fullname'] = this.fullname;
    data['avatar'] = this.avatar;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['address'] = this.address;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;

    return data;
  }

  @override
  String toString() {
    return '$fullname';
  }
}
