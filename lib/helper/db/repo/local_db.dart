import 'package:isar/isar.dart';
import 'package:midesk/helper/db/entities/isar_entities.dart';
import 'package:midesk/helper/db/repo/localDb.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class LocalDbRepositoryIsarImpl extends LocalDbRepository {
  late Future<Isar> db;

  LocalDbRepositoryIsarImpl() {
    db = openDB();
  }

  Future<Isar> openDB() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      final isar = await Isar.open([UserTestSchema], directory: dir.path);
      return isar;
    }
    return Future.value(Isar.getInstance());
  }

  @override
  Future<void> addTodo({required String description}) async {
    final Isar isar = await db;
    const uuid = Uuid();
    await isar.writeTxn(() async {
      final newTodo = UserTest(isarId: uuid.v4().length, name: description, age: 0);
      await isar.userTests.put(newTodo);
    });
  }

  @override
  Future<void> deleteTodo(String id) async {
    final Isar isar = await db;
    final UserTest? todo = await isar.userTests.filter().isarIdEqualTo(id as Id).findFirst();
    if (todo != null) {
      await isar.writeTxn(() async {
        await isar.userTests.delete(todo.isarId);
      });
    }
  }

  @override
  Future<void> toggleTodo(String id) async {
    final Isar isar = await db;
    await isar.writeTxn(() async {
      final UserTest? todo = await isar.userTests.filter().isarIdEqualTo(id as Id).findFirst();

      if (todo != null) {
        todo.name = todo.name;
        await isar.userTests.put(todo);
      }
    });
  }

  @override
  Future<List<UserTest>> loadTodos() async {
    final Isar isar = await db;
    final todos = await isar.userTests.where(sort: Sort.desc).anyIsarId().findAll();
    return todos;
  }
}