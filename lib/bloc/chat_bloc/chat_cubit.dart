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
        msg.removeWhere((element) {
          print('key msg' + element.id_key);
          print('key mess' + messages.id_key);
          return element.id_key == messages.id_key;
        });
        IsarService().checkDataExists(messages);
        // if (!messages.name.contains(AppString.textMiDesk)) {
        msg.insert(0, messages);
        emit(state.copyWith(status: StateStatus.loaded, chats: msg));
        // }
      } // handle logic refresh id chat
    });
  }
  void loadMoreChats() async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    }
    emit(state.copyWith(page: state.page + 1));
    print('pageToInt ${state.page}');
    await ChatRepository()
        .fetchChat(
      page: state.page,
      index: state.index,
    )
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

  Future fetchChatLocal() async {
    IsarService isars = IsarService<List<ChatMessage>>();
    await isars.openDB();
    var newData = await isars.getAllChat();
    log('data local ' + newData.toString());
    emit(state.copyWith(chats: newData, status: StateStatus.loaded));
  }

  Future resultApiFromIndex(int page, int index) async {
    ChatRepository().fetchChat(page: page, index: index).then((response) async {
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
      for (var item in newData) {
        await IsarService().checkDataExists(item);
      }
      inbox = newData;
      comment = newData;
      emit(state.copyWith(chats: newData, status: StateStatus.loaded));
      log('check data when chats Empty $newData');
    });
  }

  List<ChatMessage> inbox = [];
  List<ChatMessage> comment = [];
  List<ChatMessage> inbox1 = [];
  List<ChatMessage> inbox2 = [];
  fetchChatInbox() {
    emit(state.copyWith(status: StateStatus.loaded, chats: inbox));
  }

  fetchChatComment() {
    emit(state.copyWith(status: StateStatus.loaded, chats: comment));
  }

  Future fetchChats(
      {bool refresh = false, int index = 0, bool shadow = false}) async {
    int page = 1;
    emit(state.copyWith(page: 1));
    inbox = [];
    comment = [];
    if (index == 0) {
      // if (refresh == false) {
      //   resultApiFromIndex(page, index).onError((String error, stackTrace) {
      //     emit(state.copyWith(status: StateStatus.failure, mess: error));
      //   });
      // } else {
      IsarService().getAllChatFromType('inbox').then((value) async {
        if (value.isNotEmpty) {
          inbox = value;
          emit(state.copyWith(chats: value, status: StateStatus.loaded));

          log('check data when chats NotEmptys $value');
        } else if (value.isEmpty) {
          // await IsarService().checkTimeChatGreaterCondition('inbox');
          emit(state.copyWith(status: StateStatus.loadingShadow));
          var oldChats = <ChatMessage>[];
          if (refresh == true) {
            emit(state.copyWith(
                status: StateStatus.loading, page: page, chats: oldChats));
          }
          if (shadow == true) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
          }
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
            for (var item in newData) {
              await IsarService().checkDataExists(item);
            }
            inbox = newData;
            emit(state.copyWith(chats: newData, status: StateStatus.loaded));
            log('check data when chats Empty $newData');
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        }
      });
      IsarService().getAllChatFromType('comment').then((value) async {
        if (value.isNotEmpty) {
          // emit(state.copyWith(chats: value, status: StateStatus.loaded));
          comment = value;
          log('check data when chats NotEmptys $value');
        } else if (value.isEmpty) {
          // await IsarService().checkTimeChatGreaterCondition('inbox');
          // emit(state.copyWith(status: StateStatus.loadingShadow));
          var oldChats = <ChatMessage>[];
          if (refresh == true) {
            emit(state.copyWith(
                status: StateStatus.loading, page: page, chats: oldChats));
          }
          if (shadow == true) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
          }
          ChatRepository()
              .fetchChat(page: page, index: 1)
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
            for (var item in newData) {
              await IsarService().checkDataExists(item);
            }
            comment = newData;
            log('check data when chats Empty $newData');
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        }
      });
    }
    // } else
    if (index == 1) {
      if (refresh == false) {
        resultApiFromIndex(page, index).onError((String error, stackTrace) {
          emit(state.copyWith(status: StateStatus.failure, mess: error));
        });
      } else {
        IsarService().getAllChatFromType('comment').then((value) async {
          if (value.isNotEmpty) {
            emit(state.copyWith(chats: value, status: StateStatus.loaded));
            log('check data when chats NotEmpty comment $value');
            // emit(state.copyWith(status: StateStatus.loadingShadow));
          } else if (value.isEmpty) {
            // await IsarService().checkTimeChatGreaterCondition('comment');=>check value >30days
            var oldChats = <ChatMessage>[];
            if (refresh == true) {
              emit(state.copyWith(
                  status: StateStatus.loading, page: page, chats: oldChats));
            }
            if (shadow == true) {
              emit(state.copyWith(status: StateStatus.loadingShadow));
            }
            resultApiFromIndex(page, index).onError((String error, stackTrace) {
              emit(state.copyWith(status: StateStatus.failure, mess: error));
            });
          }
        });
      }
    } else if (index == 2) {
      if (refresh == false) {
        resultApiFromIndex(page, index).onError((String error, stackTrace) {
          emit(state.copyWith(status: StateStatus.failure, mess: error));
        });
      } else {
        IsarService().getAllChatFromType('chat').then((value) async {
          if (value.isEmpty) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
            print('sddssd');
            resultApiFromIndex(page, index).onError((String error, stackTrace) {
              emit(state.copyWith(status: StateStatus.failure, mess: error));
            });
          } else {
            emit(state.copyWith(status: StateStatus.loadingShadow));
            await IsarService().checkTimeChatGreaterCondition('chat');
            emit(state.copyWith(chats: value, status: StateStatus.loaded));
            log('check data when chats  NotEmpty $value');
          }
        });
      }
    } else if (index == 3) {
      if (refresh == false) {
        resultApiFromIndex(page, index).onError((String error, stackTrace) {
          emit(state.copyWith(status: StateStatus.failure, mess: error));
        });
      } else {
        IsarService().getAllChatFromType('solved').then((value) async {
          if (value.isEmpty) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
            resultApiFromIndex(page, index).onError((String error, stackTrace) {
              emit(state.copyWith(status: StateStatus.failure, mess: error));
            });
          } else {
            await IsarService().checkTimeChatGreaterCondition('solved');
            emit(state.copyWith(chats: value, status: StateStatus.loaded));
            log('check data when chats  NotEmpty $value');
          }
        });
      }
    }
    // var nww = await IsarService().getAllChat();
    // log('dada check ' + nww.toString());
    // emit(state.copyWith(status: StateStatus.loaded, chats: nww));
    //call api update
    // await IsarService().checkTimeChatGreaterCondition();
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
