import '../../model/home/contacts/contact.dart';
import '../../network/rest_api.dart';

class ContactAPI {
  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchcontacts() async {
    var params = {
      'page': '1',
      'limit': '20',
    };
    var res =
        await _apiDioHttpProvider.dioGetRequest('contact', params: params);
    if (res != null) {
      print('result api customers');
      print(res.toString());
      return res;
    }
    return {};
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
