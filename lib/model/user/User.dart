class User {
  final String? access_token;
  final String? token_type;
  final int? expires_in;
  final DataUser? data_user;
  //final Roles? roles;
  //final List<String>? department;

  User({this.access_token, this.token_type, this.expires_in, this.data_user});

  factory User.fromJson(Map<String, dynamic> jsonData) {
    return User(
        access_token: jsonData['access_token'],
        token_type: jsonData['token_type'],
        expires_in: jsonData['expires_in'],
        data_user: DataUser.fromRawJson(jsonData['data_user']));
  }
  Map<String, dynamic> toJson() {
    return {
      "access_token": access_token,
      "token_type": token_type,
      "expires_in": expires_in,
      "data_user": data_user,
    };
  }
}

class DataUser {
  final int? agent_id;
  final String? email;
  final String? firstname;
  final String? lastname;
  final String? fullname;
  final String? level;
  final String? extension;

  DataUser(
      {this.agent_id,
      this.email,
      this.firstname,
      this.lastname,
      this.fullname,
      this.level,
      this.extension});

  factory DataUser.fromRawJson(Map<String, dynamic> jsonData) {
    return DataUser(
        agent_id: jsonData['agent_id'],
        email: jsonData['email'],
        firstname: jsonData['firstname'],
        lastname: jsonData['lastname'],
        fullname: jsonData['fullname'],
        level: jsonData['level'],
        extension: jsonData['extension']);
  }
  Map<String, dynamic> toJson() {
    return {
      "agent_id": agent_id,
      "email": email,
      "firstname": firstname,
      "lastname": lastname,
      "fullname": fullname,
      "level": level,
      "extension": extension
    };
  }
}

class Roles {
  final String? name;
  List<String>? type;

  Roles({this.name, this.type});

  factory Roles.fromRawJson(Map<String, dynamic> jsonData) {
    return Roles(
      name: jsonData['agent_id'],
      type: jsonData['email'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "type": type,
    };
  }
}

class Permissions {}
