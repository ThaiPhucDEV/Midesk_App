import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_bloc.dart';
import 'package:midesk/bloc/auth_bloc/auth_event.dart';
import 'package:midesk/bloc/auth_bloc/auth_state.dart';
import 'package:midesk/bloc/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/core/observe.dart';
import 'package:midesk/libs/src/sip_ua_helper.dart';
import 'package:midesk/respository/contacts_repository.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
import 'package:midesk/screen/home_screen/home_screen.dart';
import 'package:midesk/screen/splash_screen/intro_page.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'bloc/chat_bloc/chat_cubit.dart';
import 'bloc/contact_bloc/cubit/contact_cubit.dart';
import 'bloc/ticket_bloc/ticket_bloc.dart';
import 'network/rest_api.dart';
import 'screen/chat/chat_screen.dart';

Future main() async {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  NavigationService().setupLocator();
  await dotenv.load(fileName: ".env");
  final userRepository = UserRepository();

  BlocOverrides.runZoned(
      () => runApp(
            MultiRepositoryProvider(
              providers: [
                RepositoryProvider(
                  create: (context) {
                    return UserRepository();
                  },
                ),
                RepositoryProvider(
                  create: (context) => TicketRepository(),
                )
              ],
              child: BlocProvider<AuthenticationBloc>(
                  create: (context) {
                    return AuthenticationBloc(
                        userRepository: context.read<UserRepository>())
                      ..add(AppStarted());
                  },
                  child: MyApp()),
            ),
          ),
      blocObserver: MyBlocObserver());
}

class MyApp extends StatelessWidget {
  DioHttpProvider api = DioHttpProvider();

  MyApp({
    Key? key,
  }) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final userRepository = UserRepository();
    final customersRepo = CustomersRepo();
    final SIPUAHelper _helper = SIPUAHelper();
    PreferenceUtils.init();
    return MultiBlocProvider(
      providers: [
        BlocProvider<TicketBloc>(
          create: (context) => TicketBloc(),
          lazy: false,
        ),
        BlocProvider<TicketsCubit>(
            create: (context) => TicketsCubit(context.read<TicketRepository>()),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<TicketDetailCubit>(
            create: (context) =>
                TicketDetailCubit(context.read<TicketRepository>()),
            // lazy: false,
            child: TicketScreen()),
        BlocProvider<ChatCubit>(
            create: (context) => ChatCubit(), child: ChatsScreen(_helper)),
        BlocProvider<ContactsCubit>(
          create: (context) => ContactsCubit(customersRepo),
        ),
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
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF6584f7)),
                          strokeWidth: 4.0,
                        ),
                      )
                    ],
                  ),
                ),
              );
            }
            if (state is AuthenticationUnauthenticated)
              //  if (userRepository.isLogin == true) {

              // return LoginScreen( );

              return IntroPage(userRepository: userRepository);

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
    );
  }
}
