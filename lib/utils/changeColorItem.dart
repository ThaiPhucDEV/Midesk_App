import 'dart:ui';

import '../accessories/style/HexColor.dart';

changeColorStatus(String status) {
  if (status == "New") {
    return kNewStatus;
  } else if (status == "Open") {
    return kOpenStatus;
  } else if (status == "Pending") {
    return kPendingStatus;
  } else {
    return kSolvedStatus;
  }
}

Color changeColorPriority(String priority, {String name = ''}) {
  if (priority == "4" || name == 'Low') {
    return kLowPriority;
  } else if (priority == "3" || name == 'Medium') {
    return kNormalPriority;
  } else if (priority == "2" || name == 'High') {
    return kHighPriority;
  } else if (priority == "1") {
    return kUrgentPriority;
  } else {
    return kUrgentPriority;
  }
}

changeColorChannel(String channel) {
  if (channel == 'facebook') {
    return Kfacebook;
  } else if (channel == 'voice') {
    return KVoice;
  } else if (channel == 'zalo') {
    return KZalo;
  } else if (channel == 'email') {
    return KEmail;
  } else if (channel == 'web') {
    return KWeb;
  } else {
    return KOther;
  }
}
