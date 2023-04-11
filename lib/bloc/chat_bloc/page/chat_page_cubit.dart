import 'dart:async';

import 'package:bloc/bloc.dart';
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
  bool data = false;
  final ChatRepository _chatPageRepository;
  ChatPageCubit(this._socket, this._chatPageRepository)
      : super(ChatPageInitial()) {
    //initSocket
    _socket.connect();
    _socket.listenMessage(
      (newMessages) {
        if (state is ChatPageLoaded) {
          var msg = (state as ChatPageLoaded).messageDetails.toList();
          msg.insertAll(0, newMessages);
          var state2 = ChatPageLoaded(messageDetails: msg);
          emit(state2);
        }
      },
    );
    _socket.typing();
    _socket.handleTyping(
      (p0) {
        var data = p0['action'];
        if (data == 'typing') {
          emit(ChatPageLoaded(
              messageDetails: (state as ChatPageLoaded).messageDetails,
              typing: true));
        }
        if (data == 'stop') {
          emit(ChatPageLoaded(
              messageDetails: (state as ChatPageLoaded).messageDetails,
              typing: false));
        }
      },
    );
  }

  void checkTyping(bool typing) {
    emit(ChatPageLoaded(
        messageDetails: (state as ChatPageLoaded).messageDetails,
        typing: typing));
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
        messageDetails: zaloMessage ?? <BaseMessenger>[],
      ));

      print('data detail');
      print(value.toJson());
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(ChatPageLoadError(mess: error));
    });
  }
}
