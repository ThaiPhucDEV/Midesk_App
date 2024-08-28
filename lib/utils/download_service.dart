import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../bloc/sip/cubit.dart';
import '../screen/home_screen/bottomNav/ticket/export/export_new_ticket.dart';

class DownLoadService {
  static Future downloadFile(String url, String name) async {
    SipCubit.instance.isBlockLife = true;
    final appStorage = await getApplicationDocumentsDirectory();
    final file = File('${appStorage.path}/$name');

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    // final thirtyDaysAgo = now;
    final List<FileSystemEntity> fileEntities = appStorage.listSync();
    try {
      //check datetime modified > 30 days will delete
      var syncPath = file.path;
      bool existsFile = await File(syncPath).exists();
      log('Check exists file $existsFile');

      File(syncPath).stat().then((value) => log('information file :: $value'));
      if (existsFile) {
        //check list file if greater than 7 days then delete
        for (var entity in fileEntities) {
          if (entity is File && isImageFile(entity.path)) {
            final stat = await entity.stat();
            final creationDate = stat.changed;
            if (creationDate.isBefore(thirtyDaysAgo)) {
              await entity.delete();
            }
          }
        }
      }
      await handleDown(url, file);
      // OpenFile.open(file.path);
      print('path URL img----> ${appStorage.path}');
      return file;
    } catch (e) {
      print('downfile $e');
      return null;
    }
  }

  static Future<void> handleDown(String url, File file) async {
    final response = await Dio()
        .get(url, options: Options(responseType: ResponseType.bytes, followRedirects: false, receiveTimeout: const Duration(milliseconds: 0)));
    final raf = file.openSync(mode: FileMode.write);
    raf.writeFromSync(response.data);
    await raf.close();
  }

  static bool isImageFile(String path) {
    final imageExtensions = ['.jpg', '.jpeg', '.png', '.pdf', '.doc', '.docx', 'xlsx', 'pptx', 'ppt']; //docx', 'pdf', 'xlsx', 'pptx', 'ppt'
    return imageExtensions.any((extension) => path.toLowerCase().endsWith(extension));
  }
}
