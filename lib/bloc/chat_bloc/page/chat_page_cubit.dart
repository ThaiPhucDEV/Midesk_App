import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/home/ticket/ticket/ticket_model.dart';
import '../../../respository/ticket_repository.dart';

part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatsPageState> {
  final SocketChat _socket;
  int chatId = 0;
  bool data = false;

  final ChatRepository _chatPageRepository;
  final TicketRepository ticketRepo;
  ChatPageCubit(this._socket, this._chatPageRepository, this.ticketRepo)
      : super(ChatsPageState()) {
    //initSocket
    _socket.connect();

    _socket.listenMessage(
      (newMessages) {
        if (state.status == Status.success) {
          var a1 = newMessages.first.keyId;
          var a = state.idKey;
          if (a1 == a) {
            var msg = state.newListen.toList();
            msg.insertAll(0, newMessages);
            emit(state.copyWith(
                newListen: msg, status: Status.success, newMess: true));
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
  changeStateNewMess(bool data) {
    emit(state.copyWith(newMess: data));
  }

  changeIdKey(String id) {
    emit(state.copyWith(idKey: id));
  }

  changeisVisible(bool data) {
    emit(state.copyWith(isVisible: data));
  }

  loadingFile(List<XFile> image) {
    var data = state.imageList.toList();
    data.addAll(image);
    // print('data.toString()');
    // print(data.toString());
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
  showButton(bool data) {
    emit(state.copyWith(isButton: data));
    print('isButton ' + state.isButton.toString());
  }

  getStateButton() {
    return state.isButton;
  }

  Future fetchTicketClose({required String id}) async {
    await ticketRepo.fetchTicketDetailCloseChat(id).then((value) {
      emit(state.copyWith(ticket: value, status: Status.success));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(idTicket: false));
    });
  }

  Future initData(String id) async {
    Future.wait([fetchData(id: id)]);
  }

  Future fetchData({required String id, bool refresh = false}) async {
    emit(state.copyWith(status: Status.loading));
    await _chatPageRepository.fetchingMessage(1, id).then((value) {
      var newData = ResponseMessage.fromJson(value);
      if (newData.data.to < 10 || newData.data.total <= 10) {
        emit(state.copyWith(canLoadmore: false));
      }
      value['data']['id_chat'] is int
          ? state.idChat = '${value['data']['id_chat']}'
          : '';
      fetchTicketClose(id: state.idChat);
      print('this is idchat ${state.idChat}');
      emit(state.copyWith(
          status: Status.success,
          chatContact: newData.data.chatContact,
          chatData: newData.data.chatData.data));
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(status: Status.failure, mess: error));
    });
  }

  Future fetchDataLoadMore({required int id, bool refresh = false}) async {
    emit(state.copyWith(page: state.page + 1));
    await _chatPageRepository.fetchingMessage(state.page, '$id').then((value) {
      var newData = value.data.chatData.data;
      var oldData = state.chatData;
      oldData.addAll(newData);
      int to = value.data.to;
      int total = value.data.total;
      emit(state.copyWith(status: Status.success, chatData: oldData));
      if (to == total) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(status: Status.failure, mess: error));
    });
  }
}

/** 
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

*/
