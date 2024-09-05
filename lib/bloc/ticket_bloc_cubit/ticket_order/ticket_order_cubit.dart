import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../screen/home_screen/bottomNav/ticket/screen/screen_order.dart';

part 'ticket_order_state.dart';

class TicketOrderCubit extends Cubit<TicketOrderState> {
  TicketOrderCubit() : super(TicketOrderState());
  final List<ObjectOrder> listProduct = [
    ObjectOrder(name: 'IP 8 promax', price: '100000000', quantily: 0),
    ObjectOrder(name: 'Samsung j7', price: '20000000', quantily: 0),
    ObjectOrder(name: 'Read me note 9', price: '50000000', quantily: 0),
  ];
  final List<ObjectOrder> listCompany = [
    ObjectOrder(name: 'Công ty MiVN', price: '100000000', quantily: 0),
    ObjectOrder(name: 'Cty TNHH Long Hải', price: '100000000', quantily: 0),
    ObjectOrder(name: 'Cty Phần mềm GB', price: '100000000', quantily: 0)
  ];
  final List<ObjectOrder> listChannel = [
    ObjectOrder(name: 'Facebook', price: '100000000', quantily: 0),
    ObjectOrder(name: 'Zalo', price: '100000000', quantily: 0),
    ObjectOrder(name: 'ChatAPP', price: '100000000', quantily: 0)
  ];
  List<ObjectOrder> dataOrders = [
    ObjectOrder(name: 'IP 8 promax1', price: '100000000', quantily: 0),
    // ObjectOrder(name: 'Samsung j7', price: '20000000', quantily: 0),
    // ObjectOrder(name: 'Read me note 9', price: '50000000', quantily: 0),
  ];
  initScreen() {
    emit(state.copyWith(
        state: StateOrder.loaded, dataOrders: dataOrders, listProduct: listProduct, listChannel: listChannel, listCompany: listCompany));
  }

  handleAddItemCart(ObjectOrder data) {
    var listData = state.dataOrders.toList();
    listData.add(data);

    emit(state.copyWith(state: StateOrder.loaded, dataOrders: listData));
  }

  handleRemoveItemCart(ObjectOrder data) {
    var listData = state.dataOrders.toList();
    listData.removeWhere((element) => element.name == data.name);
    emit(state.copyWith(state: StateOrder.loaded, dataOrders: listData));
    log('summ cart ${state.dataOrders.length}');
  }

  //off/on search
  controlSearchProduct(bool data) {
    emit(state.copyWith(state: StateOrder.loaded, enableSearchProduct: data));
  }

  // controll selected data
  controlSelectedData(String data) {
    emit(state.copyWith(state: StateOrder.loaded, company: data));
    log('data selected ${state.company}');
  }
}
