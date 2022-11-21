import 'package:flutter/material.dart';

extension ColorExtension on String {
  ConvertHextoColor() {
    var hexString = this;
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

class ColorHex {
  static const String kAppBar = '#69BC86';
  static const String kColorTheme = '#69BC86';
  static const String kName = '#69BC86';
  static const String kBorderComment = '#B9B9B9';
  static const String kColorCommentPublic = '#FFFAED';
  static const String kBackgroundNote = '#FFFAED';
  static const String kTitle = '#000000';
  static const String kSubtitle = '#818181';
  static const String kName_customer = '#69BC86';
  static const String kChanel_zalo = '#03A9F4';
  static const String kStatus = '#FFC122';
  static const String kPriority = '#FF3C3C';
  static const String kComment = '#100F0F';
  static const String kColorBorderLine = '#E4E4E4';
}
