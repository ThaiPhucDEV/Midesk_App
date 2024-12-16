import 'dart:async';
import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeState());
  //update status for button call (show/hide)
  void updateStateButton(bool data) {
    emit(state.copyWith(activeCall: data, status: StatusHome.loaded));
  }

  void showDragCall(String input) {
    emit(state.copyWith(status: StatusHome.loaded, message: input, timeUpdate: "${DateTime.now()}"));
  }

  //timerDuration
  void changeDuration(String timerDuration) {
    emit(state.copyWith(status: StatusHome.loaded, timerDuration: timerDuration));
  }

  ///draggle
  int countTime = 0;
  Timer? _timer;
  void startTimer({bool stop = false}) {
    if (stop) {
      // setState(() {
      //   emit(state.copyWith()) = '00:00';
      emit(state.copyWith(timerDuration: '00:00'));
      countTime = 0;
      _timer?.cancel();
      // });
      print('stop:: $stop ${state.timerDuration} countTime:: $countTime');
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countTime++;
      int m = countTime ~/ 60;
      int s = countTime % 60;
      String durationString = '${(m < 10) ? '0$m' : m}:${(s < 10) ? '0$s' : s}';

      emit(state.copyWith(timerDuration: durationString));
      // setState(() => timerDuration = durationString);
      print('timerDuration ${state.timerDuration}');
    });
  }
}
