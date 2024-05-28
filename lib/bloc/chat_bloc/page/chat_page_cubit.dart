import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:html/parser.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/chat/TemplateMess.dart';
import '../../../model/chat/pinMess.dart';
import '../../../model/home/ticket/ticket/tags.dart';
import '../../../model/home/ticket/ticket/ticket_model.dart';
import '../../../network/app_exception.dart';
import '../../../respository/ticket_repository.dart';
import '../../../screen/home_screen/home_screen.dart';
import 'package:http/http.dart' show get;
part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatsPageState> {
  final SocketChat _socket;
  final ChatRepository _chatPageRepository;
  final TicketRepository ticketRepo;

  ChatPageCubit(this._socket, this._chatPageRepository, this.ticketRepo) : super(ChatsPageState()) {
    //initSocket
    _socket.connect();
    _socket.listenMessage((newMessages) {
      if (state.status == Status.success) {
        String idNewMess = newMessages.first.keyId;
        int reply = newMessages.first.reply;
        String currentIdKey = state.idKey;
        if (idNewMess == currentIdKey) {
          print('idNewMess == currentIdKey $idNewMess$currentIdKey');
          mountedSocket = true;
          List<BaseMessenger> msg = [];
          msg.insertAll(0, newMessages);
          emit(state.copyWith(chatMessae: [...msg, ...state.chatMessage], status: Status.success, isSended: false));
          ChatPageCubit.imagesSending = [];
          switch (newMessages.first.reply) {
            case 1:
              {
                print('data reply1 ${newMessages.first.reply}');
                emit(state.copyWith(status: Status.success, sendByMe: 1, isSended: false, mess: '0'));
                break;
              }
            case 0:
              {
                print('data reply2  ${newMessages.first.reply}');
                emit(state.copyWith(status: Status.success, sendByMe: 0, isSended: false, mess: '1'));
                break;
              }
          }

          // if (newMessages.last.reply == 1) {
          //   print('data reply1 ${newMessages.last.reply}');
          //   emit(state.copyWith(status: Status.success, sendByMe: 1, isSended: false, mess: ''));
          //
          // } else {
          //   print('data reply2  ${newMessages.last.reply}');
          //   emit(state.copyWith(status: Status.success, sendByMe: 0, isSended: false, mess: '1'));
          // }

          // emit(state.copyWith(isSended: false));
        }
        // if (reply == 0) {
        //   emit(state.copyWith(status: Status.success, newMess: true));
        // } else {
        //   emit(state.copyWith(status: Status.success, newMess: false));
        // }
      }
      print('NEW listenMessage $newMessages');
    });

    _socket.handleTyping(
      (dataListen) {
        String idKey = state.idKey;
        if (idKey == dataListen['id'].toString()) {
          String data = dataListen['action'];
          if (data.contains('typing')) {
            emit(state.copyWith(chatData: state.chatData, typing: true, fullname: dataListen['fullname']));
          } else if (data.contains('stop')) {
            emit(state.copyWith(chatData: state.chatData, typing: false));
          }
        }
      },
    );
  }
  static List<File> imagesSending = [];
//declare value

  int chatId = 0;
  bool data = false;
  bool isFirst = false;
  int lengthOffset = 0;
  late bool resultCompare;

  dispores() {
    _socket.dispose();
  }

  void changeContent(String data) {
    emit(state.copyWith(content: data));
  }

  Future<void> addRemoveTagToChat({required int idTag, required int idChat, bool remove = false}) async {
    await _chatPageRepository.addRemoveTagToChat(idTag: idTag, idChat: idChat, remove: remove).then((value) {
      emit(state.copyWith(status: Status.success, mess: 'add tag success'));
      emit(state.copyWith(mess: 'double'));
    });
  }

  void eventAddTagFail() {
    emit(state.copyWith(status: Status.success, mess: 'add tag fail'));
    emit(state.copyWith(status: Status.success, mess: ''));
  }

  void resetContent() {
    emit(state.copyWith(content: ''));
  }

  void changeStateNewMess(bool data) {
    emit(state.copyWith(newMess: data));
  }

  void changeIdKey(String id) {
    emit(state.copyWith(idKey: id));
  }

  Future<void> fetchTags() async {
    IsarService().getTagsChat().then((value) {
      if (value.isEmpty) {
        _chatPageRepository.fetchTags().then((value) {
          var data = (value['data']['data'] as List).map((e) {
            IsarService().saveTagsChat(TagsChat.fromJson(e));
            return TagsChat.fromJson(e);
          }).toList();
          emit(state.copyWith(tags: data, status: Status.success));
        });
      } else {
        emit(state.copyWith(tags: value, status: Status.success));
      }
    });
  }

  void changeisVisible(bool data) {
    emit(state.copyWith(isVisible: data));
  }

  void loadingFileFail() {
    emit(state.copyWith(status: Status.loadFileFail));
    emit(state.copyWith(status: Status.success));
  }

  void loadingFileSuccess() {
    emit(state.copyWith(status: Status.loadingBlur, mess: '1'));
  }

  void loadingFile(List<File> image, {bool isClear = false}) {
    if (isClear) {
      emit(state.copyWith(imageList: []));
    }
    var data = state.imageList.toList();
    data.addAll(image);
    emit(state.copyWith(imageList: data, status: Status.success));
  }

  removeImages(int index) async {
    if (state.imageList.isNotEmpty) {
      var data = state.imageList.toList();
      data.removeAt(index);
      emit(state.copyWith(status: Status.success, imageList: data));
    }
  }

  void removeAllImages() async {
    if (state.imageList.isNotEmpty) {
      state.imageList.clear();
    }
  }

  void getTemplateMessage({String? dataSearch}) async {
    var data = await ticketRepo.getTemplateMessage(dataSearch);
    emit(state.copyWith(templates: data, status: Status.success, mess: 'search template'));
    print('templates ${state.templates}');
  }

  void sendMessage(ChatMessage chat, String message) {
    // if (state.isSended == false) {
    emit(state.copyWith(isSended: true));
    _socket.sendMessage(chat, message, state.imageList);
    imagesSending = state.imageList;
    if (message != state.content) {
      emit(state.copyWith(content: ''));
    }
    emit(state.copyWith(imageList: []));
    // }
  }

  Future fetchTicketClose({required String id}) async {
    try {
      await ticketRepo.fetchTicketDetailCloseChat(id).then((value) {
        emit(state.copyWith(ticket: value, idTicket: state.idTicket = true, status: Status.success));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(idTicket: false, status: Status.success));
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

  String? idChat;
  Future initData(String id, bool isDelete, {List<ChatMessage>? dataChat = const [], int countNewChat = -1}) async {
    idChat = id;
    var dd = PreferenceUtils.getString('newChat') ?? "";
    //change seen
    if (dd.isNotEmpty) {
      List<ChatMessage> data = ChatMessage.decode(dd);
      await fetchData(id: id, isReload: isDelete, dataChat: data);
      initNewChat(data, id, countNewChat);
    } else {
      await fetchData(id: id, isReload: isDelete, dataChat: []);
    }
    await IsarService().changeSeenChatMessage(id);
  }

  Future<bool> checkTimeChat(String idChat) async {
    return await IsarService().getDetailChat(idChat, []).then((value) {
      if (value.isNotEmpty) {
        int inputTimestamp = value.first.datecreate;
        DateTime inputDateTime = DateTime.fromMillisecondsSinceEpoch(inputTimestamp * 1000,
            isUtc: true); // Chuyển đổi đầu vào từ `timespand` sang đối tượng `DateTime`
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

  Future fetchData({required String id, bool refresh = false, bool isReload = false, required List<ChatMessage> dataChat}) async {
    await IsarService().getDetailChat(id, dataChat).then((values) async {
      print('LENGTH VALUES ${values.length}');
      if (isReload == true) {
        try {
          await _chatPageRepository.fetchingMessage(1, id).then((value) {
            var newData = ResponseMessage.fromJson(value);
            if (newData.data.to < 10 || newData.data.total <= 10) {
              emit(state.copyWith(canLoadmore: false));
            }
            IsarService().saveData(newData.data);
            log('ID_CHAT ${newData.data}');
            try {
              fetchTicketClose(id: '${newData.data.idChat}');
            } on AppException catch (e) {
              tryCatchError(e);
            }
            emit(state.copyWith(
                data: newData.data,
                status: Status.success,
                chatContact: newData.data.chatContact,
                chatData: newData.data.chatData.data));
          }).onError((String error, stackTrace) {
            print(stackTrace);
            emit(state.copyWith(status: Status.failure, mess: error));
          });
        } on AppException catch (e) {
          tryCatchError(e);
        }
      }
      if (values.isNotEmpty) {
        lengthOffset = values.length;
        // print('%length isNotEmpty $lengthOffset');
        var results = values.map((e) => ChatDataChild(data: [e])).toList();
        if (results.first.data.first.reply == 1) {
          //user =0 , me = 1
          emit(state.copyWith(status: Status.success, sendByMe: 1, isSended: false));
        } else {
          emit(state.copyWith(status: Status.success, sendByMe: 0, isSended: false));
        }
        List<BaseMessenger> ds = [];
        for (var item in results) {
          for (var index in item.data) {
            ds.add(index);
          }
        }
        emit(state.copyWith(status: Status.success, chatData: results, chatMessae: ds));
        await IsarService().getDataById(id).then((value) {
          emit(state.copyWith(data: value, status: Status.success, chatContact: value.chatContact));
          try {
            fetchTicketClose(id: '${value.idChat}');
          } on AppException catch (e) {
            tryCatchError(e);
          }
        });
        emit(state.copyWith(canLoadmore: false));
        bool input = await checkTimeChat(id);

        ///Call Api to update Unread to Read
        var now = DateTime.now();
        int microsecondsSinceEpoch = now.microsecondsSinceEpoch;
        int nanosecondsSinceEpoch = microsecondsSinceEpoch * 1000;
        String output = nanosecondsSinceEpoch.toString().substring(0, 10);
        int date = int.parse(output);
        await _chatPageRepository.fetchMessageLoadMore(id, date);
        if (input == false) {
          //"thời gian không hợp lệ"
          lengthOffset = values.length;
          emit(state.copyWith(loadChatCheckTime: true));
          try {
            await _chatPageRepository.fetchMessageLoadMore(id, date).then((value) {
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
                  var results = values.map((e) => ChatDataChild(data: [e])).toList();
                  List<BaseMessenger> ds = [];
                  for (var item in newData.data.chatData.data) {
                    for (var index in item.data) {
                      ds.add(index);
                    }
                  }
                  emit(state.copyWith(
                      data: newData.data,
                      status: Status.success,
                      chatMessae: ds,
                      chatContact: newData.data.chatContact,
                      chatData: results,
                      loadChatCheckTime: false));
                });
              } else {
                var results = values.map((e) => ChatDataChild(data: [e])).toList();
                emit(state.copyWith(status: Status.success, chatData: results));
              }
            }).onError((String error, stackTrace) {
              print(stackTrace);
              emit(state.copyWith(status: Status.failure, mess: error));
            });
          } on AppException catch (e) {
            tryCatchError(e);
          }
        }
      } else if (values.isEmpty) {
        lengthOffset = 10;
        emit(state.copyWith(status: Status.loading));
        try {
          await _chatPageRepository.fetchingMessage(1, id).then((value) {
            var newData = ResponseMessage.fromJson(value);
            if (newData.data.to < 10 || newData.data.total <= 10) {
              emit(state.copyWith(canLoadmore: false));
            }
            if (newData.data.chatData.data.first.data.first.reply == 1) {
              //user =0 , me = 1
              emit(state.copyWith(sendByMe: 1, isSended: false));
            } else {
              emit(state.copyWith(sendByMe: 0, isSended: false));
            }
            IsarService().saveData(newData.data);
            log('ID_CHAT ${newData.data}');
            fetchTicketClose(id: '${newData.data.idChat}');
            List<BaseMessenger> ds = [];
            for (var item in newData.data.chatData.data) {
              for (var index in item.data) {
                ds.add(index);
              }
            }
            emit(state.copyWith(
                chatMessae: ds,
                data: newData.data,
                status: Status.success,
                chatContact: newData.data.chatContact,
                chatData: newData.data.chatData.data));
          }).onError((String error, stackTrace) {
            print(stackTrace);
            emit(state.copyWith(status: Status.failure, mess: error));
          });
        } on AppException catch (e) {
          tryCatchError(e);
        }
      }
    });
  }

  void tryCatchError(AppException e) {
    if (e is TimeOutException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'TimeOutException', canLoadmore: false));
    } else if (e is NoInternet) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'NoInternet', canLoadmore: false));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'PageNotFoundException', canLoadmore: false));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'ManyRequestException', canLoadmore: false));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'UnauthorisedException', canLoadmore: false));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'BadRequestException', canLoadmore: false));
    }
  }

  void initNewChat(List<ChatMessage> inputChat, String idkey, int countNewChat) {
    for (var i in inputChat) {
      if (i.id_key == idkey) {
        emit(state.copyWith(countNewMess: countNewChat));
      }
    }
  }

  void addNewChat(String idkey) {
    emit(state.copyWith(chatData: [], countNewMess: 0, newListen: []));
    IsarService().getDetailChatAddNew(idkey).then((value) {
      var result = value.map((e) {
        return ChatDataChild(data: [e]);
      }).toList();
      List<BaseMessenger> dataNew = [];
      for (var item in result) {
        for (var indexs in item.data) {
          dataNew.add(indexs);
        }
      }
      emit(state.copyWith(status: Status.success, chatMessae: dataNew));
    });
    var data = PreferenceUtils.getString('newChat') ?? "";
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
        return element.id != i.id;
      });
    }
    String output = ChatMessage.encode(newData);
    PreferenceUtils.setString("newChat", output);
  }

  Future updateMessPins({int index = 0, required BaseMessenger data, int? selectPin}) async {
    if (selectPin != null) {
      emit(state.copyWith(selectedPin: selectPin, status: Status.success));
      print('selectedPinn $selectPin');
    } else {
      try {
        bool insert = await _chatPageRepository.insertPinMess('${data.id}');
        if (!insert) {
          emit(state.copyWith(mess: 'add tag fail', status: Status.success, timeUpdate: "${DateTime.now()}"));
        } else {
          var data = BaseMessenger(message: "<b>Đỗ Ngọc Hoàng  Hân </b> đã ghim 1 tin nhắn.", reply: 2);
          var dataChat = state.chatMessage.toList();
          dataChat.insert(0, data);
          print('data pin ${dataChat.last}');
          state.chatMessage = dataChat;
          emit(state.copyWith(
              mess: 'add tag success', status: Status.success, timeUpdate: "${DateTime.now()}", chatMessae: state.chatMessage));
          // await fetchData(id: idChat ?? "", isReload: false, dataChat: []);
        }
      } on AppException catch (e) {
        print('Exception updateMessPins $e');
      }
    }
  }

  //delete mess pined
  Future removeMessPined(String idMess) async {
    await _chatPageRepository.removePined(idMess).then((value) {
      if (value) {
        var itemChat = BaseMessenger(message: "<b>Đỗ Ngọc Hoàng  Hân </b> đã bỏ ghim 1 tin nhắn.", reply: 2);
        var currentChatMessag = state.chatMessage.toList();
        currentChatMessag.insert(0, itemChat);
        print('data pin ${currentChatMessag.last}');
        state.chatMessage = currentChatMessag;
        emit(state.copyWith(
            mess: 'add tag success', status: Status.success, timeUpdate: "${DateTime.now()}", chatMessae: state.chatMessage));
        emit(state.copyWith(mess: '', status: Status.success));
      } else {
        emit(state.copyWith(mess: 'add tag fail', status: Status.success, timeUpdate: "${DateTime.now()}"));
        // await fetchData(id: idChat ?? "", isReload: false, dataChat: []);
      }
    });
  }

  //pin mess
  Future getChatsPined(String id) async {
    emit(state.copyWith(loadedPin: false));
    await _chatPageRepository.getChatsPinedRepo(id).then((value) {
      var newData = (value['data'] as List).map((e) => PinMess.fromJson(e)).toList();
      List<EBaseMessenger> data = [];
      for (var item in newData) {
        data.add(EBaseMessenger.convertPinToEBase(item));
      }
      emit(state.copyWith(status: Status.success, loadedPin: true, pinedList: data, mess: 'get list pined'));
    });
  }

  Future fetchDetailLoadMore({required String id, bool refresh = false}) async {
    if (isFirst == false) {
      isFirst = true;
    } else {
      lengthOffset = lengthOffset + 10;
    }
    // await IsarService().getDetailChatLoadMore(id, lengthOffset).then((value) async {
    var dataInput = state.chatMessage.last.datecreate;
    print('time lastt $dataInput title :${state.chatMessage.last.message}');
    await _chatPageRepository.fetchMessageLoadMore(id, dataInput).then((value) {
      ResponseMessage newData = ResponseMessage.fromJson(value);
      List<ChatDataChild> oldData = state.chatData;
      List<ChatDataChild> newMessage = [...oldData, ...newData.data.chatData.data];
      //oldData.addAll(newData.data.chatData.data);
      int to = newData.data.to;
      int total = newData.data.total;

      if (to == total) {
        emit(state.copyWith(status: Status.success, canLoadmore: false));
      } else {
        emit(state.copyWith(status: Status.success, canLoadmore: true));
      }
      List<BaseMessenger> ds = [];
      for (var i in newMessage) {
        for (var it in i.data) {
          ds.add(it);
        }
      }
      emit(state.copyWith(status: Status.success, chatData: newMessage, chatMessae: ds));
      // emit(state.copyWith(status: Status.loadmore, mess: ''));
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(status: Status.failure, mess: error));
    });
    // });
    print('%offset $lengthOffset');
  }

  void resetSentWidget(int senByme, bool? isSened) {
    print('sendd widget');
    emit(state.copyWith(status: Status.success, sendByMe: senByme, isSended: isSened));
  }
}
