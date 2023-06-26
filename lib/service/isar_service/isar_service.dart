// import 'package:isar/isar.dart';
// import 'package:midesk/model/home/ticket/ticket/tags.dart';
// import 'package:path_provider/path_provider.dart';

// import '../../model/home/ticket/ticket/category.dart';

// class IsarService {
//   late final Isar isar;

//   //singleton
//   static final IsarService _instance = IsarService._internal();

//   IsarService._internal();

//   factory IsarService() {
//     return _instance;
//   }

//   Future<void> openDB() async {
//     final dir = await getApplicationDocumentsDirectory();
//     this.isar = await Isar.open(
//       [TagsSchema],
//       inspector: true,
//       directory: dir.path,
//     );
//     // return Future.value(Isar.getInstance());
//   }

//   Future<List<Tags>> getAllTag() async {
//     var data = isar.collection<Tags>();
//     return await data.where().findAll();
//   }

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
