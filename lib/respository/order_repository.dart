import 'dart:developer';

import '../network/api_provider/order_api.dart';
import '../network/app_exception.dart';

class OrderRepository {
  final api = OrderAPI();

  Future fetchListOrder({String? search}) async {
    try {
      return api.fetchListOrder(search: search);
    } on AppException catch (e) {
      log('this is bug $e');
      return Future.error(e);
    }
  }
}
