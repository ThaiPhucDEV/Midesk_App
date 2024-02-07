import 'package:get/get.dart';

class Authorize {
  Map<String, dynamic> _permission = {};
  Map<String, dynamic> _roles = {};

  init(Map<String, dynamic>? values) {
    _permission = values!["permissions"];
    _roles = values["roles"];
  }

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

  ContactHide IsHidePhone(String key) {
    //config hide
    var temp = _permission[key]['contact'];
    print('data contact hide $temp');
    if (temp != null) {
      return ContactHide(fullname: temp, phone: temp, email: temp);
    } else {
      return ContactHide.empty();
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
  final String start;
  final String replace;
  const DataReplace(this.start, this.replace);
  const DataReplace.empty({this.start = '', this.replace = ''});
  factory DataReplace.fromJson(Map<String, dynamic> json) {
    return DataReplace(json['start'] ?? '', json['replace'] ?? "");
  }
}

class ContactHide {
  final String fullname;
  final DataReplace phone;
  final DataReplace email;
  ContactHide({this.fullname = '', this.phone = const DataReplace.empty(), this.email = const DataReplace.empty()});
  const ContactHide.empty({this.fullname = '', this.phone = const DataReplace.empty(), this.email = const DataReplace.empty()});
  factory ContactHide.fromJson(Map<String, dynamic> json) {
    return ContactHide(fullname: json['fullname'] ?? "", phone: json['phone'] ?? DataReplace.empty(), email: json['email'] ?? DataReplace.empty());
  }
}
