

import '../../service/libs/dart_sip/src/mifone_helper.dart';

class SipState {}

class SipIncomingCallState extends SipState {
  Call call;

  SipIncomingCallState(this.call);
}
