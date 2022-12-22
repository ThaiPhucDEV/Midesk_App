part of 'chat_page_cubit.dart';

abstract class ChatPageState {
  const ChatPageState();
  @override
  List<Object?> get props => [];
}

class ChatPageInitial extends ChatPageState {
  @override
  List<Object?> get props => [];
}

class ChatPageLoading extends ChatPageState {
  ChatPageLoading({
    required this.isFirstFetch,
  });

  late bool isFirstFetch;

  @override
  List<Object?> get props => [];
}

class ChatPageLoaded extends ChatPageState {
  final Data responseMessage;

  const ChatPageLoaded(this.responseMessage);
  @override
  List<Object?> get props => [responseMessage];

  ChatPageLoaded copyWith({
    Data? responseMessage,
  }) {
    return ChatPageLoaded(
      responseMessage ?? this.responseMessage,
    );
  }
}

class ChatPageLoadError extends ChatPageState {
  String mess;
  ChatPageLoadError({
    required this.mess,
  });
  @override
  List<Object?> get props => [];
}


// part of 'chat_page_cubit.dart';

// abstract class ChatPageState {}
// class ChatPageInitial extends ChatPageState {}

// class ChatPageLoaded extends ChatPageState {
//   final List<Message> chatsMessage;
//   ChatPageLoaded(this.chatsMessage);
// }

// class ChatPageLoading extends ChatPageState {
//   final List<Message> oldChatMessage;
//   final bool isFirstFetch;

//   ChatPageLoading(this.oldChatMessage, {this.isFirstFetch = false});
// }

// class ChatPageFailure extends ChatPageState {
//  final List<Message> chatsMessage;
//   ChatPageFailure(this.chatsMessage);
// }

