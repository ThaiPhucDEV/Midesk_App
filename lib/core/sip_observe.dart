
import '../service/libs/dart_sip/src/mifone_helper.dart';

abstract class SipObserve {
  void onRegistrationStateChanged(RegistrationStateEnum state);
  void onCallStateChange(CallStateEnum state);
}

mixin class SipListener implements SipObserve {
  @override
  void onRegistrationStateChanged(RegistrationStateEnum state) {
    // TODO: implement onRegistrationStateChanged
  }

  @override
  void onCallStateChange(CallStateEnum state) {
    // TODO: implement onCallStateChange
  }
}
