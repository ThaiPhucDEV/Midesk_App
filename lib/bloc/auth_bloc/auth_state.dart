import 'package:equatable/equatable.dart';

enum AuthenticationPage { intro, login, main }

class AuthenticationState {
  final AuthenticationPage page;
  AuthenticationState({this.page = AuthenticationPage.intro});
  AuthenticationState copyWith({
    AuthenticationPage? page,
  }) {
    return AuthenticationState(
      page: page ?? this.page,
    );
  }
}
