import '../../network/rest_api.dart';

class ContactAPI {
  final _apiDioHttpProvider = DioHttpProvider();
  Future<Map<dynamic, dynamic>> getRawFetchcontacts() async {
    var params = {'order_by': 'datecreate:desc', 'limit': '10'};
    var res =
        await _apiDioHttpProvider.dioGetRequest('customer', params: params);
    if (res != null) {
      print('result api customers');
      print(res.toString());
      return res;
    }
    return {};
  }
}
