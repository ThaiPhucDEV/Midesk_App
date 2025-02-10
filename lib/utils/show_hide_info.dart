import 'dart:developer';

import '../service/libs/auths/authorize.dart';

class ShowHideInfo {
  static bool isValidPhoneNumber(String phoneNumber) {
    // Biểu thức chính quy kiểm tra đầu số và độ dài của số điện thoại
    // RegExp regex = RegExp(r'^(84|0)([3|5|7|8|9])\d{9,11}$');
    RegExp regex = RegExp(r'^(020|02|84|0)(3|4|5|6|7|8|9)\d{7,11}$');
    return regex.hasMatch(phoneNumber);
  }

  static bool isValidLengthPhone(String phoneNumber) {
    // Biểu thức chính quy kiểm tra đầu số và độ dài của số điện thoại
    // RegExp regex = RegExp(r'^(84|0)([3|5|7|8|9])\d{9,11}$');
    RegExp regex = RegExp(r'^\d{1,15}$');
    return regex.hasMatch(phoneNumber);
  }

  static String maskPhoneNumber(String input) {
    // Biểu thức chính quy để tìm số điện thoại trong chuỗi
    RegExp regex = RegExp(r'\d{7,11}');
    // Hàm replaceAllMapped để thay thế số điện thoại hợp lệ bằng ***
    ContactHide data = Authorize().hideInformation('config_hide');
    if (data.phone.start == -1 && data.phone.replace == -1) {
      return input;
    } else {
      return input.replaceAllMapped(regex, (match) {
        String? phoneNumber = match.group(0);
        print("phone numberr $phoneNumber");
        // Kiểm tra số điện thoại có hợp lệ không
        if (isValidPhoneNumber(phoneNumber ?? "")) {
          return phoneNumber = phoneNumber?.replaceRange(data.phone.start, phoneNumber.length - 2, '*' * (phoneNumber.length - 4)) ?? "";
        }
        return phoneNumber ?? "";
      });
    }
  }

  static String maskPhoneAndEmail(String input) {
    // Biểu thức chính quy để tìm số điện thoại trong chuỗi
    RegExp regex = RegExp(r'(\d{7,11})|([\w-\.]+@([\w-]+\.)+[\w-]{2,4})');
    // Hàm replaceAllMapped để thay thế số điện thoại hợp lệ bằng ***
    ContactHide data = Authorize().hideInformation('config_hide');
    if (data.phone.start == -1 && data.phone.replace == -1 || data.email.start == -1 && data.email.replace == -1) {
      return input;
    } else {
      return input.replaceAllMapped(regex, (match) {
        String phoneNumber = match.group(0)!;
        // Kiểm tra số điện thoại có hợp lệ không
        if (isValidPhoneNumber(phoneNumber) || isValidEmail(phoneNumber)) {
          return phoneNumber = phoneNumber.replaceRange(data.phone.start, phoneNumber.length - 2, '*' * (phoneNumber.length - 4));
        }
        return phoneNumber;
      });
    }
  }

  static bool isValidEmail(String email) {
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    RegExp regExp = RegExp(emailPattern);
    return regExp.hasMatch(email);
  }

  static String maskEmail(String input) {
    // Biểu thức chính quy để tìm số điện thoại trong chuỗi
    RegExp regex = RegExp(r'[\w-\.]+@([\w-]+\.)+[\w-]{2,4}');
    // Hàm replaceAllMapped để thay thế số điện thoại hợp lệ bằng ***
    ContactHide data = Authorize().hideInformation('config_hide');
    if (data.email == const DataReplace.empty()) {
      return input;
    } else {
      return input.replaceAllMapped(regex, (match) {
        String email = match.group(0)!;
        // Kiểm tra email có hợp lệ không
        if (isValidEmail(email)) {
          return email = email.replaceRange(data.email.start, data.email.replace - 4, '*' * data.email.replace);
        }
        return email;
      });
    }
  }
}
