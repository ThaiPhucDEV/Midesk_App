import 'package:midesk/libs/dart_sip/mifone_sdk.dart';

class SipState {}

class SipIncomingCallState extends SipState {
  Call call;

  SipIncomingCallState(this.call);
}
