import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar/isar.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import '../../model/home/ticket/ticket/tags.dart';
import '../../utils/app_string.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final SocketChat socket;
  ChatCubit(this.socket) : super(ChatState()) {
    socket.connect();
    socket.listenMessages((messages) async {
      // fetchChats(refresh: false, index: state.index);
      if (state.status == StateStatus.loaded) {
        var msg = state.chats.toList();
        // msg.removeWhere((element) {
        //   print('key msg' + element.id_key);
        //   print('key mess' + messages.id_key);
        //   return element.id_key == messages.id_key;
        // });
        // await IsarService().checkDataExists(messages);
        if (!messages.name.contains(AppString.textMiDesk)) {
          // emit(state.copyWith(status: StateStatus.loaded, chats: msg));
          for (var i in msg) {
            if (i.id_key == messages.id_key) {
              msg.remove(i);
              msg.insert(0, messages);
            }
            emit(state.copyWith(chats: msg, status: StateStatus.loaded));
          }
        } // handle logic refresh id chat
      }
    });
    // IsarService().openDB().then((value) {
    //   value.chatMessages.watchLazy(fireImmediately: true).listen((event) async {
    //     switch (state.type) {
    //       case 'inbox':
    //         final chats = await IsarService().getAllChatFromInbox('inbox');
    //         emit(state.copyWith(chats: chats, status: StateStatus.loaded));
    //       case 'comment':
    //         final chats = await IsarService().getAllChatFromComment('comment');
    //         emit(state.copyWith(chats: chats, status: StateStatus.loaded));
    //       case 'chat':
    //         final chats = await IsarService().getAllChatFromChannel('chat');
    //         emit(state.copyWith(chats: chats, status: StateStatus.loaded));
    //       default:
    //         final chats = await IsarService().getChatFlag();
    //         emit(state.copyWith(chats: chats, status: StateStatus.loaded));
    //     }
    //   });
    // });
  }
  void loadMoreChats() async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));
    print('pageToInt ${state.page}');
    await ChatRepository()
        .fetchChat(page: state.page, index: state.index)
        .then((value) async {
      List<ChatMessage> data = value['data']['data'] != null
          ? (value['data']['data'] as List)
              .map((e) => ChatMessage.fromRawJson(e))
              .toList()
          : [];

      int lengthTotal = value['data']['total'];
      int lengthTo = (value['data']['to']) != null
          ? value['data']['to']
          : value['data']['total'];
      emit(state.copyWith(
          status: StateStatus.loaded,
          chats: [...state.chats, ...data],
          canLoadmore: true,
          page: state.page));

      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
    }).onError((String error, stackTrace) {
      emit(state.copyWith(status: StateStatus.failure, mess: error));
    });
  }

  changeIndex(int index) {
    emit(state.copyWith(index: index));
    print('index ${state.index}');
  }

  Future fetchChatUnRead() async {
    ChatRepository().fetchChatUnRead().then((response) async {
      return response['data']['data'] != null
          ? (response['data']['data'] as List)
              .map((e) => ChatMessage.fromRawJson(e))
              .toList()
          : (response['data']['data']);
    });
  }

  fetchChatss() {
    IsarService().getAllChatFromInbox('inbox').then((value) async {
      if (value.isNotEmpty) {
        // await IsarService().checkTimeChatGreaterCondition('comment');
        log('when not first comment $value');
        emit(state.copyWith(
            chats: value, status: StateStatus.loaded, canLoadmore: false));
      }
    });
  }

  Future fetchChats({required int index, bool? first}) async {
    int page = 1;
    emit(state.copyWith(page: 1));
    if (index == 0) {
      IsarService().getAllChatFromInbox('inbox').then((value) async {
        if (value.isNotEmpty) {
          if (first == true) {
            fetchChatUnRead().then((data) async {
              resultFromIndex(page, index, 'inbox');
              // emit(state.copyWith(chats: value, status: StateStatus.loaded));
            }).onError((String error, stackTrace) {
              emit(state.copyWith(status: StateStatus.failure, mess: error));
            });
            emit(state.copyWith(chats: value, status: StateStatus.loaded));
            log('check data when chats NotEmptys fetchChatUnRead $value');
          } else if (first == false) {
            resultFromIndex(page, index, 'inbox')
                .onError((String error, stackTrace) {
              emit(state.copyWith(status: StateStatus.failure, mess: error));
            });
          }
          print('when not first $value');
          emit(state.copyWith(chats: value, status: StateStatus.loaded));
        } else if (value.isEmpty) {
          emit(state.copyWith(status: StateStatus.loadingShadow));
          ChatRepository()
              .fetchChat(page: page, index: 0)
              .then((response) async {
            var newData = response['data']['data'] != null
                ? (response['data']['data'] as List)
                    .map((e) => ChatMessage.fromRawJson(e))
                    .toList()
                : (response['data']['data']);
            int total = response['data']['total'];
            int to = (response['data']['to']) != null
                ? response['data']['to']
                : response['data']['total'];
            print("data from fetch $response");
            if (to == total) {
              emit(state.copyWith(canLoadmore: false));
            } else {
              emit(state.copyWith(canLoadmore: true));
            }
            emit(state.copyWith(status: StateStatus.loaded, chats: newData));
          });
        }
      });
    } else if (index == 1) {
      if (state.firstComment == false) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 1).then((response) async {
          var newData = response['data']['data'] != null
              ? (response['data']['data'] as List)
                  .map((e) => ChatMessage.fromRawJson(e))
                  .toList()
              : (response['data']['data']);
          int total = response['data']['total'];
          int to = (response['data']['to']) != null
              ? response['data']['to']
              : response['data']['total'];
          print("data from fetch $response");
          if (to == total) {
            emit(state.copyWith(canLoadmore: false));
          } else {
            emit(state.copyWith(canLoadmore: true));
          }
          emit(state.copyWith(
              status: StateStatus.loaded,
              canLoadmore: false,
              firstComment: true,
              chats: newData));
        });
      } else {
        IsarService().getAllChatFromComment('comment').then((value) async {
          if (value.isNotEmpty) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
            // await IsarService().checkTimeChatGreaterCondition('comment');
            log('when not first comment $value');
            emit(state.copyWith(
                chats: value, status: StateStatus.loaded, canLoadmore: false));
          } else if (value.isEmpty) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
            ChatRepository()
                .fetchChat(page: page, index: 1)
                .then((response) async {
              response['data']['data'] != null
                  ? (response['data']['data'] as List)
                      .map((e) => ChatMessage.fromRawJson(e))
                      .toList()
                  : (response['data']['data']);
              int total = response['data']['total'];
              int to = (response['data']['to']) != null
                  ? response['data']['to']
                  : response['data']['total'];
              print("data from fetch $response");
              if (to == total) {
                emit(state.copyWith(canLoadmore: false));
              } else {
                emit(state.copyWith(canLoadmore: true));
              }
              emit(state.copyWith(
                  status: StateStatus.loaded, canLoadmore: false));
            });
          }
        });
      }
    } else if (index == 2) {
      if (state.firstLChat == false) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 2).then((response) async {
          var datas = response['data']['data'] != null
              ? (response['data']['data'] as List)
                  .map((e) => ChatMessage.fromRawJson(e))
                  .toList()
              : (response['data']['data']);
          int total = response['data']['total'];
          int to = (response['data']['to']) != null
              ? response['data']['to']
              : response['data']['total'];
          print("data from fetch $response");
          if (to == total) {
            emit(state.copyWith(canLoadmore: false));
          } else {
            emit(state.copyWith(canLoadmore: true));
          }
          emit(state.copyWith(
              status: StateStatus.loaded,
              canLoadmore: false,
              chats: datas,
              firstLChat: true));
        });
      } else {
        IsarService().getAllChatFromChannel('chat').then((value) async {
          if (value.isNotEmpty) {
            log('when not first chat $value');
            emit(state.copyWith(
                chats: value, status: StateStatus.loaded, canLoadmore: false));
          } else if (value.isEmpty) {
            // emit(state.copyWith(status: StateStatus.loadingShadow));
            // await IsarService().checkTimeChatGreaterCondition('inbox');
            ChatRepository()
                .fetchChat(page: page, index: 2)
                .then((response) async {
              response['data']['data'] != null
                  ? (response['data']['data'] as List)
                      .map((e) => ChatMessage.fromRawJson(e))
                      .toList()
                  : (response['data']['data']);
              int total = response['data']['total'];
              int to = (response['data']['to']) != null
                  ? response['data']['to']
                  : response['data']['total'];
              print("data from fetch $response");
              if (to == total) {
                emit(state.copyWith(canLoadmore: false));
              } else {
                emit(state.copyWith(canLoadmore: true));
              }
            });
          }
        });
      }
    } else if (index == 3) {
      getChatsSolved(page, index, first: true);
    }
    // var nww = await IsarService().getAllChat();
    // log('dada check ' + nww.toString());
    // emit(state.copyWith(status: StateStatus.loaded, chats: nww));
    // call api update
    // await IsarService().checkTimeChatGreaterCondition();
  }

  void getChatsSolved(int page, int index, {bool first = false}) {
    if (state.firstSolved == false) {
      emit(state.copyWith(status: StateStatus.loadingShadow));
      ChatRepository()
          .fetchChat(page: page, index: index)
          .then((response) async {
        var newData = response['data']['data'] != null
            ? (response['data']['data'] as List)
                .map((e) => ChatMessage.fromRawJson(e))
                .toList()
            : (response['data']['data']);
        int total = response['data']['total'];
        int to = (response['data']['to']) != null
            ? response['data']['to']
            : response['data']['total'];
        print("data from fetch $response");
        if (to == total) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        emit(state.copyWith(
            status: StateStatus.loaded,
            canLoadmore: false,
            firstSolved: true,
            chats: newData));
      });
    } else {
      IsarService().getChatFlag().then((values) async {
        if (values.isNotEmpty) {
          emit(state.copyWith(
              chats: values, status: StateStatus.loaded, canLoadmore: false));
          log('1check data when chats NotEmptys $values');
        } else if (values.isEmpty) {
          emit(state.copyWith(status: StateStatus.loadingShadow));
          ChatRepository()
              .fetchChat(page: page, index: index)
              .then((response) async {
            var newData = response['data']['data'] != null
                ? (response['data']['data'] as List)
                    .map((e) => ChatMessage.fromRawJson(e))
                    .toList()
                : (response['data']['data']);
            int total = response['data']['total'];
            int to = (response['data']['to']) != null
                ? response['data']['to']
                : response['data']['total'];
            print("data from fetch $response");
            if (to == total) {
              emit(state.copyWith(canLoadmore: false));
            } else {
              emit(state.copyWith(canLoadmore: true));
            }
            emit(
                state.copyWith(status: StateStatus.loaded, canLoadmore: false));
          });
        }
      });
    }
  }

  Future resultFromIndex(int page, int index, String condition,
      {bool isComment = false}) {
    return IsarService().getAllChatFromType(condition).then((data) async {
      if (data.isNotEmpty) {
        emit(state.copyWith(
            chats: data, status: StateStatus.loaded, canLoadmore: false));
        log('check data when chats NotEmptys $data');
      } else if (data.isEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 0).then((response) async {
          var newData = response['data']['data'] != null
              ? (response['data']['data'] as List)
                  .map((e) => ChatMessage.fromRawJson(e))
                  .toList()
              : (response['data']['data']);
          int total = response['data']['total'];
          int to = (response['data']['to']) != null
              ? response['data']['to']
              : response['data']['total'];
          print("data from fetch $response");
          if (to == total) {
            emit(state.copyWith(canLoadmore: false));
          } else {
            emit(state.copyWith(canLoadmore: true));
          }
          emit(state.copyWith(chats: newData, status: StateStatus.loaded));
        });
      }
    });
  }

  deleteAll() async {
    var nww = await IsarService().deleteAll();
    log('dada check ' + nww.toString());
    emit(state.copyWith(status: StateStatus.loaded, chats: nww));
  }

  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(status: StateStatus.loading));

    ChatRepository()
        .fetchChat(dataSearch: data, index: state.index)
        .then((newsChat) {
      List<ChatMessage> data = newsChat['data']['data'] != null
          ? (newsChat['data']['data'] as List)
              .map((e) => ChatMessage.fromRawJson(e))
              .toList()
          : [];

      int lengthTo = (newsChat['data']['to']) != null
          ? newsChat['data']['to']
          : newsChat['data']['total'];
      int lengthTotal = newsChat['data']['total'];

      if (lengthTo == lengthTotal) {
        emit(state.copyWith(canLoadmore: false));
      } else {
        emit(state.copyWith(canLoadmore: true));
      }
      if (data.isEmpty || data == []) {
        emit(state.copyWith(
            status: StateStatus.searchFailure,
            mess: AppString.textSearchFailNameContact,
            canLoadmore: false));
      }
      emit(
        state.copyWith(
            status: StateStatus.loaded, chats: data, page: state.page),
      );
    }).onError((String error, stackTrace) {
      emit(state.copyWith(
          status: StateStatus.searchFailure,
          mess: AppString.textSearchFailNameContact,
          canLoadmore: false));
    });
  }
}
