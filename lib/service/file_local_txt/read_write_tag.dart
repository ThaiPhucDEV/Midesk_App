import 'dart:convert';

import 'package:midesk/service/file_local_txt/readwrite_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_io/io.dart';

import '../../model/home/ticket/ticket/tags.dart';

class TagService implements ReadWriteService<Tags> {
  //1//tạo biến instance->quyền private
  static final TagService tagService = TagService.internal();
  //2 //constructor quyền private
  TagService.internal();
  //3
  factory TagService() {
    //return biến instance ở trên, thay vì tạo mới khi call TagService
    //chỉ có một thể hiện (instance) duy nhất và trong đó
    //cung cấp một cổng giao tiếp chung nhất để truy cập vào lớp đó.
    return tagService;
  } //constructor quyền private

  @override
  Future<File> get _localFile async {
    final path = await _localPath;
    print(path);
    return File('$path/tags.txt');
  }

  @override
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    print(directory.path);
    return directory.path;
  }

  @override
  Future<List<Tags>> readFile() async {
    try {
      final File file = await _localFile;

      final content = await file.readAsString();

      final json = jsonDecode(content) as List;
      return json.map((e) => Tags.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<File> writeFile(List<Tags> data) async {
    final file = await _localFile;

    var jsonNew = jsonEncode(data.map((e) => e.toJson()).toList());
    // Write the file
    return file.writeAsString(jsonNew);
  }

  Future<int> deleteFile() async {
    try {
      final file = await _localFile;
      await file.delete();
    } catch (e) {
      return 0;
    }
    return 0;
  }
}
