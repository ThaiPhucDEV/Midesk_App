import 'package:equatable/equatable.dart';

enum StatusHome { init, loaded, loading, fail }

class HomeState extends Equatable {
  StatusHome status;
  bool activeCall;
  String message;
  String timerDuration;

  HomeState({this.status = StatusHome.init, this.activeCall = false, this.timerDuration = '', this.message = ''});

  @override
  // TODO: implement props
  List<Object?> get props => [status, activeCall, message, timerDuration];

  HomeState copyWith({
    StatusHome? status,
    bool? activeCall,
    String? timerDuration,
    String? message,
  }) {
    return HomeState(
      timerDuration: timerDuration ?? this.timerDuration,
      status: status ?? this.status,
      activeCall: activeCall ?? this.activeCall,
      message: message ?? this.message,
    );
  }

  @override
  String toString() {
    return 'HomeState{status: $status, activeCall: $activeCall, message: $message}';
  }
}
