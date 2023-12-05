import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/preference_utils.dart';
import '../../screen/home_screen/home_screen.dart';
import '../../utils/app_string.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final SocketChat socket;
  int? result;
  static List<ChatMessage> outPuts = [];
  ChatCubit(this.socket) : super(ChatState()) {
    socket.connect();
    socket.listenCloseTab((data) {
      String idChat = data['id'];
      IsarService().nofitiCloseChat(idChat).then((value) async {
        final chats = await IsarService().getAllChatFromType('inbox');
        emit(state.copyWith(chats: chats));
      });
    });
    socket.listenMessages((messages) async {
      // fetchChats(refresh: false, index: state.index);
      if (state.status == StateStatus.loaded) {
        switch (state.index) {
          case 0:
            await IsarService().getAllChatFromType('inbox').then((chats) {
              emit(state.copyWith(chats: chats));
              if (mountedSocket == false) {
                outPuts.addAll(messages);
                String keyLocal = ChatMessage.encode(outPuts);
                PreferenceUtils.setString("newChat", keyLocal);

                for (var item in chats) {
                  if (messages.first.id_key == item.id_key) {
                    // chats.remove(item);
                    result;
                    result = 1 + item.countNew;
                    item.countNew = result ?? 0;
                    IsarService().saveAllChatMessage(data: item);
                    // chats.insert(0, messages.first.copyWith(countNew: result));
                    emit(state.copyWith(countNewChat: item.countNew));
                  }
                }
              }
            });
          case 1:
            final chats = await IsarService().getAllChatFromType('comment');
            emit(state.copyWith(chats: chats));
          case 2:
            final chats = await IsarService().getAllChatFromChannel();
            emit(state.copyWith(chats: chats));
          case 3:
            final chats = await IsarService().getChatFlag();
            emit(state.copyWith(chats: chats));
          default:
            final chats = await IsarService().getAllChatFromType('inbox');
            emit(state.copyWith(chats: chats));
        }
        emit(state.copyWith(status: StateStatus.loaded));
        // var msg = state.chats.toList();
        // // msg.removeWhere((element) {
        // //   print('key msg' + element.id_key);
        // //   print('key mess' + messages.id_key);
        // //   return element.id_key == messages.id_key;
        // // });
        // // await IsarService().checkDataExists(messages);
        // if (!messages.name.contains(AppString.textMiDesk)) {
        //   // emit(state.copyWith(status: StateStatus.loaded, chats: msg));
        //   for (var i in msg) {
        //     if (i.id_key == messages.id_key) {
        //       msg.remove(i);
        //       msg.insert(0, messages);
        //     }
        //     emit(state.copyWith(chats: msg, status: StateStatus.loaded));
        //   }
        // }
      }
    });
    socket.listenMessage((p0) {});
    // IsarService().openDB().then((value) {
    //   value.chatMessages.watchLazy(fireImmediately: true).listen((event) async {
    //         final chats = await IsarService().getAllChatFromInbox('inbox');
    //         emit(state.copyWith(chats: chats, status: StateStatus.loaded));
    //   });
    // });
  }

  int numPage = 0;
  void loadMoreChats() async {
    int page0 = PreferenceUtils.getInt('page0') ?? 1;
    int page1 = PreferenceUtils.getInt('page1') ?? 1;
    int page2 = PreferenceUtils.getInt('page2') ?? 1;
    int page3 = PreferenceUtils.getInt('page3') ?? 1;
    int pageInput = 0;
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    } else {
      switch (state.index) {
        case 0:
          page0 = page0 + 1;
          PreferenceUtils.setInt('page0', page0);
          page0 = PreferenceUtils.getInt('page0') ?? page0;

          pageInput = page0;
          break;
        case 1:
          page1 = page1 + 1;
          PreferenceUtils.setInt('page1', page1);
          page1 = PreferenceUtils.getInt('page1') ?? 1;

          pageInput = page1;
          break;
        case 2:
          page2 = page2 + 1;
          PreferenceUtils.setInt('page2', page2);
          page2 = PreferenceUtils.getInt('page2') ?? 1;
          print('data page2 $page2');
          pageInput = page2;
          break;
        case 3:
          page3 = page3 + 1;
          PreferenceUtils.setInt('page3', page3);
          page3 = PreferenceUtils.getInt('page3') ?? 1;
          print('data page3 $page3');
          pageInput = page3;
          break;
      }
      print('data input number $pageInput');
      // emit(state.copyWith(page: state.page + 1));
      await ChatRepository()
          .fetchChat(page: pageInput, index: state.index)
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

        if (lengthTo == lengthTotal) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        emit(state.copyWith(
            status: StateStatus.loaded,
            chats: [...state.chats, ...data],
            page: state.page));
      }).onError((String error, stackTrace) {
        emit(state.copyWith(status: StateStatus.failure, mess: error));
      });
    }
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

  Future fetchChats({required int index, bool? first}) async {
    int page = 1;
    emit(state.copyWith(page: 1));
    if (index == 0) {
      if (state.firstInbox == false) {
        await ChatRepository()
            .fetchChat(page: page, index: 0)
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
          print("data from fetch firstInbox $response");
          if (to == total) {
            emit(state.copyWith(canLoadmore: false));
          } else {
            emit(state.copyWith(canLoadmore: true));
          }
          emit(state.copyWith(firstInbox: true));
          await Future.delayed(Duration.zero, () {
            handleLogicInbox(page, first);
          });
        });
      } else if (state.firstInbox == true) {
        handleLogicInbox(page, first);
      }
    } else if (index == 1) {
      if (state.firstComment == false) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 1).then((response) async {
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
          emit(state.copyWith(firstComment: true));
          await Future.delayed(Duration.zero, () {
            handleLogicComment(page);
          });
        });
      } else if (state.firstComment == true) {
        handleLogicComment(page);
      }
    } else if (index == 2) {
      if (state.firstLChat == false) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 2).then((response) async {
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
          emit(state.copyWith(firstLChat: true));
          await Future.delayed(Duration.zero, () {
            handleLogicChat(page);
          });
        });
      } else if (state.firstLChat == true) {
        handleLogicChat(page);
      }
    } else if (index == 3) {
      getChatsSolved(page, index);
    }
  }

  void handleLogicChat(int page) {
    IsarService().getAllChatFromChannel().then((value) async {
      if (value.isNotEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        log('when not first getAllChatFromChannel $value');
        emit(state.copyWith(
            chats: value, status: StateStatus.loaded, canLoadmore: false));
      } else if (value.isEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 2).then((response) async {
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
              status: StateStatus.loaded, canLoadmore: false, chats: value));
        });
      }
    });
  }

  void handleLogicComment(int page) {
    IsarService().getAllChatFromComment('comment').then((value) async {
      if (value.isNotEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        log('when not first comment $value');
        emit(state.copyWith(
            chats: value, status: StateStatus.loaded, canLoadmore: false));
      } else if (value.isEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 1).then((response) async {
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
              status: StateStatus.loaded, canLoadmore: false, chats: value));
        });
      }
    });
  }

  void handleLogicInbox(int page, bool? first) {
    IsarService().getAllChatFromType('inbox').then((value) async {
      if (value.isEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        ChatRepository().fetchChat(page: page, index: 0).then((response) async {
          response['data']['data'] != null
              ? (response['data']['data'] as List)
                  .map((e) => ChatMessage.fromRawJson(e))
                  .toList()
              : (response['data']['data']);
          int total = response['data']['total'];
          int to = (response['data']['to']) != null
              ? response['data']['to']
              : response['data']['total'];
          print("data from fetch isEmpty $value");
          if (to == total) {
            emit(state.copyWith(canLoadmore: false));
          } else {
            emit(state.copyWith(canLoadmore: true));
          }
        });
        emit(state.copyWith(status: StateStatus.loaded, chats: value));
      } else if (value.isNotEmpty) {
        if (first == true) {
          fetchChatUnRead().then((dataa) async {
            IsarService().getAllChatFromType('inbox').then((values) {
              emit(state.copyWith(chats: values, status: StateStatus.loaded));
              log('check data when chats NotEmptys fetchChatUnRead $values');
            });
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        } else if (first == false) {
          IsarService().getAllChatFromType('inbox').then((values) {
            print('when not first $values');
            emit(state.copyWith(chats: values, status: StateStatus.loaded));
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        }
      }
    });
  }

  void getChatsSolved(int page, int index) async {
    if (state.firstSolved == false) {
      emit(state.copyWith(status: StateStatus.loadingShadow));
      await ChatRepository()
          .fetchChat(page: page, index: index)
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
            status: StateStatus.loaded, canLoadmore: false, firstSolved: true));
        await Future.delayed(Duration.zero, () {
          IsarService().checkTime();
          handleLogicSovled2(page, index);
        });
      });
    } else if (state.firstSolved == true) {
      IsarService().checkTime();
      handleLogicSovled(page, index);
    }
  }

  void handleLogicSovled(int page, int index) {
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
          emit(state.copyWith(status: StateStatus.loaded, canLoadmore: false));
          IsarService().getChatFlag().then((value) {
            if (value.isNotEmpty) {
              emit(state.copyWith(
                  chats: values,
                  status: StateStatus.loaded,
                  canLoadmore: false));
            } else {
              emit(state.copyWith(
                  chats: [], status: StateStatus.loaded, canLoadmore: false));
            }
          });
        });
      }
    });
  }

  void handleLogicSovled2(int page, int index) {
    IsarService().getChatFlag().then((values) async {
      if (values.isNotEmpty) {
        emit(state.copyWith(
            chats: values, status: StateStatus.loaded, canLoadmore: false));
        log('1check data when chats NotEmptys $values');
      } else if (values.isEmpty) {
        emit(state.copyWith(
            status: StateStatus.loaded, canLoadmore: false, chats: []));
      }
    });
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
        .fetchChat(value: data, index: state.index)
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
