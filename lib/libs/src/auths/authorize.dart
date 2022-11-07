class Authorize {
  Map<String, dynamic> _permission = {};

  init(Map<String, dynamic>? values) {
    // Map<String, dynamic> json = jsonDecode(value);

    // var value = jsonDecode(PreferenceUtils.getString('profile')!);
    // var data = User.fromJson(value);
    print('data _permissions');

    _permission = values!["permissions"];
    print('PERMISSION');
    print(_permission);
    print('---values data ---');
    print(values['permissions'].toString());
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

  bool IsEdit(String key) {
    var temp = _permission[key];
    return temp?.any((element) => element.toLowerCase() == "edit") ?? false;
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
