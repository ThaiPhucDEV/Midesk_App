import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'show_hide_bottom_state.dart';

class ShowHideBottomCubit extends Cubit<ShowHideBottomState> {
  ShowHideBottomCubit() : super(ShowHideBottomInitial());
}
