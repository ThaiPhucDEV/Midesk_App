import 'package:equatable/equatable.dart';

enum AuthenticationPage { intro, login, main }

class AuthenticationState {
  final AuthenticationPage page;
  AuthenticationState({
    this.page = AuthenticationPage.intro,
  });
//  @override//
  // List<Object> get props => [];

  AuthenticationState copyWith({
    AuthenticationPage? page,
  }) {
    return AuthenticationState(
      page: page ?? this.page,
    );
  }
}

// class AuthenticationUninitialized extends AuthenticationState {}

// /class AuthenticationAuthenticated extends AuthenticationState {}

// class AuthenticationUnauthenticated extends AuthenticationState {}

// class AuthenticationLoading extends AuthenticationState {}
