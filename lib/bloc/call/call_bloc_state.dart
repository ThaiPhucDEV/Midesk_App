abstract class CallBlocState {}

class InitState extends CallBlocState {}

class IncomingCallState extends CallBlocState {}

class OutgoingCallState extends CallBlocState {}

class HandleRegistrationState extends CallBlocState {
  bool registrationState = false;

  HandleRegistrationState(this.registrationState);
}