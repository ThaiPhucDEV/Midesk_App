/// id : 29
/// fullname : "Dân  DEV"
/// last_login : 1718957338

class AgentOnline {
  AgentOnline({
    int? id,
    String? fullname,
    int? lastLogin,
  }) {
    _id = id;
    _fullname = fullname;
    _lastLogin = lastLogin;
  }

  @override
  String toString() {
    return 'AgentOnline{ id: $_id,  fullname: $_fullname, lastLogin: $_lastLogin}';
  } //declare variable

  int? _id;
  String? _fullname;
  int? _lastLogin;
  AgentOnline.fromJson(Map<String, dynamic> json) {
    _id = json['id'] ?? 0;
    _fullname = json['fullname'] ?? "";
    _lastLogin = json['last_login'] ?? 0;
  }
  AgentOnline copyWith({
    int? id,
    String? fullname,
    int? lastLogin,
  }) =>
      AgentOnline(
        id: id ?? _id,
        fullname: fullname ?? _fullname,
        lastLogin: lastLogin ?? _lastLogin,
      );
  int? get id => _id;
  String? get fullname => _fullname;
  int? get lastLogin => _lastLogin;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['fullname'] = _fullname;
    map['last_login'] = _lastLogin;
    return map;
  }
}
