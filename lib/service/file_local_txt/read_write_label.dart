import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../utils/components/widgets/nested_menu_dialog.dart';
import 'readwrite_service.dart';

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
      print('jsonFile $json');
      return json.map((e) => NestedMenuItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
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
  Future<File> writeFile(List<NestedMenuItem> data) async {
    final file = await _localFile;
    var jsonNew = jsonEncode(data.map((e) => e.toMap()).toList());
    // Write the file
    return file.writeAsString(jsonNew);
  }
}
