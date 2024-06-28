class Template {
  int id;
  int groupid;
  String title;
  String content;
  String public;
  int createby;
  int datecreate;
  int dateupdate;
  String type;
  String keyWord;
  String type2;
  String type2Id;
  List<String> images;

  Template({
    required this.id,
    required this.groupid,
    required this.title,
    required this.content,
    required this.public,
    required this.createby,
    required this.datecreate,
    required this.dateupdate,
    required this.type,
    required this.keyWord,
    required this.type2,
    required this.type2Id,
    required this.images,
  });

  factory Template.fromJson(Map<String, dynamic> json) {
    String payload = "https://i.pinimg.com/474x/06/12/23/0612238c2c3f67edec6b07f87a26e258.jpg";
    return Template(
        id: json["id"],
        groupid: json["groupid"],
        title: json["title"],
        content: json["content"],
        public: json["public"],
        createby: json["createby"],
        datecreate: json["datecreate"],
        dateupdate: json["dateupdate"],
        type: json["type"],
        keyWord: json["key_word"],
        type2: json["type2"],
        type2Id: json["type2_id"],
        images: json["images"] != null ? (json["images"] as List).map((e) => payload.toString()).toList() : []);
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "groupid": groupid,
        "title": title,
        "content": content,
        "public": public,
        "createby": createby,
        "datecreate": datecreate,
        "dateupdate": dateupdate,
        "type": type,
        "key_word": keyWord,
        "type2": type2,
        "type2_id": type2Id,
        "images": List<dynamic>.from(images.map((x) => x)),
      };

  @override
  String toString() {
    return 'Template{id: $id, groupid: $groupid, title: $title, content: $content, public: $public, createby: $createby, datecreate: $datecreate, dateupdate: $dateupdate, type: $type, keyWord: $keyWord, type2: $type2, type2Id: $type2Id, images: $images}';
  }
}
