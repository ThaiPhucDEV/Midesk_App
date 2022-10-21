part of 'chat_page_cubit.dart';

enum StateStatus {
  init,
  loading,
  success,
  failure,
}

abstract class ChatPageState extends Equatable{
  const ChatPageState();
    @override
    List<Object?> get props => [];
}

class ChatPageInitial extends ChatPageState {
  @override
  List<Object?> get props => [];
}

class ChatPageLoading extends ChatPageState {
  @override
  List<Object?> get props => [];
}

class ChatPageLoaded extends ChatPageState {
  final ResponseMessage responseMessage;

  const ChatPageLoaded(this.responseMessage);
  @override
  List<Object?> get props => [responseMessage];

  ChatPageLoaded copyWith({
    ResponseMessage? responseMessage,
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