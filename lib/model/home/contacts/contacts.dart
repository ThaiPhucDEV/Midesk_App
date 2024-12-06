import 'package:equatable/equatable.dart';
import 'package:isar/isar.dart';
part 'contacts.g.dart';

@collection
class Contacts {
  final Id id;
  final List<DataContacts> data;

  @override
  String toString() {
    return 'Contacts{id: $id, data: $data}';
  }

  Contacts copyWith({int? id, List<DataContacts>? data}) {
    return Contacts(id: id ?? this.id, data: data ?? this.data);
  }

  Contacts({this.data = const [], this.id = -1});
  const Contacts.empty({this.data = const [], this.id = -1});

  factory Contacts.fromJson(Map<dynamic, dynamic> json) {
    return Contacts(data: json['data'] != null ? (json['data'] as List).map((e) => DataContacts.fromJson(e)).toList() : []);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['data'] = this.data.map((v) => v.toJson()).toList();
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

@embedded
class DataContacts extends Equatable {
  final int id;
  final int groupid;
  final String contactId;
  final String honor;
  final String firstname;
  final String lastname;
  final String fullname;
  final String? avatar;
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
    this.phone = '',
    this.fullname = 'Requester',
    this.avatar = ' ',
    this.email = '',
    this.address = ' ',
  });
  DataContacts(
      {this.id = -1,
      this.groupid = -1,
      this.datecreate = -1,
      this.dateupdate = -1,
      this.contactId = ' ',
      this.honor = ' ',
      this.firstname = ' ',
      this.lastname = ' ',
      this.phone = '',
      this.fullname = 'Requester',
      this.avatar = ' ',
      this.email = '',
      this.address = ' '});

  factory DataContacts.fromJson(Map<String, dynamic> json) {
    return DataContacts(
        id: json['id'] ?? -1,
        email: (json['email'] == null || json['email'] == "") ? "" : json['email'],
        groupid: json['groupid'] ?? -1,
        contactId: json['contact_id'] ?? "",
        honor: json['honor'] ?? "",
        firstname: json['firstname'] ?? "",
        lastname: json['lastname'] ?? "",
        fullname: (json['fullname'] == null || json['fullname'] == " ") ? "No name" : json['fullname'],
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
    data['name'] = this.fullname;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['address'] = this.address;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;

    return data;
  }

  @override
  String toString() {
    return 'DataContacts fullname: $fullname ';
  }

  @override
  // TODO: implement props
  List<Object?> get props => [id, groupid, datecreate, dateupdate, contactId, honor, firstname, lastname, phone, fullname, avatar, email, address];
}
