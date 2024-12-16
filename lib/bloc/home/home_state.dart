import 'package:equatable/equatable.dart';

enum StatusHome { init, loaded, loading, fail }

class HomeState extends Equatable {
  StatusHome status;
  bool activeCall;
  String message;
  String timerDuration;
  String timeUpdate;

  HomeState({this.status = StatusHome.init, this.activeCall = false, this.timeUpdate = '', this.timerDuration = '', this.message = ''});

  @override
  // TODO: implement props
  List<Object?> get props => [status, activeCall, message, timeUpdate, timerDuration];

  HomeState copyWith({
    StatusHome? status,
    bool? activeCall,
    String? timeUpdate,
    String? timerDuration,
    String? message,
  }) {
    return HomeState(
      timeUpdate: timeUpdate ?? this.timeUpdate,
      timerDuration: timerDuration ?? this.timerDuration,
      status: status ?? this.status,
      activeCall: activeCall ?? this.activeCall,
      message: message ?? this.message,
    );
  }

  @override
  String toString() {
    return 'HomeState{status: $status,timeUpdate: $timeUpdate activeCall: $activeCall, message: $message}';
  }
}
