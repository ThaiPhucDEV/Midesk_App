import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/login_bloc/login_bloc.dart';
import 'package:midesk/respository/user_repository.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  final UserRepository userRepository;

  AuthenticationBloc({required this.userRepository})
      : super(AuthenticationUninitialized()) {
    on<AppStarted>(appStarted);
    on<LoggedIn>(loggedIn);
    on<LoggedOut>(loggedOut);
  }
  void appStarted(AppStarted event, Emitter<AuthenticationState> emit) async {
    final bool hasToken = await userRepository.hasToken();
    if (hasToken) {
      emit(AuthenticationAuthenticated());
    } else {
      emit(AuthenticationUnauthenticated());
    }
  }

  void loggedOut(LoggedOut event, Emitter<AuthenticationState> emit) async {
    if (event is LoggedOut) {
      emit(AuthenticationLoading());
      await userRepository.deleteToken();
      emit(AuthenticationUnauthenticated());
    }
  }

  void loggedIn(LoggedIn event, Emitter<AuthenticationState> emit) async {
    if (event is LoggedIn) {
      emit(AuthenticationLoading());
      print("START");
      print(event.token);
      //await userRepository.persistToken("eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOlwvXC9hcGktZGV2MjAyMS5taWRlc2sudm5cL2FwaVwvdjNcL2F1dGhcL2xvZ2luIiwiaWF0IjoxNjYzMzIwMjg2LCJleHAiOjE2NjMzMzgyODYsIm5iZiI6MTY2MzMyMDI4NiwianRpIjoiZXlBWUlFaWJ3Rm5oeHdTNCIsInN1YiI6MTMsInBydiI6IjIzYmQ1Yzg5NDlmNjAwYWRiMzllNzAxYzQwMDg3MmRiN2E1OTc2ZjcifQ.XYppfPpQdcGlix1i9KBqzs4Z6HayKZeBB75QtHrBCl4");
      await userRepository.persistToken("eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOlwvXC9hcGktZGV2MjAyMS5taWRlc2sudm5cL2FwaVwvdjNcL2F1dGhcL2xvZ2luIiwiaWF0IjoxNjYzMzE5NjYzLCJleHAiOjE2NjMzMzc2NjMsIm5iZiI6MTY2MzMxOTY2MywianRpIjoiZVh1NHQwcU1VTXcxRWtUUiIsInN1YiI6MTMsInBydiI6IjIzYmQ1Yzg5NDlmNjAwYWRiMzllNzAxYzQwMDg3MmRiN2E1OTc2ZjcifQ.UAZUcZ-xPiSmQyK5aOCN_yBsVLu5OETwulC4TnPiV-c");
      emit(AuthenticationAuthenticated());
    }
  }
}
