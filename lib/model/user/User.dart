class User {
  final String access_token;
  final String token_type;
  final int expires_in;
  final DataUser data_user;
  final dynamic permissionUser;

  User({
    required this.access_token,
    required this.token_type,
    required this.expires_in,
    required this.data_user,
    required this.permissionUser,
  });

  factory User.fromJson(Map<String, dynamic> jsonData) {
    return User(
      access_token: jsonData['access_token'].toString(),
      token_type: jsonData['token_type'],
      expires_in: jsonData['expires_in'],
      data_user: jsonData['data_user'] != null
          ? DataUser.fromRawJson(jsonData['data_user'])
          : const DataUser.emprty(),
      permissionUser: jsonData['permissions'] ?? [],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "access_token": access_token,
      "token_type": token_type,
      "expires_in": expires_in,
      "permissions": permissionUser,
      "data_user": data_user,
      "permissions": permissionUser,
    };
  }

  @override
  String toString() {
    return 'User(access_token: $access_token, token_type: $token_type, expires_in: $expires_in, data_user: $data_user,permission:$permissionUser)';
  }
}

class DataUser {
  final int agent_id;
  final String email;
  final String firstname;
  final String lastname;
  final String fullname;
  final String level;
  final String extension;
  const DataUser.emprty(
      {this.agent_id = 0,
      this.email = "",
      this.firstname = "",
      this.lastname = "",
      this.fullname = "",
      this.level = "",
      this.extension = ""});
  DataUser(
      {required this.agent_id,
      required this.email,
      required this.firstname,
      required this.lastname,
      required this.fullname,
      required this.level,
      required this.extension});

  factory DataUser.fromRawJson(Map<String, dynamic> jsonData) {
    return DataUser(
        agent_id: jsonData['agent_id'] ?? 0,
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
      "fullname": fullname,
      "level": level,
      "extension": extension
    };
  }

  @override
  String toString() {
    return 'DataUser(agent_id: $agent_id, email: $email, firstname: $firstname, lastname: $lastname, fullname: $fullname, level: $level, extension: $extension)';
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
