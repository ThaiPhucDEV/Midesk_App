import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/libs/sip_ua.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/assistant/login_screen.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/splash_screen/intro_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/cupertino.dart';
import '../../bloc/auth_bloc/auth_state.dart';
import '../../theme/image.dart';
import '../assistant/login_form.dart';

class SplashScreen extends StatefulWidget {
  final UserRepository userRepository;
  SplashScreen({Key? key, required this.userRepository}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState(userRepository);
}

class _SplashScreenState extends State<SplashScreen> {
  final UserRepository userRepository;
  _SplashScreenState(this.userRepository);

  final SIPUAHelper helper = SIPUAHelper();

  void startTimer() {
    // Timer(const Duration(seconds: 3), () {
    navigateUser(); //It will redirect  after 3 seconds
    // });
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  navigateUser() async {
    BlocBuilder<AuthenticationBloc, AuthenticationState>(
      builder: (context, state) {
        switch (state.page) {
          case AuthenticationPage.intro:
            return IntroPage(
              userRepository: userRepository,
            );
          case AuthenticationPage.login:
            return LoginScreen(
              userRepository: userRepository,
            );
          case AuthenticationPage.main:
            return HomeScreen(helper);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.green,
        child: Center(
          child: Image.asset(
            logoscreen,
            width: MediaQuery.of(context).size.width / 2,
          ),
        ),
      ),
    );
  }
}
