import 'package:flutter/services.dart';

class AppMethodChannel {
  static const String _channelName = "channel_check_flag";
  static MethodChannel? _instanceMethod;
  static MethodChannel get instance => _instanceMethod!;

  static void init() {
    _instanceMethod = const MethodChannel(_channelName);
  }
}

class MethodKey {
  static const String getTokenVoip = "getTokenVoip";
  static const String checkFlagIncoming = "check_flag_incoming";
  static const String checkFlagAnswer = "checkFlagAnswer";
  static const String getCallNum = "get_call_num";
  static const String putToggleRegisterSip = "put_toggle_register_sip";
  static const String updateCallName = "update_call_name";
  static const String disableFlagAnswer = "disable_flag_answer";
  static const String disableFlagIncoming = "disable_flag_incoming";
  static const String closeApp = "close_app";
  static const String missedCall = "missed_call";
  static const String checkFlagIsTurnOnAccount = "check_flag_is_turn_on_account";
  static const String checkFlagLogout = "check_flag_logout";
  static const String disableFlagLogout = "disable_flag_logout";
  static const String putToggleTurnOnAccount = "put_toggle_turn_on_account";
  static const String toggleIsAllowNotify = "toggle_is_allow_notify";
  static const String checkIsAllowNotify = "check_is_allow_notify";
  static const String startService = "startMicroService";
  static const String stopService = "stopMicroService";
}
