import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/core/observe.dart';
import 'package:midesk/libs/src/sip_ua_helper.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/splash_screen/intro_page.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/util/preference_utils.dart';

import 'bloc/chat_bloc/chat_cubit.dart';
import 'bloc/ticket_bloc/ticket_bloc.dart';
import 'network/rest_api.dart';
import 'screen/assistant/login_screen.dart';
import 'screen/chat/chat_screen.dart';

void main() {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  NavigationService().setupLocator();
  final userRepository = UserRepository();
  final ticketRepository = TicketRepository();
  BlocOverrides.runZoned(
      () => runApp(
            BlocProvider<AuthenticationBloc>(
                create: (context) {
                  return AuthenticationBloc(userRepository: userRepository)
                    ..add(AppStarted());
                },
                child: MyApp(
                  userRepository: userRepository,
                  ticketRepository: ticketRepository,
                )),
          ),
      blocObserver: MyBlocObserver());
}

class MyApp extends StatelessWidget {
  final UserRepository userRepository;
  DioHttpProvider api = DioHttpProvider();

  final TicketRepository ticketRepository;
  MyApp(
      {Key? key, required this.userRepository, required this.ticketRepository})
      : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final SIPUAHelper _helper = SIPUAHelper();
    PreferenceUtils.init();
    return RepositoryProvider.value(
      value: ticketRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<TicketBloc>(
            create: (context) => TicketBloc(),
            lazy: false,
          ),
          BlocProvider<TicketsCubit>(
              create: (context) => TicketsCubit(ticketRepository),
              lazy: false,
              child: TicketScreen()),
          BlocProvider<ChatCubit>(
              create: (context) => ChatCubit(), child: ChatsScreen(_helper))
          //  BlocProvider<ChatBloc>(
          //   create: (context) => ChatBloc(),
          //   lazy: false,
          // ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('mn', 'MN'),
          navigatorKey: locator<NavigationService>().navigatorKey,
          //onGenerateRoute: generateRoute,
          theme: ThemeData(
            fontFamily: 'Rubik',
            primarySwatch: Colors.blueGrey,
          ),
          home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
            builder: (context, state) {
              if (state is AuthenticationAuthenticated) {
                return const HomeScreen();
              }
              if (state is AuthenticationUnauthenticated) {
                if (userRepository.isLogin == true) {
                  return LoginScreen(userRepository: userRepository);
                }

                return IntroPage(userRepository: userRepository);
              }
              if (state is AuthenticationLoading) {
                return Scaffold(
                  body: Container(
                    color: Colors.white,
                    width: MediaQuery.of(context).size.width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const <Widget>[
                        SizedBox(
                          height: 25.0,
                          width: 25.0,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF6584f7)),
                            strokeWidth: 4.0,
                          ),
                        )
                      ],
                    ),
                  ),
                );
              }
              return Scaffold(
                body: Container(
                  color: Colors.white,
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const <Widget>[
                      SizedBox(
                        height: 25.0,
                        width: 25.0,
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF6584f7)),
                          strokeWidth: 4.0,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
