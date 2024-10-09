import 'package:equatable/equatable.dart';

import '../../model/order/Order.dart';

enum OrderStatus { init, loading, loaded, failure, empty, searching, loadMore }

final class OrderState extends Equatable {
  final OrderStatus status;
  final List<Order>? orders;
  final String? message;
  final bool? loadMore;
  const OrderState({this.status = OrderStatus.init, this.orders, this.loadMore = false, this.message});

  @override
  List<Object?> get props => [status, orders, message, loadMore];

  OrderState copyWith({OrderStatus? status, List<Order>? orders, String? message, bool? loadMore}) {
    return OrderState(
      message: message ?? this.message,
      loadMore: loadMore ?? loadMore,
      status: status ?? this.status,
      orders: orders ?? this.orders,
    );
  }
}
