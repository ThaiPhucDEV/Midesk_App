import 'dart:convert';

import 'package:path_provider/path_provider.dart';
import 'package:universal_io/io.dart';

import '../../model/home/ticket/ticket/category.dart';

class ReadWriteService {
  static final ReadWriteService _instance = ReadWriteService._internal();

  ReadWriteService._internal();

  factory ReadWriteService() {
    return _instance;
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    print(directory.path);
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    print(path);
    return File('$path/category.txt');
  }

  Future<File> writeCategory(List<NestedCategoryItem> data) async {
    final file = await _localFile;

    var jsonNew = jsonEncode(data.map((e) => e.toJson()).toList());
    // Write the file
    return file.writeAsString(jsonNew);
  }

  Future<List<NestedCategoryItem>> readCategory() async {
    try {
      final File file = await _localFile;

      final xcontents = await file.readAsString();

      final json = jsonDecode(xcontents) as List;
      return json.map((e) => NestedCategoryItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }
}
