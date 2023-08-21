
import '../entities/isar_entities.dart';

abstract class LocalDbRepository {
  Future<List<UserTest>> loadTodos();
  Future<void> deleteTodo(String id);
  Future<void> addTodo({required String description});
  Future<void> toggleTodo(String id);
}