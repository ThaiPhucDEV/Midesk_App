import 'dart:developer';
import 'dart:ffi';

import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:midesk/respository/setting_repository.dart';

import '../../model/home/contacts/contacts.dart';
import '../../model/home/setting/pieChart.dart';
import '../../model/home/setting/report.dart';
import '../../screen/home_screen/bottomNav/setting/chartScreen/chart_screen.dart';
import '../../screen/home_screen/bottomNav/setting/chartScreen/sample-view.dart';
import 'chart_state.dart';

class ChartCubit extends Cubit<ChartState> {
  ChartCubit(this.settingRepo) : super(ChartState());
  SettingRepo settingRepo;
  List<DataContacts>? data = [];
  bool loadDataBackup = false;

  static String date = '';
  //init data chart for screen
  void initData({List<dynamic>? dataDepartment, List<DataContacts>? dataContact}) {
    if (loadDataBackup == false) {
      data = dataContact;
      loadDataBackup = true;
    }
    emit(state.copyWith(dataDepartments: dataDepartment, dataContact: dataContact, statusChart: StateChart.loaded));
  }

//init data contact
  void loadDataContacts() {
    emit(state.copyWith(dataContact: data, statusChart: StateChart.loaded));
  }

  //on update selected agent
  void onUpdateSelectedAgents(DataContacts? data) {
    emit(state.copyWith(message: 'data'));
    emit(state.copyWith(selectedAgents: data ?? (state.selectedAgents = null), statusChart: StateChart.loaded, message: 'null'));
  }

//update selected department
  void handleSelectedDepartment(Map<String, dynamic>? data) {
    if (data != null) {
      emit(state.copyWith(selectedDepartment: data, message: 'data', statusChart: StateChart.loaded));
    } else {
      emit(state.copyWith(selectedDepartment: state.selectedDepartment = null, message: 'null data', statusChart: StateChart.loaded));
    }
  }

//insert item
  void insertFirstItem({Map<String, dynamic>? addItemDepartments, DataContacts? addItemAgents}) {
    List<dynamic> data1 = state.dataDepartments.toList();
    List<DataContacts> data2 = state.dataContact.toList();
    if (addItemDepartments != null) {
      data1.insert(0, addItemDepartments);
    } else {
      if (data2.contains(addItemAgents) == false) {
        data2.insert(0, addItemAgents ?? DataContacts.empty());
      }
    }
    emit(state.copyWith(dataDepartments: data1, dataContact: data2));
  }

  //initial state for screen //reset

  void resetState() {
    emit(state.copyWith(statusChart: StateChart.loaded));
  }

  double resultChannel(int totalChannel) {
    if (totalChannel <= 0) return 0.0.floorToDouble();
    Channel index = state.report.channel;
    double rs;
    List<int> data = [
      index.email.total,
      index.event.total,
      index.chat.total,
      index.facebook.total,
      index.webform.total,
      index.sms.total,
      index.instagram.total,
      index.zalo.total,
      index.api.total,
      index.web.total,
      index.voice.total,
    ];
    int sum = 0;
    for (var i in data) {
      sum = sum + i;
    }
    rs = (totalChannel / sum) * 100;
    // String result = rs.toStringAsFixed(1);
    return rs.floorToDouble();
  }

  double resultSLA(int totalSLA) {
    print('rs SLA input $totalSLA');
    if (totalSLA <= 0) return 0.0.floorToDouble();
    double rs;
    List<int> data = [state.report.sla.success, state.report.sla.fail];
    int sum = 0;
    for (var i in data) {
      sum = sum + i;
    }
    rs = (totalSLA / sum) * 100;
    String result = rs.toStringAsFixed(1);
    print('rs SLA $rs');
    return double.parse(result);
  }

  double resultState(int totalSLA) {
    if (totalSLA <= 0) return 0.0.floorToDouble();
    double rs;
    List<int> data = [
      state.report.newData,
      state.report.open,
      state.report.pending,
      state.report.solved,
    ];
    int sum = 0;
    for (var i in data) {
      sum = sum + i;
    }
    rs = (totalSLA / sum) * 100;
    String result = rs.toStringAsFixed(1);
    return double.parse(result);
  }

//handle and get value of chart
  Future getDataChart({String? rangeDate, String idAgent = '', String idTeam = ''}) async {
    try {
      emit(state.copyWith(statusChart: StateChart.reportLoaded));
      await settingRepo
          .getDataChart(rangeDate: rangeDate, idAgent: idAgent, idTeam: idTeam)
          .then((value) => emit(state.copyWith(statusChart: StateChart.reportLoaded, report: value, message: 'success')));

      int pass = state.report.sla.success;
      int fail = state.report.sla.fail;
      String colorSuccess = state.report.sla.sucessColor;
      String colorFail = state.report.sla.failColor;

      List<DataPieChart> dbSLA = [
        DataPieChart(title: 'Đạt SLA', value: "${resultSLA(pass)}", color: colorSuccess),
        DataPieChart(title: 'Không đạt SLA', value: "${resultSLA(fail)}", color: colorFail)
      ];
      /**/
      int newData = state.report.newData;
      int open = state.report.open;
      int pending = state.report.pending;
      int solved = state.report.solved;
      StatusColor indexColor = state.report.statusColor;

      List<DataPieChart> dbStatus = [
        DataPieChart(title: 'New', value: '${resultState(newData)}', color: indexColor.newData),
        DataPieChart(title: 'Open', value: '${resultState(open)}', color: indexColor.open),
        DataPieChart(title: 'Pending', value: '${resultState(pending)}', color: indexColor.pending),
        DataPieChart(title: 'Solved', value: '${resultState(solved)}', color: indexColor.solved)
      ];
      /**/
      Channel index = state.report.channel;

      double api = resultChannel(index.api.total);
      double chat = resultChannel(index.chat.total);
      double email = resultChannel(index.email.total);
      double instagram = resultChannel(index.instagram.total);
      double event = resultChannel(index.event.total);
      double fb = resultChannel(index.facebook.total);
      double zalo = resultChannel(index.zalo.total);
      double sms = resultChannel(index.sms.total);
      double voice = resultChannel(index.voice.total);
      double webform = resultChannel(index.webform.total);
      double web = resultChannel(index.web.total);

      /**/
      List<DataPieChart> dbChannel = [
        DataPieChart(title: 'API', value: '$api', color: index.api.color),
        DataPieChart(title: 'Chat', value: '$chat', color: index.chat.color),
        DataPieChart(title: 'Email', value: '$email', color: index.email.color),
        DataPieChart(title: 'Instagram', value: '$instagram', color: index.instagram.color),
        DataPieChart(title: 'Event', value: '$event', color: index.event.color),
        DataPieChart(title: 'Facebook', value: '$fb', color: index.facebook.color),
        DataPieChart(title: 'Zalo', value: '$zalo', color: index.zalo.color),
        DataPieChart(title: 'SMS', value: '$sms', color: index.sms.color),
        DataPieChart(title: 'Voice', value: '$voice', color: index.voice.color),
        DataPieChart(title: 'Webform', value: '$webform', color: index.webform.color),
        DataPieChart(title: 'Web', value: '$web', color: index.web.color),
      ];
      var indexHeader = state.report.header;
      List<ItemNumber> dataTicket = [
        ItemNumber(img: '', number: '${indexHeader.unsolved}', subtitle: "Phiếu chưa xử lí"),
        ItemNumber(img: 'assets/icon/ticket_new.svg', number: '${indexHeader.newHeader}', subtitle: 'Phiếu mở mới'),
        ItemNumber(img: 'assets/icon/ticket_over_time.svg', number: '${indexHeader.failSlaButNotSolved}', subtitle: "Phiếu quá hạn"),
        ItemNumber(img: 'assets/icon/ticket_not_assign.svg', number: '${indexHeader.notAssign}', subtitle: "Phiếu chưa phân công"),
        ItemNumber(img: 'assets/icon/ticket_pending.svg', number: '${indexHeader.pending}', subtitle: "Phiếu đang chờ"),
        ItemNumber(img: 'assets/images/bell_ring.png', number: '${indexHeader.solved}', subtitle: "Phiếu đã xử lí"),
      ];
      // emit(state.copyWith(
      //     chartSla: convertData(dbSLA),
      //     chartChannel: convertData(dbChannel),
      //     chartStatus: convertData(dbStatus),
      //     statusChart: StateChart.loaded,
      //     itemNumbers: dataTicket));
      List<String> colorSLA = dbSLA.map((e) => e.color).toList();
      List<String> colorChannel = dbChannel.map((e) => e.color).toList();
      List<String> colorStatus = dbStatus.map((e) => e.color).toList();
      emit(state.copyWith(
          chartSla: convertData(dbSLA),
          colorSla: colorSLA,
          colorChannel: colorChannel,
          colorStatus: colorStatus,
          chartChannel: convertData(dbChannel),
          chartStatus: convertData(dbStatus),
          statusChart: StateChart.loaded,
          itemNumbers: dataTicket));
    } catch (e) {
      emit(state.copyWith(statusChart: StateChart.failure));
    }
  }

  List<ChartSampleData> convertData(List<DataPieChart> value) {
    log('inputt ## $value');
    List<ChartSampleData> datas = [];
    if (value.isNotEmpty) {
      for (var item in value) {
        log("item.value ${item.value}");
        datas.add(ChartSampleData(x: item.title, y: item.value == "0.0" ? 0.0 : double.parse(item.value)));
      }
    }
    return datas;
  }

//on update filter
  handleSelectFilter(String input) async {
    String result = '';
    DateFormat format = DateFormat('d/M/yyyy');
    DateTime now = DateTime.now();
    switch (input) {
      case "Hôm nay":
        result = '${format.format(now)}<=>${format.format(now)}';
      case "Hôm qua":
        result = '${format.format(now.subtract(Duration(days: 1)))}<=>${format.format(now.subtract(Duration(days: 1)))}';
      case "Tháng trước":
        final firstDayOfCurrentMonth = DateTime(now.year, now.month, 1);
        final lastDayOfPreviousMonth = firstDayOfCurrentMonth.subtract(const Duration(days: 1));
        final firstDateLastMonth = DateTime(lastDayOfPreviousMonth.year, lastDayOfPreviousMonth.month, 1);
        result = "${format.format(firstDateLastMonth)}<=>${format.format(lastDayOfPreviousMonth)}";
        print('send api $result');
      default: //16/7/2024<=>18/7/2024
        result = input;
    }

    String data = result.replaceAll('-', "<=>").replaceAll(' ', '');
    emit(state.copyWith(statusChart: StateChart.loaded, dataFiler: data));
    await getDataChart(
        rangeDate: data, idTeam: state.selectedDepartment?['team_id'].toString() ?? "", idAgent: state.selectedAgents?.id.toString() ?? "");
  }
}
