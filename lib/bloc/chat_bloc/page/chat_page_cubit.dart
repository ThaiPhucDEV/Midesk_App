import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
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
          var listenData = state.newDataListen.toList();
          listenData.addAll(newMessages);
          var a = state.idKey;
          if (a1 == a) {
            var msg = state.newDataListen.toList();
            msg.insertAll(0, listenData);
            emit(state.copyWith(
              newData: msg,
              status: Status.success,
            ));
          }
        }
      },
    );
    _socket.handleTyping(
      (dataListen) {
        String idKey = state.idKey;
        if (idKey == dataListen['id'].toString()) {
          String data = dataListen['action'];
          if (data.contains('typing')) {
            emit(state.copyWith(
                chatData: state.chatData,
                typing: true,
                fullname: dataListen['fullname']));
          } else if (data.contains('stop')) {
            emit(state.copyWith(chatData: state.chatData, typing: false));
          }
        }
      },
    );
  }
  changeIdKey(String id) {
    emit(state.copyWith(idKey: id));
  }

  loadingFile(List<XFile> image) {
    var data = state.imageList.toList();
    data.addAll(image);
    print('data.toString()');
    print(data.toString());
    emit(state.copyWith(imageList: data));
  }

  dispose() {
    _socket.dispose();
  }

  void sendMessage(ChatMessage chat, String message) {
    _socket.sendMessage(chat, message, state.imageList);
    // emit(state.copyWith(status: Status.success));
  }

  // void onTextChanged(String text) {
  //   _socket.typing();
  //   // Do something else here
  // }

  Future fetchData({required int id, bool refresh = false}) async {
    emit(state.copyWith(status: Status.loading));
    await _chatPageRepository.fetchingMessage(page, limit, id)!.then((value) {
      var zaloMessage = value.data;
      emit(state.copyWith(
        status: Status.success,
        chatContact: zaloMessage.chatContact,
        chatData: zaloMessage.chatData?.data,
      ));
      print('data detail');
      print(value.toJson());
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(status: Status.failure, mess: error));
    });
  }
}
