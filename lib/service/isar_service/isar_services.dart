import 'package:isar/isar.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/home/ticket/ticket/tags.dart';
import 'package:path_provider/path_provider.dart';

import '../../model/home/ticket/ticket/tickets.dart';

class IsarServices {
  late Future<Isar> isar;
  IsarServices() {
    isar = openDB();
  }
  // // static final IsarServices isarServices = IsarServices._internal();

  // // IsarServices._internal();
  // // factory IsarServices() {
  // //   return isarServices;
  // // }
  Future<Isar> openDB() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      await Isar.open([TicketsSchema, ChatMessageSchema],
          // inspector: true,
          directory: dir.path);
    }
    return Future.value(Isar.getInstance());
  }

  Future getData(Object data) async {}
  Future getAllData(List<Object> data) async {}
  Future insertData(Object data) async {}
  Future insertMulData(List<Object> data) async {}
  Future deleteData(Object data) async {}
  Future deleteMulData() async {}
  Future updateData() async {}
}
