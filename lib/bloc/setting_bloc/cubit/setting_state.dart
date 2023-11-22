enum StatusSetting {
  init,
  loading,
  success,
  successUpdate,
  updateFailed,
  failed
}

class SettingState {
  final StatusSetting status;
  final String messager;
  int data;
  int data2;

  SettingState(
      {this.status = StatusSetting.init,
      this.messager = 'ss',
      this.data = 0,
      this.data2 = 0});

  SettingState copyWith(
      {StatusSetting? status, String? messager, int data = 0, int data2 = 0}) {
    return SettingState(
        status: status ?? this.status,
        data2: this.data2,
        messager: messager ?? this.messager,
        data: this.data);
  }
}
