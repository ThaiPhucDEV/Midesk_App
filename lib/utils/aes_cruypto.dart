import 'dart:convert';
import 'dart:developer';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:encrypt/encrypt.dart';
import 'package:midesk/model/call/sip_info.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

class DecryptionUtil {
  static String? DecryptAES(String data) {
    try {
      if (data.isEmpty) return '';
      String key = dotenv.get('SECRET_DECRYPT_AES', fallback: '');
      final dataBytes = base64.decode(data);
      final iv = dataBytes.sublist(0, 16);
      final encrypted = dataBytes.sublist(16);

      final decrypter = Encrypter(AES(encrypt.Key.fromUtf8(key), mode: AESMode.cbc));
      final decrypted = decrypter.decryptBytes(
        Encrypted(encrypted),
        iv: IV(iv),
      );
      var dd = utf8.decode(decrypted);
      log('dd1 $dd');
      return dd;
    } catch (e) {
      return null;
    }
  }

  static SipInfo? getSipInfo() {
    String? sipEncrypted = PreferenceUtils.getString("key-sip");
    if (sipEncrypted == null) return null;
    String? parseData = DecryptionUtil.DecryptAES(sipEncrypted);
    if (parseData == null) return null;
    Map<String, dynamic> decodedData = jsonDecode(parseData);
    log('decoded key-ship $decodedData');
    String proxy = decodedData['pr'];
    String port = decodedData['wss'];
    String extension = decodedData['u'];
    String password = decodedData['p'];
    String domain = decodedData['d'];
    return SipInfo(proxy: proxy, domain: domain, port: port, extension: extension, password: password);
  }
}
