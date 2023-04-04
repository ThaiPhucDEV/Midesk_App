import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/utils/preference_utils.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final SocketService socket;
  ChatCubit(this.socket) : super(ChatState()) {
    socket.connect();
    socket.listenMessages((messages) {
      if (state.status == StateStatus.loaded) {
        var msg = state.chats.toList();

        msg.removeWhere((element) {
          print('key msg' + element.id_key);
          print('key mess' + messages.first.id_key);
          print('---------------------');
          return element.id_key == messages.first.id_key;
        });
        msg.insertAll(0, messages);
        emit(state.copyWith(status: StateStatus.loaded, chats: msg));
      }
    });
  }
  void loadMoreChats() async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));
    await ChatRepository().fetchChat(state.page).then((value) {
      var data2 = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => ChatMessage.fromRawJson(e))
              .toList()
          : [];
      if (value['data']['to'] != null) {
        int lengthTotal = value['data']['total'];
        int lengthTo = value['data']['to'];
        emit(
          state.copyWith(
              status: StateStatus.loaded,
              chats: [...state.chats, ...data2],
              canLoadmore: true,
              page: state.page),
        );
        if (lengthTo == lengthTotal) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
      }
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, mess: error));
    });
  }

  Future fetchChats({bool refresh = false}) async {
    int page = 1;
    var oldChats = <ChatMessage>[];
    if (refresh == true) {
      emit(state.copyWith(status: StateStatus.loading));
      emit(state.copyWith(chats: oldChats));
      ChatRepository().fetchChat(page).then((response) {
        var newData = response['data']['data'] != null
            ? (response['data']['data'] as List)
                .map((e) => ChatMessage.fromRawJson(e))
                .toList()
            : (response['data']['data']);
        emit(state.copyWith(chats: newData, status: StateStatus.loaded));
      });
    }
    if (refresh == false) {
      ChatRepository().fetchChat(page).then((response) {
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
