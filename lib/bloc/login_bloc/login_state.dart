// ignore_for_file: must_be_immutable

import 'package:equatable/equatable.dart';

abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  String token;
  LoginSuccess({required this.token});
}

class AuthenticateKeyCustomState extends LoginState {
  bool isSuccess;

  AuthenticateKeyCustomState(this.isSuccess);
}

class ToggleCustomDomainState extends LoginState {
  bool isCustomDomain;

  ToggleCustomDomainState(this.isCustomDomain);
}

class LoginFailure extends LoginState {
  final String error;

  LoginFailure({required this.error});

  @override
  List<Object> get props => [error];

  @override
  String toString() => 'LoginFailure { error: $error }';
}

class LoginNoInternet extends LoginState {
  final String error;

  const LoginNoInternet({required this.error});

  @override
  List<Object> get props => [error];

  @override
  String toString() => 'LoginNoInternet { error: $error }';
}
