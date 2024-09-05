import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

part 'ticket_order_state.dart';

class TicketOrderCubit extends Cubit<TicketOrderState> {
  TicketOrderCubit() : super(TicketOrderState());

  final List<String> listProduct = ['Iphone XSMAX 64GB', 'Redmi note 9', 'Samsung J7 pro', 'VinFast VF9'];
  final List<String> listCompany = ['Công ty MiVN', 'Cty TNHH Long Hải', 'Cty Phần mềm GB', 'Cty FSZ'];
  final List<String> listChannel = ['Facebook', 'Kênh thoại', 'Phone', 'Thị trường'];
  initScreen() {
    emit(state.copyWith(state: StateOrder.loaded, listProduct: listProduct, listChannel: listChannel, listCompany: listCompany));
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
