import 'package:equatable/equatable.dart';

import '../../model/order/Order.dart';

enum OrderStatus { init, loading, loaded, failure, empty, searching, loadMore }

final class OrderState extends Equatable {
  final OrderStatus status;
  final List<Order>? orders;
  final String? message;
  final bool? loadMore;
  final bool enableFilter;
  const OrderState({this.status = OrderStatus.init, this.orders, this.loadMore = false, this.message, this.enableFilter = false});

  @override
  List<Object?> get props => [status, orders, message, loadMore, enableFilter];

  OrderState copyWith({OrderStatus? status, List<Order>? orders, String? message, bool? enableFilter, bool? loadMore}) {
    return OrderState(
      message: message ?? this.message,
      loadMore: loadMore ?? loadMore,
      enableFilter: enableFilter ?? this.enableFilter,
      status: status ?? this.status,
      orders: orders ?? this.orders,
    );
  }
}
