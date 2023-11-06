import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/screen/chat/views/chat/chat_page.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/home/ticket/ticket/ticket_model.dart';
import '../../../respository/ticket_repository.dart';
import '../../../screen/home_screen/home_screen.dart';

part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatsPageState> {
  final SocketChat _socket;
  int chatId = 0;
  bool data = false;

  late bool resultCompare;
  final ChatRepository _chatPageRepository;
  final TicketRepository ticketRepo;
  ChatPageCubit(this._socket, this._chatPageRepository, this.ticketRepo)
      : super(ChatsPageState()) {
    mountedSocket = true;
    //initSocket
    _socket.connect();
    _socket.listenMessage((newMessages) {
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
      print('NEW MESS1 $newMessages');
    });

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

  changeContent(String data) {
    emit(state.copyWith(content: data));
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
    if (state.isSended == false) {
      emit(state.copyWith(isSended: true));
      _socket.sendMessage(chat, message, state.imageList);
      Future.delayed(const Duration(seconds: 2), () {
        emit(state.copyWith(isSended: false));
      });
    }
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

  Future initData(String id, bool isDelete,
      {List<ChatMessage>? dataChat = const [], int countNewChat = -1}) async {
    var dd = PreferenceUtils.getString('newChat') ?? "";
    if (dd.isNotEmpty) {
      List<ChatMessage> data = ChatMessage.decode(dd);
      await fetchData(id: id, isReload: isDelete, dataChat: data);
      initNewChat(data, id, countNewChat);
    } else {
      await fetchData(id: id, isReload: isDelete, dataChat: []);
    }
  }

  Future<bool> checkTimeChat(String idChat) async {
    return await IsarService().getDetailChat(idChat, []).then((value) {
      if (value.isNotEmpty) {
        int inputTimestamp = value.first.datecreate;
        DateTime inputDateTime = DateTime.fromMillisecondsSinceEpoch(
            inputTimestamp * 1000,
            isUtc:
                true); // Chuyển đổi đầu vào từ `timespand` sang đối tượng `DateTime`
        DateTime currentTime = DateTime.now().toUtc(); // Lấy thời gian hiện tại
        Duration difference = currentTime.difference(inputDateTime);
        int secondsDifference = difference.inSeconds; // Lấy số giây chênh lệch

        print(secondsDifference.toString());
        if (secondsDifference > 10) {
          print("Thời gian không hợp lệ");
          resultCompare = false;
        } else if (secondsDifference < 10) {
          print("Thời gian hợp lệ");
          resultCompare = true;
        }
      } else if (value.isEmpty) {
        resultCompare = false;
      }
      return resultCompare;
    });
  }

  int lengthOffset = 0;
  Future fetchData(
      {required String id,
      bool refresh = false,
      bool isReload = false,
      required List<ChatMessage> dataChat}) async {
    await IsarService().getDetailChat(id, dataChat).then((values) async {
      print('LENGTH VALUES ${values.length}');
      // bool input = await checkTimeChat(id);
      // if (input == false) {
      //   var data = checkTimeChat(id);
      //   print('data1 $data');
      //   lengthOffset = 10;
      //   emit(state.copyWith(status: Status.loading));
      //   await _chatPageRepository.fetchingMessage(1, id).then((value) {
      //     var newData = ResponseMessage.fromJson(value);

      //     if (newData.data.to < 10 || newData.data.total <= 10) {
      //       emit(state.copyWith(canLoadmore: false));
      //     }
      //     IsarService().saveData(newData.data);
      //     log('ID_CHAT ${newData.data}');
      //     fetchTicketClose(id: '${newData.data.idChat}');
      //     emit(state.copyWith(
      //         data: newData.data,
      //         status: Status.success,
      //         chatContact: newData.data.chatContact,
      //         chatData: newData.data.chatData.data));
      //   }).onError((String error, stackTrace) {
      //     print(stackTrace);
      //     emit(state.copyWith(status: Status.failure, mess: error));
      //   });
      // } else if (input) {
      //   lengthOffset = values.length;
      //   print('%length $lengthOffset');
      //   var results = values.map((e) => ChatDataChild(data: [e])).toList();
      //   emit(state.copyWith(status: Status.success, chatData: results));

      //   await IsarService().getDataById(id).then((value) {
      //     emit(state.copyWith(
      //         data: value,
      //         status: Status.success,
      //         chatContact: value.chatContact));
      //     fetchTicketClose(id: "${value.idChat}");
      //   });
      // }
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
      if (values.isNotEmpty) {
        // lengthOffset = values.length;
        // print('%length isNotEmpty $lengthOffset');
        var results = values.map((e) => ChatDataChild(data: [e])).toList();
        emit(state.copyWith(status: Status.success, chatData: results));

        await IsarService().getDataById(id).then((value) {
          emit(state.copyWith(
              data: value,
              status: Status.success,
              chatContact: value.chatContact));
          fetchTicketClose(id: "${value.idChat}");
        });
        emit(state.copyWith(canLoadmore: false));
        bool input = await checkTimeChat(id);
        if (input == false) {
          // lengthOffset = values.length;
          // print('%lengths $lengthOffset');
          // emit(state.copyWith(status: Status.success, chatData: []));
          // var results = values.map((e) => ChatDataChild(data: [e])).toList();
          // emit(state.copyWith(status: Status.success, chatData: results));

          // lengthOffset = 10;
          emit(state.copyWith(loadChatCheckTime: true));
          // var dataInput = state.chatData.last.data.last.datecreate;DateTime now = DateTime.now(); // Lấy thời gian hiện tại
          DateTime now = DateTime.now(); // Lấy thời gian hiện tại

          int microsecondsSinceEpoch = now
              .microsecondsSinceEpoch; // Thời gian tính từ Epoch tính bằng micro giây
          int nanosecondsSinceEpoch = microsecondsSinceEpoch *
              1000; // Chuyển đổi micro giây thành nanosecond
          String nanosecondsAsString = nanosecondsSinceEpoch
              .toString()
              .substring(0, 10); // Lấy 10 chữ số đầu tiên

          print('Nanoseconds since epoch (10 digits): $nanosecondsAsString');
          await _chatPageRepository
              .fetchingMessage2(id, int.parse(nanosecondsAsString))
              .then((value) {
            var newData = ResponseMessage.fromJson(value);
            if (newData.data.to < 10 || newData.data.total <= 10) {
              emit(state.copyWith(canLoadmore: false));
            }
            IsarService().saveData(newData.data);
            log('ID_CHAT ${newData.data}');
            // fetchTicketClose(id: '${newData.data.idChat}');
            if (newData.data.chatData.data.isNotEmpty) {
              IsarService().getDetailChat(id, dataChat).then((values) {
                emit(state.copyWith(status: Status.success, chatData: []));
                var results =
                    values.map((e) => ChatDataChild(data: [e])).toList();
                emit(state.copyWith(status: Status.success, chatData: results));
                emit(state.copyWith(
                    data: newData.data,
                    status: Status.success,
                    chatContact: newData.data.chatContact,
                    chatData: results));
                emit(state.copyWith(loadChatCheckTime: false)); //
              });
            } else {
              var results =
                  values.map((e) => ChatDataChild(data: [e])).toList();
              emit(state.copyWith(status: Status.success, chatData: results));
            }
          }).onError((String error, stackTrace) {
            print(stackTrace);
            emit(state.copyWith(status: Status.failure, mess: error));
          });
        }
      } else if (values.isEmpty) {
        lengthOffset = 10;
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

  initNewChat(List<ChatMessage> inputChat, String idkey, int countNewChat) {
    for (var i in inputChat) {
      if (i.id_key == idkey) {
        // var result = inputChat.map((e) {
        //   IsarService().saveAllChatMessage(data: e);
        //   return ChatDataChild(data: [BaseMessenger.chatMessToBaseMess(e)]);
        // }).toList();
        emit(state.copyWith(countNewMess: countNewChat));
      }
    }
    // emit(state.copyWith(chatData: [...state.chatData, ...datax]));
  }

  addNewChat(String idkey) {
    emit(state.copyWith(chatData: [], countNewMess: 0, newListen: []));
    IsarService().getDetailChat2(idkey).then((value) {
      var result = value.map((e) {
        return ChatDataChild(data: [e]);
      }).toList();
      emit(state.copyWith(status: Status.success, chatData: result));
    });
    var data = PreferenceUtils.getString('newChat') ?? "";
    log('PreferenceUtils.setString1 $data');
    List<ChatMessage> value = ChatMessage.decode(data);
    List<ChatMessage> newData = [];
    for (var i in value) {
      if (i.id_key != idkey) {
        newData.add(i);
      }
    }
    List<ChatMessage> data2 = ChatCubit.outPuts;
    for (var i in value) {
      data2.removeWhere((element) {
        print('VALUE2  ${element.id == i.id}');
        return element.id != i.id;
      });
    }
    String output = ChatMessage.encode(newData);
    PreferenceUtils.setString("newChat", output);
    var aa = PreferenceUtils.getString("newChat") ?? "";
    log('PreferenceUtils.setString2 $aa');

    // emit(state.copyWith(chatData: [...state.chatData, ...datax]));
  }

  bool isFirst = false;
  Future fetchDetailLoadMore({required String id, bool refresh = false}) async {
    // if (isFirst == false) {
    //   isFirst = true;
    // } else {
    //   lengthOffset = lengthOffset + 10;
    // }
    await IsarService().getDetailChatLoadMore(id, lengthOffset).then((value) {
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
      // var data = value.map((e) => ChatDataChild(data: [e])).toList();
      // if (value.isNotEmpty) {
      //   emit(state.copyWith(
      //       status: Status.success, chatData: [...state.chatData, ...data]));
      // } else if (value.isEmpty) {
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
    });
    print('%offset $lengthOffset');
  }
}
