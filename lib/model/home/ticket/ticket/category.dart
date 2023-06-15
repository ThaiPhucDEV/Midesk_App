import 'package:isar/isar.dart';

part 'category.g.dart';

@embedded
class NestedCategoryItem {
  final int id;
  final String name;

  final List<NestedCategoryItem> children;

  const NestedCategoryItem(
      {this.id = -1, this.name = '', this.children = const []});

  factory NestedCategoryItem.fromJson(Map<dynamic, dynamic> json) {
    return NestedCategoryItem(
        id: json['id'],
        name: json['name'],
        children: (json['childs'] == null)
            ? []
            : (json['childs'] as List<dynamic>)
                .map((e) => NestedCategoryItem.fromJson(e))
                .toList());
  }
}

@collection
class CategoryCollection {
  Id id = Isar.autoIncrement;
  final int idCate;
  final String name;
  final List<NestedCategoryItem> child;

  CategoryCollection({this.idCate = -1, this.name = '', this.child = const []});

  factory CategoryCollection.fromSth(CategoryCollection item) {
    return CategoryCollection(
      child: item.child,
      idCate: item.idCate,
      name: item.name,
    );
  }

  static List<CategoryCollection> fromCategories(
      List<CategoryCollection> items) {
    return items.map((e) => CategoryCollection.fromSth(e)).toList();
  }
}
