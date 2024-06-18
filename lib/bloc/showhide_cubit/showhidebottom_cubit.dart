import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/bloc/showhide_cubit/showhidebottom_state.dart';

class ShowHideBottomCubit extends Cubit<ShowHidebottomState> {
  ShowHideBottomCubit() : super(ShowHidebottomState());
  emitHide(bool data) {
    emit(state.copyWith(isHidden: data));
  }
}
