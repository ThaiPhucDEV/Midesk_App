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
  static const String borderMessage = '#B9B9B9';
}
