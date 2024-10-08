import 'package:equatable/equatable.dart';
import 'package:midesk/model/order/Detail_Order.dart';

enum StateDetailOrder { init, loading, loaded, fail }

final class DetailOrderState extends Equatable {
  final DetailOrder? orderDetail;
  final String? message;
  final StateDetailOrder? status;
  const DetailOrderState({this.orderDetail, this.message, this.status});
  @override
  // TODO: implement props
  List<Object?> get props => [orderDetail, message, status];

  DetailOrderState copyWith({
    DetailOrder? orderDetail,
    String? message,
    StateDetailOrder? status,
  }) {
    return DetailOrderState(
      orderDetail: orderDetail ?? this.orderDetail,
      message: message ?? this.message,
      status: status ?? this.status,
    );
  }
}
