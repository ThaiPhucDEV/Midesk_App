import 'package:meta/meta.dart';
import 'package:equatable/equatable.dart';

abstract class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object> get props => [];
}

class AuthenticationInited extends AuthenticationEvent {}

class AuthenticationTokenSaved extends AuthenticationEvent {
  final String token;

  const AuthenticationTokenSaved({required this.token});

  @override
  List<Object> get props => [token];

  @override
  String toString() => 'LoggedIn { token: $token }';
}

class AuthenticationLoggedOut extends AuthenticationEvent {}
