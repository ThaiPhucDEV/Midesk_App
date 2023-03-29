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
  ChatCubit() : super(ChatState());

  int page = 1;
  var oldChats = <ChatMessage>[];

  void fetchChats({bool refresh = false}) async {
    if (refresh == true) {
      emit(state.copyWith(chats: oldChats));
      ChatRepository().fetchingChat(page).then((newPosts) {
        emit(state.copyWith(chats: newPosts, status: StateStatus.loaded));
      });
    }
    if (refresh == false) {
      ChatRepository().fetchingChat(page).then((response) {
        var newData = response['data']['data'] != null
            ? (response['data']['data'] as List)
                .map((e) => ChatMessage.fromRawJson(e))
                .toList()
            : (response['data']['data']);
        emit(state.copyWith(chats: newData, status: StateStatus.loaded));
      });
    }
  }

  Future searchContactsCubit({required String data}) async {
    page = 1;
    // try {
    //   ChatRepository().fetchingChat(page, searched: data).then((newsChat) {
    //     emit(ChatLoading([]));

    //     emit(ChatLoaded(newsChat.data));
    //   });
    // } catch (e) {
    //   print("Loading Failure + $e");
    //   emit(ChatFailure([]));
    // }
  }
}
