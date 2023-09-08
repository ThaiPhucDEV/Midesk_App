import 'package:isar/isar.dart';

part 'isar_entities.g.dart';

@collection
class UserTest {
  Id isarId = Isar.autoIncrement;
  String? name;

  int? age;

  UserTest({
    required this.isarId,
    required this.name,
    required this.age,
  });
}
