class Channels {
  List<DataChannel>? data;

  Channels({this.data});

  @override
  String toString() {
    return 'Channels{data: $data}';
  }

  Channels.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <DataChannel>[];
      data = (json['data'] as List).map((e) => DataChannel.fromJson(e)).toList();
      // .forEach((v) {
      //   data!.add(new Data.fromJson(v));
      // });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DataChannel {
  int? id;
  int? groupid;
  String? name;
  String? title;
  int? sort;

  @override
  String toString() {
    return 'Data{id: $id, groupid: $groupid, name: $name, title: $title, sort: $sort}';
  }

  get names => this.name;
  DataChannel({this.id = -1, this.groupid = -1, this.name = '', this.title = '', this.sort = -1});

  factory DataChannel.fromJson(Map<String, dynamic> json) {
    return DataChannel(id: json['id'], groupid: json['groupid'], name: json['name'], title: json['title'], sort: json['sort']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['groupid'] = this.groupid;
    data['name'] = this.name;
    data['title'] = this.title;
    data['sort'] = this.sort;
    return data;
  }
}
