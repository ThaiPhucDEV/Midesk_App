import 'dart:developer';
import 'package:bloc/bloc.dart';
import '../../../model/order/Detail_Order.dart';
import '../../../repositories/order_repository.dart';
import 'detail_order_state.dart';

class DetailOrderCubit extends Cubit<DetailOrderState> {
  DetailOrderCubit() : super(DetailOrderState());
  final detailOrderRepo = OrderRepository();
  //get info order
  fetchInforOrder({String id = ''}) {
    detailOrderRepo.fetchInforOrderRepo(id: id).then((value) {
      log('message2 $value');
      emit(state.copyWith(orderDetail: value, status: StateDetailOrder.loaded));
    });
  }

  void updateQuantity(DetailProduct product) {}
}
