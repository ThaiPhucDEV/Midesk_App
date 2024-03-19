class TicketOffline {
  String title = '';
  String assign = '';
  String priority = '';
  String private = '';
  String category = '';
  String tag = '';
  String label = '';
  String user_id = '';
  String content = '';
  List<String> file = [];
  String name, phone = '';

  TicketOffline({
    this.title = '',
    this.assign = '',
    this.priority = '',
    this.private = '',
    this.category = '',
    this.tag = '',
    this.file = const [],
    this.label = '',
    this.user_id = '',
    this.name = '',
    this.phone = '',
    this.content = '',
  });
  factory TicketOffline.fromJson(Map<String, dynamic> json) {
    return TicketOffline(
        title: json["title"] ?? "",
        assign: json['assign'] ?? "",
        priority: json['priority'] ?? "",
        private: json['private'] ?? "",
        category: json['category'] ?? "",
        name: json['name'] ?? "",
        phone: json['phone'] ?? "",
        tag: json['tag'] ?? "",
        label: json['label'] ?? "",
        user_id: json['user_id'] ?? "",
        file: (json['file'] as List).map((e) => e.toString()).toList(),
        content: json['content'] ?? "");
  }
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['title'] = title;
    data['assign'] = assign;
    data['priority'] = priority;
    data['private'] = private;
    data['category'] = category;
    data['tag'] = tag;
    data['file'] = file;
    data['name'] = name;
    data['phone'] = phone;
    data['label'] = label;
    data['user_id'] = user_id;
    data['content'] = content;
    return data;
  }
}
