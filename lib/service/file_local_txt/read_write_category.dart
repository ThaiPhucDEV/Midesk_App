import 'dart:convert';
import 'package:midesk/service/file_local_txt/readwrite_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_io/io.dart';
import '../../model/home/ticket/ticket/category.dart';

class CategorySerivce implements ReadWriteService<NestedCategoryItem> {
  static final CategorySerivce instance = CategorySerivce.internal();
  factory CategorySerivce() {
    return instance;
  }
  CategorySerivce.internal();

  @override
  Future<File> get _localFile async {
    final path = await _localPath;
    print(path);
    return File('$path/category.txt');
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

  @override
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    print(directory.path);
    return directory.path;
  }

  @override
  Future<List<NestedCategoryItem>> readFile() async {
    try {
      final File file = await _localFile;

      final content = await file.readAsString();

      final json = jsonDecode(content) as List;
      return json.map((e) => NestedCategoryItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<File> writeFile(List<NestedCategoryItem> data) async {
    final file = await _localFile;

    var jsonNew = jsonEncode(data.map((e) => e.toJson()).toList());
    // Write the file
    return file.writeAsString(jsonNew);
  }
}
