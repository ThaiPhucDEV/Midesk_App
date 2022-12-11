import 'dart:convert';

import 'package:flutter/foundation.dart';

<<<<<<< HEAD

=======
>>>>>>> a41e701d559f805ee00f0994c5eb794608f4cf85
class User {
  final String access_token;
  final String token_type;
  final int expires_in;
  final DataUser data_user;
  final Roles roles;
  final dynamic permissionUser;
  final List<dynamic> departments;

  User({
    required this.departments,
    required this.roles,
    required this.access_token,
    required this.token_type,
    required this.expires_in,
    required this.data_user,
    required this.permissionUser,
  });

  factory User.fromJson(Map<String, dynamic> jsonData) {
    return User(
      access_token: jsonData['access_token'],
      token_type: jsonData['token_type'],
      expires_in: jsonData['expires_in'],
      data_user: jsonData['data_user'] != null
          ? DataUser.fromRawJson(jsonData['data_user'])
          : const DataUser.emprty(),
      permissionUser: jsonData['permissions'] ?? [],
      roles: jsonData['roles'] != null
          ? Roles.fromJson(jsonData['roles'])
          : Roles.emprty(),
      departments: jsonData['department'] ?? [],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "access_token": access_token,
      "token_type": token_type,
      "expires_in": expires_in,
      "permissions": permissionUser,
      "data_user": data_user,
      "roles": roles,
      "department": departments
    };
  }

  @override
  String toString() {
    return 'User(access_token: $access_token, token_type: $token_type, expires_in: $expires_in, data_user: $data_user, roles: $roles, permissionUser: $permissionUser, departments: $departments )';
  }
}


class DataUser {
  final int agent_id;
  final String email;
  final String firstname;
  final String lastname;
  final String avatar;
  final String fullname;
  final String level;
  final String extension;
  const DataUser.emprty(
      {this.agent_id = 0,
      this.avatar = " ",
      this.email = "",
      this.firstname = "",
      this.lastname = "",
      this.fullname = "",
      this.level = "",
      this.extension = ""});
  DataUser(
      {required this.agent_id,
      required this.avatar,
      required this.email,
      required this.firstname,
      required this.lastname,
      required this.fullname,
      required this.level,
      required this.extension});

  factory DataUser.fromRawJson(Map<String, dynamic> jsonData) {
    return DataUser(
        agent_id: jsonData['agent_id'] ?? 0,
        avatar: jsonData['avatar'] ?? "",
        email: jsonData['email'] ?? "",
        firstname: jsonData['firstname'] ?? "",
        lastname: jsonData['lastname'] ?? "",
        fullname: jsonData['fullname'] ?? "",
        level: jsonData['level'] ?? "",
        extension: jsonData['extension'] ?? "");
  }
  Map<String, dynamic> toJson() {
    return {
      "agent_id": agent_id,
      "email": email,
      "firstname": firstname,
      "lastname": lastname,
      "avatar": avatar,
      "fullname": fullname,
      "level": level,
      "extension": extension
    };
  }

  @override
  String toString() {
    return 'DataUser(agent_id: $agent_id, email: $email, firstname: $firstname, lastname: $lastname, fullname: $fullname, level: $level, extension: $extension,avata:$avatar)';
  }
}

class PermissionnUser {
  List<dynamic> dashboard;
  List<dynamic> monitorChat;
  PermissionnUser.emprty(
      {this.dashboard = const [], this.monitorChat = const []});
  PermissionnUser({
    required this.dashboard,
    required this.monitorChat,
  });

  PermissionnUser copyWith({
    List<dynamic>? dashboardCskh,
    List<dynamic>? monitorChat,
  }) {
    return PermissionnUser(
      dashboard: dashboardCskh ?? dashboard,
      monitorChat: monitorChat ?? this.monitorChat,
    );
  }

  factory PermissionnUser.fromJson(Map<String, dynamic> json) {
    return PermissionnUser(
        dashboard: json['dashboard'].cast<String>() ?? "",
        monitorChat: json['monitor_chat'].cast<String>() ?? "");
  }

  Map<String, dynamic> toJson() {
    return {"monitor_chat": monitorChat, "dashboard": dashboard};
  }

  @override
  String toString() =>
      'Permissions(dashboardCskh: $dashboard, monitorChat: $monitorChat)';
}

class Roles {
  final NameRole nameRoles;
  final List<dynamic> types;
  Roles({
    required this.nameRoles,
    required this.types,
  });
  const Roles.emprty({this.nameRoles = const NameRole.emprty(), this.types = const []});

  Roles copyWith({
    NameRole? nameRoles,
    List<dynamic>? types,
  }) {
    return Roles(
      nameRoles: nameRoles ?? this.nameRoles,
      types: types ?? this.types,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': nameRoles,
      'type': types,
    };
  }

  factory Roles.fromJson(Map<String, dynamic> map) {
    return Roles(
      nameRoles: map['name'] == null
          ? NameRole.emprty()
          : NameRole.fromJson(map['name']),
      types: List<dynamic>.from(map['type'] ?? []),
    );
  }

  @override
  String toString() => 'Roles(nameRoles: $nameRoles, types: $types)';
}


class NameRole{
  final String? name;
  final String? type;

  NameRole({
    required this.name,
    required this.type,
  });
  const NameRole.emprty({this.name = 'null', this.type = ""});

  NameRole copyWith({
    String? name,
    String? type,
  }) {
    return NameRole(
      name: name ?? this.name,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
    };
  }

  factory NameRole.fromJson(Map<String, dynamic> map) {
    return NameRole(
      name: map['name'] ?? '',
      type: map['type'] ?? "",
    );
  }

  @override
  String toString() => 'Roles(nameRoles: $name, types: $type)';
}

// class PermissionnUser {
//   List<dynamic> dashboard;
//   List<dynamic> monitorChat;

//   PermissionnUser.emprty(
//       {this.dashboard = const [], this.monitorChat = const []});

//   PermissionnUser({
//     required this.dashboard,
//     required this.monitorChat,
//   });

//   PermissionnUser copyWith({
//     List<dynamic>? dashboardCskh,
//     List<dynamic>? monitorChat,
//   }) {
//     return PermissionnUser(
//       dashboard: dashboardCskh ?? dashboard,
//       monitorChat: monitorChat ?? this.monitorChat,
//     );
//   }

//   factory PermissionnUser.fromJson(Map<String, dynamic> json) {
//     return PermissionnUser(
//         dashboard: json['dashboard'] ?? [],
//         monitorChat:
//             json['monitor_chat'] ?? []);
//   }

//   Map<String, dynamic> toJson() {
//     return {"monitor_chat": monitorChat, "dashboard": dashboard};
//   }

//   @override
//   String toString() =>
//       'Permissions(dashboardCskh: $dashboard, monitorChat: $monitorChat)';
// }