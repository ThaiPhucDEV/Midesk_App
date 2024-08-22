import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/state_manager.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/respository/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import '../../model/chat/paramsChat.dart';
import '../../screen/home_screen/home_screen.dart';
import '../../service/service_location.dart';
import '../../utils/app_string.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  late SocketChat socket;
  ChatRepository chatRepo = ChatRepository();
  int? result;
  static List<ChatMessage> chatsOriginal = [];
  bool loadingShimmer = false;
  // check current context is Detail or List chat
  static bool isContextDetail = false;
  // turn on mode filter Chat
  static bool enableFilterChat = false;
  int numPage = 0;
  ChatCubit(this.socket) : super(ChatState()) {
    int idAgent = locator<UserLocator>().getId();
    socket.connect();
    socket.listenCloseTab((data) {
      String idChat = data['id'];
      String idUserClose = data['accountid'];
      IsarService().notifyCloseChat(idChat).then((value) async {
        (idUserClose == '$idAgent') ? fetchChats(index: state.pageIndex) : fetchChats(index: state.pageIndex, isBackChat: true);
        log('close_tabb');
      });
    });
    socket.listenMessages((messages) async {
      // fetchChats(refresh: false, index: state.index);
      // if (state.status == StateStatus.loaded) {
      switch (state.pageIndex) {
        case 0:
          if (isContextDetail) {
            emit(state.copyWith(chats: messages, countNewChat: 1, status: StateStatus.loaded));
          } else {
            IsarService().getAllChatType('inbox').then((chats) {
              if (mountedSocket == false) {
                List<ChatMessage> listMessage = [];
                var element = ChatMessage();
                // outPuts.addAll(messages);
                // String keyLocal = ChatMessage.encode(outPuts);
                // PreferenceUtils.setString("newChat", keyLocal);
                for (var item in state.chats) {
                  if (messages.last.id_key == item.id_key) {
                    listMessage = messages;
                    element = item;
                    // chats.remove(item);
                    // result = 1 + item.countNew;
                    // item.countNew = result ?? 0;
                    // await IsarService().saveAllChatMessage(data: item);
                  }
                }
                if (listMessage.isNotEmpty) {
                  List<ChatMessage> payloads = state.chats.toList();
                  List<ChatMessage> response = [];
                  payloads.remove(element);
                  response = payloads;
                  var data = listMessage.last.copyWith(
                      message: listMessage.last.message,
                      name: element.name,
                      avatar: element.avatar,
                      reply: listMessage.last.reply,
                      assign_name: element.assign_name,
                      id_key: element.id_key,
                      id_channel: element.id_channel,
                      seen: false,
                      tags: element.tags,
                      countNew: 1);
                  response.insert(0, data);
                  IsarService().checkDataExists(data, 'chat cubit pageIndex 0');
                  emit(state.copyWith(chats: response, countNewChat: 1, status: StateStatus.loaded));
                  clearBackup();
                }
                // emit(state.copyWith(chats: state.chats, countNewChat: 1, status: StateStatus.loaded));
                if (listMessage.isEmpty) {
                  //handle data when 1st connected
                  print('call api if no exists:::::');
                  fetchChats(index: 0, isBackChat: true);
                }
              }
            });
          }
        case 1:
          Future.delayed(const Duration(milliseconds: 500), () async {
            final chats = await IsarService().getAllChatType('comment');
            if (isContextDetail) {
              emit(state.copyWith(chats: messages, countNewChat: 1, status: StateStatus.loaded));
            } else {
              log('current state $messages');
              emit(state.copyWith(chats: chats));
              clearBackup();
            }
          });
        case 2:
          if (isContextDetail) {
            emit(state.copyWith(chats: messages, countNewChat: 1, status: StateStatus.loaded));
          } else {
            bool existsChat = false;
            for (var item in state.chats) {
              if (messages.last.id_key == item.id_key) {
                existsChat == true;
                result = 1 + item.countNew;
                item.countNew = result ?? 0;
                log('messsageIDKEY ${messages.last.id_key} === itemIDKEY ${item.id_key}');
                // await IsarService().saveAllChatMessage(data: item);
                List<ChatMessage> payloads = state.chats.toList();
                List<ChatMessage> response = [];
                payloads.remove(item);
                response = payloads;
                var data = messages.last.copyWith(
                    message: messages.last.message,
                    name: item.name,
                    avatar: item.avatar,
                    reply: messages.last.reply,
                    assign_name: item.assign_name,
                    id_key: item.id_key,
                    seen: false,
                    tags: item.tags,
                    countNew: 1,
                    id_channel: messages.last.id_key == '' ? messages.last.id_channel : messages.last.id_key);
                response.insert(0, data);
                emit(state.copyWith(chats: response, countNewChat: 1, status: StateStatus.loaded));
                clearBackup();
                IsarService().checkDataExists(data, 'chat cubit pageIndex 2');
              }
            }
            if (!existsChat) {
              fetchChats(index: 2, isBackChat: true);
            }
          }
        // final chats = await IsarService().getAllChatChannel();
        // emit(state.copyWith(chats: chats));
        case 3:
          // final chats = fetchChats(index: 3, isBackChat: true);
          final chats = await IsarService().getChatFlag();
          print('check chat flag $chats');
          emit(state.copyWith(chats: chats));
        default:
          print('case default');
          final chats = await IsarService().getAllChatType('inbox');
          emit(state.copyWith(chats: chats));
      }
      emit(state.copyWith(status: StateStatus.loaded));
    });
  }
//backup for filter chat
  var filterDynamic = DynamicFilterChat();
  List<ParentFilter> backupFilter = [];
  List<String>? _tags;
  List<String>? _options;
  List<String>? _fanpages;
  List<String>? _channels;
  List<String>? _assignee;
  String? _startDate;
  String? _endDate;

  //reset state
  void resetState() {
    emit(ChatState());
  }

// update index selected Tabbar
  changeIndex(int index) {
    emit(state.copyWith(index: index));
    print('changeIndex===> ${state.index}');
  }

  //get list chat UnRead
  Future fetchChatUnRead() async {
    try {
      return await chatRepo.fetchChatUnRead().then((response) async {
        return response['data']['data'] != null
            ? (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList()
            : (response['data']['data']);
      });
    } on AppException catch (e) {
      log('handle Code fetchChatUnRead $e');
      tryCatchError(e);
    }
  }

//close dialog
  void dismissDialog() {
    emit(state.copyWith(status: StateStatus.loaded, isVisibi: true));
  }

//update state when loaded shimmer
  void changeFirstState({required bool firstInbox, required bool firstSolved, required bool firstComment, required bool firstLChat}) {
    emit(state.copyWith(firstSolved: firstSolved, firstComment: firstComment, firstInbox: firstInbox, firstLChat: firstLChat));
  }

// handle fetch chat
  Future<List<ChatMessage>> fetchChatFromNetwork(
      {int page = 1,
      int offset = 0,
      int index = 0,
      bool isComment = false,
      bool enableFilter = false,
      List<List<String>>? filterAdvanced,
      bool isLoadmore = false}) async {
    try {
      // int offset = state.chats.isEmpty ? 0 : state.chats.length;
      int dateLoadMore = state.chats.isEmpty ? 0 : state.chats.last.datecreate;

      final response = isLoadmore
          ? await chatRepo.fetchChat(
              isLoadmore: state.canLoadmore,
              index: index,
              dateLoamore: dateLoadMore,
              offset: offset,
              endDate: _endDate ?? "",
              startDate: _startDate ?? "",
              filterAdvanced: filterAdvanced,
              enableFilter: enableFilter)
          : await chatRepo.fetchChat(offset: offset, index: index);
      if (response != null) {
        int total = response['data']['total'];
        int to = (response['data']['to']) != null ? response['data']['to'] : response['data']['total'];
        print("data from fetch firstInbox $response");
        if (to == total) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        List<ChatMessage> result = (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList();
        if (isComment && state.pageIndex == index) {
          emit(state.copyWith(status: StateStatus.loaded, chats: result, canLoadmore: false));
          clearBackup();
        }
        emit(state.copyWith(
          status: StateStatus.loaded,
          // firstSolved: true,
          firstInbox: true,
          firstComment: true,
          firstLChat: true,
        ));
        clearBackup();
        return result;
      } else {
        emit(state.copyWith(canLoadmore: false));
        return [];
      }
    } on AppException catch (e) {
      log('handle Code fetchChatFromNetwork $e');
      tryCatchError(e);
      return [];
    }
  }

//handle try catch
  void tryCatchError(AppException e) {
    bool showError = true;
    log('handle Code tryCatchError $e');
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

//get list params filter
  Future<void> fetchParamsDynamic() async {
    await chatRepo.fetchParamsDynamic().then((value) {
      DynamicFilterChat data = DynamicFilterChat.fromJson(value['data']);
      List<ParentFilter> itemRow = [
        ParentFilter(subject: 'Channels', itemFilter: [
          ItemFilter(title: 'Zalo', query: "zalo"),
          ItemFilter(title: 'Chat', query: "chat"),
          ItemFilter(title: 'Facebook', query: "facebook")
        ]),
        ParentFilter(subject: 'Options', itemFilter: [
          ItemFilter(title: 'Trả lời', query: "is_reply"),
          ItemFilter(title: 'Chưa trả lời', query: "no_reply"),
          ItemFilter(title: 'Có số điện thoại', query: "phone"),
          ItemFilter(title: 'Đã xử lý', query: "is_closed"),
          ItemFilter(title: 'Chưa xử lý', query: "no_closed")
        ]),
        ParentFilter(subject: 'Assignee', itemFilter: [for (var item in data.users ?? []) AgentChat.convertToItemFilter(item)]),
        ParentFilter(subject: 'Fanpage', itemFilter: [for (var item in data.fanpages ?? []) Fanpages.convertToItemFilter(item)]),
        ParentFilter(subject: 'Tags', itemFilter: [for (var item in data.tags ?? []) Tags.convertToItemFilter(item)])
      ];
      filterDynamic = data;
      backupFilter = itemRow;
      emit(state.copyWith(dynamicFilter: data, rowDialogFilter: itemRow));
    });
  }

  //fetch list chats
  Future fetchChats({required int index, bool? first = false, bool? isBackChat = false, bool loadingShadow = false}) async {
    //set mode filter chat and current context
    int page = 1;
    isContextDetail = false;
    enableFilterChat = false;
    //show once loading
    if (!loadingShimmer) {
      loadingShimmer = true;
      emit(state.copyWith(status: StateStatus.loading));
    }
    if (loadingShadow) {
      emit(state.copyWith(status: StateStatus.loadingShadow));
    }
    emit(state.copyWith(page: 1));
    switch (index) {
      //handle inbox
      case 0:
        emit(state.copyWith(pageIndex: 0));
        if (!state.firstInbox || isBackChat == true) {
          if (!state.firstInbox) {
            emit(state.copyWith(status: StateStatus.loading, pageIndex: 0, firstInbox: true));
          }
          log('state.firstInbox ${state.firstInbox}');
          var data = await fetchChatFromNetwork(page: page, index: 0);
          if (state.pageIndex == index) {
            emit(state.copyWith(status: StateStatus.loaded, chats: data, canLoadmore: false, pageIndex: 0));
            clearBackup();
          }
        } else if (state.firstInbox) {
          emit(state.copyWith(pageIndex: 0));
          print('state.firstInbox =>  ${state.firstInbox} pageIndexx ${state.pageIndex}');
          handleLogicInbox(page, first, index);
        }
      //handle comment
      case 1:
        emit(state.copyWith(pageIndex: 1));
        if (!state.firstComment || isBackChat == true) {
          if (!state.firstComment) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
          }
          emit(state.copyWith(firstComment: true, pageIndex: 1));
          await fetchChatFromNetwork(page: page, index: index, isComment: true);
          // await handleLogicComment(page);
        } else if (state.firstComment) {
          handleLogicComment(page, index);
        }
      //handle livechat
      case 2:
        emit(state.copyWith(pageIndex: 2));
        if (state.firstLChat == false || isBackChat == true) {
          if (!state.firstLChat) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
          }
          var data = await fetchChatFromNetwork(page: page, index: index);
          if (state.pageIndex == index) {
            emit(state.copyWith(
              status: StateStatus.loaded,
              chats: data,
              canLoadmore: false,
              firstLChat: true,
              pageIndex: 2,
            ));
            clearBackup();
          }
        } else if (state.firstLChat == true) {
          print('firstLChat ${state.pageIndex}');
          emit(state.copyWith(pageIndex: 2));
          handleLogicLiveChat(page, index);
        }
      //handle solved chat
      case 3:
        emit(state.copyWith(pageIndex: 3));
        handleChatSolved(page, index, isBackChat!);
    }
  }

  //clear data backup (handle name ChatMessage when receiver new_message)
  void clearBackup() {
    // chatsOriginal = [];
    // chatsOriginal = state.chats; //old

    //check data if dont exist in array to be added
    List<ChatMessage> chats = [];
    chats.addAll(state.chats);
    for (var item in chats) {
      if (!chatsOriginal.any((e) => item.id_key == e.id_key)) {
        chatsOriginal.add(item);
      }
    }
    log('length chats ${chatsOriginal.length}');
  }

// handle logic of tab Livechat
  Future<void> handleLogicLiveChat(int page, int index) async {
    bool equalCurrentPage = state.pageIndex == index;
    emit(state.copyWith(pageIndex: 2));
    // emit(state.copyWith(status: StateStatus.loadingShadow, pageIndex: 2));
    IsarService().getAllChatChannel().then((value) async {
      if (value.isNotEmpty) {
        log('when not first getAllChatFromChannel isNotEmpty ${value.length}');
        emit(state.copyWith(chats: value, status: StateStatus.loaded, canLoadmore: false));
        clearBackup();
      } else if (value.isEmpty) {
        log('when not first getAllChatFromChannel isEmpty ${value.length}');
        try {
          await ChatRepository().fetchChat(offset: page, index: 2).then((response) async {
            response['data']['data'] != null
                ? (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList()
                : (response['data']['data']);
            int total = response['data']['total'];
            int to = (response['data']['to']) != null ? response['data']['to'] : response['data']['total'];
            print("data from fetch $response");
            emit(state.copyWith(status: StateStatus.loaded, canLoadmore: to == total ? false : true));
            if (equalCurrentPage) {
              emit(state.copyWith(status: StateStatus.loaded, canLoadmore: false, chats: value));
            }
          });
          clearBackup();
        } on AppException catch (e) {
          log('handle Code handleLogicLiveChat $e');
          tryCatchError(e);
        }
      }
    });
  }

// handle logic of comment tab
  Future<void> handleLogicComment(int page, int index) async {
    bool equalCurrentPage = state.pageIndex == index;
    IsarService().getAllChatFromComment('comment').then((value) async {
      emit(state.copyWith(status: StateStatus.loadingShadow));
      if (value.isNotEmpty) {
        log('when not first comment $value');

        emit(state.copyWith(chats: value, status: StateStatus.loaded, canLoadmore: false));
        clearBackup();
      } else if (value.isEmpty) {
        try {
          await ChatRepository().fetchChat(offset: page, index: 1).then((response) async {
            response['data']['data'] != null
                ? (response['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList()
                : (response['data']['data']);
            int total = response['data']['total'];
            int to = (response['data']['to']) != null ? response['data']['to'] : response['data']['total'];
            log("data from fetch $response");
            if (to == total) {
              emit(state.copyWith(canLoadmore: false));
            } else {
              emit(state.copyWith(canLoadmore: true));
            }
            if (equalCurrentPage) {
              emit(state.copyWith(status: StateStatus.loaded, canLoadmore: false, chats: value));
              clearBackup();
            }
          });
        } on AppException catch (e) {
          log('handle Code handleLogicComment $e');
          tryCatchError(e);
        }
      }
    });
  }

  //Load more chat
  void loadMoreChats() async {
    emit(state.copyWith(canLoadmore: true));
    if (state.canLoadmore == false) {
      return;
    } else {
      List<List<String>> listQuery = [_channels ?? [], _options ?? [], _assignee ?? [], _fanpages ?? [], _tags ?? []];
      List<ChatMessage> data = await fetchChatFromNetwork(
          enableFilter: state.enableFilter, isLoadmore: state.canLoadmore, index: state.index, offset: state.chats.length, filterAdvanced: listQuery);
      emit(state.copyWith(status: StateStatus.loaded, chats: [...state.chats, ...data], page: state.page));
      clearBackup();
    }
  }

  //clear cache query filter advanced
  clearQuery({bool setEnableFilter = false}) {
    _channels = [];
    _options = [];
    _assignee = [];
    _fanpages = [];
    _tags = [];
    _startDate = '';
    _endDate = '';
    var listFilter = state.rowDialogFilter;
    for (var item in listFilter) {
      for (var element in item.itemFilter) {
        element.checked = false;
      }
    }
    emit(state.copyWith(rowDialogFilter: listFilter));

    if (setEnableFilter) {
      emit(state.copyWith(enableFilter: false));
    }
  }

  // action submit filter chat
  void filterChat(
      {List<String>? tags,
      List<String>? options,
      List<String>? fanpages,
      List<String>? channels,
      List<String>? assignee,
      String startDate = '',
      String endDate = ''}) async {
    emit(state.copyWith(status: StateStatus.loadingShadow, enableFilter: true));
    List<List<String>> data = [channels ?? [], options ?? [], assignee ?? [], fanpages ?? [], tags ?? []];
    enableFilterChat = true; // enable filter chat

    //copy with data
    _channels = channels;
    _options = options;
    _assignee = assignee;
    _fanpages = fanpages;
    _tags = tags;
    _startDate = startDate;
    _endDate = endDate;
    // insertNotEmpty(queryFanpage, outPutData);
    await chatRepo.fetchChat(filterAdvanced: data, index: state.index, enableFilter: true, startDate: startDate, endDate: endDate).then((value) {
      var data = (value['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList();
      emit(state.copyWith(status: StateStatus.loaded, enableFilter: true, chats: data, canLoadmore: false));
    });
  }

  //handle logic Tab inbox
  Future<void> handleLogicInbox(int page, bool? first, int index) async {
    // bool equalCurrentPage = state.pageIndex == index;
    IsarService().getAllChatType('inbox').then((value) async {
      if (value.isEmpty) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
        List<ChatMessage> chatMessage = await fetchChatFromNetwork(page: page, index: 0);
        // if (state.mess != 'ManyRequestException') {
        //   emit(state.copyWith(status: StateStatus.loaded, chats: chatMessage, canLoadmore: false));
        // } else {
        if (state.pageIndex == index) {
          emit(state.copyWith(
            status: StateStatus.loaded,
            chats: chatMessage,
            mess: state.mess,
            canLoadmore: false,
            isVisibi: true,
          ));
          clearBackup();
        } // }
      } else if (value.isNotEmpty) {
        //first ==true when called initState
        if (first == true) {
          // emit(state.copyWith(status: StateStatus.loadingShadow));
          await fetchChatUnRead().then((data) async {
            print('fetch data iunread');
            await IsarService().getAllChatType('inbox').then((values) {
              if (state.status != StateStatus.handleByStatusCode) {
                if (state.pageIndex == index) {
                  print('log indexx ${state.pageIndex}');
                  emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false));
                  clearBackup();
                  log('fetchChatUnRead $values');
                }
              }
            });
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        } else if (first == false) {
          // emit(state.copyWith(status: StateStatus.loading));
          IsarService().getAllChatType('inbox').then((values) {
            log('isFirst $values');
            if (state.pageIndex == index) {
              print('log indexx2 ${state.pageIndex}');
              emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false));
              clearBackup();
            }
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        }
      }
    });
  }

  /*handle logic Tab Chat Solved*/
  void handleChatSolved(int page, int index, bool isBackChat) async {
    if (state.firstSolved == false || isBackChat == true) {
      if (state.firstSolved == false) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
      }
      await fetchChatFromNetwork(page: page, index: 3, isComment: true);
      log('solved chat isBack $isBackChat');
      // await IsarService().checkTime();
      emit(state.copyWith(firstSolved: true, pageIndex: 3));
    } else if (state.firstSolved) {
      IsarService().getChatFlag().then((values) async {
        if (values.isNotEmpty) {
          emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false, dateUpdate: '${DateTime.now().millisecond}'));
          log('handleChatSolved ${values.length}');
        } else if (values.isEmpty) {
          try {
            fetchChatFromNetwork(page: page, index: 3);
            await IsarService().getChatFlag().then((value) {
              if (state.pageIndex == index) {
                emit(state.copyWith(chats: values, status: StateStatus.loaded, canLoadmore: false, dateUpdate: '${DateTime.now().millisecond}'));
              }
            });
          } on AppException catch (e) {
            log('handle Code handleChatSolved $e');
            tryCatchError(e);
          }
        }
      });
    }
  }

//search chat contact
  Future searchContactsCubit({required String data}) async {
    emit(state.copyWith(status: StateStatus.loadingShadow));
    try {
      await ChatRepository().fetchChat(dataSearch: data, index: state.index).then((newsChat) {
        List<ChatMessage> data =
            newsChat['data']['data'] != null ? (newsChat['data']['data'] as List).map((e) => ChatMessage.fromRawJson(e)).toList() : [];
        int lengthTo = (newsChat['data']['to']) != null ? newsChat['data']['to'] : newsChat['data']['total'];
        int lengthTotal = newsChat['data']['total'];

        if (lengthTo == lengthTotal) {
          emit(state.copyWith(canLoadmore: false));
        } else {
          emit(state.copyWith(canLoadmore: true));
        }
        if (data.isEmpty) {
          emit(state.copyWith(status: StateStatus.searchFailure, isVisibi: false, mess: AppString.textSearchFailNameContact, canLoadmore: false));
        } else {
          emit(state.copyWith(status: StateStatus.loaded, chats: data, page: state.page));
        }
      });
    } on AppException catch (e) {
      log('handle Code searchContactsCubit $e');
      tryCatchError(e);
    }
  }
}
