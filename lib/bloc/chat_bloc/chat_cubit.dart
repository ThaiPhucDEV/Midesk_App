import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/network/app_exception.dart';
import 'package:midesk/repositories/chat_respository.dart';
import 'package:midesk/service/isar_service/isar_service.dart';
import 'package:midesk/service/socket/socket_service_chat.dart';
import '../../model/chat/paramsChat.dart';
import '../../screen/home_screen/home_screen.dart';
import '../../service/service_singleton.dart';
import '../../utils/app_string.dart';
import 'chat_state.dart';

enum PageChat { allChat, facebook, zaloChat, liveChat, solvedChat }

class ChatCubit extends Cubit<ChatState> {
  late SocketChat socket;
  final chatRepo = ChatRepository();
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
        (idUserClose == '$idAgent')
            ? fetchChats(pageChat: state.pageChat, index: state.indexFacebook)
            : fetchChats(
                pageChat: state.pageChat,
                isBackChat: true,
                index: state.indexFacebook);
        log('close_tabb');
      });
    });
    socket.listenMessages((messages) async {
      // fetchChats(refresh: false, index: state.index);
      // if (state.status == StateStatus.loaded) {
      log('state when new message ${state.pageChat}');
      switch (state.pageChat) {
        case PageChat.allChat:
          if (isContextDetail) {
            emit(state.copyWith(
                chats: messages, countNewChat: 1, status: StateStatus.loaded));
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
                  emit(state.copyWith(
                      chats: response,
                      countNewChat: 1,
                      status: StateStatus.loaded));
                  clearBackup();
                } else {
                  // emit(state.copyWith(chats: state.chats, countNewChat: 1, status: StateStatus.loaded));
                  log('call api if no exists:::::');
                  fetchChats(
                      index: 0, isBackChat: true, pageChat: state.pageChat);
                }
              }
            });
          }
        case PageChat.facebook:
          Future.delayed(const Duration(milliseconds: 500), () async {
            if (isContextDetail) {
              emit(state.copyWith(
                  chats: messages,
                  countNewChat: 1,
                  status: StateStatus.loaded));
            } else {
              bool currentTabInbox = state.indexFacebook == 0;
              final chats = currentTabInbox
                  ? await IsarService().getListInboxFromFacebook()
                  : await IsarService().getListCommentFromFacebook();
              log('current chats facebook :: $chats');
              emit(state.copyWith(
                  chats: chats,
                  status: StateStatus.loaded,
                  pageChat: PageChat.facebook));
              clearBackup();
            }
          });
        case PageChat.liveChat:
          if (isContextDetail) {
            emit(state.copyWith(
                chats: messages, countNewChat: 1, status: StateStatus.loaded));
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
                    id_channel: messages.last.id_key == ''
                        ? messages.last.id_channel
                        : messages.last.id_key);
                response.insert(0, data);
                emit(state.copyWith(
                    chats: response,
                    countNewChat: 1,
                    status: StateStatus.loaded));
                clearBackup();
                IsarService().checkDataExists(data, 'chat cubit pageIndex 2');
              }
            }
            if (!existsChat) {
              fetchChats(isBackChat: true, pageChat: state.pageChat);
            }
          }
        // final chats = await IsarService().getAllChatChannel();
        // emit(state.copyWith(chats: chats));
        case PageChat.zaloChat:
          // final chats = fetchChats(index: 3, isBackChat: true);
          if (isContextDetail) {
            emit(state.copyWith(
                chats: messages, countNewChat: 1, status: StateStatus.loaded));
          } else {
            Future.delayed(const Duration(milliseconds: 500), () async {
              final chats = await IsarService().getAllChatZalo();
              if (chats.isEmpty) {
                var listZalo =
                    await fetchChatFromNetwork(pageChat: PageChat.zaloChat);
                emit(state.copyWith(
                    chats: listZalo,
                    status: StateStatus.loaded,
                    pageChat: PageChat.zaloChat));
              } else {
                log('current chats zalo :: $chats');
                emit(state.copyWith(
                    chats: chats,
                    status: StateStatus.loaded,
                    pageChat: PageChat.zaloChat));
              }
              clearBackup();
            });
          }
        case PageChat.solvedChat:
          // final chats = fetchChats(index: 3, isBackChat: true);
          final chats = await IsarService().getChatFlag();
          print('current chats solved:: $chats');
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
//   changeIndex(int index) {
//     emit(state.copyWith(index: index));
//     print('changeIndex===> ${state.index}');
//   }

  //get list chat UnRead
  Future fetchChatUnRead() async {
    try {
      return await chatRepo.fetchChatUnRead().then((response) async {
        return response['data']['data'] != null
            ? (response['data']['data'] as List)
                .map((e) => ChatMessage.fromRawJson(e))
                .toList()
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
  void changeFirstState(
      {required bool firstInbox,
      required bool firstSolved,
      required bool firstComment,
      required bool firstLChat}) {
    emit(state.copyWith(
        firstSolved: firstSolved,
        firstComment: firstComment,
        firstInbox: firstInbox,
        firstLChat: firstLChat));
  }

  //loaded data -> true ( show data from isar )
  // bool isLoadedData = false;
// handle fetch chat loadmore data
  Future<List<ChatMessage>> fetchChatFromNetwork(
      {int page = 1,
      int offset = 0,
      int indexFacebook = 0,
      required PageChat pageChat,
      bool isComment = false,
      bool enableFilter = false,
      List<List<String>>? filterAdvanced,
      bool isLoadMore = false}) async {
    try {
      // int offset = state.chats.isEmpty ? 0 : state.chats.length;
      int dateLoadMore = state.chats.isEmpty ? 0 : state.chats.last.datecreate;

      final response = isLoadMore
          ? await chatRepo.fetchChat(
              pageChat: pageChat,
              isLoadmore: state.canLoadmore,
              indexFacebook: indexFacebook,
              dateLoamore: dateLoadMore,
              offset: offset,
              endDate: _endDate ?? "",
              startDate: _startDate ?? "",
              filterAdvanced: filterAdvanced,
              enableFilter: enableFilter)
          : await chatRepo.fetchChat(
              offset: offset, indexFacebook: indexFacebook, pageChat: pageChat);
      emit(state.copyWith(canLoadmore: true, status: StateStatus.loaded));
      if (response != null) {
        int total = response['data']['total'];
        int to = (response['data']['to']) != null
            ? response['data']['to']
            : response['data']['total'];
        print("data from fetch firstInbox----------------");
        print("===> total :::+ $total ---- to:::  $to");
        (to == total)
            ? emit(
                state.copyWith(canLoadmore: false, status: StateStatus.loaded))
            : emit(
                state.copyWith(status: StateStatus.loaded, canLoadmore: true));

        log('state loadmoree after compare ${state.canLoadmore}');
        List<ChatMessage> result = (response['data']['data'] as List)
            .map((e) => ChatMessage.fromRawJson(e))
            .toList();
        // if (isComment && state.pageChat == PageChat.facebook) {
        //   emit(state.copyWith(status: StateStatus.loaded, chats: result, canLoadmore: false));
        //   clearBackup();
        // }
        emit(state.copyWith(
          status: StateStatus.loaded,
          firstSolved: true,
          firstInbox: true,
          firstZaloChat: true,
          firstComment: true,
          firstLChat: true,
          // canLoadmore: false
        ));
        log('state loadmoree ${state.canLoadmore}');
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
    log('handle Code tryCatchError $e');
    if (e is TimeOutException) {
      // emit(state.copyWith(status: StateStatus.handleByStatusCode, mess: 'TimeOutException', isVisibi: true));
    } else if (e is NoInternet) {
      emit(state.copyWith(
          status: StateStatus.noInternet, mess: 'NoInternet', isVisibi: true));
    } else if (e is PageNotFoundException) {
      emit(state.copyWith(
          status: StateStatus.handleByStatusCode,
          mess: 'PageNotFoundException',
          isVisibi: true));
    } else if (e is ManyRequestException) {
      emit(state.copyWith(
          status: StateStatus.handleByStatusCode,
          mess: 'ManyRequestException',
          isVisibi: true));
    } else if (e is UnauthorisedException) {
      emit(state.copyWith(
          status: StateStatus.handleByStatusCode,
          mess: 'UnauthorisedException',
          isVisibi: true));
    } else if (e is BadRequestException) {
      emit(state.copyWith(
          status: StateStatus.handleByStatusCode,
          mess: 'BadRequestException',
          isVisibi: true));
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
        ParentFilter(subject: 'Assignee', itemFilter: [
          for (var item in data.users ?? []) AgentChat.convertToItemFilter(item)
        ]),
        ParentFilter(subject: 'Fanpage', itemFilter: [
          for (var item in data.fanpages ?? [])
            Fanpages.convertToItemFilter(item)
        ]),
        ParentFilter(subject: 'Tags', itemFilter: [
          for (var item in data.tags ?? []) Tags.convertToItemFilter(item)
        ])
      ];
      filterDynamic = data;
      backupFilter = itemRow;
      emit(state.copyWith(dynamicFilter: data, rowDialogFilter: itemRow));
    }).onError((AppException error, stackTrace) {
      tryCatchError(error);
    });
  }

  //fetch list chats
  Future fetchChats(
      {int index = -1,
      bool? first = false,
      bool? isBackChat = false,
      bool loadingShadow = false,
      PageChat pageChat = PageChat.allChat}) async {
    //set mode filter chat and current context
    int page = 1;
    isContextDetail = false;
    enableFilterChat = false;
    //check variable loadingShimmer to hide/show once loading
    if (!loadingShimmer) {
      loadingShimmer = true;
      emit(state.copyWith(status: StateStatus.loading));
    }
    //show loading widget
    if (loadingShadow) emit(state.copyWith(status: StateStatus.loadingShadow));
    emit(state.copyWith(page: 1, pageChat: pageChat, indexFacebook: index));
    log('current page Chat:: ${state.pageChat}');

    switch (pageChat) {
      //handle all inbox
      case PageChat.allChat:
        emit(state.copyWith(pageChat: pageChat));
        if (!state.firstInbox || isBackChat == true) {
          // if firstInbox is false -> show loading
          if (!state.firstInbox) {
            emit(state.copyWith(
                status: StateStatus.loading, pageIndex: 0, firstInbox: true));
          }
          log('state.firstInbox ${state.firstInbox} ${state.pageChat}');
          //get new data
          var data = await fetchChatFromNetwork(
              page: page, indexFacebook: -1, pageChat: pageChat);
          if (state.pageChat == pageChat) {
            emit(state.copyWith(
                status: StateStatus.loaded,
                chats: data,
                canLoadmore: false,
                pageIndex: 0,
                firstInbox: true));
            clearBackup();
          }
        } else if (state.firstInbox) {
          emit(state.copyWith(pageChat: pageChat, firstInbox: true));
          print(
              'state.firstInbox =>  ${state.firstInbox} pageIndexx ${state.pageChat}');
          handleLogicInbox(page, first, pageChat);
        }
      //handle facebook
      case PageChat.facebook:
        if (!state.firstComment || isBackChat == true) {
          // if firstInbox is false -> show loading
          if (!state.firstComment) {
            emit(state.copyWith(
                status: StateStatus.loadingShadow, firstComment: true));
          }
          var data = await fetchChatFromNetwork(
              page: page,
              indexFacebook: index,
              isComment: true,
              pageChat: pageChat);
          emit(state.copyWith(firstComment: true, chats: data));
          // await handleLogicComment(page);
        } else if (state.firstComment) {
          log('comment fb ${state.firstComment}');
          bool isInboxFb = index == 0;

          List<ChatMessage> dataIsar;
          if (isInboxFb) {
            dataIsar = await IsarService().getListInboxFromFacebook();
            emit(state.copyWith(
                status: StateStatus.loaded,
                chats: dataIsar,
                canLoadmore: false));
          } else {
            dataIsar = await IsarService().getListCommentFromFacebook();
            emit(state.copyWith(
                status: StateStatus.loaded,
                chats: dataIsar,
                canLoadmore: false));
          }
          if (dataIsar.isEmpty) {
            dataIsar = await fetchChatFromNetwork(
                pageChat: PageChat.facebook, indexFacebook: isInboxFb ? 0 : 1);
            emit(state.copyWith(
                status: StateStatus.loaded,
                chats: dataIsar,
                canLoadmore: false));
          }
          // handleLogicComment(page, pageChat);
        }
      //handle livechat
      case PageChat.liveChat:
        emit(state.copyWith(pageChat: pageChat));
        if (state.firstLChat == false || isBackChat == true) {
          if (!state.firstLChat) {
            emit(state.copyWith(status: StateStatus.loadingShadow));
          }
          var data = await fetchChatFromNetwork(
              page: page, indexFacebook: -1, pageChat: pageChat);
          if (pageChat == state.pageChat) {
            emit(state.copyWith(
                status: StateStatus.loaded,
                chats: data,
                canLoadmore: false,
                firstLChat: true,
                pageIndex: 2));
            clearBackup();
          }
        } else if (state.firstLChat == true) {
          print('firstLChat ${state.pageChat}');
          emit(state.copyWith(pageChat: pageChat));
          handleLogicLiveChat(page, pageChat);
        }
      case PageChat.zaloChat:
        if (state.firstZaloChat == false || isBackChat == true) {
          var data = await fetchChatFromNetwork(page: page, pageChat: pageChat);
          emit(state.copyWith(
              status: StateStatus.loaded,
              chats: data,
              canLoadmore: false,
              firstZaloChat: true));
        } else {
          var listChatZalo = await IsarService().getAllChatZalo();
          emit(state.copyWith(status: StateStatus.loadingShadow));
          if (listChatZalo.isNotEmpty) {
            emit(state.copyWith(
                status: StateStatus.loaded,
                chats: listChatZalo,
                canLoadmore: false));
          } else {
            var data =
                await fetchChatFromNetwork(page: page, pageChat: pageChat);
            emit(state.copyWith(
                status: StateStatus.loaded, chats: data, canLoadmore: false));
          }
          clearBackup();
        }
      //handle solved chat
      case PageChat.solvedChat:
        handleChatSolved(page, pageChat, isBackChat!);
      default:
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
  Future<void> handleLogicLiveChat(int page, PageChat pageChat) async {
    bool equalCurrentPage = state.pageChat == pageChat;
    emit(state.copyWith(pageIndex: 2));
    // emit(state.copyWith(status: StateStatus.loadingShadow, pageIndex: 2));
    IsarService().getAllChatChannel().then((value) async {
      if (value.isNotEmpty) {
        log('when not first getAllChatFromChannel isNotEmpty ${value.length}');
        emit(state.copyWith(
            chats: value, status: StateStatus.loaded, canLoadmore: false));
        clearBackup();
      } else if (value.isEmpty) {
        log('when not first getAllChatFromChannel isEmpty ${value.length}');
        try {
          await chatRepo
              .fetchChat(
                  offset: page, indexFacebook: -1, pageChat: state.pageChat)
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
            emit(state.copyWith(
                status: StateStatus.loaded,
                canLoadmore: to == total ? false : true));
            if (equalCurrentPage) {
              emit(state.copyWith(
                  status: StateStatus.loaded,
                  canLoadmore: false,
                  chats: value));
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
  Future<void> handleLogicComment(int page, PageChat pageChat) async {
    bool equalCurrentPage = state.pageChat == pageChat;
    IsarService().getListInboxFromFacebook().then((value) async {
      emit(state.copyWith(status: StateStatus.loadingShadow));
      if (value.isNotEmpty) {
        log('when not first comment $value');
        emit(state.copyWith(
            chats: value, status: StateStatus.loaded, canLoadmore: false));
        clearBackup();
      } else if (value.isEmpty) {
        try {
          await chatRepo
              .fetchChat(
                  offset: page,
                  indexFacebook: state.indexFacebook,
                  pageChat: state.pageChat)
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
            log("data from fetch $response");
            if (to == total) {
              emit(state.copyWith(canLoadmore: false));
            } else {
              emit(state.copyWith(canLoadmore: true));
            }
            if (equalCurrentPage) {
              emit(state.copyWith(
                  status: StateStatus.loaded,
                  canLoadmore: false,
                  chats: value));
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

//check variable loadMoreChat to call api
  bool loadMoreChat = false;
  //Load more chat
  void loadMoreChats() async {
    loadMoreChat = true;
    emit(state.copyWith(status: StateStatus.loaded, canLoadmore: true));
    if (state.canLoadmore == false) return;
    log('loadmoree ${state.canLoadmore}');
    List<List<String>> listQuery = [
      _channels ?? [],
      _options ?? [],
      _assignee ?? [],
      _fanpages ?? [],
      _tags ?? []
    ];
    List<ChatMessage> data = await fetchChatFromNetwork(
        pageChat: state.pageChat,
        isComment: state.indexFacebook != -1,
        enableFilter: state.enableFilter,
        isLoadMore: state.canLoadmore,
        indexFacebook: state.indexFacebook,
        offset: state.chats.length,
        filterAdvanced: listQuery);
    emit(state.copyWith(
        status: StateStatus.loaded,
        chats: [...state.chats, ...data],
        page: state.page));
    loadMoreChat = false;
    clearBackup();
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

    if (setEnableFilter) emit(state.copyWith(enableFilter: false));
  }

//enable and disable alert filter
  updateAlertFilter(bool data) {
    emit(state.copyWith(alertFilter: data, status: StateStatus.loaded));
    log('updateAlertFilter  ${state.alertFilter}');
  }

  // action submit filter chat
  Future filterChat(
      {List<String>? tags,
      List<String>? options,
      List<String>? fanpages,
      List<String>? channels,
      List<String>? assignee,
      String? search,
      String startDate = '',
      String endDate = ''}) async {
    emit(state.copyWith(status: StateStatus.loadingShadow, enableFilter: true));
    List<List<String>> data = [
      channels ?? [],
      options ?? [],
      assignee ?? [],
      fanpages ?? [],
      tags ?? []
    ];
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
    await chatRepo
        .fetchChat(
            filterAdvanced: data,
            dataSearch: search,
            indexFacebook: state.indexFacebook,
            enableFilter: true,
            startDate: startDate,
            endDate: endDate,
            pageChat: state.pageChat)
        .then((value) {
      var data = (value['data']['data'] as List)
          .map((e) => ChatMessage.fromRawJson(e))
          .toList();
      emit(state.copyWith(
          status: StateStatus.loaded,
          enableFilter: true,
          chats: data,
          canLoadmore: false,
          pageChat: PageChat.allChat));
    });
  }

  //handle logic Tab inbox
  Future<void> handleLogicInbox(
      int page, bool? first, PageChat pageChat) async {
    // bool equalCurrentPage = state.pageIndex == index;
    IsarService().getAllChatType('inbox', isComment: true).then((value) async {
      if (value.isEmpty) {
        log('valuee handleLogicInbox isEmpty -----');
        emit(state.copyWith(status: StateStatus.loadingShadow));
        List<ChatMessage> chatMessage = await fetchChatFromNetwork(
            page: page, indexFacebook: 0, pageChat: state.pageChat);
        // if (state.mess != 'ManyRequestException') {
        //   emit(state.copyWith(status: StateStatus.loaded, chats: chatMessage, canLoadmore: false));
        // } else {
        if (state.pageChat == pageChat) {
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
        log('valuee isNotEmpty ------');
        //first ==true when called initState
        if (first == true) {
          emit(state.copyWith(status: StateStatus.loadingShadow));
          await fetchChatUnRead().then((data) async {
            print('fetch data iunread');
            await IsarService().getAllChatType('inbox').then((values) {
              if (state.status != StateStatus.handleByStatusCode) {
                if (state.pageChat == pageChat) {
                  emit(state.copyWith(
                      chats: values,
                      status: StateStatus.loaded,
                      canLoadmore: false));
                  clearBackup();
                  log('fetchChatUnRead $values');
                }
              }
            });
          }).onError((String error, stackTrace) {
            emit(state.copyWith(status: StateStatus.failure, mess: error));
          });
        } else if (first == false) {
          log("firstt $first");
          // emit(state.copyWith(status: StateStatus.loading));
          IsarService().getAllChatType('inbox').then((values) {
            if (state.pageChat == pageChat) {
              emit(state.copyWith(
                  chats: values,
                  status: StateStatus.loaded,
                  canLoadmore: false));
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
  void handleChatSolved(int page, PageChat pageChat, bool isBackChat) async {
    if (state.firstSolved == false || isBackChat == true) {
      if (state.firstSolved == false) {
        emit(state.copyWith(status: StateStatus.loadingShadow));
      }
      var data =
          await fetchChatFromNetwork(page: page, pageChat: state.pageChat);
      log('solved chat isBack $isBackChat');
      // await IsarService().checkTime();
      //notify for UI to rebuild
      emit(state.copyWith(
          status: StateStatus.loaded, firstSolved: true, chats: data));
    } else if (state.firstSolved) {
      IsarService().getChatFlag().then((values) async {
        if (values.isNotEmpty) {
          emit(state.copyWith(
              chats: values,
              status: StateStatus.loaded,
              canLoadmore: false,
              dateUpdate: '${DateTime.now().millisecond}'));
          log('handleChatSolved ${values.length}');
        } else {
          try {
            await fetchChatFromNetwork(page: page, pageChat: state.pageChat);
            IsarService().getChatFlag().then((value) {
              emit(state.copyWith(
                  chats: values,
                  status: StateStatus.loaded,
                  canLoadmore: false,
                  dateUpdate: '${DateTime.now().millisecond}'));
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
      await chatRepo
          .fetchChat(
              dataSearch: data,
              indexFacebook: state.indexFacebook,
              pageChat: state.pageChat)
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
        if (data.isEmpty) {
          emit(state.copyWith(
              status: StateStatus.searchFailure,
              isVisibi: false,
              mess: AppString.textSearchFailNameContact,
              canLoadmore: false));
        } else {
          emit(state.copyWith(
              status: StateStatus.loaded, chats: data, page: state.page));
        }
      });
    } on AppException catch (e) {
      log('handle Code searchContactsCubit $e');
      tryCatchError(e);
    }
  }
}
