// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/service/service_location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/user/User.dart';
import '../../model/user/user_locator.dart';
import '../../network/rest_api.dart';
import '../../utils/preference_utils.dart';

class AuthenticationBloc extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;

  AuthenticationBloc({required this.userRepository}) : super(AuthenticationState()) {
    on<AuthenticationInited>(initial);
    on<AuthenticationLoggedOut>(loggedOut);
    on<AuthenticationTokenSaved>(saveToken);
  }

  bool isCustomDomain = false;
//initial data for screen , logic when start app
  Future initial(AuthenticationInited event, Emitter<AuthenticationState> emit) async {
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

//handle logout action
  void loggedOut(AuthenticationLoggedOut event, Emitter<AuthenticationState> emit) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    removeKeys();
    IsarService().deleteAllIsar();
    locator<DioHttpProvider>().setBaseUrl("");
    if (!(MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.NONE") ||
        MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.UNREGISTERED"))) {
      prefs.remove('token');
      prefs.remove("profile");
      prefs.remove("key-sip");
      await MifoneService.instance.unregister();
    } else {
      prefs.remove('token');
      prefs.remove("profile");
      prefs.remove("key-sip");
    }
    emit(state.copyWith(page: AuthenticationPage.login));
  }

//remove all key shared preferences
  Future<void> removeKeys() async {
    await SharedPreferences.getInstance().then((prefs) {
      prefs.remove('customDomain');
      prefs.remove('ticketOff');
      prefs.remove("profile");
      prefs.remove("socketChat");
      prefs.remove('RegisterFailed');
      prefs.remove('isTurnOn');
      prefs.remove('titleTicketPin');
      prefs.remove('idTicketPin');
      prefs.remove('ticketId');
      prefs.remove('showPin');
      prefs.remove('deleteTicket');
      // prefs.remove('page0');
      // prefs.remove('page1');
      // prefs.remove('page2');
      // prefs.remove('page3');
      prefs.remove('PinTickets');
      log('remove keys');
    });
  }

//save token
  void saveToken(AuthenticationTokenSaved event, Emitter<AuthenticationState> emit) async {
    SharedPreferences _shared = await SharedPreferences.getInstance();
    _shared.setString('token', event.token);
    emit(state.copyWith(page: AuthenticationPage.main));
  }
}
