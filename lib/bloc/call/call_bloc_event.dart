import 'package:midesk/model/call/Call.dart';

enum StateCallDart {imcoming, outgoingall, registered}

class CallBlocEvent {
   CallBlocEvent();
}

class CallInited extends CallBlocEvent {}

class CallIncoming extends CallBlocEvent {
  final CallModel callModel;
  CallIncoming({required this.callModel});
}

class CallOutgoing extends CallBlocEvent {}
