class Departments {
  int teamId;
  String teamName;
  int countAgent;
  Departments({this.teamId = 0, this.teamName = '', this.countAgent = 0});

  factory Departments.fromJson(Map<String, dynamic> json) {
    return Departments(countAgent: json['countAgent'], teamId: json['team_id'], teamName: json['team_name']);
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = Map<String, dynamic>();
    json['countAgent'] = this.countAgent;
    json['team_id'] = this.teamId;
    json['team_name'] = this.teamName;
    return json;
  }
}

class AssignAgents {}
