import '../../screen/chat/chat_screen.dart';

/// data : {"tags":[{"id":388,"name":"MiCXM","color":"#1629a4"},{"id":109,"name":"Midesk","color":"#ca146f"},{"id":1140,"name":"Sản phẩm công nghệ","color":"#2d6034"},{"id":1141,"name":"Support","color":"#b3d7d7"},{"id":703,"name":"Tư vấn bán hàng","color":"#15ddea"},{"id":1136,"name":"Tư vấn đổi trả","color":"#9b740a"}],"fanpages":[{"id":456,"name_page":"The Sun Also Rises","id_page":"101134809302159"}],"users":[{"id":1017,"fullname":"Admin Thùy"},{"id":1048,"fullname":"Agent Đạt"},{"id":106,"fullname":"Anh Tuấn"},{"id":631,"fullname":"Bích Ngoc"},{"id":29,"fullname":"Dân  DEV"},{"id":1042,"fullname":"Dat Van super"},{"id":1050,"fullname":"Dev Agent Dan"},{"id":1030,"fullname":"Đặng Kỳ  Nam"},{"id":1038,"fullname":"Đạt Admin"},{"id":1047,"fullname":"Đỗ Ngọc Hoàng  Hân"},{"id":1052,"fullname":"Giang Trường BA"},{"id":1046,"fullname":"Hang admin"},{"id":1015,"fullname":"Hiếu Supervisor"},{"id":1026,"fullname":"Khổng Quốc Toàn"},{"id":26,"fullname":"Kỳ Trân Dev"},{"id":1019,"fullname":"Ngô Thủy Tiên"},{"id":1016,"fullname":"Nguyễn Hằng"},{"id":625,"fullname":"Nguyễn Hiên"},{"id":1051,"fullname":"PosApp Test"},{"id":1040,"fullname":"Sup Dat"},{"id":13,"fullname":"Tiến Cọ"},{"id":805,"fullname":"Trinh  agent"},{"id":628,"fullname":"TT Trinh"}]}

class ParamsChat {
  ParamsChat({
    DynamicFilterChat? data,
  }) {
    _data = data;
  }

  ParamsChat.fromJson(dynamic json) {
    _data = json['data'] != null ? DynamicFilterChat.fromJson(json['data']) : null;
  }
  DynamicFilterChat? _data;
  ParamsChat copyWith({
    DynamicFilterChat? data,
  }) =>
      ParamsChat(
        data: data ?? _data,
      );
  DynamicFilterChat? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    return map;
  }
}

/// tags : [{"id":388,"name":"MiCXM","color":"#1629a4"},{"id":109,"name":"Midesk","color":"#ca146f"},{"id":1140,"name":"Sản phẩm công nghệ","color":"#2d6034"},{"id":1141,"name":"Support","color":"#b3d7d7"},{"id":703,"name":"Tư vấn bán hàng","color":"#15ddea"},{"id":1136,"name":"Tư vấn đổi trả","color":"#9b740a"}]
/// fanpages : [{"id":456,"name_page":"The Sun Also Rises","id_page":"101134809302159"}]
/// users : [{"id":1017,"fullname":"Admin Thùy"},{"id":1048,"fullname":"Agent Đạt"},{"id":106,"fullname":"Anh Tuấn"},{"id":631,"fullname":"Bích Ngoc"},{"id":29,"fullname":"Dân  DEV"},{"id":1042,"fullname":"Dat Van super"},{"id":1050,"fullname":"Dev Agent Dan"},{"id":1030,"fullname":"Đặng Kỳ  Nam"},{"id":1038,"fullname":"Đạt Admin"},{"id":1047,"fullname":"Đỗ Ngọc Hoàng  Hân"},{"id":1052,"fullname":"Giang Trường BA"},{"id":1046,"fullname":"Hang admin"},{"id":1015,"fullname":"Hiếu Supervisor"},{"id":1026,"fullname":"Khổng Quốc Toàn"},{"id":26,"fullname":"Kỳ Trân Dev"},{"id":1019,"fullname":"Ngô Thủy Tiên"},{"id":1016,"fullname":"Nguyễn Hằng"},{"id":625,"fullname":"Nguyễn Hiên"},{"id":1051,"fullname":"PosApp Test"},{"id":1040,"fullname":"Sup Dat"},{"id":13,"fullname":"Tiến Cọ"},{"id":805,"fullname":"Trinh  agent"},{"id":628,"fullname":"TT Trinh"}]

class DynamicFilterChat {
  DynamicFilterChat({
    List<Tags>? tags,
    List<Fanpages>? fanpages,
    List<AgentChat>? users,
  }) {
    tags = tags;
    fanpages = fanpages;
    users = users;
  }
  List<Tags>? tags;
  List<Fanpages>? fanpages;
  List<AgentChat>? users;

  @override
  String toString() {
    return 'DynamicFilterChat{tags: $tags, fanpages: $fanpages, users: $users}';
  }

  DynamicFilterChat.empty({this.tags = const [], this.fanpages = const [], this.users = const []});

  DynamicFilterChat.fromJson(dynamic json) {
    if (json['tags'] != null) {
      tags = [];
      json['tags'].forEach((v) {
        tags?.add(Tags.fromJson(v));
      });
    }
    if (json['fanpages'] != null) {
      fanpages = [];
      json['fanpages'].forEach((v) {
        fanpages?.add(Fanpages.fromJson(v));
      });
    }
    if (json['users'] != null) {
      users = [];
      json['users'].forEach((v) {
        users?.add(AgentChat.fromJson(v));
      });
    }
  }
  DynamicFilterChat copyWith({
    List<Tags>? tags,
    List<Fanpages>? fanpages,
    List<AgentChat>? users,
  }) =>
      DynamicFilterChat(
        tags: tags ?? tags,
        fanpages: fanpages ?? fanpages,
        users: users ?? users,
      );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (tags != null) {
      map['tags'] = tags?.map((v) => v.toJson()).toList();
    }
    if (fanpages != null) {
      map['fanpages'] = fanpages?.map((v) => v.toJson()).toList();
    }
    if (users != null) {
      map['users'] = users?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

/// id : 1017
/// fullname : "Admin Thùy"

class AgentChat {
  AgentChat({
    int? id,
    String? fullname,
  }) {
    id = -1;
    fullname = '';
  }
  // AgentChat({this.id=-1,this.fullname=''})
  static ItemFilter convertToItemFilter(AgentChat item) {
    return ItemFilter(id: "${item.id}", title: "${item.fullname}");
  }

  AgentChat.fromJson(dynamic json) {
    id = json['id'];
    fullname = json['fullname'];
  }
  int? id;
  String? fullname;
  AgentChat copyWith({
    int? id,
    String? fullname,
  }) =>
      AgentChat(
        id: id ?? id,
        fullname: fullname ?? fullname,
      );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['fullname'] = fullname;
    return map;
  }
}

/// id : 456
/// name_page : "The Sun Also Rises"
/// id_page : "101134809302159"

class Fanpages {
  Fanpages({
    int? id,
    String? namePage,
    String? idPage,
  }) {
    _id = id;
    _namePage = namePage;
    _idPage = idPage;
  }

  static ItemFilter convertToItemFilter(Fanpages item) {
    return ItemFilter(id: "${item.idPage}", title: "${item.namePage}");
  }

  Fanpages.fromJson(dynamic json) {
    _id = json['id'];
    _namePage = json['name_page'];
    _idPage = json['id_page'];
  }
  int? _id;
  String? _namePage;
  String? _idPage;
  Fanpages copyWith({
    int? id,
    String? namePage,
    String? idPage,
  }) =>
      Fanpages(
        id: id ?? _id,
        namePage: namePage ?? _namePage,
        idPage: idPage ?? _idPage,
      );
  int? get id => _id;
  String? get namePage => _namePage;
  String? get idPage => _idPage;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['name_page'] = _namePage;
    map['id_page'] = _idPage;
    return map;
  }
}

/// id : 388
/// name : "MiCXM"
/// color : "#1629a4"

class Tags {
  Tags({
    int? id,
    String? name,
    String? color,
  }) {
    _id = id;
    _name = name;
    _color = color;
  }

  static ItemFilter convertToItemFilter(Tags item) {
    return ItemFilter(id: "${item.id}", title: "${item.name}", color: item.color);
  }

  Tags.fromJson(dynamic json) {
    _id = json['id'];
    _name = json['name'];
    _color = json['color'];
  }
  int? _id;

  @override
  String toString() {
    return 'Tags{_id: $_id, _name: $_name, _color: $_color}';
  }

  String? _name;
  String? _color;
  Tags copyWith({
    int? id,
    String? name,
    String? color,
  }) =>
      Tags(
        id: id ?? _id,
        name: name ?? _name,
        color: color ?? _color,
      );
  int? get id => _id;
  String? get name => _name;
  String? get color => _color;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['name'] = _name;
    map['color'] = _color;
    return map;
  }
}

class ParentFilter {
  String subject;
  List<ItemFilter> itemFilter;

  @override
  String toString() {
    return 'ParentFilter{subject: $subject, itemFilter: $itemFilter}';
  }

  ParentFilter({this.subject = '', this.itemFilter = const []});
}

class ItemFilter {
  String title;
  String? color;
  String id;
  bool checked;
  String? query;
  @override
  String toString() {
    return 'ItemFilter{title: $title, color: $color, id: $id, checked: $checked, sendQuery: $query}';
  }

  ItemFilter({this.query, this.id = '', this.color = '', this.title = '', this.checked = false});
}
