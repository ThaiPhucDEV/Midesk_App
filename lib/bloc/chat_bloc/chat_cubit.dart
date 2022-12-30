import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(ChatInitial());

  int page = 1;
  var oldChats = <ChatMessage>[];
  void loadPosts({bool refresh = false}) async {
    if (state is ChatLoading) return;

    final currentState = state;

    if (currentState is ChatLoaded) {
      oldChats = currentState.chats;
    }

    if (refresh == true) {
      page = 1;
      emit(ChatLoading(oldChats, isFirstFetch: page == 1));
      try {
        ChatRepository().fetchingChat(page).then((newPosts) {
          page++;
          // final chats = (state as ChatLoading).oldChat;
          // chats.addAll(newPosts.data);
          emit(ChatLoaded(newPosts.data));
        });
      } catch (e) {
        print("Loading Failure + $e");
        emit(ChatFailure([]));
      }
    } else {
      emit(ChatLoading(oldChats, isFirstFetch: page == 1));
      try {
        ChatRepository().fetchingChat(page).then((newPosts) {
          page++;
          final chats = (state as ChatLoading).oldChat;
          chats.addAll(newPosts.data);
          emit(ChatLoaded(chats));
        });
      } catch (e) {
        print("Loading Failure + $e");
        emit(ChatFailure([]));
      }
    }
  }

  Future searchContactsCubit({required String data}) async {
    page = 1;
    try {
      ChatRepository().fetchingChat(page, searched: data).then((newsChat) {
        emit(ChatLoading([]));

        emit(ChatLoaded(newsChat.data));
      });
    } catch (e) {
      print("Loading Failure + $e");
      emit(ChatFailure([]));
    }
  }
}
