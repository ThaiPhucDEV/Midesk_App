import '../../service/service_singleton.dart';
import '../app_exception.dart';
import '../rest_api.dart';

class OrderAPI {
  final _apiDioHttpProvider = locator<DioHttpProvider>();
// get list Order
  Future fetchListOrder({String? search, int? page}) {
    try {
      print('fetch notification');
      var param = {'order_by': 'created_at:asc', if (page != null) 'page': page, if (search != null) 'search': search};
      return _apiDioHttpProvider.dioGetRequest('v3/order', params: param);
    } on AppException catch (e) {
      print('AppException:: $e');
      return Future.error(e);
    }
  }

// get profile customer
  Future getProfileCustomer({int? id}) {
    try {
      return _apiDioHttpProvider.dioGetRequest('v3/customer/$id');
    } on AppException catch (e) {
      print('AppException:: $e');
      return Future.error(e);
    }
  }

  //Show Detail API
  Future fetchInforOrder({String id = ''}) {
    try {
      return _apiDioHttpProvider.dioGetRequest('v3/order/$id');
    } on AppException catch (e) {
      print('AppException:: $e');
      return Future.error(e);
    }
  }
}
