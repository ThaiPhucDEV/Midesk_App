import 'package:bloc/bloc.dart';

import '../../model/home/contacts/contacts.dart';
import 'chart_state.dart';

class ChartCubit extends Cubit<ChartState> {
  ChartCubit() : super(ChartState());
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
}
