enum AuthenticationPage { intro, login, main }

class AuthenticationState {
  final AuthenticationPage page;
  final String mess;
  AuthenticationState({this.page = AuthenticationPage.intro, this.mess = ''});
  AuthenticationState copyWith({AuthenticationPage? page, String? mess}) {
    return AuthenticationState(page: page ?? this.page, mess: mess ?? this.mess);
  }
}
