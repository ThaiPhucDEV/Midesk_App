class Province {
  final String name;
  final int id;
  final List<District> district;
  @override
  String toString() {
    return 'Province{name: $name, id: $id, district: $district}';
  }

  const Province.empty({this.id = 0, this.name = '', this.district = const []});
  Province({this.name = '', this.id = 0, this.district = const []});
  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(name: json['name'], id: json['id'], district: (json['district'] as List).map((e) => District.fromJson(e)).toList());
  }
}

class District {
  final int id;
  final String name;
  @override
  String toString() {
    return 'District{name: $name, id: $id}';
  }

  District({this.id = 0, this.name = ''});
  const District.empty({this.id = 0, this.name = ''});
  factory District.fromJson(Map<String, dynamic> json) {
    return District(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
}
