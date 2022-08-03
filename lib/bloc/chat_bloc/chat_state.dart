part of 'chat_bloc.dart';


enum ChatStatus { initial, success, failure }

class ChatState extends Equatable {
   const ChatState({
    this.status = ChatStatus.initial,
    this.chats = const DataMessage(current_page: 1, data: []),
    this.hasReachedMax = false,
  });

  final ChatStatus status;
  final DataMessage chats;
  final bool hasReachedMax;

  ChatState copyWith({
    ChatStatus? status,
    DataMessage? chats,
    bool? hasReachedMax,
  }) {
    return ChatState(
      status: status ?? this.status,
      chats: chats ?? this.chats,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  String toString() {
    return '''ChatState { status: $status, hasReachedMax: $hasReachedMax, posts: ${chats} }''';
  }

  @override
  List<Object> get props => [status, chats, hasReachedMax];
}