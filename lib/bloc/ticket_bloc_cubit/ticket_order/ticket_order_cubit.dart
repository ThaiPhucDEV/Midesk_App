import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../model/home/ticket/ticket/province.dart';
import '../../../screen/home_screen/bottomNav/ticket/screen/screen_order.dart';

part 'ticket_order_state.dart';

class TicketOrderCubit extends Cubit<TicketOrderState> {
  TicketOrderCubit() : super(TicketOrderState());
  final List<Province> provinces = [
    Province(
        name: 'Quang nam',
        id: 11,
        district: [District(name: 'huyen 1', id: 1), District(name: 'huyen 2', id: 12), District(name: 'huyen 3', id: 13)]),
    Province(name: "Binh dinh", id: 245, district: [District(name: 'huyen bd1', id: 1)]),
    Province(name: 'Quang binh', id: 35, district: []),
  ];
  final List<ObjectOrder> listProduct = [
    ObjectOrder(name: 'IP 8 promax', price: '100000000', quantity: 0, vat: "500.000"),
    ObjectOrder(name: 'Samsung j7', price: '20000000', quantity: 0, vat: "300.000"),
    ObjectOrder(name: 'Read me note 9me note 9', price: '50000000', quantity: 0, vat: "600.000"),
  ];
  final List<ObjectOrder> listCompany = [
    ObjectOrder(name: 'Công ty MiVN', price: '100000000', quantity: 0),
    ObjectOrder(name: 'Cty TNHH Long Hải', price: '100000000', quantity: 0),
    ObjectOrder(name: 'Cty Phần mềm GB', price: '100000000', quantity: 0)
  ];
  final List<ObjectOrder> listChannel = [
    ObjectOrder(name: 'Facebook', price: '100000000', quantity: 0),
    ObjectOrder(name: 'Zalo', price: '100000000', quantity: 0),
    ObjectOrder(name: 'ChatAPP', price: '100000000', quantity: 0)
  ];
  List<ObjectOrder> dataOrders = [
    // ObjectOrder(name: 'IP 8 promax1', price: '100000000', quantity: 0),
    // ObjectOrder(name: 'Samsung j7', price: '20000000', quantily: 0),
    // ObjectOrder(name: 'Read me note 9', price: '50000000', quantily: 0),
  ];
  String timeUpdate = '${DateTime.now()}';
  initScreen() {
    //handle add create
    List<ObjectOrder> channels = listChannel;
    List<ObjectOrder> companies = listCompany;
    companies.insert(0, ObjectOrder(name: 'Thêm mới'));
    channels.insert(0, ObjectOrder(name: 'Thêm mới'));

    // emit to state
    emit(state.copyWith(
        state: StateOrder.loaded,
        provinces: provinces,
        districts: provinces.first.district,
        dataOrders: dataOrders,
        provinceSelected: provinces.first,
        districtSelected: provinces.first.district.first,
        listProduct: listProduct,
        listChannel: channels,
        listCompany: companies));
  }

//change value Province
  handleSelectProvince(Province data) {
    emit(state.copyWith(
      state: StateOrder.loaded,
      provinceSelected: data,
      districts: data.district,
      districtSelected: data.district.firstOrNull,
      timeUpdate: timeUpdate,
    ));
  }

  //change value District
  handleSelectDistrict(District data) {
    emit(state.copyWith(state: StateOrder.loaded, districtSelected: data, timeUpdate: timeUpdate));
  }

  handleAddItemCart(ObjectOrder data) {
    var listData = state.dataOrders.toList();
    if (!listData.contains(data)) {
      listData.add(data);
      emit(state.copyWith(state: StateOrder.loaded, dataOrders: listData, message: 'new data', timeUpdate: timeUpdate));
    } else {
      emit(state.copyWith(message: 'exists data', state: StateOrder.loaded, timeUpdate: '${DateTime.now()}'));
    }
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
