import 'dart:convert';

class SeeMoreModel {
  String? subject;
  String? status;
  String? assignee;
  String? priority;
  String? type;
  SeeMoreModel({
    this.subject,
    this.status,
    this.assignee,
    this.priority,
    this.type,
  });

  SeeMoreModel copyWith({
    String? subject,
    String? status,
    String? assignee,
    String? priority,
    String? type,
  }) {
    return SeeMoreModel(
      subject: subject ?? this.subject,
      status: status ?? this.status,                                                
      assignee: assignee ?? this.assignee,
      priority: priority ?? this.priority,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'status': status,
      'assignee': assignee,
      'priority': priority,
      'type': type,
    };
  }

  factory SeeMoreModel.fromMap(Map<String, dynamic> map) {
    return SeeMoreModel(
      subject: map['subject'],
      status: map['status'],
      assignee: map['assignee'],
      priority: map['priority'],
      type: map['type'],
    );
  }

  String toJson() => json.encode(toMap());

  factory SeeMoreModel.fromJson(String source) =>
      SeeMoreModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'SeeMoreModel(subject: $subject, status: $status, assignee: $assignee, priority: $priority, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SeeMoreModel &&
        other.subject == subject &&
        other.status == status &&
        other.assignee == assignee &&
        other.priority == priority &&
        other.type == type;
  }

  @override
  int get hashCode {
    return subject.hashCode ^
        status.hashCode ^
        assignee.hashCode ^
        priority.hashCode ^
        type.hashCode;
  }
}
