import 'package:midesk/network/api_provider/setting_api.dart';

import '../model/home/setting/report.dart';
import '../network/app_exception.dart';
import '../utils/app_string.dart';

class SettingRepo {
  SettingAPI settingAPI = SettingAPI();
  Future updatePositionAdress(String oldPass, String newPass) async {
    try {
      return await settingAPI.updatePasswordAPI(passNew: newPass, passOld: oldPass);
    } on AppException catch (e) {
      return Future.error(e);
    }
    // on TimeOutException {
    //   return Future.error(AppString.textInternetFail);
    // } on BadRequestException {
    //   return Future.error('Data already exists!');
    // } on ManyRequestException {
    //   return Future.error('Many requester to server');
    // } on PageNotFoundException {
    //   //old pass equal new pass
    //   return Future.error('Please check old password and new password');
    // } on UnauthorisedException {
    //   return Future.error('The new password can not be like the old one');
    // } on SyntaxRequestException {
    //   return Future.error(
    //       'Character length error! Characters must be more than 6');
    // }
  }

  Future getDataChart({String? rangeDate, String idAgent = '', String idTeam = ''}) async {
    var data = await settingAPI.getDataChart(rangeDate: rangeDate, idAgent: idAgent, idTeam: idTeam);
    return (DataReport.fromJson(data['data']));
  }

  Future updateProfileRepo(
      {required String firstName, required String lastName, required String email, required String phone}) async {
    try {
      return await settingAPI.updateProfileAPI(firstName: firstName, lastName: lastName, email: email, phone: phone);
    } on AppException catch (e) {
      print('error updateProfileRepo repo2 $e');
      return Future.error(e);
    }
  }
}
