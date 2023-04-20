import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;
  AuthenticationBloc({required this.userRepository})
      : super(AuthenticationState()) {
    on<AuthenticationInited>(initial);
    on<AuthenticationLoggedOut>(loggedOut);
    on<AuthenticationTokenSaved>(saveToken);
  }

  initial(AuthenticationInited event, Emitter<AuthenticationState> emit) async {
    SharedPreferences _shared = await SharedPreferences.getInstance();
    var keyFirstLogin = _shared.getBool('keyIsFirstLaunch');
    var token = _shared.getString('token');
    print("token of user 1");
    print(token);
    print('============================');
    print(keyFirstLogin);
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

  void loggedOut(
      AuthenticationLoggedOut event, Emitter<AuthenticationState> emit) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
    emit(state.copyWith(page: AuthenticationPage.login));
  }

  void saveToken(
      AuthenticationTokenSaved event, Emitter<AuthenticationState> emit) async {
    print("START Logged");
    print(event.token);
    // emit(AuthenticationLoading());
    SharedPreferences _shared = await SharedPreferences.getInstance();
    _shared.setString('token', event.token);
    emit(state.copyWith(page: AuthenticationPage.main));
  }
}
