import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:midesk/respository/setting_repository.dart';

import '../../model/home/contacts/contacts.dart';
import '../../screen/home_screen/bottomNav/setting/chartScreen/chart_screen.dart';
import 'chart_state.dart';

class ChartCubit extends Cubit<ChartState> {
  ChartCubit(this.settingRepo) : super(ChartState());
  SettingRepo settingRepo;
  List<DataContacts>? data = [];
  bool loadDataBackup = false;
  void initData({List<dynamic>? dataDepartment, List<DataContacts>? dataContact}) {
    if (loadDataBackup == false) {
      data = dataContact;
      loadDataBackup = true;
    }
    emit(state.copyWith(dataDepartments: dataDepartment, dataContact: dataContact, state: StateChart.loaded));
  }

  void loadDataContacts() {
    emit(state.copyWith(dataContact: data, state: StateChart.loaded));
  }

  void changeSelectedAgents(String? data) {
    emit(state.copyWith(message: 'data'));
    emit(state.copyWith(selectedAgents: data ?? (state.selectedAgents = null), state: StateChart.loaded, message: 'null'));
  }

  void changeSelectedDepartment(Map<String, dynamic>? data) {
    if (data != null) {
      emit(state.copyWith(selectedDepartment: data, message: 'data', state: StateChart.loaded));
    } else {
      emit(state.copyWith(selectedDepartment: state.selectedDepartment = null, message: 'null data', state: StateChart.loaded));
    }
  }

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

  Future getDataChart() async {
    await settingRepo.getDataChart().then((value) => emit(state.copyWith(state: StateChart.reportLoaded, report: value)));
    print('data2 ${state.report}');

    int pass = state.report.sla.fail ?? 0;
    int fail = state.report.sla.success ?? 0;

    List<DataPieChart> dbSLA = [
      DataPieChart(title: 'Đạt SLA', value: '$pass', color: '#D32F2F'),
      DataPieChart(title: 'Không đạt SLA', value: '$fail', color: '#616161')
    ];
    //

    int newData = state.report.newData ?? 0;
    int open = state.report.open ?? 0;
    int pending = state.report.pending ?? 0;
    int solved = state.report.solved ?? 0;
    int closed = state.report.closed ?? 0;

    List<DataPieChart> dbStatus = [
      DataPieChart(title: 'New', value: '$newData', color: '#6ac1b9'),
      DataPieChart(title: 'Open', value: '$open', color: '#F2887F'),
      DataPieChart(title: 'Pending', value: '$pending', color: '#9CCC65'),
      DataPieChart(title: 'Solved', value: '$solved', color: '#CC3FF2'),
      DataPieChart(title: 'Close', value: '$closed', color: '#616161')
    ];
    //
    int api = state.report.channel.api.total;
    int chat = state.report.channel.chat.total;
    int email = state.report.channel.email.total;
    int instagram = state.report.channel.instagram.total;
    int event = state.report.channel.event.total;
    int fb = state.report.channel.facebook.total;
    int zalo = state.report.channel.zalo.total;
    int sms = state.report.channel.sms.total;
    int voice = state.report.channel.voice.total;
    int webform = state.report.channel.webform.total;
    int web = state.report.channel.web.total;
//
    List<DataPieChart> dbChannel = [
      DataPieChart(title: 'API', value: '$api', color: '#6ac1b9'),
      DataPieChart(title: 'Chat', value: '$chat', color: '#6ac1b9'),
      DataPieChart(title: 'Email', value: '$email', color: '#6ac1b9'),
      DataPieChart(title: 'Instagram', value: '$instagram', color: '#6ac1b9'),
      DataPieChart(title: 'Event', value: '$event', color: '#6ac1b9'),
      DataPieChart(title: 'Facebook', value: '$fb', color: '#6ac1b9'),
      DataPieChart(title: 'Zalo', value: '$zalo', color: '#6ac1b9'),
      DataPieChart(title: 'SMS', value: '$sms', color: '#6ac1b9'),
      DataPieChart(title: 'Voice', value: '$voice', color: '#CC3FF2'),
      DataPieChart(title: 'Webform', value: '$webform', color: '#6ac1b9'),
      DataPieChart(title: 'Wen', value: '$web', color: '#6ac1b9'),
    ];
    emit(state.copyWith(chartSla: dbSLA, chartChannel: dbChannel, chartStatus: dbStatus));
  }
}
