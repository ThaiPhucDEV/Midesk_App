import 'package:bloc/bloc.dart';
import 'package:midesk/bloc/call/call_bloc_event.dart';
import 'package:midesk/bloc/call/call_bloc_state.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';

class CallDartBloc extends Bloc<CallBlocEvent, CallBlocState> {
  CallDartBloc() : super(InitState()) {
    print("object");
  }

  
}

Future<void> incomingCall(CallInited event, Emitter<CallBlocState> emit) async {
  MifoneSdkFlutter.instance.setEventListener((events) {
    print("");
  });
}
