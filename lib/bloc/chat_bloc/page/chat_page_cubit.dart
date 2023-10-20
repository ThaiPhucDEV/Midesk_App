import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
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
  dispores() {
    _socket.dispose();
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

  Future fetchTicketClose({required String id}) async {
    await ticketRepo.fetchTicketDetailCloseChat(id).then((value) {
      emit(state.copyWith(
          ticket: value, status: Status.success, idTicket: true));
    }).onError((String error, stackTrace) {
      emit(state.copyWith(idTicket: false, status: Status.success));
    });
  }

  Future initData(String id, bool isDelete) async {
    await fetchData(id: id, isReload: isDelete);
  }

  int lengths = 0;
  Future fetchData(
      {required String id, bool refresh = false, bool isReload = false}) async {
    await IsarService().getDetailChat(id).then((value) async {
      if (isReload == true) {
        await _chatPageRepository.fetchingMessage(1, id).then((value) {
          var newData = ResponseMessage.fromJson(value);
          if (newData.data.to < 10 || newData.data.total <= 10) {
            emit(state.copyWith(canLoadmore: false));
          }
          IsarService().saveData(newData.data);
          log('ID_CHAT ${newData.data}');
          fetchTicketClose(id: '${newData.data.idChat}');
          emit(state.copyWith(
              data: newData.data,
              status: Status.success,
              chatContact: newData.data.chatContact,
              chatData: newData.data.chatData.data));
        }).onError((String error, stackTrace) {
          print(stackTrace);
          emit(state.copyWith(status: Status.failure, mess: error));
        });
      }
      if (value.isNotEmpty) {
        lengths = value.length;
        print('%length $lengths');
        var results = value.map((e) => ChatDataChild(data: [e])).toList();

        emit(state.copyWith(status: Status.success, chatData: results));

        await IsarService().getDataById(id).then((value) {
          emit(state.copyWith(
              data: value,
              status: Status.success,
              chatContact: value.chatContact));
          fetchTicketClose(id: "${value.idChat}");
        });
      } else if (value.isEmpty) {
        emit(state.copyWith(status: Status.loading));
        await _chatPageRepository.fetchingMessage(1, id).then((value) {
          var newData = ResponseMessage.fromJson(value);
          if (newData.data.to < 10 || newData.data.total <= 10) {
            emit(state.copyWith(canLoadmore: false));
          }
          IsarService().saveData(newData.data);
          log('ID_CHAT ${newData.data}');
          fetchTicketClose(id: '${newData.data.idChat}');
          emit(state.copyWith(
              data: newData.data,
              status: Status.success,
              chatContact: newData.data.chatContact,
              chatData: newData.data.chatData.data));
        }).onError((String error, stackTrace) {
          print(stackTrace);
          emit(state.copyWith(status: Status.failure, mess: error));
        });
      }
    });
    // await _chatPageRepository.fetchingMessage(1, id).then((value) {
    //   var newData = ResponseMessage.fromJson(value);
    //   if (newData.data.to < 10 || newData.data.total <= 10) {
    //     emit(state.copyWith(canLoadmore: false));
    //   }
    //   IsarService().saveData(newData.data);
    //   // value['data']['id_chat'] is int
    //   //     ? state.idChat = '${value['data']['id_chat']}'
    //   //     : '';
    //   log('ID_CHAT ${newData.data}');
    //   fetchTicketClose(id: '${newData.data.idChat}');
    //   emit(state.copyWith(
    //       data: newData.data,
    //       status: Status.success,
    //       chatContact: newData.data.chatContact,
    //       chatData: newData.data.chatData.data));
    // }).onError((String error, stackTrace) {
    //   print(stackTrace);
    //   emit(state.copyWith(status: Status.failure, mess: error));
    // });
  }

  bool isFirst = false;
  Future fetchDetailLoadMore({required String id, bool refresh = false}) async {
    // lengths = lengths;
    if (isFirst == false) {
      isFirst = true;
    } else {
      lengths = lengths + 10;
    }
    await IsarService().getDetailChatLoadMore(id, lengths).then((value) {
      var data = value.map((e) => ChatDataChild(data: [e])).toList();
      if (value.isNotEmpty) {
        emit(state.copyWith(
            status: Status.success, chatData: [...state.chatData, ...data]));
        // if (data.length == state.chatData.length || data.length == 0) {
        //   var dataInput = state.chatData.last.data.last.datecreate;
        //   _chatPageRepository.fetchingMessage2(id, dataInput).then((value) {
        //     var newData = ResponseMessage.fromJson(value);
        //     var oldData = state.chatData;
        //     oldData.addAll(newData.data.chatData.data);
        //     int to = newData.data.to;
        //     int total = newData.data.total;

        //     emit(state.copyWith(status: Status.success, chatData: oldData));
        //     if (to == total) {
        //       emit(state.copyWith(canLoadmore: false));
        //     } else {
        //       emit(state.copyWith(canLoadmore: true));
        //     }
        //   }).onError((String error, stackTrace) {
        //     print(stackTrace);
        //     emit(state.copyWith(status: Status.failure, mess: error));
        //   });
        // }
      } else if (value.isEmpty) {
        var dataInput = state.chatData.last.data.last.datecreate;
        _chatPageRepository.fetchingMessage2(id, dataInput).then((value) {
          var newData = ResponseMessage.fromJson(value);
          var oldData = state.chatData;
          oldData.addAll(newData.data.chatData.data);
          int to = newData.data.to;
          int total = newData.data.total;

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
    });
    //lan sau +10
    print('%offset $lengths');

    // var dataInput = state.chatData.last.data.last.datecreate;
    // await _chatPageRepository.fetchingMessage2(id, dataInput).then((value) {
    //   var newData = ResponseMessage.fromJson(value);
    //   var oldData = state.chatData;
    //   oldData.addAll(newData.data.chatData.data);
    //   int to = newData.data.to;
    //   int total = newData.data.total;

    //   emit(state.copyWith(status: Status.success, chatData: oldData));
    //   if (to == total) {
    //     emit(state.copyWith(canLoadmore: false));
    //   } else {
    //     emit(state.copyWith(canLoadmore: true));
    //   }
    // }).onError((String error, stackTrace) {
    //   print(stackTrace);
    //   emit(state.copyWith(status: Status.failure, mess: error));
    // });
  }
}
