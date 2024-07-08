import 'dart:convert';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/setting_bloc/cubit/setting_state.dart';
import 'package:midesk/network/app_exception.dart';

import '../../../model/user/User.dart';
import '../../../respository/setting_repository.dart';
import '../../../utils/preference_utils.dart';

class SettingCubit extends Cubit<SettingState> {
  SettingCubit(this.settingRepo) : super(SettingState());
  late SettingRepo settingRepo;
  String fName = '';
  String lName = '';
  String phone = '';
  String email = '';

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

  void notifyChangeField(
      {String? firstName, String? lastName, String? phone, String? email, String roles = '', bool initState = false}) {
    if (initState) {}
    fName = firstName ?? "";
    lName = lastName ?? "";
    this.phone = phone ?? "";
    this.email = email ?? "";
    print("value input $fName, $lName ,${this.phone} ,${this.email}");
    emit(state.copyWith(firstName: firstName, lastName: lastName, phone: phone, email: email, roles: roles));
  }

//check changed
  bool isUpdated() =>
      (state.firstName != fName || state.lastName != lName || state.phone != phone || state.email != email) ? true : false;

  //handle action update profile
  Future<bool> handleUpdateProfile() async {
    try {
      //get api
      final data = await settingRepo.updateProfileRepo(
          firstName: state.firstName, lastName: state.lastName, email: state.email, phone: state.phone);
      log('handle result $data');
      emit(state.copyWith(status: StatusSetting.successUpdate, message: 'success'));

      /// get data local
      var user = PreferenceUtils.getString("profile");
      User users = User.fromJson(jsonDecode(user ?? ""));
      User newData = users.copyWith(
          data_user: users.data_user.copyWith(
              firstname: state.firstName,
              lastname: state.lastName,
              email: state.email,
              phone: state.phone,
              fullname: state.firstName + " " + state.lastName));
      PreferenceUtils.setString("profile", jsonEncode(newData));
      var user2 = PreferenceUtils.getString("profile");
      log('newData profile =>> $user2');
      return true;
    } on AppException catch (e) {
      emit(state.copyWith(status: StatusSetting.updateFailed, message: 'failed'));
      emit(state.copyWith(status: StatusSetting.success, message: 'success'));
      print('error update Cubit $e');
      return false;
    }
  }
}
