import 'package:bloc/bloc.dart';
import 'package:midesk/bloc/login_bloc/login_event.dart';
import 'package:midesk/bloc/login_bloc/login_state.dart';
import 'package:midesk/respository/ticket_repository.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/service/file_local_txt/read_write_label.dart';

import '../../libs/widgets/nested_menu_dialog.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../service/file_local_txt/read_write_tag.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final UserRepository userRepository;
  final TicketRepository ticketRepository;
  LoginBloc({
    required this.userRepository,
    required this.ticketRepository,
  }) : super(LoginInitial()) {
    on<LoginButtonPressed>(loginButton);
  }

  void loginButton(LoginButtonPressed event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    try {
      //call api login
      await userRepository
          .login(event.username, event.password)
          .then((value) async {
        emit(LoginSuccess(token: value));

        await LabelSerivce().deleteFile();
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
      print("LoginFailureToken " + error.toString());
      emit(LoginFailure(error: error.toString()));
    }
  }

  @override
  void onTransition(Transition<LoginEvent, LoginState> transition) {
    // TODO: implement onTransition
    super.onTransition(transition);
  }
}
