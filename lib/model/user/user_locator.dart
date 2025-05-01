import 'dart:convert';
import 'dart:developer';

import '../../model/user/User.dart';
import '../../utils/preference_utils.dart';

enum RemoveRestore { restore, removed, normal }

class UserLocator {
  getUserMap() {
    var data = PreferenceUtils.getString("profile") ?? "";
    if (data != '') {
      return jsonDecode(PreferenceUtils.getString("profile") ?? "");
    }
  }

  RemoveRestore actionRemoveRestore = RemoveRestore.normal;

  set setRemoveRestore(RemoveRestore payload) {
    actionRemoveRestore = payload;
    log('setRemoveRestore $actionRemoveRestore');
  }

  RemoveRestore get getRemoveRestore {
    log('getRemove $actionRemoveRestore');
    return actionRemoveRestore;
  }

  int getId() {
    var userMap = jsonDecode(PreferenceUtils.getString("profile") ?? "");
    var data = User.fromJson(userMap);
    log("getId User  $data");
    return data.data_user.agent_id;
  }

  User getUser() {
    var userMap = jsonDecode(PreferenceUtils.getString("profile") ?? "");
    return User.fromJson(userMap);
  }

  DataUser getDataUser() {
    return getUser().data_user;
  }

  List<Department> getDepartment() {
    var userMap = jsonDecode(PreferenceUtils.getString("profile") ?? "");
    var data = User.fromJson(userMap);
    return data.departments;
  }

  int getGroupId() {
    var userMap = jsonDecode(PreferenceUtils.getString("profile") ?? "");
    var data = User.fromJson(userMap);
    return data.data_user.groupId;
  }
}
