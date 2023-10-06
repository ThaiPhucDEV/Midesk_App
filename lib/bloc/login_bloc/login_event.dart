import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();
}

class LoginButtonPressed extends LoginEvent {
  final String username;
  final String password;
  final String? key;

  LoginButtonPressed({
    required this.username,
    required this.password,
    this.key,
  });

  @override
  List<Object> get props => [username, password];

  @override
  String toString() =>
      'LoginButtonPressed { username: $username, password: $password }';
}

class ToggleCustomDomainEvent extends LoginEvent {
  bool isCustomDomain;

  ToggleCustomDomainEvent(this.isCustomDomain);

  @override
  // TODO: implement props
  List<Object?> get props => [];
}
