import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/login_bloc/login_bloc.dart';
import 'package:midesk/bloc/login_bloc/login_event.dart';
import 'package:midesk/bloc/login_bloc/login_state.dart';
import 'package:midesk/utils/lang/l10n/language_constant.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/login/screen_verification.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../network/rest_api.dart';
import '../../service/service_location.dart';
import '../../theme/image.dart';
import '../../utils/accessories/style/HexColor.dart';
import '../../utils/app_env.dart';

class LoginForm extends StatefulWidget {
  final UserRepository userRepository;

  const LoginForm({Key? key, required this.userRepository})
      : assert(userRepository != null),
        super(key: key);

  @override
  // ignore: no_logic_in_create_state
  State<LoginForm> createState() => LoginFormState();
}

class VersionKey {
  String name = '';
  VersionKey(this.name);
}

class LoginFormState extends State<LoginForm> {
  // final UserRepository userRepository;
  LoginFormState(//this.userRepository
      );

  bool isCustomDomain = false;
  bool _isChecked = false;
  bool showpassword = true;

  // ignore: non_constant_identifier_names
  final Urtext = TextEditingController();

  // ignore: non_constant_identifier_names
  final Passkeys = TextEditingController();
  final customDomainController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late bool? _isUserError = false;
  late bool? _isPassError = false;
  String dropdownvalue = 'Việt Nam';
  var scrollController = ScrollController();
  var items = ["Việt Nam", "English"];
  int? languageIndex;
  String version = '';

  VersionKey? valueSelected;
  String? valueVersion;
  bool firstClickLogin = false;
  List<VersionKey> keyDatas = [
    VersionKey('Midesk Portal'),
    VersionKey('Midesk Omni'),
    VersionKey('Midesk Omni v3'),
    if (kDebugMode) VersionKey('Midesk Uat'),
  ];
  @override
  void initState() {
    super.initState();
    _initPackageInfo();
    String keyDomain = PreferenceUtils.getString('keyDomain') ?? "";

    valueVersion = keyDomain;
    customDomainController.text = keyDomain;
    if (customDomainController.text != '') {
      isCustomDomain = true;
    }
    //import
    getKeyForVersion();
    _loadUserEmailPassword();
    //language
    getLocale().then((value) {
      if (value.languageCode == 'vi') {
        languageIndex = 1;
        dropdownvalue = "Việt Nam";
      } else {
        languageIndex = 0;
        dropdownvalue = "English";
      }
    });
  }

  actionClearKey() {
    PreferenceUtils.remove('keyDomain');
    setState(() {
      valueVersion = PreferenceUtils.getString('keyDomain') ?? "";
      valueSelected = null;
    });
  }

  void getKeyForVersion() {
    switch (valueVersion) {
      case "midesk-portal":
        setState(() {
          valueSelected = keyDatas[0];
        });
      case "midesk-omni":
        setState(() {
          valueSelected = keyDatas[1];
        });
      case "midesk-omni-v3":
        setState(() {
          valueSelected = keyDatas[2];
        });

      case "midesk-uat":
        setState(() {
          valueSelected = keyDatas[3];
        });
    }
  }

  void scrollBottom() {
    scrollController.animateTo(50.0, curve: Curves.easeOut, duration: const Duration(milliseconds: 100));
  }

  Future<void> _initPackageInfo() async {
    PackageInfo.fromPlatform().then((packageInfo) {
      print('[DEVICE INFO] appName: ' + packageInfo.appName);
      print('[DEVICE INFO] packageName: ' + packageInfo.packageName);
      print('[DEVICE INFO] version: ' + packageInfo.version);
      print('[DEVICE INFO] buildNumber: ' + packageInfo.buildNumber);
      setState(() {
        version = packageInfo.version;
      });
    });
  }

  void changeLanguages(int index, String selectedCountry) {
    String language = '';
    if (index == 1) {
      language = "Việt Nam".toUpperCase();
    } else {
      language = "English".toUpperCase();
    }
    if (index != languageIndex) {
      setState(() {
        languageIndex = index;
        snackBarWidget(data: translation(context).notifiChangeLanguage(language), color: kThemeApp);
      });
      changeLanguage(context, selectedCountry);
    } else {
      snackBarWidget(data: translation(context).notifiLanguage(language));
    }
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> snackBarWidget({required String data, Color color = Colors.redAccent}) {
    return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: color,
        // padding: EdgeInsets.all(4.0),
        behavior: SnackBarBehavior.floating,
        padding: color == kThemeApp ? EdgeInsets.all(4.0) : EdgeInsets.all(12.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
        content: color == kThemeApp
            ? Row(children: [
                LottieBuilder.asset('assets/lottie/checked.json', animate: true, width: 30.0, height: 30.0),
                Flexible(child: Text(data, style: const TextStyle(fontSize: 12.0)))
              ])
            : Container(alignment: Alignment.centerLeft, child: Text(data, style: const TextStyle(fontSize: 12.0)))));
  }

  initDomain() async {
    String domain = AppEnvironment().getApiURL();
    locator<DioHttpProvider>().setBaseUrl("https://api-dev2021.midesk.vn/api/");
    await PreferenceUtils.setString('customDomain', domain);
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

  final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
    foregroundColor: Colors.black87,
    backgroundColor: const Color.fromARGB(255, 11, 147, 115),
    minimumSize: const Size(88, 36),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(2)),
    ),
  );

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
          LoginButtonPressed(username: Urtext.text, password: Passkeys.text, key: valueVersion),
        );
      }
      setState(() {
        firstClickLogin = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(listenWhen: (prev, curr) {
      return curr is LoginFailure || curr is LoginNoInternet || curr is LoginSuccess || curr is AuthenticateKeyCustomState;
    }, listener: (context, state) {
      print('DEBUG TOGGLE: from listener: ${state.runtimeType}');
      if (state is LoginFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${translation(context).login} ${translation(context).fail}".toUpperCase()),
            backgroundColor: Colors.red,
          ),
        );
      }
      if (state is LoginNoInternet) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(" ${translation(context).noNetwork}".toUpperCase()),
            backgroundColor: Colors.red,
          ),
        );
      }
      if (state is LoginSuccess) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        BlocProvider.of<AuthenticationBloc>(context).add(AuthenticationTokenSaved(token: state.token));
      }
      if (state is AuthenticateKeyCustomState) {
        if (!state.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(translation(context).notFoundDomain), backgroundColor: Colors.red));
        }
      }
    }, child: BlocBuilder<LoginBloc, LoginState>(builder: (context, state) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Center(
          child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Image.asset(
                          logoMideskLogin,
                          width: MediaQuery.of(context).size.width / 5,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8.0, 20.0, 0, 0),
                        child: Text(
                          translation(context).hello,
                          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10.0, 10.0, 0, 20.0),
                        child: Text(
                          translation(context).welcome,
                          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.normal),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                        child: TextField(
                          onChanged: (data) {
                            PreferenceUtils.setString("email", data);
                          },
                          controller: Urtext,
                          decoration: InputDecoration(
                            errorText: _isUserError! ? translation(context).alertEmpty : null,
                            labelText: translation(context).userName,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10.0, 10.0, 10.0, 0),
                        child: Stack(
                          alignment: AlignmentDirectional.centerEnd,
                          children: <Widget>[
                            TextField(
                              onChanged: (value) {
                                PreferenceUtils.setString("password", value);
                                // var _remeberMe =
                                //     PreferenceUtils.getBool("remember_me") ?? false;
                                // if (_remeberMe) {
                                //   setState(() {
                                //     _isChecked = true;
                                //   });
                                // }
                              },
                              controller: Passkeys,
                              obscureText: showpassword,
                              decoration: InputDecoration(
                                errorText: _isPassError! ? translation(context).alertEmpty : null,
                                labelText: translation(context).password,
                              ),
                            ),
                            TextButton(
                                onPressed: () {
                                  setState(() {
                                    showpassword = !showpassword;
                                  });
                                },
                                child: Icon(
                                  showpassword ? Icons.visibility : Icons.visibility_off,
                                  color: const Color.fromARGB(255, 11, 147, 115),
                                  size: 25,
                                )),
                          ],
                        ),
                      ),

                      /////////////AUTHEN FIELD
                      // Visibility(
                      //   visible: isCustomDomain,
                      //   child: Padding(
                      //     padding: const EdgeInsets.fromLTRB(10.0, 20.0, 10.0, 10),
                      //     child: Stack(
                      //       alignment: AlignmentDirectional.centerEnd,
                      //       children: <Widget>[
                      //         Row(
                      //           children: [
                      //             Text('Version:'),
                      //             SizedBox(width: 20),
                      //             DropdownButton2<String>(
                      //                 items: <String>['Midesk Portal', 'Midesk Omni', 'Midesk Omni v3'].map((String value) {
                      //                   return DropdownMenuItem<String>(
                      //                     value: value,
                      //                     child: Text(value),
                      //                   );
                      //                 }).toList(),
                      //                 onChanged: (data) {
                      //                   setState(() {
                      //                     valueVersion = data!;
                      //                   });
                      //                 },
                      //                 isDense: true,
                      //                 style: TextStyle(fontSize: 12, color: Colors.black),
                      //                 value: valueVersion,
                      //                 offset: Offset(0, 0),
                      //                 dropdownPadding: EdgeInsets.zero,
                      //                 buttonDecoration:
                      //                     BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(width: 0.2, color: Colors.grey)),
                      //                 dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                      //                 underline: SizedBox()),
                      //           ],
                      //         )
                      //
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10.0, 10.0, 10.0, 0),
                        child: TextField(
                          controller: customDomainController,
                          onChanged: (value) {
                            setState(() {
                              valueVersion = value;
                            });
                            print('key valueVersion:: $valueVersion');
                          },
                          decoration: InputDecoration(
                            labelText: translation(context).version,
                            hintText: translation(context).pleaseEnterKey,
                            // suffixIcon: Icon(Icons.key)
                          ),
                        ),
                      ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      // Container(
                      //     margin: const EdgeInsets.only(top: 20.0, right: 10, left: 10),
                      //     child: Row(
                      //       children: [
                      //         Expanded(
                      //           child: DropdownButtonHideUnderline(
                      //               child: DropdownButtonFormField2<VersionKey>(
                      //                   buttonPadding: EdgeInsets.zero,
                      //                   itemPadding: EdgeInsets.zero,
                      //                   offset: const Offset(0.0, -10),
                      //                   decoration: InputDecoration(
                      //                     labelText: translation(context).version,
                      //                     // errorText: valueVersion == '' && firstClickLogin == true ? "" : null,
                      //                     contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      //                     isDense: true,
                      //                     // border: OutlineInputBorder(
                      //                     //   borderSide: const BorderSide(color: Colors.red, width: 2.0),
                      //                     //   borderRadius: BorderRadius.circular(10.0),
                      //                     // ),
                      //                   ),
                      //                   dropdownPadding: EdgeInsets.only(left: 10),
                      //                   dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: kF4F4F4),
                      //                   // dropdownPadding: EdgeInsets.only(left: 10),
                      //                   hint: Text("${translation(context).choose} ${translation(context).version.toLowerCase()}",
                      //                       style: TextStyle(color: Colors.grey.shade500)),
                      //                   value: valueSelected,
                      //                   icon: const Padding(
                      //                       padding: EdgeInsets.only(right: 0.0), child: Icon(Icons.keyboard_arrow_down, color: kBlackColor)),
                      //                   items: keyDatas.map((VersionKey data) {
                      //                     return DropdownMenuItem(value: data, child: Row(children: [Text(data.name)]));
                      //                   }).toList(),
                      //                   onChanged: (VersionKey? newValue) {
                      //                     switch (newValue!.name) {
                      //                       case "Midesk Portal":
                      //                         valueVersion = 'midesk-portal';
                      //                       case "Midesk Uat":
                      //                         valueVersion = 'midesk-uat';
                      //                       case "Midesk Omni":
                      //                         valueVersion = 'midesk-omni';
                      //                       case "Midesk Omni v3":
                      //                         valueVersion = 'midesk-omni-v3';
                      //                     }
                      //                     setState(() {
                      //                       valueVersion;
                      //                     });
                      //                     print('data select version:: $valueVersion');
                      //                   })),
                      //         ),
                      //         // if (kDebugMode)
                      //         //   IconButton(
                      //         //     icon: Icon(Icons.highlight_remove_sharp, color: kredAccent),
                      //         //     onPressed: () {
                      //         //       actionClearKey();
                      //         //     },
                      //         //   ),
                      //       ],
                      //     )),

                      // Visibility(
                      //   visible: isCustomDomain,
                      //   child: Padding(
                      //     padding: const EdgeInsets.fromLTRB(10.0, 20.0, 10.0, 10),
                      //     child: Stack(
                      //       alignment: AlignmentDirectional.centerEnd,
                      //       children: <Widget>[
                      //         Row(
                      //           children: [
                      //             Text('Ngôn ngữ:'),
                      //             SizedBox(width: 10),
                      //             DropdownButton2<String>(
                      //                 items: <String>['Việt nam', 'English'].map((String value) {
                      //                   return DropdownMenuItem<String>(
                      //                     value: value,
                      //                     child: Text(value),
                      //                   );
                      //                 }).toList(),
                      //                 onChanged: (data) {
                      //                   setState(() {
                      //                     valueVersion2 = data!;
                      //                   });
                      //                 },
                      //                 isDense: true,
                      //                 style: TextStyle(fontSize: 12, color: Colors.black),
                      //                 value: valueVersion2,
                      //                 offset: Offset(0, 0),
                      //                 dropdownPadding: EdgeInsets.zero,
                      //                 buttonDecoration:
                      //                     BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(width: 0.2, color: Colors.grey)),
                      //                 dropdownDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
                      //                 underline: SizedBox()),
                      //           ],
                      //         )
                      //
                      // TextField(
                      //   controller: customDomainController,
                      //   decoration: const InputDecoration(
                      //     labelText: "Version",
                      //     hintText: "Version",
                      //     // suffixIcon: Icon(Icons.key)
                      //   ),
                      // ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      // Container(
                      //     margin: const EdgeInsets.only(top: 20.0, right: 0),
                      //     child: DropdownButtonHideUnderline(
                      //         child: DropdownButtonFormField2(
                      //             buttonPadding: EdgeInsets.zero,
                      //             offset: const Offset(0.0, -10),
                      //             decoration: InputDecoration(
                      //               labelText: translation(context).selectLanguage,
                      //               contentPadding: const EdgeInsets.all(8.0),
                      //               isDense: true,
                      //               border: OutlineInputBorder(
                      //                 borderSide: const BorderSide(color: Colors.red, width: 2.0),
                      //                 borderRadius: BorderRadius.circular(10.0),
                      //               ),
                      //             ),
                      //             dropdownDecoration: BoxDecoration(
                      //               borderRadius: BorderRadius.circular(10),
                      //               color: kF4F4F4,
                      //             ),
                      //             value: dropdownvalue,
                      //             icon: const Padding(
                      //               padding: EdgeInsets.only(right: 0.0),
                      //               child: Icon(Icons.keyboard_arrow_down, color: kBlackColor),
                      //             ),
                      //             items: items.map((String data) {
                      //               return DropdownMenuItem(
                      //                 value: data,
                      //                 child: Row(
                      //                   children: [
                      //                     Text(data),
                      //                     // Checkbox(
                      //                     //   value: newValueLanguage == dropdownvalue,
                      //                     //   onChanged: (data) {},
                      //                     //   tristate: true,
                      //                     // )
                      //                   ],
                      //                 ),
                      //               );
                      //             }).toList(),
                      //             onChanged: (String? newValue) {
                      //               if (newValue == "Việt Nam") {
                      //                 changeLanguages(1, "vi");
                      //               } else {
                      //                 changeLanguages(2, "en");
                      //               }
                      //             }))),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(10.0, 20.0, 10.0, 10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            SizedBox(
                                height: 45,
                                child: state is LoginLoading
                                    ? const Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: <Widget>[
                                            Center(
                                                child: Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [SizedBox(height: 25.0, width: 25.0, child: CupertinoActivityIndicator())]))
                                          ])
                                    : ElevatedButton(
                                        style: ButtonStyle(
                                            backgroundColor: MaterialStateProperty.all<Color>(const Color.fromARGB(255, 11, 147, 115)),
                                            shape: MaterialStateProperty.all<RoundedRectangleBorder>(RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16.0), side: BorderSide(color: kThemeApp)))),
                                        onPressed: _onLoginButtonPressed,
                                        child: Text(translation(context).login.toUpperCase(),
                                            style: const TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: Colors.white)))),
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
                              Text(translation(context).remember)
                            ],
                          ),
                          // if (kDebugMode)
                          TextButton(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(
                                  builder: (context) {
                                    return ScreenSendOTP();
                                  },
                                ));
                              },
                              child: const Text("Forgot password", style: TextStyle(color: Colors.blue)))
                        ],
                      ),

                      // Row(
                      //   crossAxisAlignment: CrossAxisAlignment.center,
                      //   children: [
                      //     Checkbox(
                      //       checkColor: Colors.white,
                      //       value: isCustomDomain,
                      //       shape: const CircleBorder(),
                      //       onChanged: (value) {
                      //         if (value != null) {
                      //           setState(() {
                      //             isCustomDomain = value;
                      //             initDomain();
                      //           });
                      //           // scrollBottom();
                      //           BlocProvider.of<LoginBloc>(context).add(ToggleCustomDomainEvent(value));
                      //         }
                      //       },
                      //     ),
                      //     Text(translation(context).customDomain)
                      //   ],
                      // ),
                      // Padding(
                      //   padding: EdgeInsets.all(8.0),
                      //   child: SizedBox(
                      //     width: double.infinity,
                      //     child: Center(
                      //         child: Text(
                      //       translation(context).iHaveAccount,
                      //     )),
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
                      //               Navigator.push(context, CupertinoPageRoute(builder: (context) => QRViewExample()));
                      //             },
                      //             child: Text(translation(context).loginByQR))
                      //       ],
                      //     )),
                    ],
                  ),
                ),
              )),
        ),
        bottomNavigationBar: SizedBox(
            height: 60.0,
            child: Center(
                child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(translation(context).poweredBy),
                const SizedBox(height: 2.0),
                RichText(
                    overflow: TextOverflow.clip,
                    text: TextSpan(children: <TextSpan>[
                      TextSpan(text: translation(context).version, style: TextStyle(color: kBlackColor.withOpacity(0.5), fontSize: 12.0)),
                      TextSpan(text: version, style: TextStyle(color: kBlackColor.withOpacity(0.5), fontSize: 12.0))
                    ])),
              ],
            ))),
      );
    }));
  }
}
