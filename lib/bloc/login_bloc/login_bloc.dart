import 'dart:convert';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:midesk/bloc/login_bloc/login_event.dart';
import 'package:midesk/bloc/login_bloc/login_state.dart';
import 'package:midesk/respository/firebase_push_token.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/utils/aes_cruypto.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final UserRepository userRepository;

  LoginBloc({
    required this.userRepository,
  }) : super(LoginInitial()) {
    on<LoginButtonPressed>(loginButton);
  }

  void loginButton(LoginButtonPressed event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    try {
      //call api login
      await userRepository.login(event.username, event.password).then((value) {
        emit(LoginSuccess(token: value));
      });
    } catch (error) {
      emit(LoginFailure(error: error.toString()));
    }
  }

  @override
  void onTransition(Transition<LoginEvent, LoginState> transition) {
    // TODO: implement onTransition
    super.onTransition(transition);
  }
}
