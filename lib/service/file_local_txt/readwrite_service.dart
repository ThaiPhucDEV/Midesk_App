import 'dart:convert';

import 'package:path_provider/path_provider.dart';
import 'package:universal_io/io.dart';

import 'package:midesk/libs/widgets/nested_menu_dialog.dart';

import '../../model/home/ticket/ticket/category.dart';
import '../../model/home/ticket/ticket/tags.dart';

abstract class ReadWriteService<T> {
  Future<String> get _localPath;
  Future<File> get _localFile;

  Future<File> writeFile(List<T> data) async {
    throw UnimplementedError();
  }

  Future<List<T>> readFile() async {
    throw UnimplementedError();
  }
}

class TagService implements ReadWriteService<Tags> {
  static final TagService instance =
      TagService.internal(); //tạo biến instance->quyền private

  factory TagService() {
    //return biến instance ở trên, thay vì tạo mới khi call TagService
    //chỉ có một thể hiện (instance) duy nhất và trong đó
    //cung cấp một cổng giao tiếp chung nhất để truy cập vào lớp đó.
    return instance;
  }
  TagService.internal(); //constructor quyền private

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
}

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

class LabelSerivce implements ReadWriteService<NestedMenuItem> {
  static final LabelSerivce instance = LabelSerivce.internal();
  factory LabelSerivce() {
    return instance;
  }
  LabelSerivce.internal();

  @override
  Future<File> get _localFile async {
    final path = await _localPath;
    print(path);
    return File('$path/label.txt');
  }

  @override
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    print(directory.path);
    return directory.path;
  }

  @override
  Future<List<NestedMenuItem>> readFile() async {
    try {
      final File file = await _localFile;

      final content = await file.readAsString();
      final json = jsonDecode(content) as List;
      return json.map((e) => NestedMenuItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<File> writeFile(List<NestedMenuItem> data) async {
    final file = await _localFile;
    var jsonNew = jsonEncode(data.map((e) => e.toMap()).toList());
    // Write the file
    return file.writeAsString(jsonNew);
  }
}
