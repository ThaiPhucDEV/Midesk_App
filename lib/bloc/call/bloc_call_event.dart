import 'package:midesk/model/call/Call.dart';

enum StateCallDart { imcoming, outgoingall, registered }

class CallBlocEvent {
  const CallBlocEvent();

  @override
  List<Object> get props => [];
}

class CallInitedEvent extends CallBlocEvent {}

class CallIncomingEvent extends CallBlocEvent {
  String callModel;
  CallIncomingEvent({required this.callModel});
}

class CallOutgoingEvent extends CallBlocEvent {
  String callModel;
  CallOutgoingEvent({required this.callModel});
}

class RemoveListenerSipEvent extends CallBlocEvent {}

class AcceptCallEvent extends CallBlocEvent {}

class DeclineCallEvent extends CallBlocEvent {}

class CancelCallEvent extends CallBlocEvent {}

class FetchConfigEvent extends CallBlocEvent {

  FetchConfigEvent();

  @override
  List<Object> get props => [];
}

class FetchRegisterEvent extends CallBlocEvent {
  final bool checkRegister;

  FetchRegisterEvent({required this.checkRegister});

  @override
  List<Object> get props => [checkRegister];
}

