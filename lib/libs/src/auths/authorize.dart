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
    return temp?.any((element) => element == "adminx" || element == "Supervisor"
            //  ||
            // element == "Admin"
            ) ??
        false;
  }

  List<String> permission = <String>[
    "view",
    "view_data",
    "add",
    "edit",
    "delete",
    "export"
  ];

  bool isPresent(String permissionName) {
    return permission.contains(permissionName);
  }
}
