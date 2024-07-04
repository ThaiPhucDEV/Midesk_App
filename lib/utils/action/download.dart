import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class DownLoadService {
  static Future downloadFile(String url, String name) async {
    final appStorage = await getApplicationDocumentsDirectory();
    final file = File('${appStorage.path}/$name');
    try {
      var syncPath = file.path; // for a file// await File(syncPath).exists();
      bool existsFile = File(syncPath).existsSync();

      print("Check exists file ${File(syncPath).existsSync()}");
      if (!existsFile) {
        final response = await Dio().get(url,
            options: Options(
                responseType: ResponseType.bytes, followRedirects: false, receiveTimeout: const Duration(milliseconds: 0)));
        final raf = file.openSync(mode: FileMode.write);
        raf.writeFromSync(response.data);
        await raf.close();
      }
      // OpenFile.open(file.path);
      print('path URL img----> ${appStorage.path}');
      return file;
    } catch (e) {
      print('downfile $e');
      return null;
    }
  }
}
