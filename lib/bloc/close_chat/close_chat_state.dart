part of 'close_chat_cubit.dart';

enum StatusClose { init, loading, success, failure }

class CloseChatState {
  StatusClose stateStatus;
  String subject;
  String request;
  String assign;
  String priority;
  String category;
  String status;
  String tag;

  CloseChatState({
    this.subject = '',
    this.stateStatus = StatusClose.init,
    this.request = '',
    this.assign = '',
    this.priority = '',
    this.category = '',
    this.status = '',
    this.tag = '',
  });

  @override
  String toString() {
    return 'CloseChatState(subject: $subject, request: $request, assign: $assign, priority: $priority, category: $category, status: $status, tag: $tag)';
  }

  CloseChatState copyWith({
    String? subject,
    String? request,
    String? assign,
    String? priority,
    StatusClose? stateStatus,
    String? category,
    String? status,
    String? tag,
  }) {
    return CloseChatState(
      subject: subject ?? this.subject,
      request: request ?? this.request,
      stateStatus: stateStatus ?? this.stateStatus,
      assign: assign ?? this.assign,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      status: status ?? this.status,
      tag: tag ?? this.tag,
    );
  }
}
