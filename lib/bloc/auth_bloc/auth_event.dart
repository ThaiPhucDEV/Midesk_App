import 'package:meta/meta.dart';
import 'package:equatable/equatable.dart';

class AuthenticationEvent {
  const AuthenticationEvent();
}

class AuthenticationInited extends AuthenticationEvent {}

class AuthenticationTokenSaved extends AuthenticationEvent {
  final String token;
  AuthenticationTokenSaved({required this.token});
  @override
  String toString() => 'LoggedIn { token: $token }';
}

class AuthenticationLoggedOut extends AuthenticationEvent {}
