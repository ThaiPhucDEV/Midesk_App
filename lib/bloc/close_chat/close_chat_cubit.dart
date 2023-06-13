import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'close_chat_state.dart';

class CloseChatCubit extends Cubit<CloseChatState> {
  CloseChatCubit() : super(CloseChatState());

  changeDatSubject(String data) {
    emit(state.copyWith(subject: data, stateStatus: StatusClose.success));
  }
}
