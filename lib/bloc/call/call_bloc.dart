import 'package:bloc/bloc.dart';
import 'package:midesk/bloc/call/call_bloc_event.dart';
import 'package:midesk/bloc/call/call_bloc_state.dart';
import 'package:midesk/service/call_service.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';

class CallDartBloc extends Bloc<CallBlocEvent, CallBlocState> {
  bool flagRegister = false;
  CallDartBloc() : super(InitState()) {
    //CallService().listenerEvent(callback, context, callId, number);
    MifoneSdkFlutter.instance
        .setRegistrationStateEventListener((eventRegister) {
      print("Register ${eventRegister.state.toString()}");
      if (MifoneSdkFlutter.instance
              .getRegisteredState()
              .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
          MifoneSdkFlutter.instance
              .getRegisteredState()
              .contains("RegistrationStateEnum.NONE") ||
          MifoneSdkFlutter.instance
              .getRegisteredState()
              .contains("RegistrationStateEnum.UNREGISTERED")) {
        flagRegister = false;
        emit(HandleRegistrationState(flagRegister));
      } else {
        flagRegister = true;
        emit(HandleRegistrationState(flagRegister));
      }
    });
  }

  Future<void> checkRegister(
      CallInited event, Emitter<CallBlocState> emit) async {
    MifoneSdkFlutter.instance
        .setRegistrationStateEventListener((eventRegister) {
      print("Register ${eventRegister.state.toString()}");
      if (MifoneSdkFlutter.instance
              .getRegisteredState()
              .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
          MifoneSdkFlutter.instance
              .getRegisteredState()
              .contains("RegistrationStateEnum.NONE") ||
          MifoneSdkFlutter.instance
              .getRegisteredState()
              .contains("RegistrationStateEnum.UNREGISTERED")) {
        flagRegister = false;
        emit(HandleRegistrationState(flagRegister));
      } else {
        flagRegister = true;
        emit(HandleRegistrationState(flagRegister));
      }
    });
  }

  Future<void> incomingCall(
      CallInited event, Emitter<CallBlocState> emit) async {
    MifoneSdkFlutter.instance.setEventListener((events) {
      print("Nhận trạng thái $events");
    });
  }
}
