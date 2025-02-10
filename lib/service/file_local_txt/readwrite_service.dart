import 'dart:io';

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
