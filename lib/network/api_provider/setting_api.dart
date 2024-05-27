import '../../service/service_location.dart';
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
      print('error from update $e');
      return Future.error(e);
    }
  }

  Future getDataChart({String? rangeDate, String idAgent = '', String idTeam = ''}) async {
    //{{url}}api/v2/report/ReportAll
    var params = {'date': rangeDate, 'team': idTeam, 'agent': idAgent};
    var data = await _apiDioHttpProvider.dioGetRequest('v2/report/ReportAll', params: params);
    print('data report $data');
    return data;
  }
}
