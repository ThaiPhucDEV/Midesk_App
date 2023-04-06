import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/socket/socket_service.dart';

import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../model/chat/MessageDetail.dart';

part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatPageState> {
  final SocketService _socket;
  int chatId = 0;
  int page = 1;
  int limit = 20;
  final ChatRepository _chatPageRepository;
  ChatPageCubit(this._socket, this._chatPageRepository)
      : super(ChatPageInitial()) {
    //initSocket
    _socket.connect();
    _socket.typing();
    _socket.listenMessage(
      (newMessages) {
        if (state is ChatPageLoaded) {
          var msg = (state as ChatPageLoaded).messageDetails.toList();
          msg.insertAll(0, newMessages);
          var state2 = ChatPageLoaded(msg);
          emit(state2);
        }
      },
    );
  }
  dispose() {
    _socket.dispose();
  }

  sendMessage(ChatMessage chat, String message) {
    _socket.sendMessage(chat, message);
  }

  void onTextChanged(String text) {
    _socket.typing();
    // Do something else here
  }

  Future fetchData({required int id, bool refresh = false}) async {
    emit(ChatPageLoading(isFirstFetch: page == 1));
    await _chatPageRepository.fetchingMessage(page, limit, id)!.then((value) {
      var zaloMessage = value.data.chatData?.data;
      emit(ChatPageLoaded(
        zaloMessage ?? <BaseMessenger>[],
      ));

      print('data detail');
      print(value.toJson());
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(ChatPageLoadError(mess: error));
    });
  }
}
