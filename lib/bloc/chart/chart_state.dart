import 'package:equatable/equatable.dart';

import '../../model/home/contacts/contacts.dart';

enum StateChart { init, loading, loaded, failure }

class ChartState extends Equatable {
  StateChart state;
  List<DataContacts> dataContact;
  String message;
  String? selectedAgents;
  List<dynamic> dataDepartments;
  Map<String, dynamic>? selectedDepartment;

  ChartState(
      {this.selectedDepartment,
      this.message = '',
      this.selectedAgents,
      this.dataContact = const [],
      this.state = StateChart.init,
      this.dataDepartments = const []});
  ChartState copyWith(
      {String? selectedAgents,
      Map<String, dynamic>? selectedDepartment,
      StateChart? state,
      String? message,
      List<DataContacts>? dataContact,
      List<dynamic>? dataDepartments}) {
    return ChartState(
        selectedAgents: selectedAgents ?? this.selectedAgents,
        state: state ?? this.state,
        message: message ?? this.message,
        selectedDepartment: selectedDepartment ?? this.selectedDepartment,
        dataContact: dataContact ?? this.dataContact,
        dataDepartments: dataDepartments ?? this.dataDepartments);
  }

  @override
  // TODO: implement props
  List<Object?> get props => [dataContact, message, dataDepartments, selectedDepartment, selectedAgents, state];
}
