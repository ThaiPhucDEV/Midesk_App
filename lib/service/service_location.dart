import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/service/status_network/network_service.dart';
import 'package:midesk/service/store/share_preference_manager.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../respository/contacts_repository.dart';
import '../respository/seemore_repository.dart';
import '../respository/ticket_repository.dart';

GetIt locator = GetIt.instance;

class SingletonService {
  Future<void> setupLocator() async {
    locator.registerLazySingleton(() => NavigationService());
    locator.registerLazySingleton(() => SocketChat());
    locator.registerSingleton<DioHttpProvider>(DioHttpProvider());
    locator.registerSingleton<UserLocator>(UserLocator());
    locator.registerSingletonAsync<SharedPreferencesManager>(() => SharedPreferencesManager.getInstance());
    await locator.allReady();
    //add route .key,pushname,class
  }
}

//get current context
class NavigationService {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  Future<dynamic> navigateTo(String routeName) {
    return navigatorKey.currentState!.pushNamed(routeName);
  }

  void backToLogin() {
    BlocProvider.of<AuthenticationBloc>(navigatorKey.currentState!.context).add(AuthenticationLoggedOut());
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
