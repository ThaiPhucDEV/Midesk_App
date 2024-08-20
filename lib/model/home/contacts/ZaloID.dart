class ZaloId {
  ZaloId({this.page = '', this.avatar = '', this.zaloOa = '', this.prefix = ''});

  ZaloId.fromJson(dynamic json) {
    page = json['page'];
    avatar = json['avatar'];
    zaloOa = json['zalo_oa'];
    prefix = json['prefix'];
  }
  String? page;
  String? avatar;
  String? zaloOa;
  String? prefix;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['page'] = page;
    map['avatar'] = avatar;
    map['zalo_oa'] = zaloOa;
    map['prefix'] = prefix;
    return map;
  }
}
