// ignore_for_file: no_leading_underscores_for_local_identifiers
import 'dart:async';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/repositories/user_repository.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/service_singleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../model/user/User.dart';
import '../../network/rest_api.dart';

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

  aa() {
    emit(state.copyWith(page: AuthenticationPage.main, mess: 'alert'));
  }

//handle logout action
  void loggedOut(AuthenticationLoggedOut event, Emitter<AuthenticationState> emit) async {
    removeKeys();
    IsarService().deleteAllIsar();
    locator<DioHttpProvider>().setBaseUrl("");
    SipCubit.instance.unregister();
    emit(state.copyWith(page: AuthenticationPage.login));
  }

//remove all key shared preferences
  Future<void> removeKeys() async {
    log('remove keys...');
    var profile = PreferenceUtils.getString("profile") ?? "";
    await PreferenceUtils.remove("userMenu");
    await PreferenceUtils.setString("userMenu", profile);
    var profile2 = PreferenceUtils.getString("listBottomBar") ?? "";
    log('userMenu2 $profile2');
    await SharedPreferences.getInstance().then((prefs) {
      prefs.remove('customDomain');
      prefs.remove('ticketOff');
      prefs.remove("profile");
      prefs.remove("socketChat");
      prefs.remove("addButtonCall");
      //   prefs.remove("keyDomain");
      prefs.remove('RegisterFailed');
      prefs.remove('isTurnOn');
      prefs.remove('titleTicketPin');
      prefs.remove('idTicketPin');
      prefs.remove('ticketId');
      prefs.remove('token');
      prefs.remove("profile");
      prefs.remove('showPin');
      prefs.remove('deleteTicket');
      prefs.remove('key-sip');
      prefs.remove('PinTickets');
      // prefs.remove('userMenu');
      // prefs.remove('listBottomBar');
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
