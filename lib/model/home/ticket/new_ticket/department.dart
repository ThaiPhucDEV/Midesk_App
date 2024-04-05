import 'package:isar/isar.dart';
part 'department.g.dart';

@collection
class Departments {
  Id teamId;
  String teamName;
  int countAgent;
  Departments({this.teamId = 0, this.teamName = '', this.countAgent = 0});

  factory Departments.fromJson(Map<String, dynamic> json) {
    return Departments(countAgent: json['countAgent'] ?? 0, teamId: json['team_id'] ?? -1, teamName: json['team_name'] ?? "");
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = Map<String, dynamic>();
    json['countAgent'] = this.countAgent;
    json['team_id'] = this.teamId;
    json['team_name'] = this.teamName;
    return json;
  }
}

@collection
class AssignAgents {
  Id idAgent = Isar.autoIncrement;
  int id;
  String phone;
  String name;
  String email;
  int teamId;
  int createBy;
  int dateCreate;
  AssignAgents(
      {this.id = -1,
      this.dateCreate = -1,
      this.teamId = -1,
      this.createBy = -1,
      this.phone = '',
      this.name = '',
      this.email = ''});
  factory AssignAgents.fromJson(Map<String, dynamic> json) {
    return AssignAgents(
        teamId: json['teamId'] ?? -1,
        id: json['id'] ?? -1,
        phone: json['phone'] ?? "",
        dateCreate: json['datecreate'] ?? -1,
        createBy: json['createby'] ?? -1,
        name: json['fullname'] ?? "",
        email: json['email'] ?? "");
  }

  @override
  String toString() {
    return 'AssignAgents{  phone: $phone, name: $name, email: $email, teamId: $teamId, createBy: $createBy}';
  }
}
