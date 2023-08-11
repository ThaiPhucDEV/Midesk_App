import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/showhide_cubit/showhidebottom_state.dart';

class ShowhidebottomCubit extends Cubit<ShowHidebottomState> {
  ShowhidebottomCubit() : super(ShowHidebottomState());
  emitHide(bool data) {
    print(data.toString() + 'data.toString()');
    emit(state.copyWith(isHidden: data));
  }

  // getIsHideBottom() {
  //   return state.isHide;
  // }
}
