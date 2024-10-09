import 'dart:developer';
import 'package:midesk/model/order/Detail_Order.dart';
import '../network/api_provider/order_api.dart';
import '../network/app_exception.dart';

class OrderRepository {
  final api = OrderAPI();
  //get list order
  Future fetchListOrder({String? search, int? page}) async {
    try {
      return api.fetchListOrder(search: search, page: page);
    } on AppException catch (e) {
      log('this is bug $e');
      return Future.error(e);
    }
  }

  //get info user
  Future getProfileCustomer({int? id}) async {
    try {
      return api.getProfileCustomer(id: id).then((value) {});
    } on AppException catch (e) {
      log('this is bug $e');
      return Future.error(e);
    }
  }

  //Show detail order Repository
  Future<DetailOrder> fetchInforOrderRepo({String id = ''}) async {
    try {
      return api.fetchInforOrder(id: id).then((value) {
        log('fetchInforOrderRepo $value');
        var data = DetailOrder.fromJson(value['data']);

        return data;
      });
    } on AppException catch (e) {
      log('this is bug $e');
      return Future.error(e);
    }
  }
}
