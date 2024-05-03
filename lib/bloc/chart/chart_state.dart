import 'package:equatable/equatable.dart';

import '../../model/home/contacts/contacts.dart';
import '../../model/home/setting/report.dart';
import '../../screen/home_screen/bottomNav/setting/chartScreen/chart_screen.dart';

enum StateChart { init, loading, loaded, failure, reportLoaded }

class ChartState extends Equatable {
  StateChart state;
  List<DataContacts> dataContact;
  String message;
  String? selectedAgents;
  List<dynamic> dataDepartments;
  Map<String, dynamic>? selectedDepartment;
  DataReport report;
  List<DataPieChart> chartSla = [];
  List<DataPieChart> chartStatus = [];
  List<DataPieChart> chartChannel = [];

  ChartState(
      {this.selectedDepartment,
      this.message = '',
      this.report = const DataReport.empty(),
      this.selectedAgents,
      this.dataContact = const [],
      this.chartSla = const [],
      this.chartStatus = const [],
      this.chartChannel = const [],
      this.state = StateChart.init,
      this.dataDepartments = const []});
  ChartState copyWith(
      {String? selectedAgents,
      Map<String, dynamic>? selectedDepartment,
      StateChart? state,
      DataReport? report,
      List<DataPieChart>? chartSla,
      List<DataPieChart>? chartStatus,
      List<DataPieChart>? chartChannel,
      String? message,
      List<DataContacts>? dataContact,
      List<dynamic>? dataDepartments}) {
    return ChartState(
        selectedAgents: selectedAgents ?? this.selectedAgents,
        state: state ?? this.state,
        report: report ?? this.report,
        chartSla: chartSla ?? this.chartSla,
        chartChannel: chartChannel ?? this.chartChannel,
        chartStatus: chartStatus ?? this.chartStatus,
        message: message ?? this.message,
        selectedDepartment: selectedDepartment ?? this.selectedDepartment,
        dataContact: dataContact ?? this.dataContact,
        dataDepartments: dataDepartments ?? this.dataDepartments);
  }

  @override
  // TODO: implement props
  List<Object?> get props => [
        dataContact,
        chartChannel,
        chartSla,
        chartStatus,
        report,
        message,
        dataDepartments,
        selectedDepartment,
        selectedAgents,
        state
      ];
}
