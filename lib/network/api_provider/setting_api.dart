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
      var data = await _apiDioHttpProvider
          .dioPostRequest('v3/auth/password-change', params: param);
      return data;
    } catch (e) {
      print('error from update $e');
      return Future.error(e);
    }
  }
}
