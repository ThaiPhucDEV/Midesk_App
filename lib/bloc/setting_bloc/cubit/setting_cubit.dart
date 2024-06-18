import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_state.dart';
import 'package:midesk/network/app_exception.dart';

import '../../../respository/setting_repository.dart';

class SettingCubit extends Cubit<SettingState> {
  SettingCubit(this.settingRepo) : super(SettingState());
  late SettingRepo settingRepo;

  //handle update password
  Future updatePassword(String oldPass, newPass) async {
    try {
      emit(state.copyWith(status: StatusSetting.loading));
      await settingRepo.updatePositionAdress(oldPass, newPass).then((value) {
        emit(state.copyWith(status: StatusSetting.successUpdate));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StatusSetting.updateFailed, message: error));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

//try catch error
  void tryCatchError(AppException e) {
    // on TimeOutException {
    //   return Future.error(AppString.textInternetFail);
    // } on BadRequestException {
    //   return Future.error('Data already exists!');
    // } on ManyRequestException {
    //   return Future.error('Many requester to server');
    // } on PageNotFoundException {
    //   //old pass equal new pass
    //   return Future.error('Please check old password and new password');
    // } on UnauthorisedException {
    //   return Future.error('The new password cannot be the same as the old password');
    // } on SyntaxRequestException {
    //   return Future.error(
    //       'Character length error! Characters must be more than 6');
    // }
    if (e is TimeOutException) {
      emit(state.copyWith(status: StatusSetting.updateFailed, message: 'TimeOutException'));
    } else if (e is PageNotFoundException) {
      if (e.message.toString().contains('invalid')) {
        emit(state.copyWith(status: StatusSetting.updateFailed, message: 'WrongOldPass'));
      } else {
        emit(state.copyWith(status: StatusSetting.updateFailed, message: 'PageNotFoundChangePassWord'));
      }
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: StatusSetting.updateFailed, message: 'ManyRequestException'));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: StatusSetting.updateFailed, message: 'BadRequestException'));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: StatusSetting.updateFailed, message: 'UnauthorisedExceptionChanePassWord'));
    }
  }
}
