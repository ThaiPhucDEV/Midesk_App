import 'package:midesk/model/chat/ChatMessage.dart';

abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoaded extends ChatState {
  final List<ChatMessage> chats;
  ChatLoaded(this.chats);
}

class ChatLoading extends ChatState {
  final List<ChatMessage> oldChat;
  final bool isFirstFetch;

  ChatLoading(this.oldChat, {this.isFirstFetch = false});
}

class ChatFailure extends ChatState {
 final List<ChatMessage> chats;
  ChatFailure(this.chats);
}
