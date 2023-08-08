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

  SettingState({this.status = StatusSetting.init, this.messager = ''});

  SettingState copyWith({StatusSetting? status, String? messager}) {
    return SettingState(
        status: status ?? this.status, messager: messager ?? this.messager);
  }
}
