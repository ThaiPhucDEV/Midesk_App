import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/login_bloc/login_bloc.dart';
import 'package:midesk/bloc/login_bloc/login_event.dart';
import 'package:midesk/bloc/login_bloc/login_state.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/assistant/camera_qrcode.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/image.dart';
import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:flutter/cupertino.dart';

import '../../utils/app_string.dart';
import '../home_screen/home_screen.dart';

class LoginForm extends StatefulWidget {
  final UserRepository userRepository;
  const LoginForm({Key? key, required this.userRepository})
      : assert(userRepository != null),
        super(key: key);

  @override
  // ignore: no_logic_in_create_state
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  // final UserRepository userRepository;
  _LoginFormState(//this.userRepository
      );
  bool _value = false;
  bool _isChecked = false;
  bool showpassword = true;
  // ignore: non_constant_identifier_names
  final Urtext = TextEditingController();
  // ignore: non_constant_identifier_names
  final Passkeys = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _userError = "Please enter your username!";
  final _passError = "Please enter your password!";
  late bool? _isUserError = false;
  late bool? _isPassError = false;

  @override
  void initState() {
    super.initState();
    _loadUserEmailPassword();
  }

  void _handleRemeberme(bool value) {
    print("Handle Rember Me");
    _isChecked = value;
    SharedPreferences.getInstance().then(
      (prefs) {
        prefs.setBool("remember_me", value);
        prefs.setString('email', Urtext.text);
        prefs.setString('password', Passkeys.text);
      },
    );
    setState(() {
      _isChecked = value;
    });
  }

  void _loadUserEmailPassword() async {
    print("Load Email");
    try {
      SharedPreferences _prefs = await SharedPreferences.getInstance();
      var _email = _prefs.getString("email") ?? "";
      var _password = _prefs.getString("password") ?? "";
      var _remeberMe = _prefs.getBool("remember_me") ?? false;
      if (_remeberMe) {
        setState(() {
          _isChecked = true;
        });
        Urtext.text = _email;
        Passkeys.text = _password;
      }
    } catch (e) {
      print(e);
    }
  }

  // ignore: non_constant_identifier_names
  void NavigatorShow() async {
    if (Urtext.text == '' || Passkeys.text == '') {
      const snackBar = SnackBar(
        content: Text('Please Enter Username & Password!'),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    } else {
      try {
        //_buildBody(context);
      } catch (e) {
        print(e.toString());
        const snackBar = SnackBar(
          content: Text('Please Enter Username & Password!'),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    }
  }

  void onSignInClicked() {
    if (_formKey.currentState!.validate()) {
      NavigatorShow();
    }
  }

  @override
  Widget build(BuildContext context) {
    var _isLoading = false;

    _onLoginButtonPressed() {
      setState(() {
        if (Urtext.text.length < 2 || Urtext.text.isEmpty) {
          _isUserError = true;
        } else {
          _isUserError = false;
        }

        if (Passkeys.text.length < 2 || Passkeys.text.isEmpty) {
          _isPassError = true;
        } else {
          _isPassError = false;
        }
        if (!_isUserError! && !_isPassError!) {
          BlocProvider.of<LoginBloc>(context).add(
            LoginButtonPressed(username: Urtext.text, password: Passkeys.text),
          );
          //   userRepository.isLogin = true;
        }
      });
    }

    final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
      onPrimary: Colors.black87,
      primary: const Color.fromARGB(255, 11, 147, 115),
      minimumSize: const Size(88, 36),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    );

    return BlocListener<LoginBloc, LoginState>(listener: (context, state) {
      if (state is LoginFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppString.textLoginFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
      if (state is LoginSuccess) {
        BlocProvider.of<AuthenticationBloc>(context)
            .add(LoggedIn(token: state.token));
      }
    }, child: BlocBuilder<LoginBloc, LoginState>(builder: (context, state) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8.0, 0, 0, 0),
                    child: Image.asset(
                      logoMideskLogin,
                      width: MediaQuery.of(context).size.width / 5,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(8.0, 20.0, 0, 0),
                    child: Text(
                      AppString.textHello,
                      style:
                          TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(10.0, 10.0, 0, 20.0),
                    child: Text(
                      AppString.textWelcomeMidesk,
                      style: TextStyle(
                          fontSize: 30, fontWeight: FontWeight.normal),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                    child: TextField(
                      controller: Urtext,
                      decoration: InputDecoration(
                        errorText: _isUserError! ? _userError : null,
                        labelText: AppString.textUsername,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10.0, 10.0, 10.0, 0),
                    child: Stack(
                      alignment: AlignmentDirectional.centerEnd,
                      children: <Widget>[
                        TextField(
                          controller: Passkeys,
                          obscureText: showpassword,
                          decoration: InputDecoration(
                            errorText: _isPassError! ? _passError : null,
                            labelText: AppString.textPassword,
                          ),
                        ),
                        TextButton(
                            onPressed: () {
                              setState(() {
                                showpassword = !showpassword;
                              });
                            },
                            child: Text(
                                showpassword
                                    ? AppString.textShow
                                    : AppString.textHide,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.blue))),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10.0, 40.0, 10.0, 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SizedBox(
                            height: 45,
                            child: state is LoginLoading
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Center(
                                          child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          SizedBox(
                                            height: 25.0,
                                            width: 25.0,
                                            child: CupertinoActivityIndicator(),
                                          )
                                        ],
                                      ))
                                    ],
                                  )
                                : ElevatedButton(
                                    style: raisedButtonStyle,
                                    onPressed: _onLoginButtonPressed,
                                    child: const Text(AppString.btnLogin,
                                        style: TextStyle(
                                            fontSize: 12.0,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white)))),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            checkColor: Colors.white,
                            value: _isChecked,
                            shape: const CircleBorder(),
                            onChanged: (bool? value) {
                              _handleRemeberme(value!);
                            },
                          ),
                          const Text(AppString.checkboxRename)
                        ],
                      ),
                      // TextButton(
                      //     onPressed: () {},
                      //     child: const Text(AppString.textForgotpassword))
                    ],
                  ),
                  // const Padding(
                  //   padding: EdgeInsets.all(8.0),
                  //   child: SizedBox(
                  //     width: double.infinity,
                  //     child: Center(child: Text(AppString.textQrcode)),
                  //   ),
                  // ),
                  // SizedBox(
                  //     width: double.infinity,
                  //     child: Row(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         Image.asset(
                  //           unnamed,
                  //           width: 30,
                  //           height: 30,
                  //         ),
                  //         TextButton(
                  //             onPressed: () {
                  //               Navigator.push(
                  //                   context,
                  //                   CupertinoPageRoute(
                  //                       builder: (context) => CameraQRCode()));
                  //             },
                  //             child: const Text(AppString.textLoginbyQR))
                  //       ],
                  //     )),
                ],
              ),
            )),
        bottomNavigationBar: const SizedBox(
            height: 50, child: Center(child: Text(AppString.textPowerby))),
      );
    }));
  }
}
