// @Collection()
import 'package:isar/isar.dart';
part 'tags.g.dart';

// @embedded
@collection
class Tags {
  // final Id id = Isar.autoIncrement;
  final Id idTag;
  final String name;
  final String color;

  const Tags.empty({this.idTag = -1, this.name = "", this.color = '#FF0000'});
  Tags({this.idTag = -1, this.name = "", this.color = '#FF0000'});

  factory Tags.fromJson(Map<String, dynamic> json) {
    return Tags(
        idTag: json['id'] ?? -1,
        name: json['name'] ?? "",
        color: json['color'] ?? "#FF0000");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.idTag;
    data['name'] = this.name;
    data['color'] = this.color;
    return data;
  }

  Tags copyWith({
    int? id,
    String? name,
    String? color,
  }) {
    return Tags(
      idTag: id ?? this.idTag,
      name: name ?? this.name,
      color: color ?? this.color,
    );
  }

  @override
  String toString() => 'Tags(idTag: $idTag, name: $name, color: $color)';
}

@embedded
class TagsContact {
  final int idTag;
  final String name;
  final String color;

  const TagsContact.empty(
      {this.idTag = -1, this.name = "", this.color = '#FF0000'});
  TagsContact({this.idTag = -1, this.name = "", this.color = '#FF0000'});

  factory TagsContact.fromJson(Map<String, dynamic> json) {
    return TagsContact(
        idTag: json['id'] ?? -1,
        name: json['name'] ?? "",
        color: json['color'] ?? "#FF0000");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.idTag;
    data['name'] = this.name;
    data['color'] = this.color;
    return data;
  }

  TagsContact copyWith({
    int? id,
    String? name,
    String? color,
  }) {
    return TagsContact(
      idTag: id ?? this.idTag,
      name: name ?? this.name,
      color: color ?? this.color,
    );
  }

  @override
  String toString() => 'TagsContact(idTag: $idTag, name: $name, color: $color)';
}
