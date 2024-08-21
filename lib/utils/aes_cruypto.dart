import 'dart:convert';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:encrypt/encrypt.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

class DecryptionUtil {
  static String DecryptAES(String data) {
    // String key = '5fd60f8ef37c4f1c90f13d8fe849715f';
    // final parts = data.split('/');
    // print(parts);
    // final iv = IV.fromBase16(parts[0]);
    // final encrypted = Encrypted.fromBase16(parts[1]);
    // final decrypter =
    //     Encrypter(AES(encrypt.Key.fromUtf8(key), mode: AESMode.cbc));

    // final decrypted = decrypter.decrypt(encrypted, iv: iv);
    // print('decrypted=====');
    // print(decrypted);

    // String encodedText = base64.decode(decrypted).toString();
    // List<int> encodedBytes = jsonDecode(encodedText).cast<int>();

    // String decodedText = utf8.decode(encodedBytes);

    // print('Decoded Text: $decodedText');

    // return decodedText;
    if (data.isEmpty) return '';
    String key = '5fd60f8ef37c4f1c90f13d8fe849715f';
    final dataBytes = base64.decode(data);
    final iv = dataBytes.sublist(0, 16);
    final encrypted = dataBytes.sublist(16);

    final decrypter = Encrypter(AES(encrypt.Key.fromUtf8(key), mode: AESMode.cbc));
    final decrypted = decrypter.decryptBytes(
      Encrypted(encrypted),
      iv: IV(iv),
    );

    if (decrypted == null) {
      // Xử lý lỗi giải mã không thành công
      return 'KEY_INVALID_:((';
    }
    // print('[DEBUG]  ${utf8.decode(decrypted)}');
    return utf8.decode(decrypted);
  }

  static SipInfo? getSipInfo() {
    String? sipEncrypted = PreferenceUtils.getString("key-sip");
    if (sipEncrypted == null) return null;
    String parseData = DecryptionUtil.DecryptAES(sipEncrypted);
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    String proxy = decodedData['pr'];
    String port = decodedData['wss'];
    String extension = decodedData['u'];
    String password = decodedData['p'];
    String domain = decodedData['d'];
    return SipInfo(
        proxy: proxy, domain: domain, port: port, extension: extension, password: password);
  }

  // static String deTest(String value) {
  //   final key = Key.fromUtf8('5fd60f8ef37c4f1c90f13d8fe849715f');
  //   final iv = IV.fromLength(16);
  //
  //   final encrypter = Encrypter(AES(key));
  //
  //   final encrypted = encrypter.encrypt(value, iv: iv);
  //   final decrypted = encrypter.decrypt(encrypted, iv: iv);
  //
  //   print(decrypted);
  //   print(encrypted.base64);
  //   return decrypted;
  // }

  // static Map<String, dynamic> decryptAndDecode() {
  //   String decrypted = decryptAES();

  //   Map<String, dynamic> decodedData = jsonDecode(decrypted);
  //   print(decodedData);
  //   return decodedData;
  // }
}
