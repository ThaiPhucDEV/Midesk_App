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
  final List<BaseMessenger> messageDetails;
  // final List<MessageDetail> BaseMessenger;

  ChatPageLoaded(
    this.messageDetails,
  );
  @override
  List<Object?> get props => [messageDetails];

  ChatPageLoaded copyWith({
    List<BaseMessenger>? responseMessage,
  }) {
    return ChatPageLoaded(
      responseMessage ?? this.messageDetails,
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