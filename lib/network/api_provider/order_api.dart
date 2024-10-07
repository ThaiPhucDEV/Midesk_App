import '../../service/service_singleton.dart';
import '../app_exception.dart';
import '../rest_api.dart';

class OrderAPI {
  final _apiDioHttpProvider = locator<DioHttpProvider>();
  Future fetchListOrder({String? search}) {
    try {
      print('fetch notification');
      var param = {'order_by': 'created_at:asc', if (search != null) 'search': "ord_code<=>$search"};
      return _apiDioHttpProvider.dioGetRequest('v3/order', params: param);
    } on AppException catch (e) {
      print('AppException:: $e');
      return Future.error(e);
    }
  }
}
