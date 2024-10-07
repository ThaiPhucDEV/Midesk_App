import 'package:equatable/equatable.dart';

import '../../model/order/Order.dart';

enum OrderStatus { init, loading, loaded, failure, empty }

final class OrderState extends Equatable {
  final OrderStatus status;
  final List<Order>? orders;
  final String? message;
  const OrderState({this.status = OrderStatus.init, this.orders, this.message});

  @override
  List<Object?> get props => [status, orders, message];

  OrderState copyWith({OrderStatus? status, List<Order>? orders, String? message}) {
    return OrderState(
      message: message ?? this.message,
      status: status ?? this.status,
      orders: orders ?? this.orders,
    );
  }
}
