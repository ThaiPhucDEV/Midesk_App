import 'package:equatable/equatable.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/chartScreen/sample-view.dart';

import '../../model/home/contacts/contacts.dart';
import '../../model/home/setting/pieChart.dart';
import '../../model/home/setting/report.dart';
import '../../screen/home_screen/bottomNav/setting/chartScreen/chart_screen.dart';

enum StateChart { init, loading, loaded, failure, reportLoaded }

class ChartState extends Equatable {
  StateChart statusChart;
  List<DataContacts> dataContact;
  String message;
  DataContacts? selectedAgents;
  List<dynamic> dataDepartments;
  Map<String, dynamic>? selectedDepartment;
  DataReport report;
  List<ChartSampleData> chartSla = [];
  List<ChartSampleData> chartStatus = [];
  List<ChartSampleData> chartChannel = [];
  List<String> colorChannel = [];
  List<String> colorSla = [];
  List<String> colorStatus = [];

  List<ItemNumber> itemNumbers = [];
  String dataFiler = '';

  ChartState(
      {this.selectedDepartment,
      this.dataFiler = '',
      this.message = '',
      this.report = const DataReport.empty(),
      this.selectedAgents,
      this.dataContact = const [],
      this.chartSla = const [],
      this.colorChannel = const [],
      this.colorSla = const [],
      this.colorStatus = const [],
      this.itemNumbers = const [],
      this.chartStatus = const [],
      this.chartChannel = const [],
      this.statusChart = StateChart.init,
      this.dataDepartments = const []});
  ChartState copyWith(
      {DataContacts? selectedAgents,
      Map<String, dynamic>? selectedDepartment,
      StateChart? statusChart,
      DataReport? report,
      List<ChartSampleData>? chartSla, //ChartSampleData
      List<ChartSampleData>? chartStatus,
      List<ItemNumber>? itemNumbers,
      List<String>? colorChannel,
      List<String>? colorSla,
      List<String>? colorStatus,
      List<ChartSampleData>? chartChannel,
      String? message,
      String? dataFiler,
      List<DataContacts>? dataContact,
      List<dynamic>? dataDepartments}) {
    return ChartState(
        colorStatus: colorStatus ?? this.colorStatus,
        selectedAgents: selectedAgents ?? this.selectedAgents,
        colorSla: colorSla ?? this.colorSla,
        colorChannel: colorChannel ?? this.colorChannel,
        statusChart: statusChart ?? this.statusChart,
        report: report ?? this.report,
        chartSla: chartSla ?? this.chartSla,
        dataFiler: dataFiler ?? this.dataFiler,
        itemNumbers: itemNumbers ?? this.itemNumbers,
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
        colorChannel,
        colorStatus,
        colorSla,
        dataContact,
        chartChannel,
        itemNumbers,
        chartSla,
        dataFiler,
        chartStatus,
        report,
        message,
        dataDepartments,
        selectedDepartment,
        selectedAgents,
        statusChart
      ];
}
