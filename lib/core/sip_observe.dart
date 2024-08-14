import 'package:midesk/libs/dart_sip/mifone_sdk.dart';

abstract class SipObserve {
  void onRegistrationStateChanged(RegistrationStateEnum state);
}

mixin class SipListener implements SipObserve {
  @override
  void onRegistrationStateChanged(RegistrationStateEnum state) {
    // TODO: implement onRegistrationStateChanged
  }
}
