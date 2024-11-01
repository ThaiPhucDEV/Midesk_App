import 'dart:convert';

import 'package:archive/archive.dart';

class ConvertBuffer {
  convert(dynamic value) {
    List<int> decompressedData = GZipDecoder().decodeBytes(value);
    // Chuyển dữ liệu giải nén sang chuỗi
    String result = utf8.decode(decompressedData);
    return result;
  }
}
