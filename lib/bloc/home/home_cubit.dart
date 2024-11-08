import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeState()) {}
  //update status for button call (show/hide)
  void updateStateButton(bool data) {
    emit(state.copyWith(activeCall: data, status: StatusHome.loaded));
  }

  void showDragCall(String input) {
    emit(state.copyWith(message: ''));
    emit(state.copyWith(status: StatusHome.loaded, message: input));
  }
}
