import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_state.dart';

import '../../../respository/setting_repository.dart';

class SettingCubit extends Cubit<SettingState> {
  SettingCubit(this.settingRepo) : super(SettingState());
  late SettingRepo settingRepo;

  Future updatePassword(String oldPass, newPass) async {
    emit(state.copyWith(status: StatusSetting.loading));
    await settingRepo.updatePositionAdress(oldPass, newPass).then((value) {
      emit(state.copyWith(status: StatusSetting.successUpdate));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StatusSetting.updateFailed, messager: error));
    });
  }
}
