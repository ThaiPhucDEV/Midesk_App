import 'dart:convert';

import '../../model/user/User.dart';
import '../../utils/preference_utils.dart';

class UserLocator {
  getUserMap() {
    return jsonDecode(PreferenceUtils.getString("profile")!);
  }

  int getId() {
    var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
    var data = User.fromJson(userMap!);

    return data.data_user.agent_id;
  }

  User getUser() {
    var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
    return User.fromJson(userMap);
  }
  int getGroupId() {
    var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
    var data = User.fromJson(userMap!);

    return data.data_user.groupId;
  }
}
