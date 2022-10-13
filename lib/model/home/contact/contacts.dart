class Contacts {
  final List<Data>? data;

  Contacts({required this.data});
  const Contacts.emprty({this.data = const []});

  factory Contacts.fromJson(Map<dynamic, dynamic> json) {
    return Contacts(
        data: json['data'] != null
            ? (json['data'] as List).map((e) => Data.fromJson(e)).toList()
            : []);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? firstname;
  String? lastname;
  String? fullname;
  String? phone;
  String? email;
  int? datecreate;
  int? dateupdate;

  Data({
    this.firstname,
    this.lastname,
    this.fullname,
    this.phone,
    this.email,
  });

  Data.fromJson(Map<String, dynamic> json) {
    firstname = json['firstname'];
    lastname = json['lastname'];
    fullname = json['fullname'];
    phone = json['phone'];

    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();

    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    data['email'] = this.email;
    return data;
  }
}
