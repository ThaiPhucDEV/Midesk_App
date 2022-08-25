import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(ChatInitial());

  int page = 1;

  void loadPosts() {
    if (state is ChatLoading) return;

    final currentState = state;

    var oldChats = <ChatMessage>[];
    if (currentState is ChatLoaded) {
      oldChats = currentState.chats;
    }

    emit(ChatLoading(oldChats, isFirstFetch: page == 1));

    ChatRepository().fetchingChat(page).then((newPosts) {
      page++;

      final chats = (state as ChatLoading).oldChat;
      chats.addAll(newPosts.data);
      print(
          "======================================================================================");
      print(chats);
      emit(ChatLoaded(chats));
    });
  }
}
