// ignore_for_file: import_of_legacy_library_into_null_safe

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/assistant/login_screen.dart';
import 'package:midesk/store/share_preference_manager.dart';
import 'package:midesk/utils/app_string.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../service/service_location.dart';

class IntroPage extends StatefulWidget {
  final UserRepository userRepository;
  IntroPage({Key? key, required this.userRepository}) : super(key: key);

  @override
  // ignore: no_logic_in_create_state
  _IntroPageState createState() => _IntroPageState(userRepository);
}

class _IntroPageState extends State<IntroPage> {
  final UserRepository userRepository;
  _IntroPageState(this.userRepository);

  late AuthenticationBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<AuthenticationBloc>();
  }

  List<PageViewModel> pages = [
    PageViewModel(
      titleWidget: Column(
        children: <Widget>[
          const Text(
            'MiDesk',
            style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.w600),
          ),
          const SizedBox(
            height: 8,
          ),
          Container(
            height: 3,
            width: 100,
            decoration: BoxDecoration(
                color: Style.Colors.mainColor,
                borderRadius: BorderRadius.circular(10)),
          )
        ],
      ),
      body: AppString.textIntroMidesk,
      image:
          Center(child: Image.asset("assets/images/midesk_logo_support.png")),
      decoration: const PageDecoration(
          pageColor: Colors.white,
          bodyTextStyle: TextStyle(
            color: Colors.black54,
            fontSize: 16,
          ),
          //descriptionPadding: EdgeInsets.only(left: 20, right: 20),
          imagePadding: EdgeInsets.all(20)),
    ),
    PageViewModel(
      titleWidget: Column(
        children: <Widget>[
          const Text(
            AppString.textOmniChannel,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(
            height: 8,
          ),
          Container(
            height: 3,
            width: 100,
            decoration: BoxDecoration(
                color: Style.Colors.mainColor,
                borderRadius: BorderRadius.circular(10)),
          )
        ],
      ),
      body: AppString.textIntroOmnicannel,
      image: Center(
          child: SizedBox(
        width: 450.0,
        child: Image.asset("assets/images/dakenh_midesk omnichannel.png"),
      )),
      decoration: const PageDecoration(
          pageColor: Colors.white,
          bodyTextStyle: TextStyle(
            color: Colors.black54,
            fontSize: 16,
          ),
          // descriptionPadding: EdgeInsets.only(left: 20, right: 20),
          imagePadding: EdgeInsets.all(20)),
    ),
    PageViewModel(
      titleWidget: Column(
        children: <Widget>[
          const Text(
            AppString.textMultiChannel,
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
          ),
          const SizedBox(
            height: 8,
          ),
          Container(
            height: 3,
            width: 100,
            decoration: BoxDecoration(
                color: Style.Colors.mainColor,
                borderRadius: BorderRadius.circular(10)),
          )
        ],
      ),
      body: AppString.textIntroMultiChannel,
      image: Center(
          child: SizedBox(
        width: 250.0,
        child: Image.asset("assets/images/multichannel.png"),
      )),
      decoration: const PageDecoration(
          pageColor: Colors.white,
          bodyTextStyle: TextStyle(
            color: Colors.black54,
            fontSize: 16,
          ),
          imagePadding: EdgeInsets.all(20)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      pages: pages,
      onDone: () async {
        SharedPreferences _share = await SharedPreferences.getInstance();
        _share.setBool('keyIsFirstLaunch', false);
        _bloc.add(AuthenticationInited());
      },
      onSkip: () async {
        SharedPreferences _share = await SharedPreferences.getInstance();
        _share.setBool('keyIsFirstLaunch', false);
        _bloc.add(AuthenticationInited());
      },
      showSkipButton: true,
      skip: const Text(AppString.textSkip,
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
      next: const Icon(Icons.navigate_next),
      done: const Text(AppString.textDone,
          style: TextStyle(fontWeight: FontWeight.w600)),
      dotsDecorator: DotsDecorator(
          size: const Size.square(7.0),
          activeSize: const Size(20.0, 5.0),
          activeColor: Style.Colors.mainColor,
          color: Colors.black12,
          spacing: const EdgeInsets.symmetric(horizontal: 3.0),
          activeShape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0))),
    );
  }
}
