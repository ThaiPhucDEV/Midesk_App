abstract class CallBlocState {
  const CallBlocState();

  @override
  List<Object> get props => [];
}

class InitState extends CallBlocState {}

class IncomingCallState extends CallBlocState {
  String remoteCall;
  IncomingCallState(this.remoteCall);
}

class OutgoingCallState extends CallBlocState {
  String remoteCall;

  OutgoingCallState(this.remoteCall);
}

class FetchConfigLoading extends CallBlocState {}

class FetchConfigSuccess extends CallBlocState {}

class FetchConfigFailure extends CallBlocState {
  final String error;

  FetchConfigFailure({required this.error});

  @override
  List<Object> get props => [error];

  @override
  String toString() => 'FetchConfigFailure { error: $error }';
}

class RegisterCallLoading extends CallBlocState {}

class RegisterCallLoaded extends CallBlocState {
  bool checkRegister;
  RegisterCallLoaded({
    required this.checkRegister,
  });

  @override
  List<Object> get props => [checkRegister];
}

class RegisterCallFailure extends CallBlocState {
  bool checkRegister;
  RegisterCallFailure({
    required this.checkRegister,
  });

  @override
  List<Object> get props => [checkRegister];
}
