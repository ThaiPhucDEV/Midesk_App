import 'dart:convert';
import 'package:midesk/model/user/User.dart';

class Authorize {
  late Map<String, dynamic> _permission = <String, dynamic>{};
  void init(String value) {
    Map<String, dynamic>? json = jsonDecode(value);
    print('-------------- object -------------- ');
    print(json);
    _permission = json?['permissions'];
  }

  bool IsView(String key) {
    final temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "view") ?? false;
  }

  bool IsEdit(String key) {
    final temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "Edit") ?? false;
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
