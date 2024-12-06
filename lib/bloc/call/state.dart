import 'dart:ui';

class AppCallState {}

enum AppCallingStateEnum {
  end,
  answer,
  disableButton,
  incoming,
  callOut,
  failed
}

class AppCallingState extends AppCallState {
  AppCallingStateEnum callingState;
  AppCallingState(this.callingState);
}

class BuildWaveState extends AppCallState {}

class BuildDisplayName extends AppCallState {
  String name;
  BuildDisplayName(this.name);
}

class SipCallState extends AppCallState {
  Color color;
  String message;

  SipCallState({required this.color, required this.message});
}

class TimerSate extends AppCallState {
  String durationString;

  TimerSate(this.durationString);
}

class BuildOptionCallState extends AppCallState {}

class DisableHangupButton extends AppCallState {}
