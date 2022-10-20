import 'dart:async' show Future;

class Permission {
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
