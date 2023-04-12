import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/socket/socket_service.dart';

import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../model/chat/MessageDetail.dart';

part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatsPageState> {
  final SocketService _socket;
  int chatId = 0;
  int page = 1;
  int limit = 20;
  bool data = false;
  final ChatRepository _chatPageRepository;
  ChatPageCubit(this._socket, this._chatPageRepository)
      : super(ChatsPageState()) {
    //initSocket
    _socket.connect();
    _socket.listenMessage(
      (newMessages) {
        if (state.status == Status.success) {
          var a1 = newMessages.first.keyId;
          var a = state.idKey;
          if (a1 == a) {
            var msg = state.messageDetails.toList();
            msg.insertAll(0, newMessages);
            // var state2 = ChatPageLoaded(messageDetails: msg);
            emit(state.copyWith(messageDetails: msg, status: Status.success));
          }
        }
      },
    );
    _socket.typing();

    _socket.handleTyping(
      (dataListen) {
        var dataOld = state.idKey;

        if (dataOld == dataListen['id'].toString()) {
          var data = dataListen['action'];
          if (data == 'typing') {
            emit(state.copyWith(
                messageDetails: state.messageDetails,
                typing: true,
                fullname: dataListen['fullname']));
          }
          if (data == 'stop') {
            emit(state.copyWith(
                messageDetails: state.messageDetails, typing: false));
          }
        }
      },
    );
  }
  changeidKey(String id) {
    emit(state.copyWith(idKey: id));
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
    emit(state.copyWith(status: Status.loading));
    await _chatPageRepository.fetchingMessage(page, limit, id)!.then((value) {
      var zaloMessage = value.data.chatData?.data;
      emit(state.copyWith(
        status: Status.success,
        messageDetails: zaloMessage ?? <BaseMessenger>[],
      ));

      print('data detail');
      print(value.toJson());
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(status: Status.failure, mess: error));
    });
  }
}
