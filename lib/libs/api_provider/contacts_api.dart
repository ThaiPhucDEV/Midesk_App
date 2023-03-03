import 'package:midesk/model/home/contacts/contacts.dart';
import 'package:midesk/network/app_exception.dart';

import '../../network/rest_api.dart';

class ContactAPI {
  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchcontacts() async {
    var params = {'order_by': 'id:asc,contact_id:desc', 'limit': 100};
    var res = await _apiDioHttpProvider.dioGetRequestWithV2('contact',
        params: params);
    if (res != null) {
      print('result api customers');
      print(res.toString());
      return res;
    }
    return {};
  }

  // create contact
  Future createContactAPI({required DataContacts contact}) async {
    String url = 'contact';
    Map<String, dynamic> body = {
      'fullname': contact.fullname,
      'phone': contact.phone,
      'email': contact.email,
      'address': contact.address
    };
    try {
      var res = await _apiDioHttpProvider.dioPostRequest(url, body: body);
      print('data create contact API');
      print('data create contact API :' + res.toString());
    } on AppException catch (e) {
      print(e.toString());
      return Future.error(e.errorCode.toString());
    }
  }

  Future searchContactAPI(String value) async {
    try {
      String url = 'contact';
      var params = {
        "search_all": "$value",
        "order_by": "id:asc,contact_id:desc"
      };
      var res =
          await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);

      print('data search contact ' + res.toString());
      return res;
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

//fetch details contact
  Future<Map<String, dynamic>> fetchDetailContact(int id) async {
    try {
      var Url = 'contact/$id';
      var res = await _apiDioHttpProvider.dioGetRequest(Url);
      return res;
    } on Exception catch (e) {
      return Future.error(e);
    }
  }
}
