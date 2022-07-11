class Contact {
  bool? status;
  String? message;
  Data? data;

  Contact({this.status, this.message, this.data});

  Contact.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? contactId;
  Null? honor;
  String? firstname;
  String? lastname;
  String? fullname;
  Null? gender;
  Null? phone;
  String? email;
  Null? address;
  Null? province;
  Null? district;
  Null? birthday;
  Null? facebookId;
  Null? facebookName;
  Null? zaloId;
  Null? zaloName;
  Null? zaloAvatar;

  Data(
      {this.id,
      this.contactId,
      this.honor,
      this.firstname,
      this.lastname,
      this.fullname,
      this.gender,
      this.phone,
      this.email,
      this.address,
      this.province,
      this.district,
      this.birthday,
      this.facebookId,
      this.facebookName,
      this.zaloId,
      this.zaloName,
      this.zaloAvatar});
  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    contactId = json['contact_id'];
    honor = json['honor'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    fullname = json['fullname'];
    gender = json['gender'];
    phone = json['phone'];
    email = json['email'];
    address = json['address'];
    province = json['province'];
    district = json['district'];
    birthday = json['birthday'];
    facebookId = json['facebook_id'];
    facebookName = json['facebook_name'];
    zaloId = json['zalo_id'];
    zaloName = json['zalo_name'];
    zaloAvatar = json['zalo_avatar'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contact_id'] = this.contactId;
    data['honor'] = this.honor;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['fullname'] = this.fullname;
    data['gender'] = this.gender;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['address'] = this.address;
    data['province'] = this.province;
    data['district'] = this.district;
    data['birthday'] = this.birthday;
    data['facebook_id'] = this.facebookId;
    data['facebook_name'] = this.facebookName;
    data['zalo_id'] = this.zaloId;
    data['zalo_name'] = this.zaloName;
    data['zalo_avatar'] = this.zaloAvatar;
    return data;
  }
}
