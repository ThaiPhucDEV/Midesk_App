import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/chat_bloc/chat_cubit.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/repositories/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../../model/chat/AgentOnline.dart';
import '../../../model/chat/MessageDetail.dart';
import '../../../model/chat/TemplateMess.dart';
import '../../../model/chat/pinMess.dart';
import '../../../model/home/ticket/ticket/tags.dart';
import '../../../model/home/ticket/ticket/ticket_model.dart';
import '../../../network/app_exception.dart';
import '../../../repositories/ticket_repository.dart';
import '../../../screen/home_screen/bottomNav/ticket/export/export_new_ticket.dart';
import '../../../screen/home_screen/home_screen.dart';
import 'package:http/http.dart' show get;
part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatsPageState> {
  final SocketChat _socket;
  final ChatRepository _chatPageRepository;
  final TicketRepository ticketRepo;

  ChatPageCubit(this._socket, this._chatPageRepository, this.ticketRepo) : super(ChatsPageState()) {
    //initSocket
    Debouncers debounce = Debouncers();
    _socket.connect();
    _socket.listenHandleMess((p0) {
      // var inValid = 'Access token is invalid';
      // var reconnectOA = 'Reconnect OA';
      var keyErrorJson = "${p0['errorMessage']}";
      // if (keyErrorJson.contains(reconnectOA) || keyErrorJson.contains(inValid)) {
      if (!_isDisposed) {
        emit(state.copyWith(mess: keyErrorJson, status: Status.reconnectOA, isSended: false));
        emit(state.copyWith(status: Status.success, isSended: false));
        log('===:: EVENT HANDLE MESSAGE SOCKET $p0');
      }
      // }
    });
    _socket.listenHandleMessNotToken((p0) {
      log('handle Message1 ::${p0['message']}');
      bool data = "${p0['message']}".contains('Not found');
      log("handle listenHandleMessNotToken:::  $data");
      if (data) {
        emit(state.copyWith(mess: 'DisconnectZalo', status: Status.reconnectOA, isSended: false));
        emit(state.copyWith(status: Status.success, isSended: false));
        log('===:: EVENT HANDLE MESSAGE SOCKET Response  $p0');
      }
    });
    _socket.listenMessage((newMessages) {
      log('NEW listenMessage $newMessages');
      if (_isDisposed) return;
      String? idNewMess;
      // if (state.status == Status.success) {
      // if (newMessages.first.channel == 'facebook') {
      idNewMess = (newMessages.first is LiveChat)
          ? newMessages.first.channel == 'chat'
              ? newMessages.first.idKey
              : newMessages.first.keyId
          : newMessages.first.keyId;
      // } else {
      //   idNewMess = newMessages.first.keyId;
      // }
      log('data listen $newMessages');
      String currentIdKey = state.idKey;
      log('idNewMess = $idNewMess = currentIdKey $currentIdKey');
      if (idNewMess == currentIdKey) {
        mountedSocket = true;
        List<dynamic> msg = [];
        msg.insertAll(0, newMessages);
        debounce.run(() {
          emit(state.copyWith(chatMessage: [...msg, ...state.chatMessage], status: Status.success, isSended: false));
          log('data chat fb :${state.chatMessage}');
          ChatPageCubit.imagesSending = [];
          switch (newMessages.first.reply) {
            case 1:
              {
                log('log reply1 ${newMessages.first.reply}');
                emit(state.copyWith(status: Status.success, sendByMe: 1, isSended: false, mess: '0'));
                break;
              }
            case 0:
              {
                log('log reply2  ${newMessages.first.reply}');
                emit(state.copyWith(status: Status.success, sendByMe: 0, isSended: false, mess: '1'));
                break;
              }
          }
        }, milliseconds: state.chatMessage.first.channel == 'facebook' && state.chatMessage.first.type == 'inbox' ? 1500 : 0);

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
      // }
    });
    _socket.handleTyping(
      (dataListen) {
        String idKey = state.idKey;
        if (idKey == dataListen['id'].toString()) {
          String data = dataListen['action'];
          if (data.contains('typing')) {
            if (!_isDisposed) {
              emit(state.copyWith(chatData: state.chatData, typing: true, fullname: dataListen['fullname']));
            }
          } else if (data.contains('stop')) {
            if (!_isDisposed) {
              emit(state.copyWith(chatData: state.chatData, typing: false));
            }
          }
        }
      },
    );
  }

//declare value
  static bool isLike = false;
  static List<File> imagesSending = [];
  int chatId = 0;
  bool data = false;
  bool isFirst = false;
  int lengthOffset = 0;
  late bool resultCompare;
  int numberLiked = 0;
  String? sampleMessSearch;
  bool _isDisposed = false;
  List<Template>? listShortCut = [];

  void dispose() {
    // _socket.dispose();
    _isDisposed = true;
  }

  void changeContent(String data) {
    emit(state.copyWith(content: data));
  }

  //send reply comment on FB
  handleReplyComment({String content = ''}) async {
    try {
      if (state.imageList.isNotEmpty || content != '') {
        emit(state.copyWith(isSended: true));
        imagesSending = state.imageList.toList();
        var item = state.data.commentInfo;
        final result = await _chatPageRepository.handleReplyComment(item.idPage, item.keyComment, item.keySendComment, content,
            file: content != '' ? null : state.imageList.first);
        log('response reply comment $result');
        return result;
      }
    } on AppException catch (e) {
      if ("${e.message}".contains('Not found Token Page')) {
        emit(state.copyWith(status: Status.noInternet, mess: 'ExpiredTokenPage'));
        emit(state.copyWith(status: Status.success));
      }
    }
  }

  //send File in LiveChat
  handleSendFileLiveChat() async {
    try {
      emit(state.copyWith(isSended: true));
      imagesSending = state.imageList.toList();

      final result = await _chatPageRepository.sendFileLiveChat(state.imageList.first, state.chatMessage.first.idKey.toString());
      log('response handleSendFileLiveChat $result');
      return result;
    } on AppException catch (e) {
      if (e is BadRequestException) {
        emit(state.copyWith(mess: 'You can not send this file', timeUpdate: "${DateTime.now().millisecond}"));
        emit(state.copyWith(mess: '', timeUpdate: "${DateTime.now().millisecond}"));
      }
    }
  }

  //Like comment
  handleLikeComment(String idChat, int isLike) async {
    final result = await _chatPageRepository.handleLikeComment(idChat, isLike);
    log('response handleLikeComment $result');
  }

  //get list agent online
  Future<List<AgentOnline>> getUsersOnline() async {
    try {
      final result = await _chatPageRepository.getUsersOnline().then((value) {
        final result = (value['data'] as List).map((e) => AgentOnline.fromJson(e)).toList();
        log('data cubit user online $result');
        emit(state.copyWith(status: Status.success, agentsOnline: result));
      });
      return result;
    } catch (e, st) {
      log('error getUsersOnlineCubit $e , stackTrace $st');
      return [];
    }
  }

  //forward chat for agent online
  onForWardChat({String idChat = '', String idUser = '', String channel = ''}) async {
    try {
      final result = await _chatPageRepository.onForWardChat(channel: channel, idChat: idChat, idUser: idUser).then((value) {
        log('data cubit user online $value');
        // emit(state.copyWith(status: Status.success, agentsOnline: result));
      });
      return result;
    } catch (e, st) {
      log('error onForWardChat $e , stackTrace $st');
      return [];
    }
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
    emit(state.copyWith(idKey: id, status: Status.success));
    log('idKeyy ${state.idKey}');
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

  void changePageSampleMess(int page) {
    emit(state.copyWith(pageSampleMess: page, status: Status.success, mess: 'page template'));
  }

  Future getTemplateMessage({String? dataSearch, int? page = 1, bool loadMore = false, bool enableShortcut = false}) async {
    sampleMessSearch = dataSearch;

    try {
      var data = await ticketRepo.getTemplateMessage(sampleMessSearch, page: page, enableShortcut: enableShortcut);
      if (enableShortcut) return data;
      if (loadMore) {
        emit(state.copyWith(templates: [...state.templates, ...data], status: Status.success, mess: 'search template', pageSampleMess: page));
      } else {
        emit(state.copyWith(templates: data, status: Status.success, mess: 'search template', pageSampleMess: page));
      }
    } on Exception catch (e) {
      log("getTemplateMessage Exception $e");
      if (enableShortcut) {
        return [];
      } else {
        emit(state.copyWith(templates: [], status: Status.success, mess: 'template empty', pageSampleMess: page));
      }
      // TODO
    }
  }

  Future sendMessage(ChatMessage chat, String message, String typeChat) async {
    // if (state.isSended == false) {
    emit(state.copyWith(isSended: true));
    imagesSending = state.imageList.toList();

    _socket.sendMessage(chat, message, state.imageList, typeChat);
    if (message != state.content) {
      emit(state.copyWith(content: '', mess: 'clear content'));
    }
    if (state.imageList.isNotEmpty) {
      // onSendImage(keyId: chat.id_key, files: state.imageList.first, channel: chat.channel, idPage: chat.id_page);
    }
    emit(state.copyWith(imageList: [], mess: 'clear images'));
    // }
  }

//send file to server
  onSendImage({String? idPage, String? keyId, String? channel, required File files}) async {
    await _chatPageRepository.onSendImage(channel: channel, files: files, idPage: idPage, keyId: keyId);
  }

  Future fetchTicketClose({required String id}) async {
    try {
      await ticketRepo.fetchTicketDetailCloseChat(id).then((value) {
        emit(state.copyWith(ticket: value, idTicket: state.idTicket = true, status: Status.success));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(idTicket: false, status: Status.success));
      });
    } on AppException catch (e, st) {
      log('=====Exception from fetch ticket close Chat====>$e, stacktrace==>  $st');
    }
  }

  static bool isDispose = false;
  String? idChat;
  Future initData(ChatMessage chats,
      {List<ChatMessage>? dataChat = const [], bool isFromFCM = false, int countNewChat = -1, String? typeChat}) async {
    //currentDetailChat
    isDispose = false;
    ChatCubit.isContextDetail = true;

    idChat = chats.id.toString();
    var dd = PreferenceUtils.getString('newChat') ?? "";
    //change seen
    if (dd.isNotEmpty) {
      List<ChatMessage> data = ChatMessage.decode(dd);
      await fetchData(
          isFromFCM: isFromFCM,
          id: chats.channel == 'chat' && chats.id_channel.isNotEmpty ? chats.id_channel : chats.id_key,
          dataChat: data,
          typeChat: typeChat,
          channel: chats.channel,
          flag: chats.flag);
      // await initNewChat(data, id, countNewChat);
    } else {
      await fetchData(
          isFromFCM: isFromFCM,
          id: chats.channel == 'chat' && chats.id_channel.isNotEmpty ? chats.id_channel : chats.id_key,
          dataChat: [],
          typeChat: typeChat,
          channel: chats.channel,
          flag: chats.flag);
    }
    await IsarService().changeSeenChatMessage("${chats.id}");
    // if (isDispose) return;
    emit(state.copyWith(chatSolved: chats.flag == 1 ? true : false));
  }

  Future<bool> checkTimeChat(String idChat) async {
    return await IsarService().getDetailChat(idChat, []).then((value) {
      if (value.isNotEmpty) {
        int inputTimestamp = value.first.datecreate;
        DateTime inputDateTime =
            DateTime.fromMillisecondsSinceEpoch(inputTimestamp * 1000, isUtc: true); // Chuyển đổi đầu vào từ `timespand` sang đối tượng `DateTime`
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

  Future fetchData(
      {required String id,
      bool refresh = false,
      bool isFromFCM = false,
      bool isReload = false,
      List<ChatMessage> dataChat = const [],
      String? channel,
      String? typeChat,
      int flag = 0}) async {
    var values = await IsarService().getDetailChat(id, dataChat);

    if (values.isEmpty || isFromFCM) {
      lengthOffset = 10;
      print('isFromFCM $isFromFCM');
      emit(state.copyWith(status: Status.loading));
      try {
        await _chatPageRepository.fetchingMessage(1, id, typeChat, channel: channel).then((value) {
          var newData = ResponseMessage.fromJson(value);
          if (newData.data.chatData.data.first.data.isNotEmpty) {
            BaseMessenger itemLastBaseMess = newData.data.chatData.data.first.data.first;
            print('log reply chat notEmpty $itemLastBaseMess');

            //show hide sent widget
            emit(state.copyWith(sendByMe: itemLastBaseMess.reply == 1 ? 1 : 0, isSended: false, canLoadmore: true));
          }

          IsarService().saveData(newData.data);
          log('ID_CHAT1 ${newData.data}');
          fetchTicketClose(id: '${newData.data.idChat}');
          List<BaseMessenger> ds = filterElement(newData.data.chatData.data);
          var getId = newData.data.chatContact.id;
          //get id to call api activities
          int finalId = getId == 0 ? newData.data.idChatContact : getId;
          emit(state.copyWith(
            chatMessage: ds,
            data: newData.data,
            postFb: newData.data.commentInfo.postFb,
            status: Status.success,
            idContact: finalId,
            chatData: newData.data.chatData.data,
          ));
          int lengthChat = state.chatMessage.length;
          if (lengthChat >= newData.data.total || newData.data.total <= 10) {
            emit(state.copyWith(isSended: false, sendByMe: 0, canLoadmore: false));
            // emit(state.copyWith(isSended: false, sendByMe: 0, chatEmpty: true));
          } else {
            emit(state.copyWith(canLoadmore: true));
          }
          if (state.chatMessage.isNotEmpty) {
            var lastDateSend = state.chatMessage.firstWhere((element) => element.reply == 0); //1721009521
            if (!isWithinSevenDays(lastDateSend.datecreate) && channel == 'facebook' && typeChat == 'inbox' || channel == 'facebook' && flag == 1) {
              emit(state.copyWith(isBlockSendMessFB: true, isSended: false, sendByMe: 0));
            } else {
              emit(state.copyWith(isBlockSendMessFB: false));
            }
          }
        }).onError((String error, stackTrace) {
          print(stackTrace);
          emit(state.copyWith(status: Status.failure, mess: error));
        });
      } on AppException catch (e) {
        print('logcat $e');
        tryCatchError(e);
      }
    }
    // if (isReload == true) {
    //   try {
    //     await _chatPageRepository.fetchingMessage(1, id, typeChat).then((value) {
    //       var newData = ResponseMessage.fromJson(value);
    //       if (newData.data.to < 10 || newData.data.total <= 10) {
    //         emit(state.copyWith(canLoadmore: false));
    //       }
    //       IsarService().saveData(newData.data);
    //       log('ID_CHAT ${newData.data}');
    //       try {
    //         fetchTicketClose(id: '${newData.data.idChat}');
    //       } on AppException catch (e) {
    //         tryCatchError(e);
    //       }
    //       emit(state.copyWith(
    //           data: newData.data,
    //           status: Status.success,
    //           chatContact: newData.data.chatContact,
    //           chatData: newData.data.chatData.data));
    //     }).onError((String error, stackTrace) {
    //       print(stackTrace);
    //       emit(state.copyWith(status: Status.failure, mess: error));
    //     });
    //   } on AppException catch (e) {
    //     tryCatchError(e);
    //   }
    // }
    else if (values.isNotEmpty) {
      lengthOffset = values.length;
      // print('%length isNotEmpty $lengthOffset');
      var results = values.map((e) => ChatDataChild(data: [e])).toList();
      if (results.first.data.first.reply == 1) {
        //user =0 , me = 1
        emit(state.copyWith(status: Status.success, sendByMe: 1, isSended: false));
      } else {
        emit(state.copyWith(status: Status.success, sendByMe: 0, isSended: false));
      }
      List<BaseMessenger> ds = filterElement(results);
      emit(state.copyWith(status: Status.success, chatData: results, chatMessage: ds));
      await IsarService().getDataById(id).then((value) {
        emit(state.copyWith(data: value, status: Status.success, idContact: value.chatContact.id));
        try {
          fetchTicketClose(id: '${value.idChat}');
        } on AppException catch (e) {
          tryCatchError(e);
        }
      });
      emit(state.copyWith(canLoadmore: false));
      bool input = await checkTimeChat(id);

      ///Call Api to update Unread to Read
      // var now = DateTime.now();
      // int microsecondsSinceEpoch = now.microsecondsSinceEpoch;
      // int nanosecondsSinceEpoch = microsecondsSinceEpoch * 1000;
      // String output = nanosecondsSinceEpoch.toString().substring(0, 10);
      // int date = int.parse(output);
      int offset = 0;
      // if (typeChat == 'liveChat' || typeChat == 'zalo') {
      //   params = state.chatMessage.length;
      // } else {
      //   params = date;
      // }

      await _chatPageRepository.fetchMessageLoadMore(id, offset, typeChat, channel);
      if (input == false) {
        //"thời gian không hợp lệ"
        lengthOffset = values.length;
        emit(state.copyWith(loadChatCheckTime: true));
        try {
          await _chatPageRepository.fetchMessageLoadMore(id, offset, typeChat, channel).then((value) {
            var newData = ResponseMessage.fromJson(value);
            IsarService().saveData(newData.data);
            log('ID_CHAT2 ${newData.data}');
            // fetchTicketClose(id: '${newData.data.idChat}');
            if (newData.data.chatData.data.isNotEmpty) {
              IsarService().getDetailChat(id, dataChat).then((values) {
                emit(state.copyWith(status: Status.success, chatData: []));
                var results = values.map((e) => ChatDataChild(data: [e])).toList();
                List<BaseMessenger> ds = filterElement(newData.data.chatData.data);
                emit(state.copyWith(
                    data: newData.data,
                    status: Status.success,
                    chatMessage: ds,
                    idContact: newData.data.chatContact.id,
                    chatData: results,
                    loadChatCheckTime: false));
              });

              int lengthChat = state.chatMessage.length;
              if (lengthChat >= newData.data.total || newData.data.total <= 10) {
                emit(state.copyWith(canLoadmore: false));
              } else {
                emit(state.copyWith(canLoadmore: true));
              }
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
    }
  }

  bool isWithinSevenDays(int timespan) {
    DateTime currentTime = DateTime.now();
    DateTime comparisonTime = DateTime.fromMillisecondsSinceEpoch(timespan * 1000);
    // Sử dụng Duration để kiểm tra khoảng cách 7 ngày
    return currentTime.difference(comparisonTime) <= const Duration(days: 7);
  }

  List<BaseMessenger> filterElement(List<ChatDataChild> newData) {
    List<BaseMessenger> ds = [];
    for (var item in newData) {
      for (var index in item.data) {
        ds.add(index);
      }
    }
    return ds;
  }

  void tryCatchError(AppException e) {
    if (e is TimeOutException) {
      // emit(state.copyWith(status: Status.handleByStatusCode, mess: 'TimeOutException', canLoadmore: false));
    } else if (e is NoInternet) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'NoInternet', canLoadmore: false, isHideMoreAction: true));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'PageNotFoundException', canLoadmore: false, isHideMoreAction: true));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'ManyRequestException', canLoadmore: false));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'UnauthorisedException', canLoadmore: false));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: Status.handleByStatusCode, mess: 'BadRequestException', canLoadmore: false));
    }
  }

  Future<void> initNewChat(List<ChatMessage> inputChat, String idkey, int countNewChat) async {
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
      emit(state.copyWith(status: Status.success, chatMessage: dataNew));
    });
    var data = PreferenceUtils.getString('newChat') ?? "";
    List<ChatMessage> value = ChatMessage.decode(data);
    List<ChatMessage> newData = [];
    for (var i in value) {
      if (i.id_key != idkey) {
        newData.add(i);
      }
    }
    List<ChatMessage> data2 = ChatCubit.chatsOriginal;
    for (var i in value) {
      data2.removeWhere((element) {
        return element.id != i.id;
      });
    }
    String output = ChatMessage.encode(newData);
    PreferenceUtils.setString("newChat", output);
  }

  //delete chat remove At
  void handleRemoveElementChat(int index, BaseMessenger item) async {
    List<BaseMessenger> listData = state.chatMessage.toList();
    listData.removeAt(index);
    emit(state.copyWith(chatMessage: listData));
    var removeRs = await _chatPageRepository.removeItemChat(item.commentId);
    await IsarService().deleteChatMessage(item.idKey);
    log('Removed $removeRs');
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
          state.chatMessage.insert(0, data);
          emit(state.copyWith(mess: 'add tag success', status: Status.success, timeUpdate: "${DateTime.now()}", chatMessage: state.chatMessage));
          // await fetchData(id: idChat ?? "", isReload: false, dataChat: []);
          emit(state.copyWith(mess: '', status: Status.success));
        }
      } on AppException catch (e) {
        print('Exception updateMessPins $e');
      }
    }
  }

  //delete mess pined
  Future removeMessPined(String idMess) async {
    await _chatPageRepository.removePined(idMess).then((value) async {
      if (value) {
        var itemChat = BaseMessenger(message: "<b>Đỗ Ngọc Hoàng  Hân </b> đã bỏ ghim 1 tin nhắn.", reply: 2);
        state.chatMessage.insert(0, itemChat);
        emit(state.copyWith(mess: 'add tag success', status: Status.success, timeUpdate: "${DateTime.now()}", chatMessage: state.chatMessage));
        emit(state.copyWith(mess: '', status: Status.success));
        // await fetchData(id: idChat ?? "", isReload: false, dataChat: []);
        //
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

  bool getCurrentStateLoadMore() {
    log('current state CanLoadmore ${state.canLoadmore}');
    return state.canLoadmore;
  }

  Future fetchDetailLoadMore({required String id, bool refresh = false, String? type, String? channel}) async {
    if (isFirst == false) {
      isFirst = true;
    } else {
      lengthOffset = lengthOffset + 10;
    }
    var dataInput = state.chatMessage.length;
    // await IsarService().getDetailChatLoadMore(id, lengthOffset).then((value) async {
    // if (type == 'liveChat' || channel == 'chat') {
    //
    // } else {
    //   dataInput = state.chatMessage.last.datecreate;
    // }

    print('time last $dataInput title :${state.chatMessage.last.message}');
    await _chatPageRepository.fetchMessageLoadMore(id, dataInput, type, channel).then((value) {
      // ResponseMessage newData = ResponseMessage.fromJson(value);
      ChatData newData = ChatData.fromRawJson(value['data']['chat_data']);

      List<ChatDataChild> currentChat = state.chatData.toList();
      List<ChatDataChild> preChat = [
        ChatDataChild(data: [...state.chatMessage])
      ];

      currentChat = preChat;
      List<ChatDataChild> newMessage = [...currentChat, ...newData.data];
      Data newData2 = Data.fromRawJson(value['data']);
      List<BaseMessenger> ds = filterElement(newMessage);
      emit(state.copyWith(status: Status.success, chatData: newMessage, chatMessage: ds));
      // int to = newData2.to;
      int to = state.chatMessage.length;
      int total = newData2.total;
      if (to == total) {
        emit(state.copyWith(status: Status.success, canLoadmore: false));
      } else {
        emit(state.copyWith(status: Status.success, canLoadmore: true));
      }
    }).onError((String error, stackTrace) {
      print(stackTrace);
      emit(state.copyWith(status: Status.failure, mess: error));
    });
    // });
    print('%offset $lengthOffset');
  }

  void resetSentWidget(int senByMe, bool? isSent) {
    emit(state.copyWith(status: Status.success, sendByMe: senByMe, isSended: isSent, mess: "forward"));
  }

  Future onForWardLayout({String? name, BaseMessenger? forward}) async {
    final listChat = state.chatMessage.toList();
    if (forward != null) {
      listChat.insert(0, forward);
      emit(state.copyWith(status: Status.success, chatMessage: listChat));
    }
  }
}
