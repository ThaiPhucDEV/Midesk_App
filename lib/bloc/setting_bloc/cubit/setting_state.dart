import '../../../model/home/setting/report.dart';

enum StatusSetting { init, loading, success, successUpdate, updateFailed, handleByStatusCode, failed }

class SettingState {
  final StatusSetting status;
  final String message;
  int data;
  int data2;

  SettingState({this.status = StatusSetting.init, this.message = 'ss', this.data = 0, this.data2 = 0});

  SettingState copyWith({DataReport? report, StatusSetting? status, String? message, int data = 0, int data2 = 0}) {
    return SettingState(status: status ?? this.status, data2: this.data2, message: message ?? this.message, data: this.data);
  }
}
