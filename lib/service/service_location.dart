import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/store/share_preference_manager.dart';
import 'package:midesk/utils/preference_utils.dart';

GetIt locator = GetIt.instance;

class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  Future<dynamic> navigateTo(String routeName) {
    return navigatorKey.currentState!.pushNamed(routeName);
  }

  Future<void> setupLocator() async {
    locator.registerSingleton(() => int);
    locator.registerLazySingleton(() => NavigationService());
    locator.registerSingleton<DioHttpProvider>(DioHttpProvider());
    locator.registerSingletonAsync<SharedPreferencesManager>(
      () => SharedPreferencesManager.getInstance(),
    );
    await locator.allReady();
    //add route .key,pushname,class
  }

  void backToLogin() {
    BlocProvider.of<AuthenticationBloc>(navigatorKey.currentState!.context)
        .add(AuthenticationLoggedOut());
    PreferenceUtils.remove("profile");
  }

  void showMyDialog() {
    showDialog(
        // The user CANNOT close this dialog  by pressing outsite it
        barrierDismissible: false,
        context: navigatorKey.currentContext!,
        builder: (_) {
          return const Dialog(
            // The background color
            backgroundColor: Colors.white,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The loading indicator
                  CircularProgressIndicator(),
                  SizedBox(
                    height: 15,
                  ),
                  // Some text
                  Text('Loading...')
                ],
              ),
            ),
          );
        });
  }
}
