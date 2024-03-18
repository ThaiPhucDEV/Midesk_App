import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart' as dio;
import 'package:midesk/bloc/login_bloc/login_event.dart';
import 'package:midesk/bloc/login_bloc/login_state.dart';
import 'package:midesk/libs/widgets/nested_menu_dialog.dart';
import 'package:midesk/main.dart';
import 'package:midesk/model/home/ticket/ticket/tags.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/service/file_local_txt/read_write_label.dart';
import 'package:midesk/service/network_service/network_service.dart';
import 'package:midesk/service/service_location.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../screen/assistant/login_form.dart';
import '../../service/file_local_txt/read_write_category.dart';
import '../../service/file_local_txt/read_write_tag.dart';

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

  Future<bool> authenticateCustomDomain(String key) async {
    print('key: $key');
    Map<String, String> mapData = {"key": key};
    try {
      var responseAuth = (await dio.Dio(dio.BaseOptions(baseUrl: "https://webapp-api-dev.micxm.vn/"))
          .post("user/middleware/auth?code=Prd2023%23", data: mapData));
      if ((responseAuth.data["status"] as bool)) {
        String url = responseAuth.data!['data']['url'];
        String socketUrl = responseAuth.data!['data']['socket_url'];
        PreferenceUtils.setStringDomain(url, socketUrl);
        PreferenceUtils.setString('keyDomain', key);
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

  void loginButton(LoginButtonPressed event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    try {
      String? key = event.key;
      if (key != null && MyApp.network == NetworkStatus.connect) {
        print('DEBUGAUTHENKEY1: $key');
        bool isAuthenticateSuccess = await authenticateCustomDomain(key);
        print('DEBUGAUTHENKEY: isSuccess: $isAuthenticateSuccess');
        if (!isAuthenticateSuccess) {
          emit(AuthenticateKeyCustomState(false));
          return;
        }
      }
      //call api login
      await userRepository.login(event.username, event.password).then((value) async {
        emit(LoginSuccess(token: value));
        print('DEBUGAUTHENKEY12: $key');

        await LabelSerivce().deleteFile();
        await CategorySerivce().deleteFile();
        await TagService().deleteFile();

        await ticketRepository.getLabels().then((value) async {
          List<NestedMenuItem> data = value;
          await LabelSerivce().writeFile(data);
        });
        await ticketRepository.getTagsRepo().then((value) async {
          List<Tags> data = value;
          await TagService().writeFile(data);
        });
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
