import 'package:equatable/equatable.dart';

class Priority {
  final int id;
  final String name;
  final String nameEn;
  final String color;
  final int sort;

  const Priority.empty({this.id = -1, this.name = '', this.nameEn = '', this.color = '', this.sort = -1});
  Priority({this.id = -1, this.name = '', this.nameEn = '', this.color = '', this.sort = -1});

  factory Priority.fromJson(Map<String, dynamic> json) {
    return Priority(
        id: json['id'] ?? -1, name: json['name'] ?? "", nameEn: json['name_en'] ?? "", color: json['color'] ?? "", sort: json['sort'] ?? -1);
  }
}

class ParentMacro {
  final String title;
  final Macros macros;

  @override
  String toString() {
    return 'ParentMacro{title: $title} \n';
  }

  ParentMacro({this.title = '', this.macros = const Macros.empty()});
  factory ParentMacro.fromJson(Map<String, dynamic> json) {
    return ParentMacro(title: json['title'], macros: Macros.fromJson(json['data']));
  }
}

class Macros extends Equatable {
  final String title;
  final Priority priority;
  final Category category;
  final String answer;
  final Assignee assignee;
  final ActionMacro action;
  final String status;
  final int public;
  Macros(
      {this.title = '',
      this.priority = const Priority.empty(),
      this.category = const Category.empty(),
      this.answer = '',
      this.status = '',
      this.public = -1,
      this.assignee = const Assignee.empty(),
      // this.tag = const Tag.empty(),
      this.action = const ActionMacro.empty()});

  const Macros.empty(
      {this.title = '',
      this.priority = const Priority.empty(),
      this.category = const Category.empty(),
      this.status = '',
      this.answer = '',
      this.public = -1,
      this.assignee = const Assignee.empty(),
      this.action = const ActionMacro.empty()});
  factory Macros.fromJson(Map<String, dynamic> json) {
    return Macros(
      title: json['title'] ?? "",
      public: json['public'] ?? -1,
      status: json['status'] ?? "",
      priority: json['priority'] != null ? Priority.fromJson(json['priority']) : const Priority.empty(),
      category: json['category'] is List ? const Category.empty() : Category.fromJson(json['category']),
      answer: json['answer'] ?? "",
      assignee: json['agent'] is! List ? Assignee.fromJson(json['agent']) : Assignee.empty(),
      action: (json['action'] is List || json['action'] == null) ? const ActionMacro.empty() : ActionMacro.fromJson(json['action']),
    );
  }

  Macros copyWith({
    String? title,
    int? public,
    Priority? priority,
    Category? category,
    String? answer,
    String? status,
    Assignee? assignee,
    ActionMacro? action,
  }) {
    return Macros(
      title: title ?? this.title,
      public: public ?? this.public,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      // category: category ?? this.category,
      answer: answer ?? this.answer,
      assignee: assignee ?? this.assignee,
      action: action ?? this.action,
    );
  }

  @override
  String toString() {
    return 'Datas(title: $title,public: $public status:$status priority: $priority, category :$category, answer: $answer, assignee: $assignee,   action: $action)';
  }

  @override
  // TODO: implement props
  List<Object?> get props => [title, public, priority, category, answer, status, assignee, action];
}

class Category {
  final String id;
  final List<String> titleCate;

  Category({this.id = '', this.titleCate = const []});
  const Category.empty({this.id = '', this.titleCate = const []});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(id: json['id'] ?? "", titleCate: List<String>.from(json['name'] ?? []));
  }

  @override
  String toString() => 'Category(id: $id, titlecate: $titleCate)';
}

class Agent {
  final int id;
  final String nameAgent;

  const Agent.empty({this.id = -1, this.nameAgent = ''});
  Agent({this.id = -1, this.nameAgent = ''});

  @override
  String toString() {
    return 'Agent{id: $id, nameAgent: $nameAgent}';
  }

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(id: json['id'] ?? -1, nameAgent: json['fullname'] ?? "");
  }
}

class Assignee {
  final Agent agent;

  @override
  String toString() {
    return 'Assignee{agent: $agent}';
  }

  const Assignee.empty({this.agent = const Agent.empty()});

  Assignee({this.agent = const Agent.empty()});

  factory Assignee.fromJson(Map<String, dynamic> json) {
    return Assignee(agent: json['assign_agent'] != null ? Agent.fromJson(json['assign_agent']) : const Agent.empty());
  }
}

// class Tag {
//   final dynamic id;
//   final String color;
//   final String name;

//   Tag({this.id = 0, this.color = '', this.name = ''});
//   const Tag.empty({this.id = 0, this.color = '', this.name = ''});

//   factory Tag.fromJson(Map<String, dynamic> json) {
//     return Tag(
//       id: json['id'] ?? 0,
//       color: json['color'] ?? "",
//       name: json['name'] ?? "",
//     );
//   }
// }

class ActionMacro {
  final String type;
  final String value;

  ActionMacro({this.type = '', this.value = ''});
  const ActionMacro.empty({this.type = '', this.value = ''});

  factory ActionMacro.fromJson(Map<String, dynamic> json) {
    return ActionMacro(type: json['type'] ?? "", value: json['title'] ?? "");
  }

  ActionMacro copyWith({
    String? type,
    String? value,
  }) {
    return ActionMacro(
      type: type ?? this.type,
      value: value ?? this.value,
    );
  }

  @override
  String toString() => 'Action(type: $type, value: $value)';
}
