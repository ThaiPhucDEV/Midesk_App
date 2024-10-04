class Authorize {
  Map<String, dynamic> _permission = {};
  Map<String, dynamic> _roles = {};

  init(Map<String, dynamic>? values) {
    _permission = values!["permissions"];
    _roles = values["roles"];
  }

  static final Authorize _singleton = Authorize._internal();
  factory Authorize() {
    return _singleton;
  }
  Authorize._internal();

//---begin-permissions---///
  // isDashBoardViews(List<dynamic> values) {
  //   if (values.contains("view")) return true;
  //   return false;
  // }

//---end---///

  bool IsView(String key) {
    var temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "view") ?? false;
  }

  bool isViewAddEdit(String key) {
    var temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "view" || element.toLowerCase() == "add" || element.toLowerCase() == "edit") ?? false;
  }

  ContactHide hideInformation(String key) {
    //config hide
    var temp = _permission[key];
    if (temp != null) {
      var value = temp['contact'];
      return ContactHide.fromJson(value);
    } else {
      return const ContactHide.empty();
    }
  }

  bool IsAdd(String key) {
    var temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "add") ?? false;
  }

  bool IsDelete(String key) {
    var temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "delete") ?? false;
  }

  bool IsEdit(String key) {
    var temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "edit") ?? false;
  }

  bool IsViewDepartment(String key) {
    var temp = _roles[key];
    return temp?.any((element) => element == "admin" || element == "Supervisor"
            //  ||
            // element == "Admin"
            ) ??
        false;
  }

  List<String> permission = <String>["view", "view_data", "add", "edit", "delete", "export"];

  bool isPresent(String permissionName) {
    return permission.contains(permissionName);
  }
}

class DataReplace {
  final int start;
  final int replace;
  const DataReplace(this.start, this.replace);
  const DataReplace.empty({this.start = -1, this.replace = -1});
  factory DataReplace.fromJson(Map<String, dynamic> json) {
    return DataReplace(json['start'] ?? -1, json['replace'] ?? -1);
  }
}

class ContactHide {
  final String fullname;
  final DataReplace phone;
  final DataReplace email;
  ContactHide({this.fullname = '', this.phone = const DataReplace.empty(), this.email = const DataReplace.empty()});
  const ContactHide.empty({this.fullname = '', this.phone = const DataReplace.empty(), this.email = const DataReplace.empty()});
  factory ContactHide.fromJson(Map<String, dynamic> json) {
    return ContactHide(
        fullname: json['fullname'] ?? "",
        phone: json['phone'] != null ? DataReplace.fromJson(json['phone']) : const DataReplace.empty(),
        email: json['email'] != null ? DataReplace.fromJson(json['email']) : const DataReplace.empty());
  }
}
