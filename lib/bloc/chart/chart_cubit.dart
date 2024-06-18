import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/respository/setting_repository.dart';

import '../../model/home/contacts/contacts.dart';
import '../../model/home/setting/pieChart.dart';
import '../../model/home/setting/report.dart';
import '../../screen/home_screen/bottomNav/setting/chartScreen/chart_screen.dart';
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
      emit(state.copyWith(
          selectedDepartment: state.selectedDepartment = null, message: 'null data', statusChart: StateChart.loaded));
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
        DataPieChart(title: 'Đạt SLA', value: '$pass', color: colorSuccess),
        DataPieChart(title: 'Không đạt SLA', value: '$fail', color: colorFail)
      ];
      /**/
      int newData = state.report.newData;
      int open = state.report.open;
      int pending = state.report.pending;
      int solved = state.report.solved;
      StatusColor indexColor = state.report.statusColor;

      List<DataPieChart> dbStatus = [
        DataPieChart(title: 'New', value: '$newData', color: indexColor.newData),
        DataPieChart(title: 'Open', value: '$open', color: indexColor.open),
        DataPieChart(title: 'Pending', value: '$pending', color: indexColor.pending),
        DataPieChart(title: 'Solved', value: '$solved', color: indexColor.solved)
      ];
      /**/
      Channel index = state.report.channel;
      int api = index.api.total;
      int chat = index.chat.total;
      int email = index.email.total;
      int instagram = index.instagram.total;
      int event = index.event.total;
      int fb = index.facebook.total;
      int zalo = index.zalo.total;
      int sms = index.sms.total;
      int voice = index.voice.total;
      int webform = index.webform.total;
      int web = index.web.total;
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
        ItemNumber(
            img: 'assets/icon/ticket_over_time.svg', number: '${indexHeader.failSlaButNotSolved}', subtitle: "Phiếu quá hạn"),
        ItemNumber(
            img: 'assets/icon/ticket_not_assign.svg', number: '${indexHeader.notAssign}', subtitle: "Phiếu chưa phân công"),
        ItemNumber(img: 'assets/icon/ticket_pending.svg', number: '${indexHeader.pending}', subtitle: "Phiếu đang chờ"),
        ItemNumber(img: 'assets/images/bell_ring.png', number: '${indexHeader.solved}', subtitle: "Phiếu đã xử lí"),
      ];
      emit(state.copyWith(
          chartSla: dbSLA,
          chartChannel: dbChannel,
          chartStatus: dbStatus,
          statusChart: StateChart.loaded,
          itemNumbers: dataTicket));
    } catch (e) {
      emit(state.copyWith(statusChart: StateChart.failure));
    }
  }

//on update filter
  handleSelectFilter(String input) async {
    String result = '';
    switch (input) {
      case "Hôm nay":
        result = 'this:day';
      case "Hôm qua":
        result = 'this:yesterday';
      case "Tháng trước":
        result = 'last:month';
      default:
        result = input;
    }

    String data = result.replaceAll('-', "<=>").replaceAll(' ', '');
    emit(state.copyWith(statusChart: StateChart.loaded, dataFiler: data));
    await getDataChart(
        rangeDate: data,
        idTeam: state.selectedDepartment?['team_id'].toString() ?? "",
        idAgent: state.selectedAgents?.id.toString() ?? "");
  }
}
