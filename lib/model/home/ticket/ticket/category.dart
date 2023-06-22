// part 'category.g.dart';

// @embedded
class NestedCategoryItem {
  int id;
  String name;
  List<NestedCategoryItem> children;

  NestedCategoryItem({this.id = -1, this.name = '', this.children = const []});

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
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'childs': children.map((x) => x.toJson()).toList(),
    };
  }

  @override
  String toString() =>
      'NestedCategoryItem(id: $id, name: $name, children: $children)';
}

// // @collection
// class CategoryCollection {
//   // Id id = Isar.autoIncrement;

//   // var category=IsarLinks<NestedCategoryItem>();
//   NestedCategoryItem category;
//   CategoryCollection(this.category);

//   factory CategoryCollection.fromSth(NestedCategoryItem item) {
//     return CategoryCollection(item);
//   }

//   static List<CategoryCollection> fromCategories(
//       List<NestedCategoryItem> items) {
//     return items.map((e) => CategoryCollection.fromSth(e)).toList();
//   }
// }
