import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:midesk/repositories/order_repository.dart';
import '../../model/order/Order.dart';
import '../../network/app_exception.dart';
import 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit() : super(const OrderState());
  final repository = OrderRepository();

  //get profile customer
  getProfileCustomer(int id) {
    repository.getProfileCustomer(id: 11).then((value) {
      log('data profile $value');
    });
  }

//update state enableFilter
  changeStateFilter(bool data) {
    emit(state.copyWith(enableFilter: data, status: OrderStatus.loaded));
  }

// get list order
  void fetchListOrder({String? search, bool loadMore = false, int? page}) async {
    try {
      if (search != null) emit(state.copyWith(status: OrderStatus.searching));
      if (loadMore) emit(state.copyWith(status: OrderStatus.loadMore));
      await repository.fetchListOrder(search: search, page: page).then((value) {
        final listOrder = (value['data']['data'] as List).map((e) => Order.fromJson(e)).toList();
        if (listOrder.isEmpty) {
          emit(state.copyWith(orders: [], status: OrderStatus.loaded, loadMore: null));
          return;
        }
        if (search != null) {
          emit(state.copyWith(orders: listOrder, status: OrderStatus.loaded, loadMore: null));
        } else {
          emit(state.copyWith(orders: [...?state.orders, ...listOrder], status: OrderStatus.loaded, loadMore: true));
        }
      });
    } on AppException catch (e, st) {
      tryCatchError(e);
    }
  }

//try catch error
  void tryCatchError(AppException e) {
    if (e is TimeOutException) {
      // emit(state.copyWith(status: OrderStatus.failure));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(status: OrderStatus.empty, message: 'not found', orders: [], loadMore: null));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: OrderStatus.failure));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: OrderStatus.failure));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: OrderStatus.failure));
    } else if (e is NoPermissionException) {
      emit(state.copyWith(status: OrderStatus.failure));
    }
  }
}
