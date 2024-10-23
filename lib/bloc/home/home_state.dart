import 'package:equatable/equatable.dart';

enum StatusHome { init, loaded, loading, fail }

class HomeState extends Equatable {
  StatusHome status;
  bool activeCall;
  String message;

  HomeState({this.status = StatusHome.init, this.activeCall = false, this.message = ''});

  @override
  // TODO: implement props
  List<Object?> get props => [status, activeCall, message];

  HomeState copyWith({
    StatusHome? status,
    bool? activeCall,
    String? message,
  }) {
    return HomeState(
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
