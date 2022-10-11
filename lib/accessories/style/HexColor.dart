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
  static const String name = '#69BC86';
  static const String borderComment = '#B9B9B9';
  static const String colorCommentPublic = '#FFFAED';
  static const String backgroundNote = '#FFFAED';
  //
  static const String title = '#000000';
  static const String subtitle = '#818181';
  static const String name_customer = '#69BC86';
  static const String chanel_zalo = '#03A9F4';
  static const String status = '#FFC122';
  static const String Priority = '#FF3C3C';
  static const String comment = '#100F0F';
  static const String colorBorderLine = '#E4E4E4';
}
