import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../utils/preference_utils.dart';

class Department extends Equatable {
  final int id;
  final String name;
  const Department.empty({this.id = -1, this.name = ''});
  Department({required this.id, required this.name});

  @override
  // TODO: implement props
  List<Object?> get props => [id, name];
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }

  factory Department.fromJson(Map<String, dynamic> map) {
    return Department(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
    );
  }

  String toJsonString() => json.encode(toJson());

  @override
  String toString() => 'Department(id: $id, name: $name)';
}

class User extends Equatable {
  final String access_token;
  final String token_type;
  final int expires_in;
  final DataUser data_user;
  final Roles roles;
  final dynamic permissionUser;
  final List<Department> departments;

  @override
  // TODO: implement props
  List<Object?> get props => [
        token_type,
        expires_in,
        data_user,
        roles,
        permissionUser,
        departments,
      ]; //access_token
  @override
  String toString() {
    return 'User{access_token: $access_token, token_type: $token_type, expires_in: $expires_in, data_user: $data_user, roles: $roles, permissionUser: $permissionUser, departments: $departments}';
  }

  User({
    required this.departments,
    required this.roles,
    required this.access_token,
    required this.token_type,
    required this.expires_in,
    required this.data_user,
    required this.permissionUser,
  });
  const User.empty({
    this.departments = const [],
    this.roles = const Roles.empty(),
    this.access_token = '',
    this.token_type = '',
    this.expires_in = -1,
    this.data_user = const DataUser.empty(),
    this.permissionUser,
  });

  factory User.fromJson(Map<String, dynamic> jsonData) {
    return User(
      access_token: jsonData['access_token'],
      token_type: jsonData['token_type'],
      expires_in: jsonData['expires_in'],
      data_user: jsonData['data_user'] != null ? DataUser.fromRawJson(jsonData['data_user']) : const DataUser.empty(),
      permissionUser: jsonData['permissions'] ?? [],
      roles: jsonData['roles'] != null ? Roles.fromJson(jsonData['roles']) : const Roles.empty(),
      departments: jsonData['department'] != null ? (jsonData['department'] as List).map((e) => Department.fromJson(e)).toList() : [],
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

  User copyWith({
    String? access_token,
    String? token_type,
    int? expires_in,
    DataUser? data_user,
    Roles? roles,
    dynamic? permissionUser,
    List<Department>? departments,
  }) {
    return User(
      access_token: access_token ?? this.access_token,
      token_type: token_type ?? this.token_type,
      expires_in: expires_in ?? this.expires_in,
      data_user: data_user ?? this.data_user,
      roles: roles ?? this.roles,
      permissionUser: permissionUser ?? this.permissionUser,
      departments: departments ?? this.departments,
    );
  }
}

class DataUser extends Equatable {
  final int agent_id;
  final String email;
  final String firstname;
  final String lastname;
  final String avatar;
  final String fullname;
  final String level;
  final String extension;
  final int contactId;
  final int groupId;
  final String amiDomain;
  final String phone;

  @override
  // TODO: implement props
  List<Object?> get props => [agent_id, email, firstname, lastname, avatar, fullname, level, extension, contactId, groupId, amiDomain, phone];
  const DataUser.empty(
      {this.agent_id = 0,
      this.amiDomain = "",
      this.phone = "",
      this.avatar = "",
      this.groupId = -1,
      this.contactId = -1,
      this.email = "",
      this.firstname = "",
      this.lastname = "",
      this.fullname = "",
      this.level = "",
      this.extension = ""});
  DataUser(
      {required this.agent_id,
      required this.avatar,
      required this.phone,
      required this.email,
      required this.groupId,
      required this.contactId,
      required this.amiDomain,
      required this.firstname,
      required this.lastname,
      required this.fullname,
      required this.level,
      required this.extension});

  factory DataUser.fromRawJson(Map<String, dynamic> jsonData) {
    return DataUser(
        phone: jsonData['phone'] ?? "0909090909**",
        agent_id: jsonData['agent_id'] ?? 0,
        avatar: jsonData['avatar'] ?? "",
        amiDomain: jsonData['ami_domain'] ?? "",
        email: jsonData['email'] ?? "",
        groupId: jsonData['groupid'] ?? -1,
        contactId: jsonData['contact_id'] ?? -1,
        firstname: jsonData['firstname'] ?? "",
        lastname: jsonData['lastname'] ?? "",
        fullname: jsonData['fullname'] ?? "",
        level: jsonData['level'] ?? "",
        extension: jsonData['extension'] ?? "Empty Extension");
  }
  Map<String, dynamic> toJson() {
    return {
      "agent_id": agent_id,
      "phone": phone,
      "email": email,
      "groupid": groupId,
      "firstname": firstname,
      "lastname": lastname,
      "avatar": avatar,
      "contact_id": contactId,
      "fullname": fullname,
      "level": level,
      "ami_domain": amiDomain,
      "extension": extension
    };
  }

  @override
  String toString() {
    return 'DataUser(phone:: $phone ,amiDomain: $amiDomain,agent_id: $agent_id, email: $email, firstname: $firstname, lastname: $lastname, fullname: $fullname, level: $level, extension: $extension,avata:$avatar)';
  }

  DataUser copyWith({
    int? agent_id,
    String? email,
    String? firstname,
    String? lastname,
    String? avatar,
    String? fullname,
    String? level,
    String? extension,
    int? contactId,
    int? groupId,
    String? amiDomain,
    String? phone,
  }) {
    return DataUser(
      agent_id: agent_id ?? this.agent_id,
      email: email ?? this.email,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      avatar: avatar ?? this.avatar,
      fullname: fullname ?? this.fullname,
      level: level ?? this.level,
      extension: extension ?? this.extension,
      contactId: contactId ?? this.contactId,
      groupId: groupId ?? this.groupId,
      amiDomain: amiDomain ?? this.amiDomain,
      phone: phone ?? this.phone,
    );
  }
}

class Roles extends Equatable {
  final NameRole nameRoles;
  final List<dynamic> types;
  Roles({
    required this.nameRoles,
    required this.types,
  });
  const Roles.empty({this.nameRoles = const NameRole.empty(), this.types = const []});

  @override
  // TODO: implement props
  List<Object?> get props => [nameRoles, types];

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
      nameRoles: map['name'] == null ? NameRole.empty() : NameRole.fromJson(map['name']),
      types: List<dynamic>.from(map['type'] ?? []),
    );
  }

  @override
  String toString() => 'Roles(nameRoles: $nameRoles, types: $types)';
}

class NameRole extends Equatable {
  final String? name;
  final String? type;

  NameRole({
    required this.name,
    required this.type,
  });
  const NameRole.empty({this.name = 'null', this.type = ""});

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

  @override
  // TODO: implement props
  List<Object?> get props => [name, type];
}
