// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'dart:async';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/preference_utils.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  AuthenticationBloc({required this.userRepository})
      : super(AuthenticationState()) {
    on<AuthenticationInited>(initial);
    on<AuthenticationLoggedOut>(loggedOut);
    on<AuthenticationTokenSaved>(saveToken);
  }

  bool isCustomDomain = false;

  Future initial(
      AuthenticationInited event, Emitter<AuthenticationState> emit) async {
    SharedPreferences shref = await SharedPreferences.getInstance();
    var keyFirstLogin = shref.getBool('keyIsFirstLaunch');
    var token = shref.getString('token');
    if (keyFirstLogin == null || keyFirstLogin == true) {
      emit(state.copyWith(page: AuthenticationPage.intro));
    } else {
      if (token == null || token.isEmpty) {
        emit(state.copyWith(page: AuthenticationPage.login));
      } else {
        emit(state.copyWith(page: AuthenticationPage.main));
      }
    }
  }

  Future<String?> _getDeviceName() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.name;
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.device;
    }
    return null;
  }

  // void loggedOut(
  //     AuthenticationLoggedOut event, Emitter<AuthenticationState> emit) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   SharedPreferences prefsMode = await PreferenceUtils.init();
  //   prefs.remove('token');
  //   prefsMode.remove("profile");
  //   MifoneSdkFlutter.instance.handleUnregistered();
  //   prefsMode.remove("key-sip");
  //   emit(state.copyWith(page: AuthenticationPage.login));
  // }

  void loggedOut(
      AuthenticationLoggedOut event, Emitter<AuthenticationState> emit) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    SharedPreferences prefsMode = await PreferenceUtils.init();

    if (!(MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.NONE") ||
        MifoneSdkFlutter.instance
            .getRegisteredState()
            .contains("RegistrationStateEnum.UNREGISTERED"))) {
      prefs.remove('token');
      prefsMode.remove("profile");
      MifoneSdkFlutter.instance.handleUnregistered();
      prefsMode.remove("key-sip");
    } else {
      prefs.remove('token');
      prefsMode.remove("profile");
      prefsMode.remove("key-sip");
    }
    removeAllKey();
    emit(state.copyWith(page: AuthenticationPage.login));
  }

  void removeAllKey() async {
    SharedPreferences prefsMode = await PreferenceUtils.init();
    prefsMode.remove('RegisterFailed');
    prefsMode.remove('isTurnOn');
    prefsMode.remove('titleTicketPin');
    prefsMode.remove('idTicketPin');
    prefsMode.remove('ticketId');
    prefsMode.remove('showPin');
    prefsMode.remove('deleteTicket');
  }

  void saveToken(
      AuthenticationTokenSaved event, Emitter<AuthenticationState> emit) async {
    SharedPreferences _shared = await SharedPreferences.getInstance();
    _shared.setString('token', event.token);
    emit(state.copyWith(page: AuthenticationPage.main));
  }
}
