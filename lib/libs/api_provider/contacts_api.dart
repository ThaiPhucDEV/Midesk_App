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

  Future searchContactAPI(String value) async {
    try {
      String url = 'contact';
      var params = {"search": "fullname<like>$value"};
      var res =
          await _apiDioHttpProvider.dioGetRequestWithV2(url, params: params);

      return res;
    } on Exception catch (e) {
      return Future.error(e);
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
