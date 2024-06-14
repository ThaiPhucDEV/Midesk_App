import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/screen/chat/chat_screen.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../../model/chat/paramsChat.dart';
import '../../screen/home_screen/home_screen.dart';
import '../../utils/app_string.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  late SocketChat socket;
  ChatRepository chatRepo = ChatRepository();
  int? result;
  static List<ChatMessage> outPuts = [];
  bool loadingShimmer = false;
  int numPage = 0;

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
            await IsarService().getAllChatFromType('inbox').then((chats) async {
              bool isEqual = false;
              if (mountedSocket == false) {
                // outPuts.addAll(messages);
                // String keyLocal = ChatMessage.encode(outPuts);
                // PreferenceUtils.setString("newChat", keyLocal);
                for (var item in state.chats) {
                  if (messages.last.id_key == item.id_key) {
                    isEqual = true;
                    // chats.remove(item);
                    print('equal ${item.id_key}');
                    result = 1 + item.countNew;
                    item.countNew = result ?? 0;
                    await IsarService().saveAllChatMessage(data: item);
                    List<ChatMessage> payloads = state.chats.toList();
                    List<ChatMessage> response = [];
                    payloads.remove(item);
                    response = payloads;
                    response.insert(
                        0,
                        messages.last.copyWith(
                            message: messages.last.message,
                            name: item.name,
                            avatar: item.avatar,
                            reply: messages.first.reply == 1 ? 1 : 0,
                            assign_name: item.assign_name,
                            countNew: 1));
                    emit(state.copyWith(chats: response, countNewChat: 1, status: StateStatus.loaded));
                    // state.chats.insert(
                    //     0,
                    //     messages.last.copyWith(
                    //         message: messages.last.message, name: item.name, avatar: item.avatar, assign_name: item.assign_name));
                    // if(messages.fi)
                  }
                }
                emit(state.copyWith(chats: state.chats, countNewChat: 1, status: StateStatus.loaded));
                if (isEqual == false) {
                  print('call api first if dont exists');
                  await fetchChats(index: 0, first: false, isBackChat: true);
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
            print('check chat flag $chats');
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

  void resetState() {
    emit(ChatState());
  }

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
        // case 0:
        //   page0 = page0 + 1;
        //   PreferenceUtils.setInt('page0', page0);
        //   page0 = PreferenceUtils.getInt('page0') ?? page0;
        //
        //   pageInput = page0;
        //   break;
        // case 1:
        //   page1 = page1 + 1;
        //   PreferenceUtils.setInt('page1', page1);
        //   page1 = PreferenceUtils.getInt('page1') ?? 1;
        //
        //   pageInput = page1;
        //   break;
        // case 2:
        //   page2 = page2 + 1;
        //   PreferenceUtils.setInt('page2', page2);
        //   page2 = PreferenceUtils.getInt('page2') ?? 1;
        //   print('data page2 $page2');
        //   pageInput = page2;
        //   break;
        // case 3:
        //   page3 = page3 + 1;
        //   PreferenceUtils.setInt('page3', page3);
        //   page3 = PreferenceUtils.getInt('page3') ?? 1;
        //   print('data page3 $page3');
        //   pageInput = page3;
        //   break;
      }
      // emit(state.copyWith(status: StateStatus.loadingShadow));
      print('data input number $pageInput');
      // emit(state.copyWith(page: state.page + 1));
      List<ChatMessage> data = await fetchChatFromNetwork(isLoadmore: state.canLoadmore, index: state.index);
      emit(state.copyWith(status: StateStatus.loaded, chats: [...state.chats, ...data], page: state.page));
    }
  }

  changeIndex(int index) {
    emit(state.copyWith(index: index));
    print('index ${state.index}');
  }

  Future fetchChatUnRead() async {
    try {
      await chatRepo.fetchChatUnRead().then((response) async {
        return response['data']['data'] != null
            ? (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList()
            : (response['data']['data']);
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }

  void dismissDialog() {
    emit(state.copyWith(status: StateStatus.loaded, isVisibi: true));
  }

  void changeFirstState(
      {required bool firstInbox, required bool firstSolved, required bool firstComment, required bool firstLChat}) {
    emit(state.copyWith(firstSolved: firstSolved, firstComment: firstComment, firstInbox: firstInbox, firstLChat: firstLChat));
  }

  Future<List<ChatMessage>> fetchChatFromNetwork(
      {int page = 1, int index = 0, bool isComment = false, bool isLoadmore = false}) async {
    try {
      int aa = state.chats.isEmpty ? 0 : state.chats.last.datecreate;
      final response = isLoadmore
          ? await chatRepo.fetchChat(isLoadmore: aa, index: index)
          : await chatRepo.fetchChat(page: page, index: index);
      //     .onError((String error, stackTrace) {
      //   emit(state.copyWith(status: StateStatus.failure, mess: error));
      // });
      if (response != null) {
        int total = response['data']['total'];
        int to = (response['data']['to']) != null ? response['data']['to'] : response['data']['total'];
        print("data from fetch firstInbox $response");
        if (to == total) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        List<ChatMessage> datas = (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList();
        if (isComment) {
          emit(state.copyWith(status: StateStatus.loaded, chats: datas, canLoadmore: false));
        }
        return datas;
      } else {
        emit(state.copyWith(canLoadmore: false));
        return [];
      }
    } on AppException catch (e) {
      tryCatchError(e);
      return [];
    }
  }

  void tryCatchError(AppException e) {
    bool showError = true;
    if (e is TimeOutException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, mess: 'TimeOutException', isVisibi: true));
    } else if (e is NoInternet) {
      emit(state.copyWith(status: StateStatus.noInternet, mess: 'NoInternet', isVisibi: true));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, mess: 'PageNotFoundException', isVisibi: true));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, mess: 'ManyRequestException', isVisibi: true));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, mess: 'UnauthorisedException', isVisibi: true));
    } else if (e is BadRequestException) {
      emit(state.copyWith(status: StateStatus.handleByStatusCode, mess: 'BadRequestException', isVisibi: true));
    }
  }

  Future<void> fetchParamsDynamic() async {
    await chatRepo.fetchParamsDynamic().then((value) {
      DynamicFilterChat data = DynamicFilterChat.fromJson(value['data']);
      List<ParentFilter> itemRow = [
        ParentFilter(subject: 'Channels', itemFilter: [
          ItemFilter(title: 'Zalo', sendQuery: "zalo"),
          ItemFilter(title: 'Chat', sendQuery: "chat"),
          ItemFilter(title: 'Facebook', sendQuery: "facebook")
        ]),
        ParentFilter(subject: 'Options', itemFilter: [
          ItemFilter(title: 'Trả lời', sendQuery: "is_reply"),
          ItemFilter(title: 'Chưa trả lời', sendQuery: "no_reply"),
          ItemFilter(title: 'Có số điện thoại', sendQuery: "phone"),
          ItemFilter(title: 'Đã xử lý', sendQuery: "is_closed"),
          ItemFilter(title: 'Chưa xử lý', sendQuery: "no_closed")
        ]),
        ParentFilter(subject: 'Assignee', itemFilter: [for (var item in data.users ?? []) AgentChat.convertToItemFilter(item)]),
        ParentFilter(subject: 'Fanpage', itemFilter: [for (var item in data.fanpages ?? []) Fanpages.convertToItemFilter(item)]),
        ParentFilter(subject: 'Tags', itemFilter: [for (var item in data.tags ?? []) Tags.convertToItemFilter(item)])
      ];
      print('DynamicFilterChat ${state.dynamicFilter}');
      emit(state.copyWith(status: StateStatus.loaded, dynamicFilter: data, rowDialogFilter: itemRow));
    });
  }

  Future fetchChats({required int index, bool? first = false, bool? isBackChat = false, bool loadingShadow = false}) async {
    int page = 1;
    if (!loadingShimmer) {
      emit(state.copyWith(status: StateStatus.loading));
      loadingShimmer = true;
    }
    if (loadingShadow) {
      emit(state.copyWith(status: StateStatus.loadingShadow));
    }
    emit(state.copyWith(page: 1));
    if (index == 0) {
      if (state.firstInbox == false || isBackChat == true) {
        if (!state.firstInbox) {
          emit(state.copyWith(status: StateStatus.loading));
        }
        emit(state.copyWith(firstInbox: true, pageIndex: 0));
        print('state.firstInbox1 ${state.firstInbox}');
        await fetchChatFromNetwork(page: page, index: index);
        await handleLogicInbox(page, first);
      } else if (state.firstInbox == true) {
        emit(state.copyWith(pageIndex: 0));
        print('state.firstInbox2 ${state.firstInbox}');
        handleLogicInbox(page, first);
      }
    } else if (index == 1) {
      if (state.firstComment == false || isBackChat == true) {
        print('firstComment false');
        if (!state.firstComment) {
          emit(state.copyWith(status: StateStatus.loadingShadow));
        }
        await fetchChatFromNetwork(
          page: page,
          index: index,
          isComment: true,
        );
        // await handleLogicComment(page);
        emit(state.copyWith(firstComment: true, pageIndex: 1));
      } else if (state.firstComment == true) {
        emit(state.copyWith(status: StateStatus.loadingShadow, pageIndex: 1));
        print('firstComment true');
        handleLogicComment(page);
      }
    } else if (index == 2) {
      if (state.firstLChat == false || isBackChat == true) {
        if (!state.firstLChat) {
          emit(state.copyWith(status: StateStatus.loadingShadow));
        }
        final chatMessage = await fetchChatFromNetwork(
          page: page,
          index: index,
        );
        await handleLogicChat(page);
        emit(state.copyWith(firstLChat: true, pageIndex: 2));
      } else if (state.firstLChat == true) {
        handleLogicChat(page);
      }
    } else if (index == 3) {
      getChatsSolved(page, index, isBackChat!);
    }
  }

  Future<void> handleLogicChat(int page) async {
    emit(state.copyWith(status: StateStatus.loadingShadow, pageIndex: 2));
    IsarService().getAllChatFromChannel().then((value) async {
      if (value.isNotEmpty) {
        log('when not first getAllChatFromChannel $value');
        emit(state.copyWith(chats: value, status: StateStatus.loaded, canLoadmore: false));
      } else if (value.isEmpty) {
        try {
          var ss = await ChatRepository().fetchChat(page: page, index: 2).then((response) async {
            response['data']['data'] != null
                ? (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList()
                : (response['data']['data']);
            int total = response['data']['total'];
            int to = (response['data']['to']) != null ? response['data']['to'] : response['data']['total'];
            print("data from fetch $response");
            (to == total)
                ? emit(state.copyWith(status: StateStatus.loaded, canLoadmore: false))
                : emit(state.copyWith(status: StateStatus.loaded, canLoadmore: true));
            emit(state.copyWith(status: StateStatus.loaded, canLoadmore: false, chats: value));
          });
        } on AppException catch (e) {
          tryCatchError(e);
        }
      }
    });
  }

  Future<void> handleLogicComment(int page) async {
    IsarService().getAllChatFromComment('comment').then((value) async {
      emit(state.copyWith(status: StateStatus.loadingShadow));
      if (value.isNotEmpty) {
        log('when not first comment $value');
        emit(state.copyWith(chats: value, status: StateStatus.loaded, canLoadmore: false));
      } else if (value.isEmpty) {
        try {
          await ChatRepository().fetchChat(page: page, index: 1).then((response) async {
            response['data']['data'] != null
                ? (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList()
                : (response['data']['data']);
            int total = response['data']['total'];
            int to = (response['data']['to']) != null ? response['data']['to'] : response['data']['total'];
            print("data from fetch $response");
            if (to == total) {
              emit(state.copyWith(canLoadmore: false));
            } else {
              emit(state.copyWith(canLoadmore: true));
            }
            emit(state.copyWith(status: StateStatus.loaded, canLoadmore: false, chats: value));
          });
        } on AppException catch (e) {
          tryCatchError(e);
        }
      }
    });
  }

  void filterChat(
      {List<String>? tags, List<String>? options, List<String>? fanpages, List<String>? channels, List<String>? assignee}) {
    String queryOption = '';
    String queryTags = '';
    String queryChannels = '';
    String queryAssignee = '';
    String queryFanpage = '';
    if (options!.isNotEmpty) {
      queryOption = options.join(',');
      print('options $queryOption');
    }
    if (tags!.isNotEmpty) {
      queryTags = tags.join(',');
      print('queryTags $queryTags');
    }
    if (fanpages!.isNotEmpty) {
      queryFanpage = fanpages.join(',');
      print('queryFanpage $queryFanpage');
    }
    if (channels!.isNotEmpty) {
      queryChannels = channels.join(',');
      print('queryChannels $queryChannels');
    }
    if (assignee!.isNotEmpty) {
      queryAssignee = assignee.join(',');
      print('queryAssignee $queryAssignee');
    }
    // emit(state.copyWith(status: StateStatus.loadingShadow, enableFilter: true));
  }

  Future<void> handleLogicInbox(int page, bool? first) async {
    IsarService().getAllChatFromType('inbox').then((value) async {
      if (value.isEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        List<ChatMessage> chatMessage = await fetchChatFromNetwork(page: page, index: 0);
        // if (state.mess != 'ManyRequestException') {
        //   emit(state.copyWith(status: StateStatus.loaded, chats: chatMessage, canLoadmore: false));
        // } else {
        emit(state.copyWith(
            status: StateStatus.handleByStatusCode, chats: chatMessage, mess: state.mess, canLoadmore: false, isVisibi: true));
        // }
      } else if (value.isNotEmpty) {
        //first ==true when called initState
        if (first == true) {
          fetchChatUnRead().then((data) async {
            await IsarService().getAllChatFromType('inbox').then((values) {
              if (state.status != StateStatus.handleByStatusCode) {
                emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false));
                log('check data when chats NotEmptys fetchChatUnRead $values');
              }
            });
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        } else if (first == false) {
          // emit(state.copyWith(status: StateStatus.loading));
          IsarService().getAllChatFromType('inbox').then((values) {
            print('when not first $values');
            emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false));
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        }
      }
    });
  }

  void getChatsSolved(int page, int index, bool isBackChat) async {
    if (state.firstSolved == false || isBackChat == true) {
      if (!state.firstSolved) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
      }
      await fetchChatFromNetwork(page: page, index: 3, isComment: true);
      // await IsarService().checkTime();
      emit(state.copyWith(firstSolved: true, pageIndex: 3));
      // await handleLogicSovled(page, index);
    } else if (state.firstSolved == true) {
      emit(state.copyWith(pageIndex: 3));
      handleLogicSovled(page, 3);
    }
  }

  Future<void> handleLogicSovled(int page, int index) async {
    emit(state.copyWith(status: StateStatus.loadingShadow, pageIndex: 3));
    IsarService().getChatFlag().then((values) async {
      if (values.isNotEmpty) {
        emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false));
        log('NotEmptysss handleLogicSovledSecond ${values.length}');
      } else if (values.isEmpty) {
        try {
          fetchChatFromNetwork(page: page, index: 3);
          await IsarService().getChatFlag().then((value) {
            emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false));
          });
        } on AppException catch (e) {
          tryCatchError(e);
        }
      }
    });
  }

  Future<void> handleLogicSovledFirst(int page, int index) async {
    await IsarService().getChatFlag().then((values) async {
      // if (values.isNotEmpty) {
      emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false, firstSolved: true, pageIndex: 3));
      log('1check data when chats NotEmptyss ${values.length}');
      // } else if (values.isEmpty) {
      //   emit(state.copyWith(status: StateStatus.loaded, canLoadmore: false, chats: [], firstSolved: true, pageIndex: 3));
      // }3
    });
  }

  Future resultFromIndex(int page, int index, String condition, {bool isComment = false}) {
    return IsarService().getAllChatFromType(condition).then((data) async {
      if (data.isNotEmpty) {
        emit(state.copyWith(chats: data, status: StateStatus.loaded, canLoadmore: false));
        log('check data when chats NotEmptys $data');
      } else if (data.isEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        List<ChatMessage> chatMessages = await fetchChatFromNetwork(page: page, index: 0);
        emit(state.copyWith(chats: chatMessages, status: StateStatus.loaded));
      }
    });
  }

  deleteAll() async {
    var data = await IsarService().deleteAll();
    log('dada check ' + data.toString());
    emit(state.copyWith(status: StateStatus.loaded, chats: data));
  }

  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(status: StateStatus.loadingShadow));
    try {
      await ChatRepository().fetchChat(value: data, index: state.index).then((newsChat) {
        List<ChatMessage> data = newsChat['data']['data'] != null
            ? (newsChat['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList()
            : [];
        int lengthTo = (newsChat['data']['to']) != null ? newsChat['data']['to'] : newsChat['data']['total'];
        int lengthTotal = newsChat['data']['total'];

        if (lengthTo == lengthTotal) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        if (data.isEmpty) {
          emit(state.copyWith(
              status: StateStatus.searchFailure, isVisibi: false, mess: AppString.textSearchFailNameContact, canLoadmore: false));
        } else {
          emit(state.copyWith(status: StateStatus.loaded, chats: data, page: state.page));
        }
      });
    } on AppException catch (e) {
      tryCatchError(e);
    }
  }
}
