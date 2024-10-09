import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart' as dio;
import 'package:midesk/bloc/login_bloc/login_event.dart';
import 'package:midesk/bloc/login_bloc/login_state.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/home/ticket/ticket/tags.dart';
import 'package:midesk/repositories/firebase_push_token.dart';
import 'package:midesk/repositories/ticket_repository.dart';
import 'package:midesk/repositories/user_repository.dart';
import 'package:midesk/service/file_local_txt/read_write_label.dart';
import 'package:midesk/service/status_network/network_service.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../service/file_local_txt/read_write_category.dart';
import '../../service/file_local_txt/read_write_tag.dart';
import '../../utils/components/widgets/nested_menu_dialog.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final UserRepository userRepository;
  final TicketRepository ticketRepository;

  bool isCustomDomain = false;

  LoginBloc({required this.userRepository, required this.ticketRepository}) : super(LoginInitial()) {
    on<LoginButtonPressed>(loginButton);
    on<ToggleCustomDomainEvent>((event, emit) async {
      print('DEBUG TOGGLE: from event: ${event.isCustomDomain}');
      print('DEBUG TOGGLE: from bloc: $isCustomDomain');
      isCustomDomain = event.isCustomDomain;
      emit(ToggleCustomDomainState(isCustomDomain));
    });
  }
  //get domain from server
  Future<bool> authenticateCustomDomain(String keyResponse) async {
    print('key Version: $keyResponse');
    Map<String, String> mapData = {"key": keyResponse};
    try {
      var responseAuth =
          (await dio.Dio(dio.BaseOptions(baseUrl: "https://webapp-api-dev.micxm.vn/")).post("user/middleware/auth?code=Prd2023%23", data: mapData));
      if (responseAuth.data["status"] as bool) {
        //this  domain test fcm LogOut
        //  String url = 'https://omni-api-uat.midesk.vn';
        String url = responseAuth.data!['data']['url'];
        String socketUrl = responseAuth.data!['data']['socket_url'];

        PreferenceUtils.setStringDomain(url, socketUrl);
        PreferenceUtils.setString('keyDomain', keyResponse);

        print("URL Signing: $url");
        isCustomDomain = true;
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("DEBUGAUTHENKEY: ERROR: $e");
      return false;
    }
  }

  //handle login
  void loginButton(LoginButtonPressed event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    try {
      String? key = event.key;
      if (key != null && MyApp.network == NetworkStatus.connect && key != '') {
        bool isAuthenticateSuccess = await authenticateCustomDomain(key ?? "");
        if (!isAuthenticateSuccess) {
          emit(AuthenticateKeyCustomState(false));
          return;
        }
      }
      //call api login
      await userRepository.login(event.username, event.password, key).then((value) async {
        PreferenceUtils.setString("token", value);
        LabelSerivce().deleteFile();
        CategorySerivce().deleteFile();
        TagService().deleteFile();
        await ticketRepository.getLabels().then((value) async {
          List<NestedMenuItem> data = value;
          await LabelSerivce().writeFile(data);
        });
        await ticketRepository.getTagsRepo().then((value) async {
          List<Tags> data = value;
          await TagService().writeFile(data);
        });
        await FirebaseTokenRepository().fetchUserConfig().then((response) async {
          if (response == null) {
            print("Can't connection with SIP");
          } else {
            String value = response['data']['encrypted'];
            PreferenceUtils.setString("key-sip", value);
          }
        });
        emit(LoginSuccess(token: value));
      });
    } catch (error) {
      if (MyApp.network != NetworkStatus.disconnect) {
        emit(LoginFailure(error: error.toString()));
      } else {
        emit(LoginNoInternet(error: error.toString()));
      }
    }
  }

  @override
  void onTransition(Transition<LoginEvent, LoginState> transition) {
    // TODO: implement onTransition
    super.onTransition(transition);
  }
}
