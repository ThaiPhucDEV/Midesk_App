import 'dart:convert';
import 'dart:developer';

import '../../model/user/User.dart';
import '../../service/service_location.dart';
import '../../utils/preference_utils.dart';
import '../app_exception.dart';
import '../constants_base.dart';
import '../rest_api.dart';

class SettingAPI {
  final _apiDioHttpProvider = locator<DioHttpProvider>();
  Future updatePasswordAPI({String passOld = '', String passNew = ''}) async {
    var param = {'old_password': passOld, 'new_password': passNew};
    try {
      // return _apiDioHttpProvider.dioGetRequestWithV2('notification/$id',
      //     params: param);
      //{{url}}api/v3/auth/password-change
      var data = await _apiDioHttpProvider.dioPostRequest('v3/auth/password-change', params: param);
      return data;
    } catch (e) {
      log('error from update $e');
      return Future.error(e);
    }
  }

  Future getDataChart({String? rangeDate, String idAgent = '', String idTeam = ''}) async {
    //{{url}}api/v2/report/ReportAll
    var params = {'date': rangeDate, 'team': idTeam, 'agent': idAgent};
    var data = await _apiDioHttpProvider.dioGetRequest('v2/report/ReportAll', params: params);
    log('data report $data');
    return data;
  }

  Future updateProfileAPI(
      {required String firstName, required String lastName, required String email, required String phone}) async {
    try {
      var user = PreferenceUtils.getString("profile");
      User users = User.fromJson(jsonDecode(user ?? ""));
      final params = {
        'firstname': firstName,
        'lastname': lastName,
        'email': email,
        'phone': phone,
      };
      var data = await _apiDioHttpProvider.dioPutRequest('v3/agent/${users.data_user.agent_id}', params: params);
      log('response updateProfileAPI $data');
      return data;
    } catch (e, stacktrace) {
      log('exception =>> $e , stacktrace =>> $stacktrace');
      return Future.error(e);
    }
  }
}
