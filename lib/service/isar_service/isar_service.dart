import 'package:isar/isar.dart';
import 'package:midesk/model/home/ticket/ticket/tickets.dart';
import 'package:midesk/model/user/User.dart';
// import 'package:midesk/model/home/ticket/ticket/tags.dart';
import 'package:path_provider/path_provider.dart';

import 'isar_services.dart';

// import '../../model/home/ticket/ticket/category.dart';

class IsarService extends IsarServices {
  // late Future<Isar> db;
  // IsarService() {
  //   db = openDB();
  // }
  // late final Isar isar;

  //singleton
  static final IsarService _isarService = IsarService._internal();

  IsarService._internal();

  factory IsarService() {
    return _isarService;
  }

  Future<Isar> openDB() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      await Isar.open([TicketsSchema],
          // inspector: true,
          directory: dir.path);
    }
    return Future.value(Isar.getInstance());
  }

  // Future<List<Tickets>> saveTickets(List<Tickets> tickets) async {
  //   final isar = await db;
  //   isar.tickets
  //   return;
  // }
  Future getAllTickets() async {
    final isar = await openDB();
    var data = isar.tickets;
    return await data.where().sortByTicketIdDesc().findAll();
  }

  Future saveAllTickets(List<Tickets> data) async {
    final isar = await openDB();
    isar.writeTxn(() async {
      await isar.tickets.putAll(data);
    });
  }
}

//   Future<void> saveTagToLocal(List<Tags> datas) async {
//     //check tags isNotempty?
//     // if (isar.tags.count() == 0) {
//     print('SAVE DATA tag $datas');
//     if ((await isar.tags.count()) == 0) {
//       isar.writeTxn(() async {
//         await isar.tags.putAll(datas);
//       });
//     }
//   }

//   Future<bool> isExistsTag() async {
//     return ((await isar.tags.count()) == 0) ? true : false;
//   }

//   // Future<void> saveCategoryToLocal(List<NestedCategoryItem> datas) async {
//   //   // var collection = CategoryCollection.fromCategories(datas);
//   //   var newData = datas.map((e) => CategoryCollection.fromSth(e)).toList();
//   //   // final count = await isar.categoryCollections.count();
//   //   // if (count == 0) {
//   //   isar.writeTxn(() async {
//   //     // await isar.categoryCollections.putAll(newData);
//   //   });
//   //   // }
//   //   print('VALUE COUNT $datas' + "DATA COLLECTION $collection");
//   // }

//   // Future<List<NestedCategoryItem>> getAllCategory() async {
//   //   var data = isar.collection<NestedCategoryItem>();
//   //   return await data.where().findAll();
//   // }
// }
